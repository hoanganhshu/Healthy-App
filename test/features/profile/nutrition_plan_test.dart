import 'package:ai_food_calo_flutter/features/profile/domain/nutrition_plan.dart';
import 'package:ai_food_calo_flutter/features/profile/data/profile_repository.dart';
import 'package:ai_food_calo_flutter/features/profile/data/profile_remote_sync.dart';
import 'package:ai_food_calo_flutter/features/profile/domain/profile.dart';
import 'package:ai_food_calo_flutter/features/profile/presentation/profile_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:async';

void main() {
  test('nutrition formula matches Kotlin for female moderate weight loss', () {
    final plan = NutritionPlan.calculate(
      age: 30,
      heightCm: 170,
      weightKg: 70,
      gender: 'Female',
      activity: '3 times',
      goal: 'Lose weight',
    );
    expect(plan.maintenance, 2250);
    expect(plan.calories, 1854);
    expect(plan.protein, 112);
    expect(plan.fats, 56);
    expect(plan.carbs, 225);
  });
  test('profile details survive repository reload', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = ProfileRepository();
    await repository.save(
      UserProfile(
        name: 'Linh',
        avatarPath: 'C:/app/profile_avatar.jpg',
        gender: 'Female',
        birthDate: DateTime(1995, 10, 15),
        onboardingComplete: true,
        activeCaloriesGoal: 450,
        healthDataAccess: const {'Steps': true, 'Sleep': false},
      ),
    );
    final profile = await repository.load();
    expect(profile.name, 'Linh');
    expect(profile.avatarPath, 'C:/app/profile_avatar.jpg');
    expect(profile.birthDate, DateTime(1995, 10, 15));
    expect(profile.onboardingComplete, isTrue);
    expect(profile.activeCaloriesGoal, 450);
    expect(profile.healthDataAccess['Steps'], isTrue);
  });
  test('profile stays saved locally when cloud sync fails', () async {
    SharedPreferences.setMockInitialValues({});
    final sync = _FailingProfileRemoteSync();
    final repository = ProfileRepository(remoteSync: sync);
    await repository.save(const UserProfile(name: 'Offline first'));
    await Future<void>.delayed(Duration.zero);

    expect(sync.called, isTrue);
    expect((await repository.load()).name, 'Offline first');
  });
  test(
    'profile uploads are ordered even when an earlier upload is slow',
    () async {
      SharedPreferences.setMockInitialValues({});
      final sync = _SlowProfileRemoteSync();
      final repository = ProfileRepository(remoteSync: sync);
      await repository.save(const UserProfile(name: 'First'));
      await repository.save(const UserProfile(name: 'Second'));
      await Future<void>.delayed(Duration.zero);
      expect(sync.names, ['First']);
      sync.first.complete();
      await Future<void>.delayed(Duration.zero);
      expect(sync.names, ['First', 'Second']);
      expect((await repository.load()).name, 'Second');
    },
  );
  test('manual macro targets persist and determine calorie goal', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = ProfileRepository();
    final profile = const UserProfile().copyWith(
      proteinOverride: 100,
      carbsOverride: 200,
      fatsOverride: 50,
      calorieOverride: 1650,
      rolloverEnabled: true,
    );
    await repository.save(profile);
    final saved = await repository.load();
    expect(saved.proteinOverride, 100);
    expect(saved.carbsOverride, 200);
    expect(saved.fatsOverride, 50);
    expect(saved.calorieGoalAt(DateTime(2026)), 1650);
    expect(saved.rolloverEnabled, isTrue);
  });
  test(
    'weight log replaces only the same calendar day and retains history',
    () async {
      SharedPreferences.setMockInitialValues({});
      final cubit = ProfileCubit(ProfileRepository());
      await cubit.ready;
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final today = DateTime.now();
      await cubit.logWeight(yesterday, 71.5);
      await cubit.logWeight(today, 70.8);
      await cubit.logWeight(DateTime.now(), 70.4);
      expect(cubit.state.weightEntries, hasLength(2));
      expect(cubit.state.weightEntries.last.kg, 70.4);
      expect(cubit.state.weightKg, 70.4);
      await cubit.close();
    },
  );
}

class _FailingProfileRemoteSync implements ProfileRemoteSync {
  bool called = false;

  @override
  Future<void> sync(UserProfile profile) async {
    called = true;
    throw StateError('Network unavailable');
  }
}

class _SlowProfileRemoteSync implements ProfileRemoteSync {
  final first = Completer<void>();
  final names = <String>[];

  @override
  Future<void> sync(UserProfile profile) async {
    names.add(profile.name);
    if (profile.name == 'First') await first.future;
  }
}
