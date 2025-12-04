import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ChartDataPoint {
  final int datasetSize;
  final double timeMs;

  ChartDataPoint({
    required this.datasetSize,
    required this.timeMs,
  });
}

class ResultChart extends StatelessWidget {
  final List<ChartDataPoint> data;
  final Color barColor;
  final String title;

  const ResultChart({
    super.key,
    required this.data,
    required this.barColor,
    this.title = '',
  });

  String _getLabel(int size) {
    if (size >= 1000) {
      return '${(size / 1000).toInt()}K';
    }
    return size.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (data.isEmpty) {
      return Center(
        child: Text(
          'No data available',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Colors.grey,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: data.map((e) => e.timeMs).reduce((a, b) => a > b ? a : b) * 1.2,
          minY: 0,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (group) => Colors.grey.shade800,
              tooltipPadding: const EdgeInsets.all(8),
              tooltipMargin: 8,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '${_getLabel(data[groupIndex].datasetSize)} records\n${rod.toY.toStringAsFixed(2)} ms',
                  TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < data.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        _getLabel(data[value.toInt()].datasetSize),
                        style: theme.textTheme.bodySmall,
                      ),
                    );
                  }
                  return const Text('');
                },
                reservedSize: 30,
              ),
              axisNameWidget: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'Dataset Size',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.grey.shade400,
                  ),
                ),
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toStringAsFixed(0),
                    style: theme.textTheme.bodySmall,
                  );
                },
                reservedSize: 40,
              ),
              axisNameWidget: Text(
                'Time (ms)',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: Colors.grey.shade400,
                ),
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(
              color: Colors.grey.shade700,
              width: 1,
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 50,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.grey.shade800,
                strokeWidth: 1,
              );
            },
          ),
          barGroups: data.asMap().entries.map((entry) {
            final index = entry.key;
            final point = entry.value;

            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: point.timeMs,
                  color: barColor,
                  width: 40,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(6),
                    topRight: Radius.circular(6),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
