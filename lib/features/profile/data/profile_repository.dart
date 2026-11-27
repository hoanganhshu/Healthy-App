import 'dart:convert';
import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/profile.dart';
import '../domain/weight_entry.dart';
import 'profile_remote_sync.dart';

class ProfileRepository {
  ProfileRepository({this.remoteSync});

  final ProfileRemoteSync? remoteSync;
  Future<void> _syncQueue = Future.value();
  Future<UserProfile> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(
      'user_profile_v1',
    );
    if (raw == null) return const UserProfile();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return UserProfile(
      name: json['name'] as String? ?? '',
      avatarPath: json['avatarPath'] as String? ?? '',
      country: json['country'] as String? ?? '',
      gender: json['gender'] as String? ?? '',
      birthDate: DateTime.tryParse(json['birthDate'] as String? ?? ''),
      note: json['note'] as String? ?? '',
      heightCm: (json['heightCm'] as num?)?.toDouble() ?? 170,
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 70,
      activity: json['activity'] as String? ?? '',
      goal: json['goal'] as String? ?? 'Maintain weight',
      speed: json['speed'] as int? ?? 50,
      calorieOverride: json['calorieOverride'] as int?,
      proteinOverride: json['proteinOverride'] as int?,
      carbsOverride: json['carbsOverride'] as int?,
      fatsOverride: json['fatsOverride'] as int?,
      activeCaloriesGoal: json['activeCaloriesGoal'] as int? ?? 600,
      rollover: json['rollover'] as int? ?? 0,
      rolloverEnabled: json['rolloverEnabled'] as bool? ?? false,
      onboardingComplete: json['onboardingComplete'] as bool? ?? false,
      weightEntries: (json['weightEntries'] as List<dynamic>? ?? const []).map((
        item,
      ) {
        final entry = item as Map<String, dynamic>;
        return WeightEntry(
          DateTime.parse(entry['time'] as String),
          (entry['kg'] as num).toDouble(),
        );
      }).toList(),
      healthDataAccess:
          (json['healthDataAccess'] as Map<String, dynamic>? ?? const {}).map(
            (key, value) => MapEntry(key, value as bool? ?? false),
          ),
      targetWeightKg: (json['targetWeightKg'] as num?)?.toDouble() ?? 62,
      diet: json['diet'] as String? ?? '',
      source: json['source'] as String? ?? '',
      otherApp: json['otherApp'] as String? ?? '',
      timezoneId: json['timezoneId'] as String? ?? '',
      units: json['units'] as String? ?? 'Metric',
      accomplishments: (json['accomplishments'] as List<dynamic>? ?? [])
          .cast<String>(),
      obstacles: (json['obstacles'] as List<dynamic>? ?? []).cast<String>(),
    );
  }

  Future<void> save(UserProfile p) async {
    await (await SharedPreferences.getInstance()).setString(
      'user_profile_v1',
      jsonEncode({
        'name': p.name,
        'avatarPath': p.avatarPath,
        'country': p.country,
        'gender': p.gender,
        'birthDate': p.birthDate?.toIso8601String(),
        'note': p.note,
        'heightCm': p.heightCm,
        'weightKg': p.weightKg,
        'activity': p.activity,
        'goal': p.goal,
        'speed': p.speed,
        'calorieOverride': p.calorieOverride,
        'proteinOverride': p.proteinOverride,
        'carbsOverride': p.carbsOverride,
        'fatsOverride': p.fatsOverride,
        'activeCaloriesGoal': p.activeCaloriesGoal,
        'rollover': p.rollover,
        'rolloverEnabled': p.rolloverEnabled,
        'onboardingComplete': p.onboardingComplete,
        'weightEntries': p.weightEntries
            .map(
              (entry) => {'time': entry.time.toIso8601String(), 'kg': entry.kg},
            )
            .toList(),
        'healthDataAccess': p.healthDataAccess,
        'targetWeightKg': p.targetWeightKg,
        'diet': p.diet,
        'source': p.source,
        'otherApp': p.otherApp,
        'timezoneId': p.timezoneId,
        'units': p.units,
        'accomplishments': p.accomplishments,
        'obstacles': p.obstacles,
      }),
    );
    final sync = remoteSync;
    if (sync != null) {
      // Serialize snapshots so a slow older upload cannot overwrite a newer one.
      _syncQueue = _syncQueue.then((_) async {
        try {
          await sync.sync(p);
        } catch (_) {
          // Local changes remain available when remote sync is unavailable.
        }
      });
      unawaited(_syncQueue);
    }
  }
}
