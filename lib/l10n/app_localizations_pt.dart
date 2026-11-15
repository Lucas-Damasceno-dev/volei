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
  String get navPickup => 'Pelada';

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
}
