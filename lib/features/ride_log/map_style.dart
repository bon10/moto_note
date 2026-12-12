import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';
import 'package:vector_tile_renderer/vector_tile_renderer.dart' as vtr;

/// 移動ログの地図に使う OpenFreeMap のスタイル（Liberty）。[rewriteRideMapStyle] で書き換えて使う。
///
/// OpenFreeMap は、登録・API キー無しで、表示回数の上限なく無料で使え、商用利用もできる。
/// 地図のデータは OpenStreetMap の全世界分で、日本の外でも地図が出る
/// （https://openfreemap.org/ の「What is OpenFreeMap?」「Is commercial usage allowed?」、2026-12-12 に確認）
const _styleUrl = 'https://tiles.openfreemap.org/styles/liberty';

/// 地図の出典。OpenFreeMap の公式ページ「Attribution」で、MapLibre 以外で表示するときに示すよう
/// 求められている文「OpenFreeMap © OpenMapTiles Data from OpenStreetMap」のうち、省いてよいとされている
/// 「OpenFreeMap」を除いたもの。幅の狭い端末（iPhone SE）でも 1 行に収めるため
const openFreeMapAttribution = '© OpenMapTiles Data from OpenStreetMap';

/// 出典をタップしたときに開く、OpenStreetMap の著作権とライセンスのページ
final openStreetMapCopyrightUrl =
    Uri.parse('https://www.openstreetmap.org/copyright');

const _httpHeaders = {'User-Agent': 'MotoNote (com.bon10.motonote)'};

/// 地名の表示。日本語の名前があれば日本語、無ければローマ字、それも無ければ現地の名前を出す。
///
/// Liberty はローマ字と現地の文字を並べて「Tokyo 東京」のように出すため、日本語だけにした。
/// 地図のデータ（OpenMapTiles）は、地名と道路名に `name:ja` と `name:latin` を持っている
/// （https://tiles.openfreemap.org/planet の `vector_layers`、2026-12-12 に確認）
const _labelExpression = [
  'coalesce',
  ['get', 'name:ja'],
  ['get', 'name:latin'],
  ['get', 'name'],
];

Future<Style>? _loading;

/// 地図のスタイルを読み込む。1 回読み込んだら、アプリが動いている間は使い回す。
///
/// 読み込んだスタイルなどは端末に保存し、電波が無いときは保存したものを使う。
/// 地図のタイル自体は vector_map_tiles が端末に一時保存するため、電波が無くても
/// 見たことのある範囲は出せるが、スタイルが読めないと地図をまったく描けないため。
/// 保存したものも無ければ失敗する（呼び出し側は、地図無しで経路だけを描く）
Future<Style> loadRideMapStyle() {
  return _loading ??= _load().catchError((Object e) {
    // 次に地図を開いたときに読み込み直せるよう、失敗は使い回さない
    _loading = null;
    throw e;
  });
}

Future<Style> _load() async {
  final styleJson =
      jsonDecode(utf8.decode(await _fetchWithCache(_styleUrl, 'liberty.json')))
          as Map<String, dynamic>;

  rewriteRideMapStyle(styleJson);
  final sources = styleJson['sources'] as Map<String, dynamic>;

  final providers = <String, VectorTileProvider>{};
  for (final MapEntry(:key, :value) in sources.entries) {
    final url = (value as Map)['url'] as String;
    final tileJson =
        jsonDecode(utf8.decode(await _fetchWithCache(url, 'source_$key.json')))
            as Map<String, dynamic>;
    providers[key] = NetworkVectorTileProvider(
      urlTemplate: (tileJson['tiles'] as List).first as String,
      maximumZoom: tileJson['maxzoom'] as int? ?? 14,
      minimumZoom: tileJson['minzoom'] as int? ?? 0,
      httpHeaders: _httpHeaders,
    );
  }

  SpriteStyle? sprites;
  final sprite = styleJson['sprite'];
  if (sprite is String) {
    try {
      final index = jsonDecode(
          utf8.decode(await _fetchWithCache('$sprite.json', 'sprite.json')));
      sprites = SpriteStyle(
        index: vtr.SpriteIndexReader().read(index),
        atlasProvider: () => _fetchWithCache('$sprite.png', 'sprite.png'),
      );
    } catch (e) {
      // 記号（アイコン）が出ないだけなので、地図は描く
      debugPrint('地図の記号の読み込みに失敗しました: $e');
    }
  }

  return Style(
    theme: vtr.ThemeReader().read(styleJson),
    providers: TileProviders(providers),
    sprites: sprites,
  );
}

/// スタイルの書き換えを区別する名前。書き換えの内容を変えたら、末尾の番号を上げる。
///
/// vector_map_tiles は、描いた地図の絵を端末の一時フォルダに保存し、その区別にスタイルの `id` を使う
/// （vector_map_tiles 9.0.0-beta.13 の `src/raster/storage_image_cache.dart`）。
/// OpenFreeMap のスタイルには `id` が無く、どのスタイルも同じ `default` として扱われるため、
/// 書き換えの内容を変えても、変える前に保存された絵が使われ続けた
const rideMapStyleId = 'motonote-liberty-1';

const _water = '#aad3df';

/// 道路の色。キーは Liberty のレイヤーの id に含まれる道路の種類で、値は（道路の色, 縁の色）。
/// 種類を 2 つまとめたレイヤー（trunk_primary など）は、道路の種類（class）で色を分ける。
/// Liberty は高速道路以外がどれも同じ黄色で、国道と県道の見分けがつかなかったため
const _roadColors = <String, (Object, Object)>{
  'motorway': ('#e892a2', '#dc2a67'),
  'trunk_primary': (
    [
      'match',
      ['get', 'class'],
      'trunk',
      '#f9b29c',
      '#fcd6a4'
    ],
    [
      'match',
      ['get', 'class'],
      'trunk',
      '#c84e2f',
      '#a06b00'
    ],
  ),
  'secondary_tertiary': (
    [
      'match',
      ['get', 'class'],
      'secondary',
      '#f7fabf',
      '#ffffff'
    ],
    [
      'match',
      ['get', 'class'],
      'secondary',
      '#707d05',
      '#8f8f8f'
    ],
  ),
  '_link': ('#fcd6a4', '#a06b00'),
};

/// OpenFreeMap のスタイル（Liberty）を、移動ログの地図向けに書き換える。
///
/// 利用者が実機で「道路地図が見づらい」と感じ、openstreetmap.org の標準の地図に近い見た目を望んだため、
/// 2026-12-13 に次の書き換えを足した。地図の配信元は OpenFreeMap のままで、登録・API キーは要らない。
/// - 河川名は、ズーム 13 以上に拡大したときだけ出す。経路全体を見たとき、青い河川名が大きく繰り返し出て、
///   経路の青い線と紛れたため
/// - 国道・県道などの番号を文字で出す。Liberty の番号は、本アプリの地図を描く部品では出なかった
///   （記号の画像と文字を重ねる指定のどこが原因かは未確認）
/// - 道路・森・水・地面の色を、openstreetmap.org の標準の地図に寄せる
@visibleForTesting
void rewriteRideMapStyle(Map<String, dynamic> styleJson) {
  styleJson['id'] = rideMapStyleId;

  // 地形の陰影の画像（ne2_shaded）は、ズーム 6 以下で全世界を見るときだけ使うもので、
  // 移動ログの地図ではほとんど出ないため、読み込まないよう外す
  final sources = (styleJson['sources'] as Map<String, dynamic>)
    ..removeWhere((_, s) => (s as Map)['type'] != 'vector');
  final layers = (styleJson['layers'] as List)
      .cast<Map<String, dynamic>>()
      .where((l) => l['source'] == null || sources.containsKey(l['source']))
      .toList();
  styleJson['layers'] = layers;

  for (final layer in layers) {
    final id = layer['id'] as String;
    final paint = (layer['paint'] ??= <String, dynamic>{}) as Map;
    final layout = (layer['layout'] ??= <String, dynamic>{}) as Map;

    if (_showsName(layout['text-field'])) {
      layout['text-field'] = _labelExpression;
    }

    switch (id) {
      case 'background':
        paint['background-color'] = '#f2efe9';
      case 'landcover_wood':
        paint['fill-color'] = '#add19e';
        paint['fill-opacity'] = 1.0;
      case 'water':
        paint['fill-color'] = _water;
      case 'waterway_tunnel' || 'waterway_river' || 'waterway_other':
        paint['line-color'] = _water;
      case 'waterway_line_label':
        layer['minzoom'] = 13;
        layout['text-size'] = 11;
        paint['text-color'] = '#4d80b3';
      case 'highway-shield-non-us':
        layout.remove('icon-image');
        layout['symbol-placement'] = 'point';
        layout['text-size'] = 11;
        paint['text-color'] = '#7a3b00';
        paint['text-halo-color'] = '#ffffff';
        paint['text-halo-width'] = 2;
    }

    if (layer['source-layer'] == 'transportation' && layer['type'] == 'line') {
      for (final MapEntry(:key, value: (fill, casing)) in _roadColors.entries) {
        if (id.contains(key)) {
          paint['line-color'] = id.endsWith('_casing') ? casing : fill;
          break;
        }
      }
    }
  }
}

bool _showsName(Object? textField) =>
    textField != null && jsonEncode(textField).contains('name');

/// [url] を読み込み、端末の [fileName] に保存して返す。読み込めなければ、前に保存したものを返す
Future<Uint8List> _fetchWithCache(String url, String fileName) async {
  File? file;
  try {
    final dir =
        Directory('${(await getApplicationSupportDirectory()).path}/map_style');
    file = File('${dir.path}/$fileName');
    final response = await http
        .get(Uri.parse(url), headers: _httpHeaders)
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
    }
    await dir.create(recursive: true);
    await file.writeAsBytes(response.bodyBytes);
    return response.bodyBytes;
  } catch (e) {
    if (file != null && await file.exists()) return file.readAsBytes();
    rethrow;
  }
}
