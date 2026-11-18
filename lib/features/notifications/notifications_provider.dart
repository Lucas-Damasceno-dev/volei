import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data.dart';
import '../../l10n/l10n.dart';
import 'fixtures.dart';
import 'notification_mapper.dart';

/// Filtros disponíveis para a lista de notificações.
enum NotificationFilter {
  all,
  turma,
  jogos,
  sistema;

  String label(AppLocalizations l10n) => switch (this) {
    NotificationFilter.all => l10n.notificationsFilterAll,
    NotificationFilter.turma => l10n.notificationsFilterTurma,
    NotificationFilter.jogos => l10n.notificationsFilterJogos,
    NotificationFilter.sistema => l10n.notificationsFilterSistema,
  };

  bool matches(NotificationCategory category) {
    return switch (this) {
      NotificationFilter.all => true,
      NotificationFilter.turma => category == NotificationCategory.turma,
      NotificationFilter.jogos => category == NotificationCategory.jogos,
      NotificationFilter.sistema => category == NotificationCategory.sistema,
    };
  }
}

/// Estado imutável da feature de notificações.
@immutable
class NotificationsState {
  const NotificationsState({
    required this.items,
    this.filter = NotificationFilter.all,
    this.doneActionIds = const {},
  });

  final List<NotificationItem> items;
  final NotificationFilter filter;
  final Set<String> doneActionIds;

  int get unreadCount => items.where((item) => item.unread).length;

  bool isActionDone(String id) => doneActionIds.contains(id);

  List<NotificationItem> get visibleItems =>
      items.where((item) => filter.matches(item.category)).toList();

  Map<NotificationGroup, List<NotificationItem>> get groupedVisibleItems {
    final map = <NotificationGroup, List<NotificationItem>>{};
    for (final group in NotificationGroup.values) {
      final inGroup = visibleItems.where((i) => i.group == group).toList();
      if (inGroup.isNotEmpty) {
        map[group] = inGroup;
      }
    }
    return map;
  }

  NotificationsState copyWith({
    List<NotificationItem>? items,
    NotificationFilter? filter,
    Set<String>? doneActionIds,
  }) {
    return NotificationsState(
      items: items ?? this.items,
      filter: filter ?? this.filter,
      doneActionIds: doneActionIds ?? this.doneActionIds,
    );
  }
}

/// Itens fixos (protótipo/testes). `null` = feed real do banco.
final notificationsInitialItemsProvider = Provider<List<NotificationItem>?>(
  (ref) => null,
);

/// Textos do feed (sobrescreva nos testes para fixar o idioma).
final notificationsL10nProvider = Provider<AppLocalizations>(
  (ref) => deviceL10n(),
);

/// Linhas já entregues do feed; reassina ao reabrir a tela (lembretes vencidos).
final notificationRowsProvider =
    StreamProvider.autoDispose<List<AppNotificationEntry>>((ref) {
      return ref
          .watch(notificationRepositoryProvider)
          .watchDelivered(DateTime.now());
    });

/// Estado das notificações: fixtures (se sobrescritas) ou feed do banco.
/// Leitura e ações são persistidas; o filtro sobrevive às atualizações.
class NotificationsNotifier extends Notifier<NotificationsState> {
  bool get _fromDb => ref.read(notificationsInitialItemsProvider) == null;

  @override
  NotificationsState build() {
    final fixed = ref.watch(notificationsInitialItemsProvider);
    final previous = stateOrNull;
    if (fixed != null) {
      return NotificationsState(
        items: fixed,
        filter: previous?.filter ?? NotificationFilter.all,
        doneActionIds: previous?.doneActionIds ?? const {},
      );
    }
    final rows = ref.watch(notificationRowsProvider).value ?? const [];
    final l10n = ref.watch(notificationsL10nProvider);
    final now = DateTime.now();
    return NotificationsState(
      items: [for (final r in rows) ?notificationFromRow(r, l10n, now)],
      filter: previous?.filter ?? NotificationFilter.all,
      doneActionIds: {
        for (final r in rows)
          if (r.actionDone) r.id,
      },
    );
  }

  void setFilter(NotificationFilter filter) {
    state = state.copyWith(filter: filter);
  }

  void markAllAsRead() {
    state = state.copyWith(
      items: state.items.map((item) => item.copyWith(unread: false)).toList(),
    );
    if (_fromDb) ref.read(notificationRepositoryProvider).markAllRead();
  }

  void executeAction(String id) {
    final newDone = Set<String>.from(state.doneActionIds)..add(id);
    final newItems = state.items.map((item) {
      if (item.id == id) {
        return item.copyWith(unread: false);
      }
      return item;
    }).toList();

    state = state.copyWith(items: newItems, doneActionIds: newDone);
    if (_fromDb) ref.read(notificationRepositoryProvider).markActionDone(id);
  }

  void markAsRead(String id) {
    state = state.copyWith(
      items: state.items.map((item) {
        if (item.id == id) {
          return item.copyWith(unread: false);
        }
        return item;
      }).toList(),
    );
    if (_fromDb) ref.read(notificationRepositoryProvider).markRead(id);
  }

  void reset() {
    ref.invalidateSelf();
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, NotificationsState>(
      NotificationsNotifier.new,
    );
