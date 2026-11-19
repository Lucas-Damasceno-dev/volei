import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';

/// Chave de persistência do tema em `app_preferences`.
const themePrefKey = 'theme_pref';

/// Preferência de tema do usuário (Configurações → Aparência).
enum ThemePref { night, sun, auto }

/// Tema escolhido. `auto` usará o sensor de luz (onda futura); por enquanto
/// equivale a [ThemePref.night].
class ThemePrefNotifier extends Notifier<ThemePref> {
  bool _userMutated = false;
  Future<void>? _hydration;

  @override
  ThemePref build() {
    _userMutated = false;
    _hydration = Future.microtask(hydrate);
    return ThemePref.night;
  }

  /// Aguarda a hidratação inicial a partir do SQLite.
  Future<void> ensureHydrated() => _hydration ??= hydrate();

  /// Carrega a preferência salva do banco, respeitando mutações síncronas.
  Future<void> hydrate() async {
    if (!ref.mounted || _userMutated) return;
    try {
      final raw = await ref
          .read(preferencesRepositoryProvider)
          .get(themePrefKey);
      if (!ref.mounted || _userMutated || raw == null) return;
      for (final pref in ThemePref.values) {
        if (pref.name == raw) {
          state = pref;
          return;
        }
      }
    } catch (_) {
      // Ignora erro caso o banco não esteja disponível (ex.: teardown).
    }
  }

  Future<void> _persist(ThemePref pref) async {
    if (!ref.mounted) return;
    try {
      await ref
          .read(preferencesRepositoryProvider)
          .set(themePrefKey, pref.name);
    } catch (_) {
      // Ignora erro caso o banco não esteja disponível (ex.: teardown).
    }
  }

  void set(ThemePref pref) {
    _userMutated = true;
    state = pref;
    unawaited(_persist(pref));
  }

  /// Atalho do placar: alterna entre Night e Sol.
  void toggleSun() {
    final next = state == ThemePref.sun ? ThemePref.night : ThemePref.sun;
    set(next);
  }

  /// Restaura o tema padrão em memória sem regravar no banco (após limpeza).
  void resetToDefault() {
    _userMutated = true;
    state = ThemePref.night;
  }
}

final themePrefProvider = NotifierProvider<ThemePrefNotifier, ThemePref>(
  ThemePrefNotifier.new,
);
