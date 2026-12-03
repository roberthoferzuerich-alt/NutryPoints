import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Local SQLite database service for scalable multi-year NutriPoints storage.
class LocalDatabaseService {
  static const String dbFileName = 'nutripoints.db';
  static const int dbVersion = 1;

  Database? _database;
  final String? customPath;

  LocalDatabaseService({this.customPath});

  static bool _ffiInitialized = false;

  static void ensureFfiInitialized() {
    if (_ffiInitialized || kIsWeb) return;
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    _ffiInitialized = true;
  }

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    ensureFfiInitialized();

    final String dbPath;
    if (customPath != null) {
      dbPath = customPath!;
    } else {
      final baseDir = await getDatabasesPath();
      dbPath = p.join(baseDir, dbFileName);
    }

    _database = await openDatabase(
      dbPath,
      version: dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE kv_store (
            key TEXT PRIMARY KEY,
            value_type TEXT NOT NULL,
            value_json TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE journal_days (
            date_key TEXT PRIMARY KEY,
            entries_json TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE water_logs (
            date_key TEXT PRIMARY KEY,
            liters REAL NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE step_logs (
            date_key TEXT PRIMARY KEY,
            steps INTEGER NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
      },
    );
    return _database!;
  }

  Future<void> upsertKv({
    required String key,
    required String valueType,
    required String valueJson,
  }) async {
    final db = await database;
    await db.insert(
      'kv_store',
      {
        'key': key,
        'value_type': valueType,
        'value_json': valueJson,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertJournalDay(String dateKey, String entriesJson) async {
    final db = await database;
    await db.insert(
      'journal_days',
      {
        'date_key': dateKey,
        'entries_json': entriesJson,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertWaterLog(String dateKey, double liters) async {
    final db = await database;
    await db.insert(
      'water_logs',
      {
        'date_key': dateKey,
        'liters': liters,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertStepLog(String dateKey, int steps) async {
    final db = await database;
    await db.insert(
      'step_logs',
      {
        'date_key': dateKey,
        'steps': steps,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, int>> getTableCounts() async {
    final db = await database;
    final kv = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM kv_store'),
    ) ?? 0;
    final journal = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM journal_days'),
    ) ?? 0;
    final water = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM water_logs'),
    ) ?? 0;
    final steps = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM step_logs'),
    ) ?? 0;
    return {
      'kv_store': kv,
      'journal_days': journal,
      'water_logs': water,
      'step_logs': steps,
    };
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
