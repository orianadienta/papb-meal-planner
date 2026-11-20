import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controller/recipe_controller.dart';
import '../models/recipe_model.dart';
import '../models/category_model.dart';
import '../widgets/bottom_navigation_bar_widget.dart';
import '../widgets/category_item.dart';
import 'detail_screen.dart';
import '../theme.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchSubmitted(String value) {
    // search aktif -> batalkan kategori
    ref.read(selectedCategoryProvider.notifier).set(null);
    ref.read(searchQueryProvider.notifier).set(value);
  }

  void _onCategoryTap(String name, String? selected) {
    // kategori dipilih -> kosongkan search (state + teks di field)
    _searchController.clear();
    ref.read(searchQueryProvider.notifier).set('');
    ref
        .read(selectedCategoryProvider.notifier)
        .set(selected == name ? null : name);
  }

  @override
  Widget build(BuildContext context) {
    final meals = ref.watch(mealListProvider);
    final categories = ref.watch(categoriesProvider);
    final selected = ref.watch(selectedCategoryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Meal Planner',
          style: AppTextStyles.heading.copyWith(
            letterSpacing: 2,
            color: AppColors.background,
          ),
        ),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(15, 4, 15, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Find Your Next Favorite Meal',
                  style: AppTextStyles.subtitle.copyWith(
                    color: AppColors.onPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
                _searchField(),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  _sectionTitle('Categories'),
                  const SizedBox(height: 12),
                  _categorySection(categories, selected),
                  const SizedBox(height: 20),

                  _sectionTitle('Explore'),
                  const SizedBox(height: 15),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: _recipeSection(context, meals, selected),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
      bottomNavigationBar: const BottomNavigationBarWidget(),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Text(
        text,
        style: AppTextStyles.subtitle.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
      ),
    );
  }

  Widget _searchField() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            spreadRadius: 2,
            blurRadius: 8,
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          if (value.trim().isEmpty) {
            ref.read(searchQueryProvider.notifier).set('');
          }
        },
        onSubmitted: _onSearchSubmitted,
        style: AppTextStyles.body,
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.all(15),
          hintText: 'Search recipes...',
          hintStyle: AppTextStyles.subtitle,
          prefixIcon: const Icon(
            Icons.search,
            color: AppColors.textSecondary,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _categorySection(
    AsyncValue<List<Categories>> categories,
    String? selected,
  ) {
    return categories.when(
      loading: () => const SizedBox(
        height: 98,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => SizedBox(
        height: 98,
        child: Center(
          child: Text('Gagal memuat kategori', style: AppTextStyles.body),
        ),
      ),
      data: (list) => SizedBox(
        height: 98,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) {
            final c = list[i];
            final name = c.strCategory ?? '';
            return CategoryItem(
              name: name,
              thumb: c.strCategoryThumb,
              selected: selected == name,
              onTap: () => _onCategoryTap(name, selected),
            );
          },
        ),
      ),
    );
  }

  Widget _recipeSection(
    BuildContext context,
    AsyncValue<List<Meals>> meals,
    String? selectedCategory,
  ) {
    return meals.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(child: Text('Error: $e', style: AppTextStyles.body)),
      ),
      data: (list) {
        if (list.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text('Recipe is not available', style: AppTextStyles.body),
            ),
          );
        }

        return Column(
          children: [
            for (int i = 0; i < list.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: _recipeCard(context, list[i], selectedCategory),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: i + 1 < list.length
                          ? _recipeCard(context, list[i + 1], selectedCategory)
                          : const SizedBox(),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _recipeCard(
    BuildContext context,
    Meals meal,
    String? selectedCategory,
  ) {
    return InkWell(
      onTap: () {
        if (meal.idMeal != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailScreen(mealId: meal.idMeal!),
            ),
          );
        }
      },
      child: Card(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        elevation: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              meal.strMealThumb ?? '',
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 180,
                color: Colors.grey[300],
                child: const Icon(Icons.broken_image, size: 50),
              ),
            ),
            Container(
              color: AppColors.surface,
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.strMeal ?? '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    // filter.php tidak mengembalikan strCategory,
                    // jadi pakai kategori yang sedang dipilih sebagai fallback
                    meal.strCategory ?? selectedCategory ?? '-',
                    style: AppTextStyles.subtitle.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}