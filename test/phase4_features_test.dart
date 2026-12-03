import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:yazio/data/services/database_migration_service.dart';
import 'package:yazio/data/services/local_database_service.dart';
import 'package:yazio/state/reminder_settings_provider.dart';
import 'package:yazio/state/theme_settings_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ReminderSettingsProvider', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('speichert und lädt Erinnerungs-Einstellungen persistent', () async {
      final provider = ReminderSettingsProvider();
      await provider.loadSettings();

      await provider.updateSettings(
        provider.settings.copyWith(
          waterEnabled: true,
          waterIntervalHours: 3,
          mealsEnabled: true,
          mealReminderHour: 13,
          mealReminderMinute: 15,
        ),
      );

      final reloaded = ReminderSettingsProvider();
      await reloaded.loadSettings();
      expect(reloaded.settings.waterEnabled, true);
      expect(reloaded.settings.waterIntervalHours, 3);
      expect(reloaded.settings.mealsEnabled, true);
      expect(reloaded.settings.mealReminderHour, 13);
      expect(reloaded.settings.mealReminderMinute, 15);
    });
  });

  group('ThemeSettingsProvider Locale', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('speichert ausgewählte App-Sprache (DE/FR/IT/EN)', () async {
      final provider = ThemeSettingsProvider();
      await provider.setLocale(const Locale('fr'));
      expect(provider.locale?.languageCode, 'fr');
      expect(provider.localeLabel, 'Français');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('np_locale'), 'fr');
    });
  });

  group('DatabaseMigrationService (SQLite)', () {
    test('migriert bestehende SharedPreferences-Daten verlustfrei nach SQLite', () async {
      SharedPreferences.setMockInitialValues({
        'np_journal_2026-12-03': '[]',
        'np_water_2026-12-03': 2.25,
        'np_steps_2026-12-03': 8500,
        'np_nutri_points': 150,
      });

      final dbService = LocalDatabaseService(customPath: inMemoryDatabasePath);
      final migrator = DatabaseMigrationService(dbService: dbService);

      final result = await migrator.migrateIfNeeded();
      expect(result.alreadyMigrated, false);
      expect(result.migratedRecords, 4);
      expect(result.tableCounts['journal_days'], 1);
      expect(result.tableCounts['water_logs'], 1);
      expect(result.tableCounts['step_logs'], 1);
      expect(result.tableCounts['kv_store'], 1);

      // Zweiter Aufruf überspringt Migration
      final second = await migrator.migrateIfNeeded();
      expect(second.alreadyMigrated, true);

      await dbService.close();
    });
  });
}
