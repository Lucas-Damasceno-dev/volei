import 'package:drift/native.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/providers.dart';

/// Banco SQLite em memória para testes (vazio a cada chamada).
AppDatabase memoryDb() => AppDatabase(NativeDatabase.memory());

/// Override do banco para `ProviderScope(overrides: [dbOverride(db)])`.
/// Feche com `addTearDown(db.close)`.
Override dbOverride(AppDatabase db) => databaseProvider.overrideWithValue(db);
