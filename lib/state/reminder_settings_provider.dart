import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/services/notification_service.dart';

class ReminderSettings {
  final bool waterEnabled;
  final int waterIntervalHours;
  final bool mealsEnabled;
  final int mealReminderHour;
  final int mealReminderMinute;
  final bool weighInEnabled;
  final int weighInHour;
  final int weighInMinute;
  final bool fastingAlertEnabled;

  const ReminderSettings({
    this.waterEnabled = false,
    this.waterIntervalHours = 2,
    this.mealsEnabled = false,
    this.mealReminderHour = 12,
    this.mealReminderMinute = 30,
    this.weighInEnabled = false,
    this.weighInHour = 7,
    this.weighInMinute = 30,
    this.fastingAlertEnabled = true,
  });

  ReminderSettings copyWith({
    bool? waterEnabled,
    int? waterIntervalHours,
    bool? mealsEnabled,
    int? mealReminderHour,
    int? mealReminderMinute,
    bool? weighInEnabled,
    int? weighInHour,
    int? weighInMinute,
    bool? fastingAlertEnabled,
  }) {
    return ReminderSettings(
      waterEnabled: waterEnabled ?? this.waterEnabled,
      waterIntervalHours: waterIntervalHours ?? this.waterIntervalHours,
      mealsEnabled: mealsEnabled ?? this.mealsEnabled,
      mealReminderHour: mealReminderHour ?? this.mealReminderHour,
      mealReminderMinute: mealReminderMinute ?? this.mealReminderMinute,
      weighInEnabled: weighInEnabled ?? this.weighInEnabled,
      weighInHour: weighInHour ?? this.weighInHour,
      weighInMinute: weighInMinute ?? this.weighInMinute,
      fastingAlertEnabled: fastingAlertEnabled ?? this.fastingAlertEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
    'waterEnabled': waterEnabled,
    'waterIntervalHours': waterIntervalHours,
    'mealsEnabled': mealsEnabled,
    'mealReminderHour': mealReminderHour,
    'mealReminderMinute': mealReminderMinute,
    'weighInEnabled': weighInEnabled,
    'weighInHour': weighInHour,
    'weighInMinute': weighInMinute,
    'fastingAlertEnabled': fastingAlertEnabled,
  };

  factory ReminderSettings.fromJson(Map<String, dynamic> json) {
    return ReminderSettings(
      waterEnabled: json['waterEnabled'] as bool? ?? false,
      waterIntervalHours: (json['waterIntervalHours'] as num?)?.toInt() ?? 2,
      mealsEnabled: json['mealsEnabled'] as bool? ?? false,
      mealReminderHour: (json['mealReminderHour'] as num?)?.toInt() ?? 12,
      mealReminderMinute: (json['mealReminderMinute'] as num?)?.toInt() ?? 30,
      weighInEnabled: json['weighInEnabled'] as bool? ?? false,
      weighInHour: (json['weighInHour'] as num?)?.toInt() ?? 7,
      weighInMinute: (json['weighInMinute'] as num?)?.toInt() ?? 30,
      fastingAlertEnabled: json['fastingAlertEnabled'] as bool? ?? true,
    );
  }
}

class ReminderSettingsProvider extends ChangeNotifier {
  static const String _storageKey = 'np_reminders';
  static const int _idWater = 101;
  static const int _idMeals = 102;
  static const int _idWeighIn = 103;

  final NotificationService _notificationService;
  ReminderSettings _settings = const ReminderSettings();

  ReminderSettings get settings => _settings;

  ReminderSettingsProvider({NotificationService? notificationService})
    : _notificationService = notificationService ?? NotificationService() {
    loadSettings();
  }

  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        _settings = ReminderSettings.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> updateSettings(ReminderSettings updated) async {
    _settings = updated;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(_settings.toJson()));
    } catch (_) {}
    await _syncSchedules();
  }

  Future<void> sendTestReminder() async {
    await _notificationService.showInstantNotification(
      id: 999,
      title: 'NutriPoints Erinnerung',
      body: 'Super! Deine lokalen Erinnerungen sind aktiv. 💧🥗',
    );
  }

  Future<void> _syncSchedules() async {
    if (_settings.waterEnabled) {
      await _notificationService.scheduleDailyNotification(
        id: _idWater,
        title: 'Wasser trinken 💧',
        body: 'Zeit für ein Glas Wasser, um dein Tagesziel zu erreichen!',
        hour: 10,
        minute: 0,
      );
    } else {
      await _notificationService.cancelNotification(_idWater);
    }

    if (_settings.mealsEnabled) {
      await _notificationService.scheduleDailyNotification(
        id: _idMeals,
        title: 'Mahlzeit eintragen 🥗',
        body: 'Vergiss nicht, deine Mahlzeit im NutriPoints-Tagebuch zu loggen.',
        hour: _settings.mealReminderHour,
        minute: _settings.mealReminderMinute,
      );
    } else {
      await _notificationService.cancelNotification(_idMeals);
    }

    if (_settings.weighInEnabled) {
      await _notificationService.scheduleDailyNotification(
        id: _idWeighIn,
        title: 'Gewicht erfassen ⚖️',
        body: 'Halte dein aktuelles Gewicht für deinen Fortschritts-Trend fest.',
        hour: _settings.weighInHour,
        minute: _settings.weighInMinute,
      );
    } else {
      await _notificationService.cancelNotification(_idWeighIn);
    }
  }
}
