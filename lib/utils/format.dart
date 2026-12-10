const g = 9.80665;

String fmt(num? v, {int digits = 2, String unit = ''}) {
  if (v == null) return '—';
  final s = v.toStringAsFixed(digits);
  return unit.isEmpty ? s : '$s $unit';
}

String fmtInt(num? v, {String unit = ''}) {
  if (v == null) return '—';
  final s = v.round().toString();
  return unit.isEmpty ? s : '$s $unit';
}

double toG(double ms2) => ms2 / g;

String fmtDuration(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  if (h > 0) return '${h}h ${m}m';
  if (m > 0) return '${m}m ${s}s';
  return '${s}s';
}

String shortMac(String mac) {
  final parts = mac.split(':');
  if (parts.length < 2) return mac;
  return parts.sublist(parts.length - 2).join(':');
}
