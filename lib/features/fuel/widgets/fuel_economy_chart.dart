import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/maintenance_record.dart';
import '../fuel_economy.dart';
import '../fuel_format.dart';

/// 区間ごとの燃費の折れ線グラフ。メンテナンス記録の日付に縦線を引く。
///
/// 横軸は日付。走行距離にしないのは、走行距離を入れていないメンテナンス記録も
/// 縦線として表示するため
class FuelEconomyChart extends StatelessWidget {
  /// 古い順の区間
  final List<FuelEconomyInterval> intervals;

  /// 縦線を引くメンテナンス記録
  final List<MaintenanceRecord> markers;

  /// 強調する記録（一覧で選んだ記録）
  final String? highlightedRecordId;

  /// 平均燃費。水平の破線で表示する
  final double? average;

  const FuelEconomyChart({
    super.key,
    required this.intervals,
    required this.markers,
    this.highlightedRecordId,
    this.average,
  });

  static const _dayMs = 24 * 60 * 60 * 1000;

  static double _x(DateTime date) => date.millisecondsSinceEpoch / _dayMs;

  static DateTime _date(double x) =>
      DateTime.fromMillisecondsSinceEpoch((x * _dayMs).round());

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spots = [
      for (final i in intervals) FlSpot(_x(i.end.date), i.kmPerLiter),
    ];
    final values = spots.map((s) => s.y);
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    // 目盛りの間隔。軸の上端・下端を間隔の倍数にそろえ、端の目盛りが隣と重ならないようにする
    final range = maxValue - minValue;
    final yInterval = range > 20 ? 10.0 : (range > 8 ? 5.0 : 2.0);
    // 値の幅が狭いと線がグラフの上下に張り付いて変化が誇張されるため、上下に 1 目盛り分の余白をとる
    final minY =
        ((minValue / yInterval).floor() - 1).clamp(0, double.infinity) *
            yInterval;
    final maxY = ((maxValue / yInterval).ceil() + 1) * yInterval;

    final xs = [...spots.map((s) => s.x), ...markers.map((m) => _x(m.date))];
    var minX = xs.reduce((a, b) => a < b ? a : b);
    var maxX = xs.reduce((a, b) => a > b ? a : b);
    if (maxX - minX < 1) {
      minX -= 1;
      maxX += 1;
    }

    return LineChart(
      LineChartData(
        minX: minX,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
        // 縦の補助線は、メンテナンス記録の縦線と見分けにくくなるため引かない
        gridData:
            FlGridData(drawVerticalLine: false, horizontalInterval: yInterval),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            color: scheme.primary,
            barWidth: 2,
            dotData: const FlDotData(show: true),
          ),
        ],
        extraLinesData: ExtraLinesData(
          extraLinesOnTop: false,
          horizontalLines: [
            if (average != null)
              HorizontalLine(
                y: average!,
                color: scheme.outline,
                strokeWidth: 1,
                dashArray: [4, 4],
              ),
          ],
          verticalLines: [
            for (final m in markers)
              VerticalLine(
                x: _x(m.date),
                color: m.id == highlightedRecordId
                    ? scheme.error
                    : scheme.tertiary.withValues(alpha: 0.5),
                strokeWidth: m.id == highlightedRecordId ? 2 : 1,
              ),
          ],
        ),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              interval: yInterval,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                child: Text(meta.formattedValue,
                    style: const TextStyle(fontSize: 11)),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              // 日付の文字幅でラベルが重ならないよう、横軸の目盛りは 3 つ程度に抑える
              interval: ((maxX - minX) / 3).ceilToDouble(),
              getTitlesWidget: (value, meta) {
                // 両端は目盛りの間隔とずれて隣の日付と重なりやすいので出さない
                if (value == meta.min || value == meta.max) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    DateFormat('yy/M/d').format(_date(value)),
                    style: const TextStyle(fontSize: 11),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touched) => [
              for (final t in touched)
                LineTooltipItem(
                  '${DateFormat('yyyy/MM/dd').format(intervals[t.spotIndex].end.date)}\n'
                  '${formatKmPerLiter(t.y)}',
                  TextStyle(color: scheme.onInverseSurface, fontSize: 12),
                ),
            ],
            getTooltipColor: (_) => scheme.inverseSurface,
          ),
        ),
        borderData: FlBorderData(show: false),
      ),
    );
  }
}
