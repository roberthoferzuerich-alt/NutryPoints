/// Web stub for LocalDatabaseService (SQLite FFI is only used on mobile/desktop).
class LocalDatabaseService {
  static const String dbFileName = 'nutripoints.db';
  static const int dbVersion = 1;

  final String? customPath;

  LocalDatabaseService({this.customPath});

  static void ensureFfiInitialized() {}

  Future<void> upsertKv({
    required String key,
    required String valueType,
    required String valueJson,
  }) async {}

  Future<void> upsertJournalDay(String dateKey, String entriesJson) async {}

  Future<void> upsertWaterLog(String dateKey, double liters) async {}

  Future<void> upsertStepLog(String dateKey, int steps) async {}

  Future<Map<String, int>> getTableCounts() async => const {
    'kv_store': 0,
    'journal_days': 0,
    'water_logs': 0,
    'step_logs': 0,
  };

  Future<void> close() async {}
}
