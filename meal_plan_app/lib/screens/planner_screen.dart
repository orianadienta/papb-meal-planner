import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controller/planner_controller.dart';
import '../models/planner_model.dart';
import '../widgets/bottom_navigation_bar_widget.dart';
import '../widgets/planner_sheet.dart';
import '../theme.dart';
import 'detail_screen.dart';

class PlannerScreen extends ConsumerWidget {
  const PlannerScreen({super.key});

  static const _mealIcons = {
    MealType.breakfast: Icons.wb_sunny_outlined,
    MealType.lunch: Icons.lunch_dining_outlined,
    MealType.dinner: Icons.nightlight_outlined,
  };

  // edit hari & meal type lewat bottom sheet
  Future<void> _editRecipe(
    BuildContext context,
    WidgetRef ref,
    PlannerModel item,
  ) async {
    final notifier = ref.read(plannerProvider.notifier);

    final result = await PlannerSheet.show(
      context,
      title: 'Edit Planner',
      confirmLabel: 'Save Changes',
      initialDay: item.day,
      initialMealType: item.mealType,
      onDelete: () => notifier.delete(item.idPlanner),
    );

    if (result == null || !context.mounted) return;

    await notifier.move(item.idPlanner, result.day, result.mealType);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primary,
        content: Text(
          'Moved to ${result.day.label} (${result.mealType.label})',
          style: const TextStyle(color: AppColors.onPrimary),
        ),
      ),
    );
  }

  // kartu per hari
  Widget _dayCard(
    BuildContext context,
    WidgetRef ref,
    List<PlannerModel> items,
    Day day,
  ) {
    final recipesForDay = items.where((item) => item.day == day).toList();
    final count = recipesForDay.length;

    return Card(
      color: AppColors.surface,
      elevation: 2,
      shadowColor: AppColors.primary.withOpacity(0.15),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: AppColors.textSecondary,
        collapsedIconColor: AppColors.textSecondary,
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        title: Text(
          day.label,
          style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
        ),
        subtitle: Text(
          count == 0
              ? 'Nothing planned'
              : '$count ${count == 1 ? 'recipe' : 'recipes'}',
          style: AppTextStyles.subtitle.copyWith(fontSize: 12),
        ),
        children: [
          for (final type in MealType.values) ...[
            const Divider(height: 1, thickness: 1, color: AppColors.divider),
            _mealSection(
              context,
              ref,
              type,
              recipesForDay.where((r) => r.mealType == type).toList(),
            ),
          ],
        ],
      ),
    );
  }

  // bagian per meal type (Breakfast / Lunch / Dinner)
  Widget _mealSection(
    BuildContext context,
    WidgetRef ref,
    MealType type,
    List<PlannerModel> items,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            spacing: 6,
            children: [
              Icon(_mealIcons[type], size: 16, color: AppColors.accent),
              Text(
                type.label,
                style: AppTextStyles.subtitle.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          if (items.isEmpty)
            Text(
              'Nothing planned',
              style: AppTextStyles.subtitle.copyWith(
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            )
          else
            for (final item in items) _recipeItem(context, ref, item),
        ],
      ),
    );
  }

  // card resep
  Widget _recipeItem(BuildContext context, WidgetRef ref, PlannerModel item) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          // detail diambil lagi dari API berdasarkan id resep
          builder: (context) => DetailScreen(mealId: item.idRecipe),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 6, 10, 6),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          spacing: 10,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                item.imageUrl,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 40,
                  height: 40,
                  color: AppColors.divider,
                  child: const Icon(
                    Icons.restaurant,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.cardTitle.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            InkWell(
              onTap: () => _editRecipe(context, ref, item),
              customBorder: const CircleBorder(),
              child: Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: AppColors.divider,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.edit_outlined,
                  size: 15,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planner = ref.watch(plannerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: AppColors.onPrimary,
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Plan Your Week',
          style: AppTextStyles.heading.copyWith(
            fontSize: 20,
            color: AppColors.onPrimary,
          ),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: planner.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('Error: $e', style: AppTextStyles.body),
        ),
        data: (items) => ListView(
          padding: const EdgeInsets.fromLTRB(15, 16, 15, 8),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                'Stay healthy, stay organized!',
                style: AppTextStyles.subtitle.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            for (final day in Day.values) _dayCard(context, ref, items, day),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavigationBarWidget(),
    );
  }
}