import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../app/theme.dart';

/// Rótulo de seção: caixa alta, pequeno, espaçado (ex.: "PRÓXIMA PELADA").
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: color ?? context.colors.muted),
  );
}

/// Cartão padrão: superfície + borda fina, cantos 18. Tocável se [onTap].
class VCard extends StatelessWidget {
  const VCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.borderColor,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: borderColor ?? c.line, width: c.borderWidth),
    );
    return Material(
      color: color ?? c.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Controle segmentado (pílulas) com alvo de toque de 44 px.
class VSegmented<T> extends StatelessWidget {
  const VSegmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.line, width: c.borderWidth),
      ),
      child: Row(
        children: [
          for (final (v, label) in options)
            Expanded(
              child: Semantics(
                selected: v == value,
                button: true,
                child: GestureDetector(
                  onTap: () => onChanged(v),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: v == value ? c.text : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: v == value ? c.bg : c.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tela provisória: ilustração + aviso. Substituída tela a tela na onda 4.
class UnderConstruction extends StatelessWidget {
  const UnderConstruction({
    super.key,
    required this.title,
    required this.message,
    this.illustration = 'assets/illustrations/empty_court.svg',
    this.kicker,
    this.links = const [],
  });

  /// Atalhos (rótulo, rota) para telas já prontas desta área.
  final List<(String, String)> links;
  final String title;
  final String message;
  final String illustration;
  final String? kicker;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          if (kicker != null) SectionLabel(kicker!),
          Text(title.toUpperCase(), style: t.displaySmall),
          const SizedBox(height: 24),
          AspectRatio(
            aspectRatio: 4 / 3,
            child: SvgPicture.asset(illustration),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: t.bodyLarge?.copyWith(color: context.colors.muted),
          ),
          if (links.isNotEmpty) const SizedBox(height: 24),
          for (int i = 0; i < links.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            VCard(
              onTap: () => context.go(links[i].$2),
              child: Row(
                children: [
                  Expanded(child: Text(links[i].$1, style: t.titleMedium)),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
