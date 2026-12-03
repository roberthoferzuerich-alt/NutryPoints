import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/custom_card.dart';
import '../../state/reminder_settings_provider.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  String _formatTime(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} Uhr';

  Future<void> _pickTime(
    BuildContext context, {
    required int hour,
    required int minute,
    required ValueChanged<TimeOfDay> onSelected,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (picked != null) {
      onSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReminderSettingsProvider>();
    final s = provider.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Erinnerungen')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CustomCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.water_drop_outlined),
                  title: const Text('Wasser trinken'),
                  subtitle: Text('Alle ${s.waterIntervalHours} Stunden erinnern'),
                  value: s.waterEnabled,
                  onChanged: (v) =>
                      provider.updateSettings(s.copyWith(waterEnabled: v)),
                ),
                if (s.waterEnabled)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Wrap(
                      spacing: 8,
                      children: [1, 2, 3, 4].map((h) {
                        return ChoiceChip(
                          label: Text('Alle ${h}h'),
                          selected: s.waterIntervalHours == h,
                          onSelected: (_) => provider.updateSettings(
                            s.copyWith(waterIntervalHours: h),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.restaurant_outlined),
                  title: const Text('Mahlzeiten-Tagebuch'),
                  subtitle: Text(
                    'Täglich um ${_formatTime(s.mealReminderHour, s.mealReminderMinute)}',
                  ),
                  value: s.mealsEnabled,
                  onChanged: (v) =>
                      provider.updateSettings(s.copyWith(mealsEnabled: v)),
                ),
                if (s.mealsEnabled)
                  ListTile(
                    dense: true,
                    title: const Text('Uhrzeit ändern'),
                    trailing: Text(
                      _formatTime(s.mealReminderHour, s.mealReminderMinute),
                    ),
                    onTap: () => _pickTime(
                      context,
                      hour: s.mealReminderHour,
                      minute: s.mealReminderMinute,
                      onSelected: (t) => provider.updateSettings(
                        s.copyWith(
                          mealReminderHour: t.hour,
                          mealReminderMinute: t.minute,
                        ),
                      ),
                    ),
                  ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.monitor_weight_outlined),
                  title: const Text('Wiege-Erinnerung'),
                  subtitle: Text(
                    'Täglich um ${_formatTime(s.weighInHour, s.weighInMinute)}',
                  ),
                  value: s.weighInEnabled,
                  onChanged: (v) =>
                      provider.updateSettings(s.copyWith(weighInEnabled: v)),
                ),
                if (s.weighInEnabled)
                  ListTile(
                    dense: true,
                    title: const Text('Uhrzeit ändern'),
                    trailing: Text(
                      _formatTime(s.weighInHour, s.weighInMinute),
                    ),
                    onTap: () => _pickTime(
                      context,
                      hour: s.weighInHour,
                      minute: s.weighInMinute,
                      onSelected: (t) => provider.updateSettings(
                        s.copyWith(
                          weighInHour: t.hour,
                          weighInMinute: t.minute,
                        ),
                      ),
                    ),
                  ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.timer_outlined),
                  title: const Text('Fasten-Ende benachrichtigen'),
                  subtitle: const Text(
                    'Hinweis sobald dein Fastenziel erreicht ist',
                  ),
                  value: s.fastingAlertEnabled,
                  onChanged: (v) => provider.updateSettings(
                    s.copyWith(fastingAlertEnabled: v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await provider.sendTestReminder();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Test-Benachrichtigung ausgelöst.'),
                  ),
                );
              },
              icon: const Icon(Icons.notifications_active_outlined),
              label: const Text('Test-Benachrichtigung senden'),
            ),
          ),
        ],
      ),
    );
  }
}
