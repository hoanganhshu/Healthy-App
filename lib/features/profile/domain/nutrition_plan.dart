class NutritionPlan {
  const NutritionPlan(
    this.calories,
    this.maintenance,
    this.protein,
    this.carbs,
    this.fats,
  );
  final int calories, maintenance, protein, carbs, fats;

  static NutritionPlan calculate({
    required int age,
    required double heightCm,
    required double weightKg,
    required String gender,
    required String activity,
    required String goal,
    int speed = 50,
  }) {
    final weight = weightKg.clamp(25.0, 350.0);
    final height = heightCm.clamp(100.0, 250.0);
    final bmr =
        10 * weight +
        6.25 * height -
        5 * age.clamp(13, 100) +
        (gender.toLowerCase().contains('female') ? -161 : 5);
    final text = activity.toLowerCase();
    final factor = text.contains('5') || text.contains('very')
        ? 1.725
        : text.contains('3') || text.contains('moderate')
        ? 1.55
        : text.contains('1') || text.contains('light')
        ? 1.375
        : 1.2;
    final maintenance = bmr * factor;
    final adjustment = ((0.12 + speed.clamp(0, 100) / 100 * 0.48) * 1100)
        .round();
    final target =
        (goal.toLowerCase().contains('lose')
                ? maintenance - adjustment
                : goal.toLowerCase().contains('gain') ||
                      goal.toLowerCase().contains('muscle')
                ? maintenance + adjustment
                : maintenance)
            .round()
            .clamp(800, 100000);
    final protein =
        (weight *
                (goal.toLowerCase().contains('gain') ||
                        goal.toLowerCase().contains('muscle')
                    ? 1.8
                    : 1.6))
            .round();
    final fats = (target * 0.27 / 9).round();
    return NutritionPlan(
      target,
      maintenance.round(),
      protein,
      ((target - protein * 4 - fats * 9) ~/ 4).clamp(0, 100000),
      fats,
    );
  }
}
