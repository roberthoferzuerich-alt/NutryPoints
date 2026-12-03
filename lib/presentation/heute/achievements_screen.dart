import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/custom_card.dart';
import '../../state/gamification_provider.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gami = context.watch<GamificationProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Challenges & Abzeichen'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.flag_rounded), text: 'Wochen-Challenges'),
              Tab(icon: Icon(Icons.emoji_events_rounded), text: 'Abzeichen'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Weekly Challenges
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                CustomCard(
                  backgroundColor: colorScheme.primaryContainer,
                  child: Row(
                    children: [
                      Icon(
                        Icons.diamond_rounded,
                        color: colorScheme.onPrimaryContainer,
                        size: 32,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Level ${gami.currentLevel.levelNumber}: ${gami.currentLevel.title}',
                              style: textTheme.titleMedium?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${gami.points} NutriPoints • ${gami.completedChallengesCount}/${gami.weeklyChallenges.length} Challenges geschafft',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ...gami.weeklyChallenges.map((challenge) {
                  final progress = challenge.progress;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CustomCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                challenge.icon,
                                style: const TextStyle(fontSize: 26),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      challenge.title,
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      challenge.description,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Chip(
                                label: Text('+${challenge.rewardPoints} NP'),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              color: challenge.isCompleted
                                  ? AppColors.success
                                  : colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${challenge.currentCount} / ${challenge.targetCount}',
                                style: textTheme.labelMedium,
                              ),
                              if (!challenge.isCompleted)
                                TextButton.icon(
                                  onPressed: () =>
                                      gami.incrementChallenge(challenge.id),
                                  icon: const Icon(Icons.add_task, size: 18),
                                  label: const Text('+1 Fortschritt'),
                                )
                              else
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: AppColors.success,
                                      size: 18,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Abgeschlossen!',
                                      style: TextStyle(
                                        color: AppColors.success,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),

            // Tab 2: Badges
            GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.95,
              ),
              itemCount: GamificationProvider.allBadges.length,
              itemBuilder: (context, index) {
                final badge = GamificationProvider.allBadges[index];
                final unlocked = gami.unlockedBadgeIds.contains(badge.id);
                return CustomCard(
                  padding: const EdgeInsets.all(14),
                  child: Opacity(
                    opacity: unlocked ? 1.0 : 0.45,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(badge.icon, style: const TextStyle(fontSize: 36)),
                        const SizedBox(height: 8),
                        Text(
                          badge.title,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          badge.description,
                          style: textTheme.bodySmall,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
