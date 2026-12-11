import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';
import 'package:vector_tile_renderer/vector_tile_renderer.dart' as vtr;

/// 移動ログの地図に使う OpenFreeMap のスタイル（Liberty）。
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
  final styleJson = jsonDecode(
          utf8.decode(await _fetchWithCache(_styleUrl, 'liberty.json')))
      as Map<String, dynamic>;

  // 地形の陰影の画像（ne2_shaded）は、ズーム 6 以下で全世界を見るときだけ使うもので、
  // 移動ログの地図ではほとんど出ないため、読み込まないよう外す
  final sources = (styleJson['sources'] as Map<String, dynamic>)
    ..removeWhere((_, s) => (s as Map)['type'] != 'vector');
  final layers = (styleJson['layers'] as List)
      .cast<Map<String, dynamic>>()
      .where((l) => l['source'] == null || sources.containsKey(l['source']))
      .toList();
  for (final layer in layers) {
    final layout = layer['layout'];
    if (layout is Map && _showsName(layout['text-field'])) {
      layout['text-field'] = _labelExpression;
    }
  }
  styleJson['layers'] = layers;

  final providers = <String, VectorTileProvider>{};
  for (final MapEntry(:key, :value) in sources.entries) {
    final url = (value as Map)['url'] as String;
    final tileJson = jsonDecode(
            utf8.decode(await _fetchWithCache(url, 'source_$key.json')))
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

bool _showsName(Object? textField) =>
    textField != null && jsonEncode(textField).contains('name');

/// [url] を読み込み、端末の [fileName] に保存して返す。読み込めなければ、前に保存したものを返す
Future<Uint8List> _fetchWithCache(String url, String fileName) async {
  File? file;
  try {
    final dir = Directory(
        '${(await getApplicationSupportDirectory()).path}/map_style');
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
