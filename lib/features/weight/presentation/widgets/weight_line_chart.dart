import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Line chart of weight logs. X axis is days since the first visible log,
/// so uneven gaps between entries are drawn to scale.
class WeightLineChart extends StatelessWidget {
  final List<Map<String, dynamic>> logs; // sorted ascending by log_date

  const WeightLineChart({super.key, required this.logs});

  static DateTime _parse(dynamic v) => DateTime.parse(v.toString());

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) return const SizedBox.shrink();

    final origin = _parse(logs.first['log_date']);
    double x(Map<String, dynamic> l) =>
        _parse(l['log_date']).difference(origin).inDays.toDouble();

    final spots = [
      for (final l in logs)
        FlSpot(x(l), (l['weight_kg'] as num).toDouble()),
    ];

    var minY = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    var maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    minY = (minY - 2).clamp(20.0, 300.0);
    maxY = (maxY + 2).clamp(20.0, 300.0);

    var minX = spots.first.x;
    var maxX = spots.last.x;
    if (maxX == minX) {
      // Single point (or all on one day): avoid a zero-width axis.
      minX -= 1;
      maxX += 1;
    }
    final span = maxX - minX;

    String dateLabel(double v) {
      final d = origin.add(Duration(days: v.round()));
      return '${d.day}/${d.month}';
    }

    return AspectRatio(
      aspectRatio: 1.6,
      child: LineChart(
        LineChartData(
          minX: minX,
          maxX: maxX,
          minY: minY,
          maxY: maxY,
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                getTitlesWidget: (value, meta) {
                  if (value == meta.min || value == meta.max) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    value.toStringAsFixed(0),
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: (span / 3).ceilToDouble().clamp(1.0, double.infinity),
                getTitlesWidget: (value, meta) {
                  // Only label real data range, once per whole day.
                  if (value < spots.first.x ||
                      value > spots.last.x ||
                      value != value.roundToDouble()) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      dateLabel(value),
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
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
                    '${dateLabel(t.x)}\n${t.y.toStringAsFixed(1)} kg',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: spots.length > 2,
              color: Colors.black,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.black.withValues(alpha: 0.05),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
