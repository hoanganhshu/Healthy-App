import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class OnboardingDraftRepository {
  static const _key = 'onboarding_draft_v1';
  Future<Map<String, dynamic>?> load() async {
    final value = (await SharedPreferences.getInstance()).getString(_key);
    if (value == null) return null;
    return jsonDecode(value) as Map<String, dynamic>;
  }

  Future<void> save(Map<String, dynamic> draft) async {
    final ok = await (await SharedPreferences.getInstance()).setString(
      _key,
      jsonEncode(draft),
    );
    if (!ok) throw StateError('Unable to save onboarding');
  }

  Future<void> clear() async =>
      (await SharedPreferences.getInstance()).remove(_key);
}
