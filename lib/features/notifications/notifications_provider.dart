import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import 'fixtures.dart';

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
  final Set<int> doneActionIds;

  int get unreadCount => items.where((item) => item.unread).length;

  bool isActionDone(int id) => doneActionIds.contains(id);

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
    Set<int>? doneActionIds,
  }) {
    return NotificationsState(
      items: items ?? this.items,
      filter: filter ?? this.filter,
      doneActionIds: doneActionIds ?? this.doneActionIds,
    );
  }
}

/// Provider de itens iniciais, permitindo override limpo em testes.
final notificationsInitialItemsProvider = Provider<List<NotificationItem>>(
  (ref) => defaultNotifications,
);

/// Gerenciador de estado em memória para notificações.
class NotificationsNotifier extends Notifier<NotificationsState> {
  @override
  NotificationsState build() {
    final initialItems = ref.watch(notificationsInitialItemsProvider);
    return NotificationsState(items: initialItems);
  }

  void setFilter(NotificationFilter filter) {
    state = state.copyWith(filter: filter);
  }

  void markAllAsRead() {
    state = state.copyWith(
      items: state.items.map((item) => item.copyWith(unread: false)).toList(),
    );
  }

  void executeAction(int id) {
    final newDone = Set<int>.from(state.doneActionIds)..add(id);
    final newItems = state.items.map((item) {
      if (item.id == id) {
        return item.copyWith(unread: false);
      }
      return item;
    }).toList();

    state = state.copyWith(items: newItems, doneActionIds: newDone);
  }

  void markAsRead(int id) {
    state = state.copyWith(
      items: state.items.map((item) {
        if (item.id == id) {
          return item.copyWith(unread: false);
        }
        return item;
      }).toList(),
    );
  }

  void reset() {
    final initialItems = ref.read(notificationsInitialItemsProvider);
    state = NotificationsState(items: initialItems);
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, NotificationsState>(
      NotificationsNotifier.new,
    );
