import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../models/planner_model.dart';
import '../models/recipe_model.dart';

// satu instance AppDatabase untuk seluruh aplikasi
final appDatabaseProvider = Provider((ref) => AppDatabase());

class PlannerNotifier extends AsyncNotifier<List<PlannerModel>> {
  AppDatabase get _db => ref.read(appDatabaseProvider);

  // jalan otomatis saat plannerProvider pertama kali dibaca
  @override
  Future<List<PlannerModel>> build() => _db.getAllPlanner();

  // tambah resep (dari API) ke slot hari + meal type
  Future<void> add(Meals meal, Day day, MealType type) async {
    final idMeal = meal.idMeal;
    if (idMeal == null || idMeal.isEmpty) return;

    final title = meal.strMeal?.trim() ?? '';

    await _db.insertPlanner(
      PlannerModel(
        idPlanner: 0, // belum disimpan, diisi database
        idRecipe: idMeal,
        title: title.isEmpty ? 'Untitled recipe' : title,
        imageUrl: meal.strMealThumb ?? '',
        day: day,
        mealType: type,
      ),
    );
    await _reload();
  }

  // edit: pindah ke hari / meal type lain
  Future<void> move(int idPlanner, Day day, MealType type) async {
    await _db.movePlanner(idPlanner, day, type);
    await _reload();
  }

  // hapus satu entri planner
  Future<void> delete(int idPlanner) async {
    await _db.deletePlanner(idPlanner);
    await _reload();
  }

  // baca ulang dari database lalu ganti state -> UI otomatis rebuild
  Future<void> _reload() async {
    state = AsyncData(await _db.getAllPlanner());
  }
}

final plannerProvider =
    AsyncNotifierProvider<PlannerNotifier, List<PlannerModel>>(
  PlannerNotifier.new,
);