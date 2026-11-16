import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database/app_database.dart';
import 'providers.dart';

/// Turma ativa: a primeira cadastrada, ou `null` se o banco está vazio.
final currentTurmaProvider = StreamProvider<TurmaEntry?>((ref) {
  return ref
      .watch(turmaRepositoryProvider)
      .watchAllTurmas()
      .map((turmas) => turmas.isEmpty ? null : turmas.first);
});

/// Todos os jogadores cadastrados.
final playersProvider = StreamProvider<List<PlayerEntry>>((ref) {
  return ref.watch(playerRepositoryProvider).watchAllPlayers();
});
