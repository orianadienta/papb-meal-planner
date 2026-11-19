enum MealType { breakfast, lunch, dinner }

enum Day { monday, tuesday, wednesday, thursday, friday, saturday, sunday }

extension MealTypeLabel on MealType {
  String get label => name[0].toUpperCase() + name.substring(1);
}

extension DayLabel on Day {
  String get label => name[0].toUpperCase() + name.substring(1);
}

class PlannerModel {
  final int idPlanner;
  final String idRecipe; // idMeal dari API TheMealDB
  final String title; // strMeal
  final String imageUrl; // strMealThumb, ''
  final Day day;
  final MealType mealType;

  const PlannerModel({
    required this.idPlanner,
    required this.idRecipe,
    required this.title,
    required this.imageUrl,
    required this.day,
    required this.mealType,
  });

  factory PlannerModel.fromMap(Map<String, Object?> map) {
    return PlannerModel(
      idPlanner: map['id_planner'] as int,
      idRecipe: map['id_recipe'] as String,
      title: map['title'] as String,
      imageUrl: (map['image_url'] as String?) ?? '',
      day: Day.values[(map['day'] as int) - 1], // 1..7 -> indeks 0..6
      mealType: MealType.values[map['meal_type'] as int], // 0..2
    );
  }

  Map<String, Object?> toMap() => {
        'id_recipe': idRecipe,
        'title': title,
        'image_url': imageUrl,
        'day': day.index + 1,
        'meal_type': mealType.index,
      };
}