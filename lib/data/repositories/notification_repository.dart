import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Feed local de notificações do app.
class NotificationRepository {
  const NotificationRepository(this.db);

  final AppDatabase db;

  /// Grava a notificação; `id` determinístico evita duplicar o mesmo fato.
  /// Se já existir, mantém lida/ação e só atualiza conteúdo e horário.
  Future<void> push({
    required String id,
    required String kind,
    Map<String, Object?> payload = const {},
    DateTime? at,
  }) async {
    await db
        .into(db.appNotifications)
        .insert(
          AppNotificationsCompanion.insert(
            id: id,
            kind: kind,
            payload: Value(jsonEncode(payload)),
            createdAt: at ?? DateTime.now(),
          ),
          onConflict: DoUpdate(
            (_) => AppNotificationsCompanion(
              kind: Value(kind),
              payload: Value(jsonEncode(payload)),
              createdAt: Value(at ?? DateTime.now()),
            ),
          ),
        );
  }

  /// Notificações já "entregues" (createdAt ≤ [now]), mais recentes primeiro.
  Stream<List<AppNotificationEntry>> watchDelivered(DateTime now) {
    return (db.select(db.appNotifications)
          ..where((t) => t.createdAt.isSmallerOrEqualValue(now))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<void> markRead(String id) async {
    await (db.update(db.appNotifications)..where((t) => t.id.equals(id))).write(
      const AppNotificationsCompanion(read: Value(true)),
    );
  }

  Future<void> markAllRead() async {
    await db
        .update(db.appNotifications)
        .write(const AppNotificationsCompanion(read: Value(true)));
  }

  Future<void> markActionDone(String id) async {
    await (db.update(db.appNotifications)..where((t) => t.id.equals(id))).write(
      const AppNotificationsCompanion(
        read: Value(true),
        actionDone: Value(true),
      ),
    );
  }

  /// Remove lembretes ainda não entregues de [kinds] (reagendamento).
  Future<void> deletePending(Set<String> kinds, DateTime now) async {
    await (db.delete(db.appNotifications)..where(
          (t) => t.kind.isIn(kinds) & t.createdAt.isBiggerThanValue(now),
        ))
        .go();
  }

  static Map<String, dynamic> decodePayload(String raw) {
    try {
      final d = jsonDecode(raw);
      if (d is Map) return d.cast<String, dynamic>();
    } catch (_) {}
    return const {};
  }
}
