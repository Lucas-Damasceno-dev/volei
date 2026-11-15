// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Volleyball';

  @override
  String get navHome => 'Home';

  @override
  String get navGroup => 'Group';

  @override
  String get navGame => 'Game';

  @override
  String get navTraining => 'Training';

  @override
  String get navStats => 'Stats';

  @override
  String confirmedPlayers(int count) {
    return '$count confirmed';
  }

  @override
  String get sunMode => 'Sun mode';

  @override
  String get underConstruction => 'Under construction';

  @override
  String get underConstructionBody =>
      'This screen is being built in the next wave. The design lives in docs/design/v2.';
}
