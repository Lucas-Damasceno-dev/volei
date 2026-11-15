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
  String get navPickup => 'Pickup';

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
}
