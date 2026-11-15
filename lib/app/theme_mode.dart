import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Preferência de tema do usuário (Configurações → Aparência).
enum ThemePref { night, sun, auto }

/// Tema escolhido. `auto` usará o sensor de luz (onda futura); por enquanto
/// equivale a [ThemePref.night].
class ThemePrefNotifier extends Notifier<ThemePref> {
  @override
  ThemePref build() => ThemePref.night;

  void set(ThemePref pref) => state = pref;

  /// Atalho do placar: alterna entre Night e Sol.
  void toggleSun() =>
      state = state == ThemePref.sun ? ThemePref.night : ThemePref.sun;
}

final themePrefProvider = NotifierProvider<ThemePrefNotifier, ThemePref>(
  ThemePrefNotifier.new,
);
