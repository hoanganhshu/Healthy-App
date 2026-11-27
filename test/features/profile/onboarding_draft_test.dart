import 'package:ai_food_calo_flutter/features/profile/data/onboarding_draft_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('onboarding draft survives reload and can be cleared', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = OnboardingDraftRepository();
    await repository.save({
      'name': 'Linh',
      'weightKg': 68.5,
      'obstacles': ['Time'],
    });
    final saved = await OnboardingDraftRepository().load();
    expect(saved?['name'], 'Linh');
    expect(saved?['weightKg'], 68.5);
    expect(saved?['obstacles'], ['Time']);
    await repository.clear();
    expect(await repository.load(), isNull);
  });
}
