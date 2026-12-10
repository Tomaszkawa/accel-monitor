import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/flags.dart';
import '../utils/format.dart';

class NodeCard extends StatelessWidget {
  const NodeCard({
    super.key,
    required this.node,
    required this.label,
    required this.onTap,
  });

  final SensorNode node;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = linkColor(node.link);
    final metrics = node.metrics;
    final stale = metrics?.stale == true || !node.online;
    final rms = metrics?.rmsTotal;
    final bat = node.status?.batteryPercent;
    final temp = node.status?.temperatureC;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.45),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    linkLabel(node.link),
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${shortMac(node.mac)} · id ${node.id} · ${deviceStateLabel(node.deviceState)}',
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _Metric(
                    title: 'RMS',
                    value: rms == null
                        ? '—'
                        : '${fmt(rms, digits: 3)} m/s²',
                    dim: stale,
                  ),
                  _Metric(
                    title: 'Dominanta Z',
                    value: metrics == null
                        ? '—'
                        : fmt(metrics.z.dominantFrequencyHz,
                            digits: 1, unit: 'Hz'),
                    dim: stale,
                  ),
                  _Metric(
                    title: 'Bateria',
                    value: bat == null ? '—' : '$bat%',
                    dim: false,
                  ),
                  _Metric(
                    title: 'Temp.',
                    value: temp == null ? '—' : fmt(temp, digits: 1, unit: '°C'),
                    dim: false,
                  ),
                ],
              ),
              if (stale && metrics != null) ...[
                const SizedBox(height: 10),
                Text(
                  'Dane nieaktualne (stale / offline)',
                  style: TextStyle(
                    color: AppColors.warn.withValues(alpha: 0.9),
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.title,
    required this.value,
    required this.dim,
  });

  final String title;
  final String value;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: dim ? AppColors.muted : AppColors.text,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
