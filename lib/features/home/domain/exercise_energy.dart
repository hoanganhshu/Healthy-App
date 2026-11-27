class ExerciseKind {
  const ExerciseKind(this.id, this.label, this.levels, this.mets);
  final String id, label;
  final List<String> levels;
  final List<double> mets;
}

class ExerciseEnergy {
  static const kinds = <ExerciseKind>[
    ExerciseKind(
      'running',
      'Running',
      ['6.4–6.8 km/h', '8.0–8.4 km/h', '9.7–10.1 km/h'],
      [6.5, 8.5, 9.3],
    ),
    ExerciseKind(
      'walking',
      'Walking',
      ['3.2–3.9 km/h, level', '4.5–5.5 km/h, level', '5.6–6.3 km/h, level'],
      [2.8, 3.8, 4.8],
    ),
    ExerciseKind(
      'cycling',
      'Cycling',
      ['Leisure, under 16 km/h', '16–19 km/h', '19–22 km/h'],
      [4, 6.8, 8],
    ),
    ExerciseKind(
      'swimming',
      'Swimming',
      ['Leisure', 'Slow freestyle', 'Fast freestyle'],
      [6, 5.8, 9.8],
    ),
    ExerciseKind(
      'lifting',
      'Weight lifting',
      ['General, multiple exercises', 'Squats / deadlifts', 'Vigorous'],
      [3.5, 5, 6],
    ),
    ExerciseKind(
      'yoga',
      'Yoga',
      ['Hatha', 'Surya Namaskar', 'Power yoga'],
      [2.3, 3.5, 4],
    ),
    ExerciseKind(
      'circuit',
      'Circuit training',
      ['Light', 'Moderate', 'Vigorous'],
      [3.5, 5, 7.5],
    ),
  ];
  static int activeCalories(
    ExerciseKind kind,
    int level,
    double kg,
    int minutes,
  ) {
    if (!kg.isFinite ||
        kg < 25 ||
        kg > 350 ||
        minutes < 1 ||
        minutes > 720 ||
        level < 0 ||
        level >= kind.mets.length) {
      throw ArgumentError('Invalid exercise input');
    }
    return ((kind.mets[level] - 1).clamp(0, double.infinity) *
            3.5 *
            kg *
            minutes /
            200)
        .round();
  }
}
