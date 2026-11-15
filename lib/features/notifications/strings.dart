/// Strings em português (pt-BR) da tela de notificações.
abstract final class NotificationsStrings {
  static const title = 'NOTIFICAÇÕES';
  static const back = 'Voltar';
  static const markAllAsRead = 'Marcar lidas';
  static const unreadDotLabel = 'não lida';
  static const emptyFilter = 'Nada por aqui nesse filtro.';
  static const settingsLink = 'Escolher o que notificar →';

  static String unreadCount(int count) =>
      count > 0 ? '$count NÃO LIDAS' : 'TUDO LIDO';

  // Filtros
  static const filterAll = 'Todas';
  static const filterTurma = 'Turma';
  static const filterJogos = 'Jogos';
  static const filterSistema = 'Sistema';

  // Grupos
  static const groupToday = 'HOJE';
  static const groupYesterday = 'ONTEM';
  static const groupThisWeek = 'ESTA SEMANA';
}
