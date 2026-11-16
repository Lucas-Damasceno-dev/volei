import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Repositório de feedbacks, bugs e sugestões dos usuários.
class FeedbackRepository {
  const FeedbackRepository(this.db);

  final AppDatabase db;

  /// Cria um novo registro de feedback.
  Future<void> createFeedback(FeedbacksCompanion feedback) async {
    await db.into(db.feedbacks).insert(feedback);
  }

  /// Conveniência para criação a partir de campos tipados.
  Future<void> submitFeedback({
    required String id,
    required String tipo,
    required String texto,
    List<String> images = const [],
    String? audioPath,
    String status = 'sent',
    DateTime? createdAt,
  }) async {
    final anexos = jsonEncode({'images': images, 'audio': ?audioPath});

    await db
        .into(db.feedbacks)
        .insert(
          FeedbacksCompanion.insert(
            id: id,
            tipo: tipo,
            texto: texto,
            anexos: Value(anexos),
            status: status,
            createdAt: Value(createdAt ?? DateTime.now()),
          ),
        );
  }

  /// Busca um feedback por id.
  Future<FeedbackEntry?> getFeedback(String id) async {
    return (db.select(
      db.feedbacks,
    )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
  }

  /// Retorna todos os feedbacks ordenados por data de criação descrescente.
  Future<List<FeedbackEntry>> getAllFeedback() async {
    return (db.select(
      db.feedbacks,
    )..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)])).get();
  }

  /// Atualiza o status do feedback (ex: in_analysis, resolved, sent).
  Future<void> updateFeedbackStatus(String id, String status) async {
    await (db.update(db.feedbacks)..where((tbl) => tbl.id.equals(id))).write(
      FeedbacksCompanion(status: Value(status)),
    );
  }

  /// Remove um feedback por id.
  Future<void> deleteFeedback(String id) async {
    await (db.delete(db.feedbacks)..where((tbl) => tbl.id.equals(id))).go();
  }

  /// Stream reativo com todos os feedbacks.
  Stream<List<FeedbackEntry>> watchAllFeedback() {
    return (db.select(
      db.feedbacks,
    )..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)])).watch();
  }
}
