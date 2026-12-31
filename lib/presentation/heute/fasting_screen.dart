import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_card.dart';
import '../../data/models/fasting_session.dart';
import '../../state/fasting_provider.dart';

String _formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  return '${h.toString().padLeft(2, '0')}h ${m.toString().padLeft(2, '0')}m';
}

/// Compact card rendered inside HeuteScreen for quick access to fasting timer.
class FastingSummaryCard extends StatelessWidget {
  const FastingSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final fasting = context.watch<FastingProvider>();
    final session = fasting.activeSession;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isActive = session != null;
    final accent = isActive ? AppColors.fiber : colorScheme.primary;
    final progress = isActive ? session.progress().clamp(0.0, 1.0) : 0.0;
    final trackColor = isDark
        ? AppColors.darkSurfaceVariant
        : accent.withValues(alpha: 0.14);

    return CustomCard(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const FastingScreen()),
        );
      },
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          // Circular progress ring timer preview
          SizedBox(
            width: 56,
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: CircularProgressIndicator(
                    value: isActive ? progress : 0.0,
                    strokeWidth: 4.5,
                    strokeCap: StrokeCap.round,
                    backgroundColor: trackColor,
                    color: accent,
                  ),
                ),
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isActive
                        ? Icons.timer_rounded
                        : Icons.hourglass_top_rounded,
                    color: accent,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      'Intervallfasten (${fasting.selectedPlan.label})',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.fiber.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: const Text(
                          'Aktiv',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.fiber,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                if (isActive)
                  Text(
                    'Verstrichen: ${_formatDuration(session.elapsed())} · '
                    'Rest: ${_formatDuration(session.remaining())}',
                    style: textTheme.bodySmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  )
                else
                  Text(
                    'Tippe hier, um deine Fasten-Session zu starten',
                    style: textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceVariant
                  : AppColors.surfaceSubtle,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class FastingScreen extends StatelessWidget {
  const FastingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fasting = context.watch<FastingProvider>();
    final session = fasting.activeSession;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final elapsed = session?.elapsed() ?? Duration.zero;
    final remaining = session?.remaining() ?? Duration.zero;
    final progress = session?.progress() ?? 0.0;
    final phase = FastingPhaseInfo.forElapsed(elapsed);

    return Scaffold(
      appBar: AppBar(title: const Text('Intervallfasten')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Timer Card
          CustomCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                SizedBox(
                  width: 190,
                  height: 190,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 180,
                        height: 180,
                        child: CircularProgressIndicator(
                          value: session != null ? progress : 0,
                          strokeWidth: 14,
                          strokeCap: StrokeCap.round,
                          color: AppColors.fiber,
                          backgroundColor: colorScheme.primary.withValues(
                            alpha: 0.12,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            session != null
                                ? _formatDuration(elapsed)
                                : '${fasting.selectedPlan.fastingHours}h 00m',
                            style: textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            session != null
                                ? (session.goalReached
                                      ? 'Ziel erreicht!'
                                      : 'Rest: ${_formatDuration(remaining)}')
                                : 'Plan ${fasting.selectedPlan.label}',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (session != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.fiber.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Aktuelle Phase: ${phase.title}',
                          style: textTheme.titleSmall?.copyWith(
                            color: AppColors.fiber,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(phase.description, style: textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Text(
                          'Start: ${DateFormat('dd.MM. HH:mm').format(session.startTime)}  •  '
                          'Ziel: ${DateFormat('dd.MM. HH:mm').format(session.targetEndTime)}',
                          style: textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: DarkPillButton(
                      label: 'Fasten beenden',
                      icon: Icons.stop_circle_outlined,
                      backgroundColor: AppColors.error,
                      onPressed: () async {
                        final finished = await fasting.stopFasting();
                        if (finished != null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Fasten beendet nach ${_formatDuration(finished.elapsed())}.',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ] else ...[
                  Text(
                    fasting.selectedPlan.description,
                    style: textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: DarkPillButton(
                      label: 'Fasten jetzt starten',
                      icon: Icons.play_arrow_rounded,
                      backgroundColor: colorScheme.primary,
                      onPressed: () => fasting.startFasting(),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),
          Text('Fasten-Plan wählen', style: textTheme.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: FastingPlan.values.map((plan) {
              final isSelected = fasting.selectedPlan == plan;
              return ChoiceChip(
                label: Text(plan.label),
                selected: isSelected,
                onSelected: fasting.isFasting
                    ? null
                    : (_) => fasting.selectPlan(plan),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Fasten-Historie', style: textTheme.titleMedium),
              Text(
                '${fasting.completedSessionsCount} Ziele erreicht',
                style: textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (fasting.history.isEmpty)
            CustomCard(
              child: Text(
                'Noch keine abgeschlossenen Fasten-Sessions.',
                style: textTheme.bodyMedium,
              ),
            )
          else
            ...fasting.history.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: CustomCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(
                        entry.goalReached
                            ? Icons.check_circle_rounded
                            : Icons.timelapse_rounded,
                        color: entry.goalReached
                            ? AppColors.success
                            : AppColors.warning,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Plan ${entry.plan.label} • ${_formatDuration(entry.elapsed())}',
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              DateFormat('dd.MM.yyyy HH:mm')
                                  .format(entry.startTime),
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 20),
                        onPressed: () => fasting.deleteHistoryEntry(entry.id),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
