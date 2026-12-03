import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Metadata and summary returned after importing a NutriPoints backup.
class BackupImportResult {
  final int importedKeyCount;
  final DateTime? exportedAt;
  final int schemaVersion;

  const BackupImportResult({
    required this.importedKeyCount,
    this.exportedAt,
    required this.schemaVersion,
  });
}

/// Preview metadata parsed from a backup JSON before applying it.
class BackupPreview {
  final int keyCount;
  final DateTime? exportedAt;
  final int schemaVersion;

  const BackupPreview({
    required this.keyCount,
    this.exportedAt,
    required this.schemaVersion,
  });
}

/// Service for exporting and restoring all local NutriPoints data as JSON.
class BackupService {
  static const String appIdentifier = 'NutriPoints';
  static const int currentSchemaVersion = 1;
  static const String keyPrefix = 'np_';

  /// Exports all `np_*` entries from SharedPreferences as formatted JSON.
  Future<String> exportBackupJson() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where((k) => k.startsWith(keyPrefix)).toList()
        ..sort();

      final Map<String, Map<String, dynamic>> entries = {};

      for (final key in keys) {
        final raw = prefs.get(key);
        if (raw is String) {
          entries[key] = {'type': 'string', 'value': raw};
        } else if (raw is int) {
          entries[key] = {'type': 'int', 'value': raw};
        } else if (raw is double) {
          entries[key] = {'type': 'double', 'value': raw};
        } else if (raw is bool) {
          entries[key] = {'type': 'bool', 'value': raw};
        } else if (raw is List<String>) {
          entries[key] = {'type': 'stringList', 'value': raw};
        }
      }

      final payload = <String, dynamic>{
        'app': appIdentifier,
        'schemaVersion': currentSchemaVersion,
        'exportedAt': DateTime.now().toUtc().toIso8601String(),
        'entries': entries,
      };

      return const JsonEncoder.withIndent('  ').convert(payload);
    } catch (e) {
      throw Exception('Fehler beim Erstellen des Backups: $e');
    }
  }

  /// Validates a JSON backup string and returns preview metadata.
  BackupPreview parsePreview(String jsonString) {
    final decoded = _decodeAndValidate(jsonString);
    final entries = decoded['entries'] as Map<String, dynamic>;
    final exportedAtRaw = decoded['exportedAt'] as String?;
    final schemaVersion = (decoded['schemaVersion'] as num?)?.toInt() ?? 1;

    return BackupPreview(
      keyCount: entries.length,
      exportedAt: exportedAtRaw != null ? DateTime.tryParse(exportedAtRaw) : null,
      schemaVersion: schemaVersion,
    );
  }

  /// Restores all entries from a validated NutriPoints JSON backup.
  /// If [clearExisting] is true, existing `np_*` keys are removed first.
  Future<BackupImportResult> importBackupJson(
    String jsonString, {
    bool clearExisting = false,
  }) async {
    try {
      final decoded = _decodeAndValidate(jsonString);
      final entries = decoded['entries'] as Map<String, dynamic>;
      final exportedAtRaw = decoded['exportedAt'] as String?;
      final schemaVersion = (decoded['schemaVersion'] as num?)?.toInt() ?? 1;

      final prefs = await SharedPreferences.getInstance();

      if (clearExisting) {
        final existingKeys =
            prefs.getKeys().where((k) => k.startsWith(keyPrefix)).toList();
        for (final key in existingKeys) {
          await prefs.remove(key);
        }
      }

      int imported = 0;
      for (final entry in entries.entries) {
        final key = entry.key;
        if (!key.startsWith(keyPrefix)) continue;

        final data = entry.value;
        if (data is! Map<String, dynamic>) continue;

        final type = data['type'] as String?;
        final value = data['value'];

        switch (type) {
          case 'string':
            if (value is String) {
              await prefs.setString(key, value);
              imported++;
            }
            break;
          case 'int':
            if (value is num) {
              await prefs.setInt(key, value.toInt());
              imported++;
            }
            break;
          case 'double':
            if (value is num) {
              await prefs.setDouble(key, value.toDouble());
              imported++;
            }
            break;
          case 'bool':
            if (value is bool) {
              await prefs.setBool(key, value);
              imported++;
            }
            break;
          case 'stringList':
            if (value is List) {
              final list = value.map((e) => e.toString()).toList();
              await prefs.setStringList(key, list);
              imported++;
            }
            break;
        }
      }

      return BackupImportResult(
        importedKeyCount: imported,
        exportedAt:
            exportedAtRaw != null ? DateTime.tryParse(exportedAtRaw) : null,
        schemaVersion: schemaVersion,
      );
    } on FormatException {
      rethrow;
    } catch (e) {
      throw Exception('Fehler beim Wiederherstellen des Backups: $e');
    }
  }

  Map<String, dynamic> _decodeAndValidate(String jsonString) {
    final dynamic raw;
    try {
      raw = jsonDecode(jsonString);
    } catch (_) {
      throw const FormatException('Die Datei enthält kein gültiges JSON.');
    }

    if (raw is! Map<String, dynamic>) {
      throw const FormatException('Ungültiges Backup-Format.');
    }
    if (raw['app'] != appIdentifier) {
      throw const FormatException(
        'Diese Datei ist kein gültiges NutriPoints-Backup.',
      );
    }
    if (raw['entries'] is! Map<String, dynamic>) {
      throw const FormatException('Im Backup wurden keine Einträge gefunden.');
    }

    return raw;
  }
}
