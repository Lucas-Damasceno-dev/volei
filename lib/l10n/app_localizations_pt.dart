// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Vôlei';

  @override
  String get navHome => 'Início';

  @override
  String get navGroup => 'Turma';

  @override
  String get navGame => 'Jogo';

  @override
  String get navTraining => 'Treinos';

  @override
  String get navStats => 'Stats';

  @override
  String confirmedPlayers(int count) {
    return '$count confirmados';
  }

  @override
  String get sunMode => 'Modo Sol';

  @override
  String get underConstruction => 'Em construção';

  @override
  String get underConstructionBody =>
      'Esta tela está sendo construída na próxima onda. O design está em docs/design/v2.';
}
