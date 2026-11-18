import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

/// Notificação agendada no sistema operacional.
@immutable
class ScheduledNotice {
  const ScheduledNotice({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
  });

  final int id;
  final DateTime at;
  final String title;
  final String body;
}

/// Agendador de notificações do aparelho.
abstract interface class LocalNotifier {
  /// Substitui todos os lembretes pendentes por [notices].
  Future<void> replaceScheduled(List<ScheduledNotice> notices);
}

/// Sem efeito (testes e plataformas sem suporte).
class NoopLocalNotifier implements LocalNotifier {
  const NoopLocalNotifier();

  @override
  Future<void> replaceScheduled(List<ScheduledNotice> notices) async {}
}

/// Android via `flutter_local_notifications`. O horário é agendado como
/// instante absoluto (UTC), sem depender do banco de fusos.
class PlatformLocalNotifier implements LocalNotifier {
  PlatformLocalNotifier();

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'pelada',
      'Pelada',
      channelDescription: 'Abertura da lista e lembrete do jogo',
    ),
  );

  Future<void> _init() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  @override
  Future<void> replaceScheduled(List<ScheduledNotice> notices) async {
    if (defaultTargetPlatform != TargetPlatform.android || kIsWeb) return;
    try {
      await (_ready ??= _init());
      await _plugin.cancelAllPendingNotifications();
      for (final n in notices) {
        await _plugin.zonedSchedule(
          id: n.id,
          scheduledDate: tz.TZDateTime.from(n.at.toUtc(), tz.UTC),
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: n.title,
          body: n.body,
        );
      }
    } catch (e) {
      debugPrint('Falha ao agendar lembretes: $e');
    }
  }
}

/// Provider global do agendador (sobrescreva com [NoopLocalNotifier] em testes).
final localNotifierProvider = Provider<LocalNotifier>(
  (ref) => PlatformLocalNotifier(),
);
