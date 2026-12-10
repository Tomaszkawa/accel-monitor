import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/models.dart';

class AccelApiException implements Exception {
  final int? statusCode;
  final String message;

  AccelApiException(this.message, {this.statusCode});

  @override
  String toString() => 'AccelApiException($statusCode): $message';
}

/// Sequential HTTP client for accel-server. Never fire overlapping requests.
class AccelApi {
  AccelApi({
    this.baseUrl = 'http://192.168.4.1',
    this.timeout = const Duration(seconds: 3),
    http.Client? client,
  }) : _client = client ?? http.Client();

  String baseUrl;
  final Duration timeout;
  final http.Client _client;
  Future<void> _queue = Future.value();

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$base$path').replace(queryParameters: query);
  }

  Future<T> _enqueue<T>(Future<T> Function() job) {
    final completer = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        completer.complete(await job());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  Future<Map<String, dynamic>> _getJson(String path,
      [Map<String, String>? query]) {
    return _enqueue(() async {
      final res = await _client
          .get(_uri(path, query), headers: {'Accept': 'application/json'})
          .timeout(timeout);

      if (res.statusCode != 200) {
        String msg = 'HTTP ${res.statusCode}';
        try {
          final err = jsonDecode(res.body);
          if (err is Map && err['error'] != null) {
            msg = err['error'].toString();
          }
        } catch (_) {}
        throw AccelApiException(msg, statusCode: res.statusCode);
      }

      final decoded = jsonDecode(res.body);
      if (decoded is! Map<String, dynamic>) {
        throw AccelApiException('Nieoczekiwany format odpowiedzi');
      }
      return decoded;
    });
  }

  Future<ServerStatus> fetchStatus() async {
    final j = await _getJson('/api/status');
    return ServerStatus.fromJson(j);
  }

  Future<List<SensorNode>> fetchNodes() async {
    final j = await _getJson('/api/nodes');
    final list = j['nodes'] as List? ?? const [];
    return list
        .map((e) => SensorNode.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<SensorNode> fetchNode(int id) async {
    final j = await _getJson('/api/nodes/$id');
    return SensorNode.fromJson(j);
  }

  Future<SpectrumResponse> fetchSpectrum(int id, {required String axis}) async {
    final j = await _getJson('/api/nodes/$id/spectrum', {'axis': axis});
    return SpectrumResponse.fromJson(j);
  }

  void dispose() => _client.close();
}
