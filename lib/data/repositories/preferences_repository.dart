import '../database/app_database.dart';

/// Repositório chave/valor para preferências locais persistidas no SQLite.
class PreferencesRepository {
  const PreferencesRepository(this.db);

  final AppDatabase db;

  /// Carrega todas as preferências salvas.
  Future<Map<String, String>> loadAll() async {
    final rows = await db.select(db.appPreferences).get();
    return {for (final row in rows) row.key: row.value};
  }

  /// Lê o valor de uma chave ou retorna `null` se não existir.
  Future<String?> get(String key) async {
    final row = await (db.select(
      db.appPreferences,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  /// Grava ou atualiza uma preferência.
  Future<void> set(String key, String value) async {
    await db
        .into(db.appPreferences)
        .insertOnConflictUpdate(
          AppPreferencesCompanion.insert(key: key, value: value),
        );
  }

  /// Grava múltiplas preferências em uma única transação.
  Future<void> setMany(Map<String, String> entries) async {
    if (entries.isEmpty) return;
    await db.transaction(() async {
      for (final entry in entries.entries) {
        await db
            .into(db.appPreferences)
            .insertOnConflictUpdate(
              AppPreferencesCompanion.insert(
                key: entry.key,
                value: entry.value,
              ),
            );
      }
    });
  }

  /// Remove uma preferência pelo nome da chave.
  Future<void> remove(String key) async {
    await (db.delete(db.appPreferences)..where((t) => t.key.equals(key))).go();
  }

  /// Apaga todas as preferências salvas.
  Future<void> clearAll() async {
    await db.delete(db.appPreferences).go();
  }
}
