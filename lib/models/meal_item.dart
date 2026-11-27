enum MealType { breakfast, lunch, dinner, snack }

class MealItem {
  final String id;
  final String name;
  final int calories;
  final int protein;
  final int carbs;
  final int fats;
  final String time;
  final MealType type;
  final String? imageAsset;
  final DateTime? timestamp;
  final String? portion;
  final String? imagePath;

  const MealItem({
    required this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.time,
    required this.type,
    this.imageAsset,
    this.timestamp,
    this.portion,
    this.imagePath,
  });

  MealItem copyWith({
    String? id,
    String? name,
    int? calories,
    int? protein,
    int? carbs,
    int? fats,
    String? time,
    MealType? type,
    String? imageAsset,
    DateTime? timestamp,
    String? portion,
    String? imagePath,
  }) {
    return MealItem(
      id: id ?? this.id,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fats: fats ?? this.fats,
      time: time ?? this.time,
      type: type ?? this.type,
      imageAsset: imageAsset ?? this.imageAsset,
      timestamp: timestamp ?? this.timestamp,
      portion: portion ?? this.portion,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}
