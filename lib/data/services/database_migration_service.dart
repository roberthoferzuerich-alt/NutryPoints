import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'local_database_service.dart';

class MigrationResult {
  final bool alreadyMigrated;
  final int migratedRecords;
  final Map<String, int> tableCounts;

  const MigrationResult({
    required this.alreadyMigrated,
    required this.migratedRecords,
    required this.tableCounts,
  });
}

/// Migrates existing SharedPreferences `np_*` data losslessly into SQLite.
class DatabaseMigrationService {
  static const String migratedFlagKey = 'np_sqlite_migrated_v1';

  final LocalDatabaseService _dbService;

  DatabaseMigrationService({LocalDatabaseService? dbService})
    : _dbService = dbService ?? LocalDatabaseService();

  Future<MigrationResult> migrateIfNeeded({bool force = false}) async {
    if (kIsWeb) {
      return const MigrationResult(
        alreadyMigrated: true,
        migratedRecords: 0,
        tableCounts: {},
      );
    }

    final prefs = await SharedPreferences.getInstance();
    final alreadyDone = prefs.getBool(migratedFlagKey) ?? false;
    if (alreadyDone && !force) {
      final counts = await _dbService.getTableCounts();
      return MigrationResult(
        alreadyMigrated: true,
        migratedRecords: 0,
        tableCounts: counts,
      );
    }

    int count = 0;
    final keys = prefs.getKeys().where((k) => k.startsWith('np_')).toList();

    for (final key in keys) {
      if (key == migratedFlagKey) continue;
      final value = prefs.get(key);
      if (value == null) continue;

      if (key.startsWith('np_journal_') && value is String) {
        final dateKey = key.substring('np_journal_'.length);
        await _dbService.upsertJournalDay(dateKey, value);
        count++;
      } else if (key.startsWith('np_water_') && value is num) {
        final dateKey = key.substring('np_water_'.length);
        await _dbService.upsertWaterLog(dateKey, value.toDouble());
        count++;
      } else if (key.startsWith('np_steps_') && value is int) {
        final dateKey = key.substring('np_steps_'.length);
        await _dbService.upsertStepLog(dateKey, value);
        count++;
      } else {
        final String type = switch (value) {
          String _ => 'string',
          int _ => 'int',
          double _ => 'double',
          bool _ => 'bool',
          List<String> _ => 'stringList',
          _ => 'json',
        };
        await _dbService.upsertKv(
          key: key,
          valueType: type,
          valueJson: jsonEncode(value),
        );
        count++;
      }
    }

    await prefs.setBool(migratedFlagKey, true);
    final counts = await _dbService.getTableCounts();

    return MigrationResult(
      alreadyMigrated: false,
      migratedRecords: count,
      tableCounts: counts,
    );
  }
}
