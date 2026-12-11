import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/recipe_model.dart';
import '../models/category_model.dart';
import '../services/meal_api.dart';

final mealApiProvider = Provider((ref) => MealApi());

// search state
class SearchQuery extends Notifier<String> {
  @override
  String build() => '';
  void set(String q) => state = q.trim();
}

final searchQueryProvider =
    NotifierProvider<SearchQuery, String>(SearchQuery.new);

// kategori terpilih (null = semua)
class SelectedCategory extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? c) => state = c;
}

final selectedCategoryProvider =
    NotifierProvider<SelectedCategory, String?>(SelectedCategory.new);

// daftar kategori
final categoriesProvider = FutureProvider<List<Categories>>((ref) async {
  final response = await ref.watch(mealApiProvider).fetchCategories();
  return response.categories ?? [];
});

// daftar resep state
final mealListProvider = FutureProvider<List<Meals>>((ref) async {
  final api = ref.watch(mealApiProvider);
  final query = ref.watch(searchQueryProvider);
  final category = ref.watch(selectedCategoryProvider);

  final RecipeModel response;
  if (query.isNotEmpty) {
    response = await api.fetchMealsBySearch(query);
  } else if (category != null) {
    response = await api.fetchMeals(category); // filter.php?c=
  } else {
    response = await api.fetchMealsByLetter('a');
  }
  return response.meals ?? [];
});

// detail resep state
final mealDetailProvider =
    FutureProvider.family<Meals?, String>((ref, id) async {
  final response = await ref.watch(mealApiProvider).fetchMealDetails(id);
  return response.meals?.firstOrNull;
});