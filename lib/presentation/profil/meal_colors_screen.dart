import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/models.dart';
import '../../state/theme_settings_provider.dart';

class MealColorsScreen extends StatelessWidget {
  const MealColorsScreen({super.key});

  final List<Color> _availableColors = const [
    Color(0xFFFFFFFF), // Default surface
    Color(0xFFE6F3EE), // Primary Light
    Color(0xFFE0F2FE), // Water Blue Light
    Color(0xFFFEF3C7), // Amber Light
    Color(0xFFF3E8FF), // Purple Light
    Color(0xFFFFEDD5), // Orange Light
    Color(0xFFFCE7F3), // Pink Light
    Color(0xFFF1F5F9), // Slate Light
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Mahlzeiten-Farben',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Passe die Hintergrundfarben für deine Mahlzeiten an. Diese werden im Tagebuch und auf der Heute-Seite angezeigt.',
            style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          _buildColorPicker(
            context,
            MealType.breakfast,
            'Frühstück',
            Icons.coffee_rounded,
          ),
          const SizedBox(height: 16),
          _buildColorPicker(
            context,
            MealType.lunch,
            'Mittagessen',
            Icons.ramen_dining_rounded,
          ),
          const SizedBox(height: 16),
          _buildColorPicker(
            context,
            MealType.dinner,
            'Abendessen',
            Icons.rice_bowl_rounded,
          ),
          const SizedBox(height: 16),
          _buildColorPicker(
            context,
            MealType.snack,
            'Snacks',
            Icons.apple_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildColorPicker(
    BuildContext context,
    MealType type,
    String title,
    IconData icon,
  ) {
    final themeSettings = context.watch<ThemeSettingsProvider>();
    final currentColor = themeSettings.getMealColor(type);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => themeSettings.resetMealColor(type),
                child: const Text('Zurücksetzen'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _availableColors.map((color) {
              final isSelected = currentColor.value == color.value;
              return GestureDetector(
                onTap: () => themeSettings.setMealColor(type, color),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.cardBorder,
                      width: isSelected ? 3 : 1,
                    ),
                    boxShadow: [
                      if (isSelected)
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                    ],
                  ),
                  child: isSelected
                      ? const Icon(
                          Icons.check_rounded,
                          color: AppColors.primary,
                          size: 20,
                        )
                      : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
