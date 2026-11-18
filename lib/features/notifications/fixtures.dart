import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/l10n.dart';

/// Categorias de notificação (filtros do protótipo).
enum NotificationCategory { turma, jogos, sistema }

/// Agrupamento temporal das notificações.
enum NotificationGroup {
  today,
  yesterday,
  thisWeek,
  earlier;

  String label(AppLocalizations l10n) => switch (this) {
    NotificationGroup.today => l10n.notificationsGroupToday,
    NotificationGroup.yesterday => l10n.notificationsGroupYesterday,
    NotificationGroup.thisWeek => l10n.notificationsGroupThisWeek,
    NotificationGroup.earlier => l10n.notificationsGroupEarlier,
  };
}

/// Modelo imutável de uma notificação do sistema.
@immutable
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.group,
    required this.category,
    required this.glyph,
    required this.colorSelector,
    required this.title,
    required this.body,
    required this.when,
    this.unread = false,
    this.actionLabel,
    this.doneLabel,
  });

  final String id;
  final NotificationGroup group;
  final NotificationCategory category;
  final String glyph;
  final Color Function(VoleiColors colors) colorSelector;
  final String title;
  final String body;
  final String when;
  final bool unread;
  final String? actionLabel;
  final String? doneLabel;

  bool get hasAction => actionLabel != null;

  NotificationItem copyWith({
    String? id,
    NotificationGroup? group,
    NotificationCategory? category,
    String? glyph,
    Color Function(VoleiColors colors)? colorSelector,
    String? title,
    String? body,
    String? when,
    bool? unread,
    String? actionLabel,
    String? doneLabel,
  }) {
    return NotificationItem(
      id: id ?? this.id,
      group: group ?? this.group,
      category: category ?? this.category,
      glyph: glyph ?? this.glyph,
      colorSelector: colorSelector ?? this.colorSelector,
      title: title ?? this.title,
      body: body ?? this.body,
      when: when ?? this.when,
      unread: unread ?? this.unread,
      actionLabel: actionLabel ?? this.actionLabel,
      doneLabel: doneLabel ?? this.doneLabel,
    );
  }
}

/// Fixtures padrão do protótipo `docs/design/v2/Notificacoes-v2.dc.html`.
final defaultNotifications = <NotificationItem>[
  NotificationItem(
    id: '1',
    group: NotificationGroup.today,
    category: NotificationCategory.turma,
    glyph: '!',
    colorSelector: (c) => c.success,
    title: 'Lista de qui 19/11 abriu',
    body: '4 vagas restantes de 18. Fixos têm prioridade até qua 19:30.',
    when: '09:12',
    unread: true,
    actionLabel: 'Confirmar presença',
    doneLabel: 'Presença confirmada ✓',
  ),
  NotificationItem(
    id: '2',
    group: NotificationGroup.today,
    category: NotificationCategory.turma,
    glyph: '↑',
    colorSelector: (c) => c.success,
    title: 'Você saiu da espera!',
    body: 'O Diego desistiu e a vaga de qui 12/11 é sua.',
    when: '08:40',
    unread: true,
  ),
  NotificationItem(
    id: '3',
    group: NotificationGroup.today,
    category: NotificationCategory.sistema,
    glyph: '✓',
    colorSelector: (c) => c.teamB,
    title: 'Feedback #1021 resolvido',
    body: '“Placar não girou a rotação no side-out” foi corrigido na v0.4.0.',
    when: '07:05',
    unread: true,
    actionLabel: 'Ver resposta',
    doneLabel: 'Aberto',
  ),
  NotificationItem(
    id: '4',
    group: NotificationGroup.yesterday,
    category: NotificationCategory.jogos,
    glyph: '≈',
    colorSelector: (c) => c.warning,
    title: 'Laranja venceu 4 seguidas',
    body: 'A regra das 2 vitórias está ligada. Quer revisar o equilíbrio para quinta?',
    when: '22:31',
    unread: false,
    actionLabel: 'Ver sugestão',
    doneLabel: 'Aberto',
  ),
  NotificationItem(
    id: '5',
    group: NotificationGroup.yesterday,
    category: NotificationCategory.turma,
    glyph: '△',
    colorSelector: (c) => c.teamA,
    title: 'Novo treino: ter 17 · 19:00',
    body: 'Foco em recepção e transição. 12 confirmados.',
    when: '18:02',
    unread: false,
  ),
  NotificationItem(
    id: '6',
    group: NotificationGroup.thisWeek,
    category: NotificationCategory.jogos,
    glyph: '★',
    colorSelector: (c) => c.purple,
    title: 'Recorde da turma',
    body: 'Rafael fez 12 pontos num jogo, o novo recorde da temporada.',
    when: 'seg',
    unread: false,
  ),
];
