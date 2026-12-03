import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/custom_card.dart';
import '../../data/models/meal_template.dart';
import '../../data/models/models.dart';
import '../../state/journal_provider.dart';
import '../../state/meal_template_provider.dart';

class MealTemplatesScreen extends StatelessWidget {
  final MealType? preselectedMealType;

  const MealTemplatesScreen({super.key, this.preselectedMealType});

  Future<void> _bookTemplate(
    BuildContext context,
    MealTemplate template,
  ) async {
    final targetMeal =
        preselectedMealType ??
        await showModalBottomSheet<MealType>(
          context: context,
          builder: (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'In welche Mahlzeit buchen?',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                for (final type in MealType.values)
                  ListTile(
                    title: Text(type.label),
                    trailing: type == template.defaultMealType
                        ? const Chip(label: Text('Standard'))
                        : null,
                    onTap: () => Navigator.pop(ctx, type),
                  ),
              ],
            ),
          ),
        );

    if (targetMeal == null || !context.mounted) return;

    final journal = context.read<JournalProvider>();
    for (final item in template.items) {
      await journal.addFoodEntry(
        mealType: targetMeal,
        foodItem: item.foodItem,
        amount: item.amount,
      );
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '„${template.name}“ (${template.items.length} Zutaten) zu ${targetMeal.label} hinzugefügt!',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  Future<void> _renameTemplate(
    BuildContext context,
    MealTemplate template,
  ) async {
    final ctrl = TextEditingController(text: template.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Vorlage umbenennen'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name der Vorlage'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Abbrechen'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
    if (newName != null && newName.isNotEmpty && context.mounted) {
      await context.read<MealTemplateProvider>().renameTemplate(
        template.id,
        newName,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MealTemplateProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Mahlzeiten-Vorlagen')),
      body: provider.templates.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bookmarks_outlined,
                      size: 56,
                      color: colorScheme.primary.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Noch keine Vorlagen gespeichert',
                      style: textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tippe im Tagebuch bei einer Mahlzeit auf das Lesezeichen-Symbol, um sie als wiederverwendbare Vorlage zu speichern.',
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.templates.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final template = provider.templates[index];
                return CustomCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  template.name,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${template.totalCalories.round()} kcal • '
                                  'KH ${template.totalCarbs.round()}g • '
                                  'P ${template.totalProtein.round()}g • '
                                  'F ${template.totalFat.round()}g',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            tooltip: 'Umbenennen',
                            onPressed: () => _renameTemplate(context, template),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: colorScheme.error,
                            ),
                            tooltip: 'Löschen',
                            onPressed: () =>
                                provider.deleteTemplate(template.id),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: template.items
                            .map(
                              (item) => Chip(
                                label: Text(
                                  '${item.foodItem.name} (${item.amount.round()} ${item.foodItem.servingUnit})',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _bookTemplate(context, template),
                          icon: const Icon(Icons.add_circle_outline_rounded),
                          label: const Text('Ins Tagebuch übernehmen'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
