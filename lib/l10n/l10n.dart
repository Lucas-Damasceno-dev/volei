import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Atalho para os textos traduzidos: `context.l10n.queueTitle`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

/// Textos fora da árvore de widgets (notificações do sistema, feed): segue o
/// idioma do aparelho (inglês se `en`, senão português).
AppLocalizations deviceL10n() {
  final lang = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  return lookupAppLocalizations(Locale(lang == 'en' ? 'en' : 'pt'));
}
