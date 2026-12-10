import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/monitor_controller.dart';
import '../theme/app_theme.dart';
import '../utils/flags.dart';
import '../utils/format.dart';
import '../widgets/spectrum_chart.dart';
import '../widgets/trend_chart.dart';

class NodeDetailScreen extends StatefulWidget {
  const NodeDetailScreen({super.key, required this.mac});

  final String mac;

  @override
  State<NodeDetailScreen> createState() => _NodeDetailScreenState();
}

class _NodeDetailScreenState extends State<NodeDetailScreen> {
  String _axis = 'z';
  bool _useG = false;
  MonitorController? _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller = context.read<MonitorController>();
      _controller!.watchSpectrum(widget.mac, axis: _axis);
    });
  }

  @override
  void dispose() {
    final c = _controller;
    if (c != null && c.spectrumMac == widget.mac) {
      c.watchSpectrum(null);
    }
    super.dispose();
  }

  void _setAxis(String axis) {
    setState(() => _axis = axis);
    context.read<MonitorController>().watchSpectrum(widget.mac, axis: axis);
  }

  Future<void> _editLabel(MonitorController c, SensorNode node) async {
    final ctrl = TextEditingController(text: c.labelFor(node.mac, node));
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Etykieta modułu'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 24,
          decoration: const InputDecoration(
            hintText: 'np. Przednia oś',
            helperText: 'Zapisywane po MAC — przetrwa restart serwera',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Anuluj'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Zapisz'),
          ),
        ],
      ),
    );
    if (result != null) {
      await c.setLabel(node.mac, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<MonitorController>();
    final node = c.nodeByMac(widget.mac);

    if (node == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Moduł')),
        body: const Center(
          child: Text('Moduł niedostępny', style: TextStyle(color: AppColors.muted)),
        ),
      );
    }

    final label = c.labelFor(node.mac, node);
    final metrics = node.metrics;
    final status = node.status;
    final color = linkColor(node.link);
    final stale = metrics?.stale == true || !node.online;
    final scale = _useG ? (1 / g) : 1.0;
    final unit = _useG ? 'g' : 'm/s²';
    final axis = metrics?.axis(_axis);

    return Scaffold(
      appBar: AppBar(
        title: Text(label),
        actions: [
          IconButton(
            tooltip: 'Zmień etykietę',
            onPressed: () => _editLabel(c, node),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 32),
        children: [
          _Header(node: node, color: color, stale: stale),
          const SizedBox(height: 14),
          _Section(
            title: 'RMS całkowity',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_useG ? 'g' : 'm/s²',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                Switch(
                  value: _useG,
                  onChanged: (v) => setState(() => _useG = v),
                ),
              ],
            ),
            child: Text(
              metrics == null
                  ? '—'
                  : fmt(metrics.rmsTotal * scale, digits: 3, unit: unit),
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                color: stale ? AppColors.muted : AppColors.accent,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Trend RMS (po frameId)',
            child: SizedBox(
              height: 180,
              child: TrendChart(points: c.trendFor(node.mac)),
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Oś pomiarowa',
            trailing: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'x', label: Text('X')),
                ButtonSegment(value: 'y', label: Text('Y')),
                ButtonSegment(value: 'z', label: Text('Z')),
              ],
              selected: {_axis},
              onSelectionChanged: (s) => _setAxis(s.first),
            ),
            child: axis == null
                ? const Text('Brak metryk', style: TextStyle(color: AppColors.muted))
                : _AxisGrid(axis: axis, scale: scale, unit: unit),
          ),
          const SizedBox(height: 12),
          _Section(
            title: 'Widmo FFT ($_axis)',
            child: SizedBox(
              height: 200,
              child: SpectrumChart(spectrum: c.spectrum),
            ),
          ),
          if (axis != null) ...[
            const SizedBox(height: 12),
            _Section(
              title: 'RMS w pasmach',
              child: _BandBars(bandRms: axis.bandRms, scale: scale, unit: unit),
            ),
          ],
          const SizedBox(height: 12),
          _Section(
            title: 'Status i diagnostyka',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _kv('MAC', node.mac),
                _kv('RSSI', node.rssi == 0 ? '—' : '${node.rssi} dBm'),
                _kv('ODR / zakres',
                    '${node.odrHz} Hz · ±${node.rangeG} g'),
                _kv('Bateria', status?.batteryPercent == null
                    ? '—'
                    : '${status!.batteryPercent}%'
                        '${status.batteryMv == null ? '' : ' (${status.batteryMv} mV)'}'),
                _kv('Temperatura',
                    status?.temperatureC == null
                        ? '—'
                        : fmt(status!.temperatureC, digits: 1, unit: '°C')),
                _kv('Uptime modułu',
                    status == null ? '—' : fmtDuration(status.uptimeS)),
                _kv('Frame / sample rate',
                    metrics == null
                        ? '—'
                        : '#${metrics.frameId} · ${fmt(metrics.sampleRateHz, digits: 1)} Hz'),
                _kv('Lost packets', '${node.counters.lostPackets}'),
                if (node.lastError != null)
                  _kv(
                    'Ostatni błąd',
                    '${lastErrorLabel(node.lastError!.code)} — ${node.lastError!.text}',
                  ),
                ..._flagChips(
                  'Jakość',
                  decodeFlags(metrics?.qualityFlags ?? 0, qualityFlags),
                ),
                ..._flagChips(
                  'Alarmy',
                  decodeFlags(status?.alarmFlags ?? 0, alarmFlags),
                ),
                if (axis != null)
                  ..._flagChips(
                    'Flagi osi',
                    decodeFlags(axis.flags, axisFlags),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 130,
              child: Text(k,
                  style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            ),
            Expanded(
              child: Text(v,
                  style: const TextStyle(color: AppColors.text, fontSize: 13)),
            ),
          ],
        ),
      );

  List<Widget> _flagChips(String title, List<String> flags) {
    if (flags.isEmpty) return const [];
    return [
      const SizedBox(height: 8),
      Text(title, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
      const SizedBox(height: 6),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final f in flags)
            Chip(
              label: Text(f, style: const TextStyle(fontSize: 11)),
              visualDensity: VisualDensity.compact,
              backgroundColor: AppColors.surfaceAlt,
              side: const BorderSide(color: AppColors.border),
            ),
        ],
      ),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.node,
    required this.color,
    required this.stale,
  });

  final SensorNode node;
  final Color color;
  final bool stale;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${linkLabel(node.link)} · ${deviceStateLabel(node.deviceState)}'
              '${stale ? ' · nieaktualne' : ''}',
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            'id ${node.id}',
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _AxisGrid extends StatelessWidget {
  const _AxisGrid({
    required this.axis,
    required this.scale,
    required this.unit,
  });

  final AxisMetrics axis;
  final double scale;
  final String unit;

  @override
  Widget build(BuildContext context) {
    Widget cell(String t, String v) => Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t,
                    style:
                        const TextStyle(color: AppColors.muted, fontSize: 11)),
                const SizedBox(height: 2),
                Text(v,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    )),
              ],
            ),
          ),
        );

    String u(double v, {int d = 3}) => fmt(v * scale, digits: d, unit: unit);

    return Column(
      children: [
        Row(children: [
          cell('RMS', u(axis.rms)),
          cell('Peak', u(axis.peak)),
          cell('P–P', u(axis.peakToPeak)),
        ]),
        Row(children: [
          cell('Mean', u(axis.mean)),
          cell('Crest', fmt(axis.crestFactor, digits: 2)),
          cell('Kurtosis', fmt(axis.kurtosis, digits: 2)),
        ]),
        Row(children: [
          cell('Dominanta',
              '${fmt(axis.dominantFrequencyHz, digits: 1)} Hz'),
          cell('Amp. dom.', u(axis.dominantAmplitude, d: 3)),
          cell('Skew', fmt(axis.skewness, digits: 2)),
        ]),
      ],
    );
  }
}

class _BandBars extends StatelessWidget {
  const _BandBars({
    required this.bandRms,
    required this.scale,
    required this.unit,
  });

  final List<double> bandRms;
  final double scale;
  final String unit;

  static const labels = [
    '10–100',
    '100–500',
    '500–1000',
    '1–2 kHz*',
  ];

  @override
  Widget build(BuildContext context) {
    final values = List<double>.generate(
      4,
      (i) => i < bandRms.length ? bandRms[i] * scale : 0,
    );
    final maxV = values.fold<double>(0, (a, b) => a > b ? a : b);
    final denom = maxV <= 0 ? 1.0 : maxV;

    return Column(
      children: [
        for (var i = 0; i < 4; i++) ...[
          Row(
            children: [
              SizedBox(
                width: 72,
                child: Text(
                  labels[i],
                  style: TextStyle(
                    color: i == 3 ? AppColors.warn : AppColors.muted,
                    fontSize: 11,
                  ),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: values[i] / denom,
                    minHeight: 10,
                    backgroundColor: AppColors.surfaceAlt,
                    color: i == 3 ? AppColors.warn : AppColors.chartX,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 72,
                child: Text(
                  fmt(values[i], digits: 3, unit: unit),
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 11, color: AppColors.text),
                ),
              ),
            ],
          ),
          if (i < 3) const SizedBox(height: 8),
        ],
        const SizedBox(height: 6),
        const Text(
          '* Pasmo 1–2 kHz orientacyjne (poza wiarygodnym zakresem czujnika)',
          style: TextStyle(color: AppColors.muted, fontSize: 10),
        ),
      ],
    );
  }
}
