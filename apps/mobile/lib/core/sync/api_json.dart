DateTime parseRemoteDateTime(Object? value) {
  if (value == null) {
    return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  }
  if (value is DateTime) {
    return value.toUtc();
  }
  final s = value.toString();
  try {
    return DateTime.parse(s).toUtc();
  } catch (_) {
    return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  }
}
