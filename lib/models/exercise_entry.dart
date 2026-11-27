class ExerciseEntry {
  const ExerciseEntry({
    required this.id,
    required this.time,
    required this.activity,
    required this.calories,
    this.durationMinutes = 0,
    this.source = 'manual',
    this.kind = '',
    this.level = -1,
  });
  final String id, activity, source;
  final String kind;
  final int level;
  final DateTime time;
  final int calories, durationMinutes;
}
