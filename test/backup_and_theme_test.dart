import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yazio/data/services/backup_service.dart';
import 'package:yazio/state/theme_settings_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BackupService', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({
        'np_water_2026-12-03': 1.75,
        'np_nutri_points': 120,
        'np_steps_connected': true,
        'np_unlocked_badges': ['b_first_log', 'b_water_master'],
        'np_theme_mode': 'dark',
        'unrelated_key': 'ignore_me',
      });
    });

    test('exportBackupJson und importBackupJson erhalten alle Datentypen', () async {
      final service = BackupService();
      final jsonStr = await service.exportBackupJson();

      final preview = service.parsePreview(jsonStr);
      expect(preview.keyCount, 5);
      expect(preview.schemaVersion, BackupService.currentSchemaVersion);

      // Clear preferences and restore
      SharedPreferences.setMockInitialValues({});
      final result = await service.importBackupJson(jsonStr);
      expect(result.importedKeyCount, 5);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getDouble('np_water_2026-12-03'), 1.75);
      expect(prefs.getInt('np_nutri_points'), 120);
      expect(prefs.getBool('np_steps_connected'), true);
      expect(
        prefs.getStringList('np_unlocked_badges'),
        ['b_first_log', 'b_water_master'],
      );
      expect(prefs.getString('np_theme_mode'), 'dark');
      expect(prefs.containsKey('unrelated_key'), false);
    });

    test('importBackupJson lehnt ungültige JSON-Dateien ab', () async {
      final service = BackupService();
      expect(
        () => service.importBackupJson('{"app": "OtherApp", "entries": {}}'),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('ThemeSettingsProvider', () {
    test('speichert und lädt ThemeMode korrekt', () async {
      SharedPreferences.setMockInitialValues({});
      final provider = ThemeSettingsProvider();
      await provider.setThemeMode(ThemeMode.dark);
      expect(provider.themeMode, ThemeMode.dark);
      expect(provider.themeModeLabel, 'Dunkel');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('np_theme_mode'), 'dark');
    });
  });
}
