import 'package:shared_preferences/shared_preferences.dart';

import '../domain/appearance_preferences.dart';

class AppearancePreferencesRepository {
  static const _weekStartsKey = 'week_starts_v1';
  static const _analyticsSharingKey = 'analytics_sharing_v1';
  static const validWeekStarts = {'Monday', 'Sunday'};

  Future<AppearancePreferences> load() async {
    final prefs = await SharedPreferences.getInstance();
    final weekStarts = prefs.getString(_weekStartsKey) ?? 'Monday';
    return AppearancePreferences(
      weekStarts: validWeekStarts.contains(weekStarts) ? weekStarts : 'Monday',
      analyticsSharing: prefs.getBool(_analyticsSharingKey) ?? true,
    );
  }

  Future<void> save(AppearancePreferences preferences) async {
    if (!validWeekStarts.contains(preferences.weekStarts)) {
      throw ArgumentError.value(preferences.weekStarts, 'weekStarts');
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_weekStartsKey, preferences.weekStarts);
    await prefs.setBool(_analyticsSharingKey, preferences.analyticsSharing);
  }
}
