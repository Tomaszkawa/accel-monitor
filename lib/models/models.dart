import 'dart:convert';

typedef Link = String;
typedef DeviceState = String;

class ServerStatus {
  final String firmware;
  final String version;
  final int uptimeS;
  final int channel;
  final int maxNodes;
  final int knownNodes;
  final int onlineNodes;
  final RxCounters rx;

  const ServerStatus({
    required this.firmware,
    required this.version,
    required this.uptimeS,
    required this.channel,
    required this.maxNodes,
    required this.knownNodes,
    required this.onlineNodes,
    required this.rx,
  });

  bool get isAccelServer => firmware == 'accel-server';

  factory ServerStatus.fromJson(Map<String, dynamic> j) => ServerStatus(
        firmware: j['firmware'] as String? ?? '',
        version: j['version'] as String? ?? '',
        uptimeS: _asInt(j['uptimeS']),
        channel: _asInt(j['channel']),
        maxNodes: _asInt(j['maxNodes']),
        knownNodes: _asInt(j['knownNodes']),
        onlineNodes: _asInt(j['onlineNodes']),
        rx: RxCounters.fromJson(_mapOrEmpty(j['rx'])),
      );
}

class RxCounters {
  final int packets;
  final int invalid;
  final int unknownSource;
  final int rejectedHello;

  const RxCounters({
    required this.packets,
    required this.invalid,
    required this.unknownSource,
    required this.rejectedHello,
  });

  factory RxCounters.fromJson(Map<String, dynamic> j) => RxCounters(
        packets: _asInt(j['packets']),
        invalid: _asInt(j['invalid']),
        unknownSource: _asInt(j['unknownSource']),
        rejectedHello: _asInt(j['rejectedHello']),
      );
}

class SensorNode {
  final int id;
  final String mac;
  final String name;
  final int nodeId;
  final Link link;
  final bool online;
  final DeviceState deviceState;
  final int rssi;
  final int lastSeenMs;
  final int odrHz;
  final int rangeG;
  final Metrics? metrics;
  final NodeStatus? status;
  final LastError? lastError;
  final NodeCounters counters;

  const SensorNode({
    required this.id,
    required this.mac,
    required this.name,
    required this.nodeId,
    required this.link,
    required this.online,
    required this.deviceState,
    required this.rssi,
    required this.lastSeenMs,
    required this.odrHz,
    required this.rangeG,
    required this.metrics,
    required this.status,
    required this.lastError,
    required this.counters,
  });

  factory SensorNode.fromJson(Map<String, dynamic> j) => SensorNode(
        id: _asInt(j['id']),
        mac: j['mac'] as String? ?? '',
        name: j['name'] as String? ?? '',
        nodeId: _asInt(j['nodeId']),
        link: j['link'] as String? ?? 'UNKNOWN',
        online: j['online'] as bool? ?? false,
        deviceState: j['deviceState'] as String? ?? 'IDLE',
        rssi: _asInt(j['rssi']),
        lastSeenMs: _asInt(j['lastSeenMs']),
        odrHz: _asInt(j['odrHz']),
        rangeG: _asInt(j['rangeG']),
        metrics: j['metrics'] == null ? null : Metrics.fromJson(_map(j['metrics'])),
        status: j['status'] == null ? null : NodeStatus.fromJson(_map(j['status'])),
        lastError:
            j['lastError'] == null ? null : LastError.fromJson(_map(j['lastError'])),
        counters: NodeCounters.fromJson(_mapOrEmpty(j['counters'])),
      );
}

class Metrics {
  final int ageMs;
  final bool stale;
  final int frameId;
  final int nodeTimestampUs;
  final double sampleRateHz;
  final int windowSize;
  final int validSamples;
  final int qualityFlags;
  final double rmsTotal;
  final AxisMetrics x;
  final AxisMetrics y;
  final AxisMetrics z;

  const Metrics({
    required this.ageMs,
    required this.stale,
    required this.frameId,
    required this.nodeTimestampUs,
    required this.sampleRateHz,
    required this.windowSize,
    required this.validSamples,
    required this.qualityFlags,
    required this.rmsTotal,
    required this.x,
    required this.y,
    required this.z,
  });

  AxisMetrics axis(String a) {
    switch (a) {
      case 'y':
        return y;
      case 'z':
        return z;
      default:
        return x;
    }
  }

  factory Metrics.fromJson(Map<String, dynamic> j) => Metrics(
        ageMs: _asInt(j['ageMs']),
        stale: j['stale'] as bool? ?? false,
        frameId: _asInt(j['frameId']),
        nodeTimestampUs: _asInt(j['nodeTimestampUs']),
        sampleRateHz: _asDouble(j['sampleRateHz']),
        windowSize: _asInt(j['windowSize']),
        validSamples: _asInt(j['validSamples']),
        qualityFlags: _asInt(j['qualityFlags']),
        rmsTotal: _asDouble(j['rmsTotal']),
        x: AxisMetrics.fromJson(_mapOrEmpty(j['x'])),
        y: AxisMetrics.fromJson(_mapOrEmpty(j['y'])),
        z: AxisMetrics.fromJson(_mapOrEmpty(j['z'])),
      );
}

class AxisMetrics {
  final double mean;
  final double rms;
  final double peak;
  final double peakToPeak;
  final double crestFactor;
  final double kurtosis;
  final double skewness;
  final double dominantFrequencyHz;
  final double dominantAmplitude;
  final List<double> bandRms;
  final int flags;

  const AxisMetrics({
    required this.mean,
    required this.rms,
    required this.peak,
    required this.peakToPeak,
    required this.crestFactor,
    required this.kurtosis,
    required this.skewness,
    required this.dominantFrequencyHz,
    required this.dominantAmplitude,
    required this.bandRms,
    required this.flags,
  });

  factory AxisMetrics.fromJson(Map<String, dynamic> j) {
    final bands = j['bandRms'];
    return AxisMetrics(
      mean: _asDouble(j['mean']),
      rms: _asDouble(j['rms']),
      peak: _asDouble(j['peak']),
      peakToPeak: _asDouble(j['peakToPeak']),
      crestFactor: _asDouble(j['crestFactor']),
      kurtosis: _asDouble(j['kurtosis']),
      skewness: _asDouble(j['skewness']),
      dominantFrequencyHz: _asDouble(j['dominantFrequencyHz']),
      dominantAmplitude: _asDouble(j['dominantAmplitude']),
      bandRms: bands is List
          ? bands.map(_asDouble).toList()
          : const [0, 0, 0, 0],
      flags: _asInt(j['flags']),
    );
  }
}

class NodeStatus {
  final int ageMs;
  final int? batteryMv;
  final int? batteryPercent;
  final double? temperatureC;
  final int uptimeS;
  final int alarmFlags;
  final int lostSamples;

  const NodeStatus({
    required this.ageMs,
    required this.batteryMv,
    required this.batteryPercent,
    required this.temperatureC,
    required this.uptimeS,
    required this.alarmFlags,
    required this.lostSamples,
  });

  factory NodeStatus.fromJson(Map<String, dynamic> j) => NodeStatus(
        ageMs: _asInt(j['ageMs']),
        batteryMv: j['batteryMv'] == null ? null : _asInt(j['batteryMv']),
        batteryPercent:
            j['batteryPercent'] == null ? null : _asInt(j['batteryPercent']),
        temperatureC:
            j['temperatureC'] == null ? null : _asDouble(j['temperatureC']),
        uptimeS: _asInt(j['uptimeS']),
        alarmFlags: _asInt(j['alarmFlags']),
        lostSamples: _asInt(j['lostSamples']),
      );
}

class LastError {
  final int code;
  final String text;

  const LastError({required this.code, required this.text});

  factory LastError.fromJson(Map<String, dynamic> j) => LastError(
        code: _asInt(j['code']),
        text: j['text'] as String? ?? '',
      );
}

class NodeCounters {
  final int rxPackets;
  final int lostPackets;
  final int duplicates;
  final int protocolErrors;
  final int restarts;
  final int metricsFrames;
  final int spectra;

  const NodeCounters({
    required this.rxPackets,
    required this.lostPackets,
    required this.duplicates,
    required this.protocolErrors,
    required this.restarts,
    required this.metricsFrames,
    required this.spectra,
  });

  factory NodeCounters.fromJson(Map<String, dynamic> j) => NodeCounters(
        rxPackets: _asInt(j['rxPackets']),
        lostPackets: _asInt(j['lostPackets']),
        duplicates: _asInt(j['duplicates']),
        protocolErrors: _asInt(j['protocolErrors']),
        restarts: _asInt(j['restarts']),
        metricsFrames: _asInt(j['metricsFrames']),
        spectra: _asInt(j['spectra']),
      );
}

class Spectrum {
  final int ageMs;
  final int frameId;
  final double sampleRateHz;
  final int fftSize;
  final double startHz;
  final double stepHz;
  final List<double> amplitude;

  const Spectrum({
    required this.ageMs,
    required this.frameId,
    required this.sampleRateHz,
    required this.fftSize,
    required this.startHz,
    required this.stepHz,
    required this.amplitude,
  });

  double freqAt(int i) => startHz + i * stepHz;

  factory Spectrum.fromJson(Map<String, dynamic> j) {
    final amp = j['amplitude'];
    return Spectrum(
      ageMs: _asInt(j['ageMs']),
      frameId: _asInt(j['frameId']),
      sampleRateHz: _asDouble(j['sampleRateHz']),
      fftSize: _asInt(j['fftSize']),
      startHz: _asDouble(j['startHz']),
      stepHz: _asDouble(j['stepHz']),
      amplitude: amp is List ? amp.map(_asDouble).toList() : const [],
    );
  }
}

class SpectrumResponse {
  final int id;
  final Map<String, Spectrum?> axes;

  const SpectrumResponse({required this.id, required this.axes});

  factory SpectrumResponse.fromJson(Map<String, dynamic> j) {
    final raw = j['axes'] as Map<String, dynamic>? ?? const {};
    final axes = <String, Spectrum?>{};
    for (final e in raw.entries) {
      if (e.value == null) {
        axes[e.key] = null;
      } else {
        axes[e.key] = Spectrum.fromJson(_map(e.value));
      }
    }
    return SpectrumResponse(id: _asInt(j['id']), axes: axes);
  }
}

class TrendPoint {
  final DateTime at;
  final int frameId;
  final double rmsTotal;
  final double rmsX;
  final double rmsY;
  final double rmsZ;
  final double dominantHz;

  const TrendPoint({
    required this.at,
    required this.frameId,
    required this.rmsTotal,
    required this.rmsX,
    required this.rmsY,
    required this.rmsZ,
    required this.dominantHz,
  });
}

Map<String, dynamic> _map(dynamic v) => Map<String, dynamic>.from(v as Map);

Map<String, dynamic> _mapOrEmpty(dynamic v) =>
    v == null ? <String, dynamic>{} : Map<String, dynamic>.from(v as Map);

int _asInt(dynamic v) {
  if (v == null) return 0;
  if (v is int) return v;
  if (v is double) return v.round();
  if (v is String) return int.tryParse(v) ?? double.tryParse(v)?.round() ?? 0;
  return 0;
}

double _asDouble(dynamic v) {
  if (v == null) return 0;
  if (v is double) return v;
  if (v is int) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? 0;
  return 0;
}

List<SensorNode> parseNodes(String body) {
  final j = jsonDecode(body) as Map<String, dynamic>;
  final list = j['nodes'] as List? ?? const [];
  return list
      .map((e) => SensorNode.fromJson(e as Map<String, dynamic>))
      .toList();
}
