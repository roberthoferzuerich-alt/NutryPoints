import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/custom_card.dart';
import '../../data/models/meal_plan.dart';
import '../../data/models/models.dart';
import '../../state/meal_plan_provider.dart';
import '../../state/meal_template_provider.dart';
import '../../state/recipe_provider.dart';

class MealPlannerScreen extends StatefulWidget {
  const MealPlannerScreen({super.key});

  @override
  State<MealPlannerScreen> createState() => _MealPlannerScreenState();
}

class _MealPlannerScreenState extends State<MealPlannerScreen> {
  final TextEditingController _manualItemCtrl = TextEditingController();

  @override
  void dispose() {
    _manualItemCtrl.dispose();
    super.dispose();
  }

  Future<void> _showAddMealDialog(BuildContext context, int weekday) async {
    final recipes = context.read<RecipeProvider>().recipes;
    final templates = context.read<MealTemplateProvider>().templates;
    MealType selectedMealType = MealType.lunch;
    final customTitleCtrl = TextEditingController();
    final customIngCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mahlzeit planen (${PlannedMeal.weekdayLabels[weekday - 1]})',
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: MealType.values.map((type) {
                    return ChoiceChip(
                      label: Text(type.label),
                      selected: selectedMealType == type,
                      onSelected: (_) =>
                          setSheetState(() => selectedMealType = type),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                if (templates.isNotEmpty) ...[
                  Text(
                    'Aus deinen Vorlagen',
                    style: Theme.of(ctx).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  ...templates.take(4).map(
                    (t) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.bookmarks_outlined),
                      title: Text(t.name),
                      subtitle: Text('${t.totalCalories.round()} kcal'),
                      onTap: () {
                        context.read<MealPlanProvider>().addPlannedMeal(
                          weekday: weekday,
                          mealType: selectedMealType,
                          title: t.name,
                          calories: t.totalCalories,
                          ingredients: t.items
                              .map((i) => i.foodItem.name)
                              .toList(),
                        );
                        Navigator.pop(ctx);
                      },
                    ),
                  ),
                  const Divider(),
                ],
                if (recipes.isNotEmpty) ...[
                  Text(
                    'Aus Entdecken-Rezepten',
                    style: Theme.of(ctx).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  ...recipes.take(5).map(
                    (r) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.restaurant_menu_rounded),
                      title: Text(r.title),
                      subtitle: Text('${r.calories} kcal'),
                      onTap: () {
                        context.read<MealPlanProvider>().addPlannedMeal(
                          weekday: weekday,
                          mealType: selectedMealType,
                          title: r.title,
                          calories: r.calories.toDouble(),
                          ingredients: r.ingredients,
                        );
                        Navigator.pop(ctx);
                      },
                    ),
                  ),
                  const Divider(),
                ],
                Text(
                  'Oder eigene Mahlzeit eintragen',
                  style: Theme.of(ctx).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: customTitleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Gericht',
                    hintText: 'z. B. Lachs mit Brokkoli',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: customIngCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Zutaten (kommagetrennt)',
                    hintText: 'Lachs, Brokkoli, Reis',
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final title = customTitleCtrl.text.trim();
                      if (title.isEmpty) return;
                      final ingredients = customIngCtrl.text
                          .split(',')
                          .map((s) => s.trim())
                          .where((s) => s.isNotEmpty)
                          .toList();
                      context.read<MealPlanProvider>().addPlannedMeal(
                        weekday: weekday,
                        mealType: selectedMealType,
                        title: title,
                        calories: 500,
                        ingredients: ingredients,
                      );
                      Navigator.pop(ctx);
                    },
                    child: const Text('Einplanen'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final planProvider = context.watch<MealPlanProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Wochenplaner & Einkauf'),
          bottom: TabBar(
            tabs: [
              const Tab(icon: Icon(Icons.calendar_view_week), text: 'Wochenplan'),
              Tab(
                icon: const Icon(Icons.shopping_cart_outlined),
                text: 'Einkauf (${planProvider.uncheckedShoppingCount})',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildWeekPlanTab(context, planProvider),
            _buildShoppingListTab(context, planProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekPlanTab(BuildContext context, MealPlanProvider provider) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: provider.plannedMeals.isEmpty
                  ? null
                  : () async {
                      final added =
                          await provider.generateShoppingListFromPlan();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            added > 0
                                ? '$added Zutaten zur Einkaufsliste hinzugefügt!'
                                : 'Alle Zutaten sind bereits auf der Einkaufsliste.',
                          ),
                        ),
                      );
                    },
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('Einkaufsliste aus Wochenplan erstellen'),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: 7,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final weekday = index + 1;
              final meals = provider.mealsForDay(weekday);
              return CustomCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          PlannedMeal.weekdayLabels[index],
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.add_circle_outline_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          tooltip: 'Mahlzeit planen',
                          onPressed: () => _showAddMealDialog(context, weekday),
                        ),
                      ],
                    ),
                    if (meals.isEmpty)
                      Text(
                        'Noch nichts geplant',
                        style: Theme.of(context).textTheme.bodySmall,
                      )
                    else
                      ...meals.map(
                        (meal) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(meal.title),
                          subtitle: Text(
                            '${meal.mealType.label} • ${meal.calories.round()} kcal',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () => provider.removePlannedMeal(meal.id),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildShoppingListTab(
    BuildContext context,
    MealPlanProvider provider,
  ) {
    final grouped = <String, List<ShoppingItem>>{};
    for (final item in provider.shoppingList) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _manualItemCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Artikel hinzufügen...',
                    isDense: true,
                  ),
                  onSubmitted: (value) {
                    provider.addShoppingItem(value);
                    _manualItemCtrl.clear();
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () {
                  provider.addShoppingItem(_manualItemCtrl.text);
                  _manualItemCtrl.clear();
                },
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        if (provider.shoppingList.any((i) => i.isChecked))
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextButton.icon(
                onPressed: provider.clearCheckedItems,
                icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                label: const Text('Erledigte entfernen'),
              ),
            ),
          ),
        Expanded(
          child: provider.shoppingList.isEmpty
              ? Center(
                  child: Text(
                    'Deine Einkaufsliste ist leer.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: grouped.entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: CustomCard(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.key,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            ...entry.value.map(
                              (item) => CheckboxListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                value: item.isChecked,
                                onChanged: (_) =>
                                    provider.toggleShoppingItem(item.id),
                                title: Text(
                                  item.name,
                                  style: TextStyle(
                                    decoration: item.isChecked
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                secondary: IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 18),
                                  onPressed: () =>
                                      provider.removeShoppingItem(item.id),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}
