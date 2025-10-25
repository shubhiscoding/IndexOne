import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../config/theme.dart';
import '../../models/index_model.dart';

class PerformanceChart extends StatelessWidget {
  final List<PerformanceDataPoint> data;
  final bool isPositive;

  const PerformanceChart({
    Key? key,
    required this.data,
    required this.isPositive,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(
          child: Text('No performance data available'),
        ),
      );
    }

    return SizedBox(
      height: 200,
      child: Padding(
        padding: const EdgeInsets.only(right: 16, top: 16),
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 1,
              getDrawingHorizontalLine: (value) {
                return FlLine(
                  color: AppTheme.dividerColor,
                  strokeWidth: 1,
                );
              },
            ),
            titlesData: FlTitlesData(
              show: true,
              rightTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    if (value.toInt() >= data.length) return const Text('');
                    final date = data[value.toInt()].date;
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${date.month}/${date.day}',
                        style: AppTheme.bodySmall,
                      ),
                    );
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  getTitlesWidget: (value, meta) {
                    return Text(
                      '\$${value.toStringAsFixed(0)}',
                      style: AppTheme.bodySmall,
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            minX: 0,
            maxX: (data.length - 1).toDouble(),
            minY: data.map((e) => e.value).reduce((a, b) => a < b ? a : b) * 0.95,
            maxY: data.map((e) => e.value).reduce((a, b) => a > b ? a : b) * 1.05,
            lineBarsData: [
              LineChartBarData(
                spots: data.asMap().entries.map((entry) {
                  return FlSpot(entry.key.toDouble(), entry.value.value);
                }).toList(),
                isCurved: true,
                gradient: LinearGradient(
                  colors: isPositive
                      ? [AppTheme.successColor, AppTheme.successColor.withOpacity(0.5)]
                      : [AppTheme.errorColor, AppTheme.errorColor.withOpacity(0.5)],
                ),
                barWidth: 3,
                isStrokeCapRound: true,
                dotData: FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: isPositive
                        ? [
                            AppTheme.successColor.withOpacity(0.2),
                            AppTheme.successColor.withOpacity(0.0),
                          ]
                        : [
                            AppTheme.errorColor.withOpacity(0.2),
                            AppTheme.errorColor.withOpacity(0.0),
                          ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MiniPerformanceChart extends StatelessWidget {
  final List<PerformanceDataPoint> data;
  final bool isPositive;
  final double width;
  final double height;

  const MiniPerformanceChart({
    Key? key,
    required this.data,
    required this.isPositive,
    this.width = 80,
    this.height = 40,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      width: width,
      height: height,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (data.length - 1).toDouble(),
          minY: data.map((e) => e.value).reduce((a, b) => a < b ? a : b) * 0.95,
          maxY: data.map((e) => e.value).reduce((a, b) => a > b ? a : b) * 1.05,
          lineBarsData: [
            LineChartBarData(
              spots: data.asMap().entries.map((entry) {
                return FlSpot(entry.key.toDouble(), entry.value.value);
              }).toList(),
              isCurved: true,
              color: isPositive ? AppTheme.successColor : AppTheme.errorColor,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: FlDotData(show: false),
            ),
          ],
        ),
      ),
    );
  }
}
