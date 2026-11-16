import 'package:flutter/material.dart';
import 'package:volei/l10n/app_localizations.dart';

/// Textos em pt para asserções: `ptL10n.queueTitle`.
final AppLocalizations ptL10n = lookupAppLocalizations(const Locale('pt'));

/// Parâmetros para o MaterialApp dos testes de tela (locale pt fixo).
const testLocale = Locale('pt');
const testDelegates = AppLocalizations.localizationsDelegates;
const testSupportedLocales = AppLocalizations.supportedLocales;
