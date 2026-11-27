import 'package:ai_food_calo_flutter/features/home/data/repositories/shared_preferences_daily_log_repository.dart';
import 'package:ai_food_calo_flutter/features/home/presentation/cubit/home_cubit.dart';
import 'package:ai_food_calo_flutter/models/meal_item.dart';
import 'package:ai_food_calo_flutter/screens/home/full_calendar_screen.dart';
import 'package:ai_food_calo_flutter/features/profile/data/profile_repository.dart';
import 'package:ai_food_calo_flutter/features/profile/presentation/profile_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('calendar selects real dates and displays their meals', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final cubit = HomeCubit(SharedPreferencesDailyLogRepository());
    await cubit.load();
    cubit.addMeal(
      MealItem(
        id: 'a',
        name: 'Calendar meal',
        calories: 321,
        protein: 2,
        carbs: 3,
        fats: 4,
        time: '12:00',
        type: MealType.lunch,
        timestamp: DateTime(2024, 2, 29, 12),
      ),
    );
    final profileCubit = ProfileCubit(ProfileRepository());
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider.value(value: profileCubit),
        ],
        child: MaterialApp(
          home: FullCalendarScreen(
            initialDate: DateTime(2024, 2, 1),
            onSelected: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('29'), findsOneWidget);
    await tester.tap(find.text('29'));
    await tester.pump();
    expect(find.text('321'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Calendar meal'), 300);
    expect(find.text('Calendar meal'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await cubit.close();
    await profileCubit.close();
  });
}
