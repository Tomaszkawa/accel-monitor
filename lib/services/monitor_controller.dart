import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/accel_api.dart';
import '../models/models.dart';

enum ConnectionPhase { connecting, connected, disconnected }

class MonitorController extends ChangeNotifier {
  MonitorController({AccelApi? api}) : _api = api ?? AccelApi();

  final AccelApi _api;
  final Map<String, SensorNode> _nodesByMac = {};
  final Map<String, Queue<TrendPoint>> _trends = {};
  final Map<String, String> _labels = {};
  final Map<String, int> _lastFrameId = {};

  static const maxTrendPoints = 120;
  static const pollInterval = Duration(milliseconds: 500);
  static const spectrumInterval = Duration(seconds: 1);
  static const maxFailuresBeforeDisconnect = 4;

  ServerStatus? status;
  ConnectionPhase phase = ConnectionPhase.connecting;
  String? lastError;
  int consecutiveFailures = 0;
  int? previousUptimeS;
  bool serverRestarted = false;

  bool _foreground = true;
  bool _running = false;
  bool _disposed = false;

  /// When non-null, spectrum for this MAC+axis is polled (~1 s).
  String? spectrumMac;
  String spectrumAxis = 'z';
  Spectrum? spectrum;
  DateTime? _lastSpectrumAt;
  DateTime? _lastStatusAt;

  List<SensorNode> get nodes {
    final list = _nodesByMac.values.toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return list;
  }

  SensorNode? nodeByMac(String mac) => _nodesByMac[mac];

  List<TrendPoint> trendFor(String mac) =>
      _trends[mac]?.toList(growable: false) ?? const [];

  String labelFor(String mac, SensorNode node) {
    final custom = _labels[mac];
    if (custom != null && custom.isNotEmpty) return custom;
    if (node.name.isNotEmpty) return node.name;
    return 'Moduł ${node.id}';
  }

  Future<void> start() async {
    if (_running) return;
    _running = true;
    await _loadLabels();
    unawaited(_loop());
  }

  void setForeground(bool value) {
    _foreground = value;
    if (value && !_running) {
      start();
    }
  }

  void watchSpectrum(String? mac, {String axis = 'z'}) {
    spectrumMac = mac;
    spectrumAxis = axis;
    if (mac == null) {
      spectrum = null;
      notifyListeners();
    }
  }

  Future<void> setLabel(String mac, String label) async {
    _labels[mac] = label.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('label_$mac', _labels[mac]!);
    notifyListeners();
  }

  Future<void> _loadLabels() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys()) {
      if (key.startsWith('label_')) {
        _labels[key.substring(6)] = prefs.getString(key) ?? '';
      }
    }
  }

  Future<void> _loop() async {
    while (_running && !_disposed) {
      if (!_foreground) {
        await Future<void>.delayed(const Duration(seconds: 1));
        continue;
      }

      final started = DateTime.now();
      try {
        await _pollOnce();
        consecutiveFailures = 0;
        if (phase != ConnectionPhase.connected) {
          phase = ConnectionPhase.connected;
          lastError = null;
        }
      } catch (e) {
        consecutiveFailures++;
        lastError = e.toString();
        if (consecutiveFailures >= maxFailuresBeforeDisconnect) {
          phase = ConnectionPhase.disconnected;
        } else {
          phase = ConnectionPhase.connecting;
        }
        notifyListeners();

        if (phase == ConnectionPhase.disconnected) {
          await _recoverStatus();
          continue;
        }
      }

      final elapsed = DateTime.now().difference(started);
      final wait = pollInterval - elapsed;
      if (wait > Duration.zero) {
        await Future<void>.delayed(wait);
      }
    }
  }

  Future<void> _recoverStatus() async {
    while (_running &&
        !_disposed &&
        phase == ConnectionPhase.disconnected &&
        _foreground) {
      try {
        final s = await _api.fetchStatus();
        if (s.isAccelServer) {
          status = s;
          consecutiveFailures = 0;
          phase = ConnectionPhase.connected;
          lastError = null;
          notifyListeners();
          return;
        }
      } catch (_) {}
      await Future<void>.delayed(const Duration(seconds: 3));
    }
  }

  Future<void> _pollOnce() async {
    final list = await _api.fetchNodes();
    final seen = <String>{};

    for (final node in list) {
      final mac = node.mac;
      if (mac.isEmpty) continue;
      seen.add(mac);
      _nodesByMac[mac] = node;

      final metrics = node.metrics;
      if (node.online && metrics != null && !metrics.stale) {
        final prev = _lastFrameId[mac];
        if (prev != metrics.frameId) {
          _lastFrameId[mac] = metrics.frameId;
          final q = _trends.putIfAbsent(mac, Queue<TrendPoint>.new);
          q.addLast(
            TrendPoint(
              at: DateTime.now(),
              frameId: metrics.frameId,
              rmsTotal: metrics.rmsTotal,
              rmsX: metrics.x.rms,
              rmsY: metrics.y.rms,
              rmsZ: metrics.z.rms,
              dominantHz: metrics.z.dominantFrequencyHz,
            ),
          );
          while (q.length > maxTrendPoints) {
            q.removeFirst();
          }
        }
      }
    }

    _nodesByMac.removeWhere((mac, _) => !seen.contains(mac));

    final needStatus = status == null ||
        consecutiveFailures > 0 ||
        _lastStatusAt == null ||
        DateTime.now().difference(_lastStatusAt!) > const Duration(seconds: 10);
    if (needStatus) {
      try {
        final s = await _api.fetchStatus();
        _applyStatus(s);
        _lastStatusAt = DateTime.now();
      } catch (_) {}
    }

    await _maybeFetchSpectrum();
    notifyListeners();
  }

  void _applyStatus(ServerStatus s) {
    if (previousUptimeS != null && s.uptimeS < previousUptimeS!) {
      serverRestarted = true;
      _lastFrameId.clear();
    }
    previousUptimeS = s.uptimeS;
    status = s;
  }

  Future<void> refreshStatus() async {
    try {
      final s = await _api.fetchStatus();
      _applyStatus(s);
      if (s.isAccelServer) {
        phase = ConnectionPhase.connected;
        consecutiveFailures = 0;
        lastError = null;
      }
      notifyListeners();
    } catch (e) {
      lastError = e.toString();
      phase = ConnectionPhase.disconnected;
      notifyListeners();
    }
  }

  Future<void> _maybeFetchSpectrum() async {
    final mac = spectrumMac;
    if (mac == null) return;
    final node = _nodesByMac[mac];
    if (node == null || !node.online) return;

    final now = DateTime.now();
    if (_lastSpectrumAt != null &&
        now.difference(_lastSpectrumAt!) < spectrumInterval) {
      return;
    }

    try {
      final resp =
          await _api.fetchSpectrum(node.id, axis: spectrumAxis);
      spectrum = resp.axes[spectrumAxis];
      _lastSpectrumAt = now;
    } catch (_) {
      // Spectrum errors shouldn't tear down the whole session.
    }
  }

  void acknowledgeRestart() {
    serverRestarted = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _running = false;
    _api.dispose();
    super.dispose();
  }
}
