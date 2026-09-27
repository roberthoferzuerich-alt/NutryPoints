import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_button.dart';
import '../../state/profile_provider.dart';
import '../main_navigation.dart';

class GoalSelectionScreen extends StatefulWidget {
  const GoalSelectionScreen({super.key});

  @override
  State<GoalSelectionScreen> createState() => _GoalSelectionScreenState();
}

class _GoalSelectionScreenState extends State<GoalSelectionScreen> {
  String? _selectedGoal;

  final List<Map<String, dynamic>> _goals = [
    {
      'title': AppStrings.goalEatHealthier,
      'icon': Icons.restaurant_rounded,
      'subtitle': 'Mehr ausgewogene Mahlzeiten und Bewusstsein',
    },
    {
      'title': AppStrings.goalLoseWeight,
      'icon': Icons.trending_down_rounded,
      'subtitle': 'Nachhaltig und gesund Kalorien reduzieren',
    },
    {
      'title': AppStrings.goalMaintainWeight,
      'icon': Icons.balance_rounded,
      'subtitle': 'Gleichbleibende Energie und Wohlbefinden',
    },
    {
      'title': AppStrings.goalBuildMuscle,
      'icon': Icons.fitness_center_rounded,
      'subtitle': 'Mehr Protein und Kraftaufbau',
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final savedGoal = context.read<ProfileProvider>().profile.primaryGoal;
      if (savedGoal != null && savedGoal.isNotEmpty) {
        setState(() {
          _selectedGoal = savedGoal;
        });
      } else {
        setState(() {
          _selectedGoal = AppStrings.goalEatHealthier;
        });
      }
    });
  }

  void _onGoalSelected(String goalTitle) {
    setState(() {
      _selectedGoal = goalTitle;
    });
    context.read<ProfileProvider>().setPrimaryGoal(goalTitle);
  }

  void _proceed() {
    if (_selectedGoal != null) {
      context.read<ProfileProvider>().setPrimaryGoal(_selectedGoal!);
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainNavigation()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: _proceed,
            child: const Text(
              AppStrings.setLater,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.chooseGoalTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                AppStrings.chooseGoalSubtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 28),

              Expanded(
                child: ListView.separated(
                  itemCount: _goals.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final goal = _goals[index];
                    final isSelected = _selectedGoal == goal['title'];

                    return CustomCard(
                      onTap: () => _onGoalSelected(goal['title'] as String),
                      backgroundColor: isSelected ? AppColors.primaryLight : AppColors.surface,
                      borderRadius: 18,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary : AppColors.background,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              goal['icon'] as IconData,
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  goal['title'] as String,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? AppColors.primaryDark : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  goal['subtitle'] as String,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.primary,
                              size: 24,
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: DarkPillButton(
                  label: AppStrings.next,
                  height: 54,
                  onPressed: _proceed,
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
