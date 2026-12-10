import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

class TrendChart extends StatelessWidget {
  const TrendChart({super.key, required this.points});

  final List<TrendPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      return const _EmptyChart(message: 'Trend pojawi się po kolejnych oknach pomiarowych');
    }

    final t0 = points.first.at.millisecondsSinceEpoch.toDouble();
    FlSpot spot(TrendPoint p, double Function(TrendPoint) y) => FlSpot(
          (p.at.millisecondsSinceEpoch - t0) / 1000.0,
          y(p),
        );

    LineChartBarData line(Color c, double Function(TrendPoint) y) =>
        LineChartBarData(
          spots: [for (final p in points) spot(p, y)],
          isCurved: false,
          color: c,
          barWidth: 2,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(show: false),
        );

    return LineChart(
      LineChartData(
        minY: 0,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => const FlLine(
            color: AppColors.border,
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (v, _) => Text(
                v.toStringAsFixed(2),
                style: const TextStyle(color: AppColors.muted, fontSize: 10),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              interval: null,
              getTitlesWidget: (v, m) {
                if (v == m.min || v == m.max) {
                  return Text(
                    '${v.toStringAsFixed(0)}s',
                    style:
                        const TextStyle(color: AppColors.muted, fontSize: 10),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touched) => [
              for (final t in touched)
                LineTooltipItem(
                  '${t.barIndex == 0 ? 'Σ' : t.barIndex == 1 ? 'X' : t.barIndex == 2 ? 'Y' : 'Z'} '
                  '${t.y.toStringAsFixed(3)}',
                  TextStyle(color: t.bar.color, fontSize: 11),
                ),
            ],
          ),
        ),
        lineBarsData: [
          line(AppColors.text, (p) => p.rmsTotal),
          line(AppColors.chartX, (p) => p.rmsX),
          line(AppColors.chartY, (p) => p.rmsY),
          line(AppColors.chartZ, (p) => p.rmsZ),
        ],
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.muted, fontSize: 13),
      ),
    );
  }
}
