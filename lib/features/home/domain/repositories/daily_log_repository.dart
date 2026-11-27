import '../../../../models/daily_log.dart';
import '../../../../models/meal_item.dart';

/// Source of truth for the day-based nutrition journal.
///
/// Keeping this interface in the domain layer lets the presentation layer use
/// the same Cubit with SharedPreferences now and a database/API later.
abstract interface class DailyLogRepository {
  Future<Map<String, DailyLog>> loadAll();
  Future<void> saveAll(Map<String, DailyLog> logs);
  DailyLog createEmpty(DateTime date);
  String keyFor(DateTime date);
  DateTime dayOf(DateTime date);
  MealItem newMeal({
    required String name,
    required int calories,
    required int protein,
    required int carbs,
    required int fats,
    required String time,
    required MealType type,
    String? imageAsset,
  });
}
