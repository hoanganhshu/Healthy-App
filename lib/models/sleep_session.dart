class SleepSession {
  const SleepSession({
    required this.start,
    required this.end,
    required this.type,
  });
  final DateTime start;
  final DateTime end;
  final String type;
  int get minutes => end.difference(start).inMinutes;
  bool overlaps(SleepSession other) =>
      start.isBefore(other.end) && end.isAfter(other.start);
}
