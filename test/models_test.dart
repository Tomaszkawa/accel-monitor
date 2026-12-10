import 'package:flutter_test/flutter_test.dart';

import 'package:accel_monitor/models/models.dart';

void main() {
  test('parses node metrics with integer and scientific doubles', () {
    final node = SensorNode.fromJson({
      'id': 1,
      'mac': '68:EE:8F:4E:DF:18',
      'name': 'FRONT_AXLE',
      'nodeId': 1,
      'link': 'ONLINE',
      'online': true,
      'deviceState': 'MEASURING',
      'rssi': -48,
      'lastSeenMs': 120,
      'odrHz': 6660,
      'rangeG': 16,
      'metrics': {
        'ageMs': 180,
        'stale': false,
        'frameId': 412,
        'nodeTimestampUs': 128934221,
        'sampleRateHz': 6667.4,
        'windowSize': 4096,
        'validSamples': 4096,
        'qualityFlags': 0,
        'rmsTotal': '1.2e-05',
        'x': {
          'mean': 0.12,
          'rms': 9,
          'peak': 0.74,
          'peakToPeak': 1.41,
          'crestFactor': 3.52,
          'kurtosis': 3.1,
          'skewness': 0.04,
          'dominantFrequencyHz': 49.8,
          'dominantAmplitude': 0.18,
          'bandRms': [0.17, 0.09, 0.04, 0.02],
          'flags': 0,
        },
        'y': {
          'mean': 0,
          'rms': 0,
          'peak': 0,
          'peakToPeak': 0,
          'crestFactor': 0,
          'kurtosis': 0,
          'skewness': 0,
          'dominantFrequencyHz': 0,
          'dominantAmplitude': 0,
          'bandRms': [0, 0, 0, 0],
          'flags': 0,
        },
        'z': {
          'mean': 0,
          'rms': 0,
          'peak': 0,
          'peakToPeak': 0,
          'crestFactor': 0,
          'kurtosis': 0,
          'skewness': 0,
          'dominantFrequencyHz': 0,
          'dominantAmplitude': 0,
          'bandRms': [0, 0, 0, 0],
          'flags': 0,
        },
      },
      'status': null,
      'lastError': null,
      'counters': {},
    });

    expect(node.mac, '68:EE:8F:4E:DF:18');
    expect(node.metrics!.rmsTotal, closeTo(1.2e-05, 1e-12));
    expect(node.metrics!.x.rms, 9);
  });
}
