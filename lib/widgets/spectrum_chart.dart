import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

class SpectrumChart extends StatelessWidget {
  const SpectrumChart({super.key, required this.spectrum});

  final Spectrum? spectrum;

  @override
  Widget build(BuildContext context) {
    final s = spectrum;
    if (s == null || s.amplitude.isEmpty) {
      return const Center(
        child: Text(
          'Brak widma FFT',
          style: TextStyle(color: AppColors.muted, fontSize: 13),
        ),
      );
    }

    // Skip bins below ~5 Hz when scaling Y / finding peaks (per API doc).
    final spots = <FlSpot>[];
    var maxY = 0.0;
    for (var i = 0; i < s.amplitude.length; i++) {
      final f = s.freqAt(i);
      final a = s.amplitude[i];
      spots.add(FlSpot(f, a));
      if (f >= 5 && a > maxY) maxY = a;
    }
    if (maxY <= 0) maxY = 0.001;

    return LineChart(
      LineChartData(
        minX: s.startHz,
        maxX: s.freqAt(s.amplitude.length - 1),
        minY: 0,
        maxY: maxY * 1.15,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          getDrawingHorizontalLine: (_) => const FlLine(
            color: AppColors.border,
            strokeWidth: 1,
          ),
          getDrawingVerticalLine: (_) => const FlLine(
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
              reservedSize: 42,
              getTitlesWidget: (v, _) => Text(
                v.toStringAsFixed(v >= 1 ? 1 : 3),
                style: const TextStyle(color: AppColors.muted, fontSize: 10),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              interval: _niceInterval(s.freqAt(s.amplitude.length - 1)),
              getTitlesWidget: (v, _) => Text(
                v.toStringAsFixed(0),
                style: const TextStyle(color: AppColors.muted, fontSize: 10),
              ),
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touched) => [
              for (final t in touched)
                LineTooltipItem(
                  '${t.x.toStringAsFixed(1)} Hz\n${t.y.toStringAsFixed(4)} m/s²',
                  const TextStyle(color: AppColors.text, fontSize: 11),
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: false,
            color: AppColors.accent,
            barWidth: 1.4,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.accent.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

double _niceInterval(double maxHz) {
  if (maxHz <= 0) return 100;
  final raw = maxHz / 4;
  final pow10 = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  final n = raw / pow10;
  final nice = n < 1.5 ? 1 : n < 3 ? 2 : n < 7 ? 5 : 10;
  return nice * pow10;
}
