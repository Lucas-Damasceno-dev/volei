import 'package:flutter/material.dart';

/// Tokens de cor do design "Kinetic Arena Broadcast" (e Modo Sol).
///
/// Acesse nas telas com `context.colors` (ver [VoleiColorsX]).
@immutable
class VoleiColors extends ThemeExtension<VoleiColors> {
  const VoleiColors({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.line,
    required this.text,
    required this.muted,
    required this.teamA,
    required this.teamB,
    required this.onTeam,
    required this.success,
    required this.warning,
    required this.danger,
    required this.purple,
    required this.court,
    required this.freeZone,
    required this.borderWidth,
  });

  final Color bg;
  final Color surface;
  final Color surface2;
  final Color line;
  final Color text;
  final Color muted;
  final Color teamA;
  final Color teamB;
  final Color onTeam;
  final Color success;
  final Color warning;
  final Color danger;
  final Color purple;
  final Color court;
  final Color freeZone;

  /// Espessura de borda: 1 no Night, 2 no Modo Sol (alto contraste).
  final double borderWidth;

  /// Escuro, padrão do app.
  static const night = VoleiColors(
    bg: Color(0xFF0A0E17),
    surface: Color(0xFF131822),
    surface2: Color(0xFF1A2130),
    line: Color(0x1AFFFFFF),
    text: Color(0xFFF3F2EF),
    muted: Color(0xFFA1A7B3),
    teamA: Color(0xFFFF7A2F),
    teamB: Color(0xFF4D8DFF),
    onTeam: Color(0xFF0B0D10),
    success: Color(0xFF3DDC84),
    warning: Color(0xFFFFC24B),
    danger: Color(0xFFFF5A5F),
    purple: Color(0xFFC084FC),
    court: Color(0xFFD47A3F),
    freeZone: Color(0xFF1E3D6E),
    borderWidth: 1,
  );

  /// Claro de alto contraste, para quadra aberta (sol).
  static const sun = VoleiColors(
    bg: Color(0xFFFFFFFF),
    surface: Color(0xFFF3F3F1),
    surface2: Color(0xFFFFFFFF),
    line: Color(0xFF111111),
    text: Color(0xFF000000),
    muted: Color(0xFF333333),
    teamA: Color(0xFFB83A06),
    teamB: Color(0xFF1D4ED8),
    onTeam: Color(0xFFFFFFFF),
    success: Color(0xFF0F7A3D),
    warning: Color(0xFF8A5A00),
    danger: Color(0xFFB91C1C),
    purple: Color(0xFF7E22CE),
    court: Color(0xFFD47A3F),
    freeZone: Color(0xFF1E3D6E),
    borderWidth: 2,
  );

  /// Verdadeiro quando o tema usa fundo escuro.
  bool get isDark => bg.computeLuminance() < 0.5;

  @override
  VoleiColors copyWith() => this;

  @override
  VoleiColors lerp(ThemeExtension<VoleiColors>? other, double t) =>
      t < 0.5 || other is! VoleiColors ? this : other;
}

extension VoleiColorsX on BuildContext {
  VoleiColors get colors => Theme.of(this).extension<VoleiColors>()!;
}

/// Família de títulos e números (estilo placar).
const displayFont = 'BarlowCondensed';

/// Família de texto corrido.
const bodyFont = 'Inter';

/// Estilo tipográfico de placar e destaque (Kinetic Arena Broadcast).
TextStyle kineticDisplay(
  VoleiColors c,
  double size, {
  Color? color,
  Color? glowColor,
  bool italic = true,
}) => TextStyle(
  fontFamily: displayFont,
  fontWeight: FontWeight.w800,
  fontSize: size,
  height: 1.0,
  fontStyle: italic ? FontStyle.italic : FontStyle.normal,
  color: color ?? c.text,
  fontFeatures: const [FontFeature.tabularFigures()],
  shadows: c.isDark && glowColor != null
      ? [Shadow(color: glowColor.withValues(alpha: 0.45), blurRadius: 16)]
      : null,
);

/// Monta o [ThemeData] a partir dos tokens.
ThemeData buildTheme(VoleiColors c) {
  final dark = c.isDark;
  final scheme = ColorScheme(
    brightness: dark ? Brightness.dark : Brightness.light,
    primary: c.teamA,
    onPrimary: c.onTeam,
    secondary: c.teamB,
    onSecondary: c.onTeam,
    error: c.danger,
    onError: c.onTeam,
    surface: c.bg,
    onSurface: c.text,
  );
  TextStyle display(double size) => TextStyle(
    fontFamily: displayFont,
    fontWeight: FontWeight.w800,
    fontSize: size,
    height: 1.05,
    color: c.text,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    fontFamily: bodyFont,
    extensions: [c],
    textTheme: TextTheme(
      displayLarge: display(64),
      displayMedium: display(44),
      displaySmall: display(34),
      headlineMedium: display(28),
      titleLarge: display(24),
      titleMedium: TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 15,
        color: c.text,
      ),
      bodyLarge: TextStyle(fontSize: 15, color: c.text),
      bodyMedium: TextStyle(fontSize: 13, color: c.text),
      bodySmall: TextStyle(fontSize: 12, color: c.muted),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.4,
        color: c.muted,
      ),
    ),
    splashFactory: InkSparkle.splashFactory,
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}

/// Rolagem do app: sem barra de rolagem fixa (padrão mobile), física nativa.
class VoleiScrollBehavior extends MaterialScrollBehavior {
  const VoleiScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
