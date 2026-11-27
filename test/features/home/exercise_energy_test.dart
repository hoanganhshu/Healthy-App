import 'package:ai_food_calo_flutter/features/home/domain/exercise_energy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('active energy excludes resting MET and validates input', () {
    expect(
      ExerciseEnergy.activeCalories(ExerciseEnergy.kinds.first, 1, 70, 30),
      276,
    );
    expect(
      () => ExerciseEnergy.activeCalories(ExerciseEnergy.kinds.first, 1, 70, 0),
      throwsArgumentError,
    );
  });
}
