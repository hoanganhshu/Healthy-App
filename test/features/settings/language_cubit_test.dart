import 'package:ai_food_calo_flutter/features/settings/presentation/cubit/language_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('selected language persists across cubit reload', () async {
    SharedPreferences.setMockInitialValues({});
    final first = LanguageCubit();
    await first.ready;
    await first.select('vi');
    await first.close();
    final restored = LanguageCubit();
    await restored.ready;
    expect(restored.state, 'vi');
    await restored.close();
  });
}
