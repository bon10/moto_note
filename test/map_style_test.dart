import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:moto_note/features/ride_log/map_style.dart';

void main() {
  // OpenFreeMap の Liberty から、書き換えの対象になるレイヤーを抜き出したもの
  // 実際と同じく JSON から読んだ形（どの値も入れ替えられる Map）にするため、文字列にしてから読み直す
  Map<String, dynamic> liberty() => jsonDecode(jsonEncode({
        'version': 8,
        'sources': {
          'ne2_shaded': {'type': 'raster'},
          'openmaptiles': {'type': 'vector', 'url': 'https://example.com'},
        },
        'layers': [
          {
            'id': 'background',
            'type': 'background',
            'paint': {'background-color': '#f8f4f0'},
          },
          {'id': 'natural_earth', 'type': 'raster', 'source': 'ne2_shaded'},
          {
            'id': 'road_trunk_primary_casing',
            'type': 'line',
            'source': 'openmaptiles',
            'source-layer': 'transportation',
            'paint': {'line-color': '#e9ac77'},
          },
          {
            'id': 'road_trunk_primary',
            'type': 'line',
            'source': 'openmaptiles',
            'source-layer': 'transportation',
            'paint': {'line-color': '#fea'},
          },
          {
            'id': 'road_motorway_link',
            'type': 'line',
            'source': 'openmaptiles',
            'source-layer': 'transportation',
            'paint': {'line-color': '#fc8'},
          },
          {
            'id': 'road_major_rail',
            'type': 'line',
            'source': 'openmaptiles',
            'source-layer': 'transportation',
            'paint': {'line-color': '#bbb'},
          },
          {
            'id': 'waterway_line_label',
            'type': 'symbol',
            'source': 'openmaptiles',
            'source-layer': 'waterway',
            'minzoom': 10,
            'layout': {
              'text-field': [
                'concat',
                ['get', 'name:latin'],
                ' ',
                ['get', 'name:nonlatin'],
              ],
              'text-size': 14,
            },
            'paint': {'text-color': '#74aee9'},
          },
          {
            'id': 'highway-shield-non-us',
            'type': 'symbol',
            'source': 'openmaptiles',
            'source-layer': 'transportation_name',
            'minzoom': 8,
            'layout': {
              'icon-image': [
                'concat',
                'road_',
                ['get', 'ref_length'],
              ],
              'symbol-placement': [
                'step',
                ['zoom'],
                'point',
                11,
                'line'
              ],
              'text-field': [
                'to-string',
                ['get', 'ref'],
              ],
            },
          },
        ],
      })) as Map<String, dynamic>;

  Map<String, dynamic> layer(Map<String, dynamic> style, String id) =>
      (style['layers'] as List)
          .cast<Map<String, dynamic>>()
          .firstWhere((l) => l['id'] == id);

  test('スタイルに id を入れ、書き換える前に保存された地図の絵と区別する', () {
    final style = liberty();
    rewriteRideMapStyle(style);
    expect(style['id'], rideMapStyleId);
  });

  test('地形の陰影の画像は読み込まない', () {
    final style = liberty();
    rewriteRideMapStyle(style);
    expect((style['sources'] as Map).keys, ['openmaptiles']);
    expect(
      (style['layers'] as List).any((l) => (l as Map)['id'] == 'natural_earth'),
      isFalse,
    );
  });

  test('河川名は拡大したときだけ、日本語を優先して出す', () {
    final style = liberty();
    rewriteRideMapStyle(style);
    final label = layer(style, 'waterway_line_label');
    expect(label['minzoom'], 13);
    expect((label['layout'] as Map)['text-field'], [
      'coalesce',
      ['get', 'name:ja'],
      ['get', 'name:latin'],
      ['get', 'name'],
    ]);
  });

  test('道路の番号は、記号の画像を使わず文字で出す', () {
    final style = liberty();
    rewriteRideMapStyle(style);
    final layout = layer(style, 'highway-shield-non-us')['layout'] as Map;
    expect(layout.containsKey('icon-image'), isFalse);
    expect(layout['symbol-placement'], 'point');
    // 番号（ref）は地名ではないため、日本語の名前に書き換えない
    expect(layout['text-field'], [
      'to-string',
      ['get', 'ref'],
    ]);
  });

  test('道路の色を種類ごとに分け、線路の色は変えない', () {
    final style = liberty();
    rewriteRideMapStyle(style);
    Object? color(String id) =>
        (layer(style, id)['paint'] as Map)['line-color'];
    expect(color('road_trunk_primary'), [
      'match',
      ['get', 'class'],
      'trunk',
      '#f9b29c',
      '#fcd6a4',
    ]);
    expect(color('road_trunk_primary_casing'), [
      'match',
      ['get', 'class'],
      'trunk',
      '#c84e2f',
      '#a06b00',
    ]);
    expect(color('road_motorway_link'), '#e892a2');
    expect(color('road_major_rail'), '#bbb');
  });
}
