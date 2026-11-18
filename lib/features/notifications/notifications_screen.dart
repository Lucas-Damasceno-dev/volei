import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../l10n/l10n.dart';
import 'fixtures.dart';
import 'notifications_provider.dart';

/// Tela pública de notificações do app de vôlei.
///
/// Reproduz fielmente o protótipo `docs/design/v2/Notificacoes-v2.dc.html`:
/// - Header com contador de não lidas e botão "Marcar lidas"
/// - Barra de filtros (Todas, Turma, Jogos, Sistema) com alvos de toque ≥ 44 px
/// - Lista agrupada (Hoje, Ontem, Esta semana) com indicador de não lida
/// - Ação inline por notificação que transiciona para estado concluído
/// - Suporte total aos temas Night e Sol via `context.colors`.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({
    super.key,
    this.onBack,
    this.onOpenSettings,
    this.onAction,
    this.onNotificationTap,
  });

  final VoidCallback? onBack;
  final VoidCallback? onOpenSettings;
  final void Function(NotificationItem item)? onAction;
  final void Function(NotificationItem item)? onNotificationTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationsProvider);
    final notifier = ref.read(notificationsProvider.notifier);
    final c = context.colors;
    final l10n = context.l10n;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(
            unreadCount: state.unreadCount,
            onBack:
                onBack ??
                () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                },
            onMarkAllAsRead: notifier.markAllAsRead,
          ),
          _FilterBar(
            currentFilter: state.filter,
            onSelectFilter: notifier.setFilter,
          ),
          Expanded(
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  if (state.groupedVisibleItems.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 24, bottom: 16),
                      child: Center(
                        child: Text(
                          l10n.notificationsEmptyFilter,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    )
                  else
                    for (final entry in state.groupedVisibleItems.entries) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 8),
                        child: Text(
                          entry.key.label(l10n),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                            color: c.muted,
                          ),
                        ),
                      ),
                      for (final item in entry.value) ...[
                        _NotificationCard(
                          item: item,
                          isDone: state.isActionDone(item.id),
                          onAction: () {
                            notifier.executeAction(item.id);
                            onAction?.call(item);
                          },
                          onTap: () {
                            notifier.markAsRead(item.id);
                            onNotificationTap?.call(item);
                          },
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  const SizedBox(height: 8),
                  _SettingsLink(onTap: onOpenSettings),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.unreadCount,
    required this.onBack,
    required this.onMarkAllAsRead,
  });

  final int unreadCount;
  final VoidCallback onBack;
  final VoidCallback onMarkAllAsRead;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Semantics(
            label: l10n.notificationsBack,
            button: true,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: onBack,
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 28,
                    color: c.text,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.notificationsUnreadCount(unreadCount),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: c.muted,
                  ),
                ),
                Text(
                  l10n.notificationsTitle,
                  style: TextStyle(
                    fontFamily: displayFont,
                    fontWeight: FontWeight.w800,
                    fontSize: 28,
                    height: 1.05,
                    color: c.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            child: Material(
              color: c.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: c.line, width: c.borderWidth),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onMarkAllAsRead,
                child: Container(
                  height: 44,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    l10n.notificationsMarkAllAsRead,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.currentFilter, required this.onSelectFilter});

  final NotificationFilter currentFilter;
  final ValueChanged<NotificationFilter> onSelectFilter;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          for (final filter in NotificationFilter.values) ...[
            _FilterChip(
              label: filter.label(l10n),
              selected: filter == currentFilter,
              onTap: () => onSelectFilter(filter),
              colors: c,
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.colors,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final VoleiColors colors;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? colors.text : colors.surface;
    final fg = selected ? colors.bg : colors.text;
    final border = selected ? colors.text : colors.line;

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: border, width: colors.borderWidth),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Container(
            height: 44,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.isDone,
    required this.onAction,
    this.onTap,
  });

  final NotificationItem item;
  final bool isDone;
  final VoidCallback onAction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final cardBg = item.unread ? c.surface2 : c.surface;

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.line, width: c.borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: item.colorSelector(c),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  item.glyph,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: c.onTeam,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                              color: c.text,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          item.when,
                          style: TextStyle(
                            fontSize: 11,
                            color: c.muted,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.body,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: c.muted,
                      ),
                    ),
                    if (item.hasAction) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _ActionButton(
                          label: isDone
                              ? (item.doneLabel ?? '')
                              : (item.actionLabel ?? ''),
                          isDone: isDone,
                          itemColor: item.colorSelector(c),
                          colors: c,
                          onTap: isDone ? null : onAction,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (item.unread) ...[
                const SizedBox(width: 8),
                Semantics(
                  label: context.l10n.notificationsUnreadDotLabel,
                  container: true,
                  child: Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: c.teamA,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.isDone,
    required this.itemColor,
    required this.colors,
    this.onTap,
  });

  final String label;
  final bool isDone;
  final Color itemColor;
  final VoleiColors colors;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bg = isDone ? colors.surface2 : itemColor;
    final fg = isDone ? colors.success : colors.onTeam;
    final border = isDone ? colors.line : Colors.transparent;

    return Semantics(
      button: !isDone,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: border, width: colors.borderWidth),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsLink extends StatelessWidget {
  const _SettingsLink({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return Center(
      child: Semantics(
        button: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: Text(
                l10n.notificationsSettingsLink,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: c.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
