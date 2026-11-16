# Ícone do app Android (bola grande, adaptive icon)

## Objetivo
Substituir o ícone padrão do Flutter pelo ícone do app: a bola de `assets/icons/editor/ball.svg`
GRANDE (ocupando ~66% da área segura do adaptive icon), sobre fundo da cor primária do tema Night
(`lib/app/theme.dart`). Gerar com `flutter_launcher_icons`.

## Contexto
- Flutter 3.47, NixOS. Recursos atuais em `android/app/src/main/res/mipmap-*`.
- Converter SVG→PNG sem instalar nada global: `nix shell nixpkgs#librsvg -c rsvg-convert ...`
  (ou `nixpkgs#inkscape`). Commite os PNGs-fonte em `assets/app_icon/`
  (`foreground.png` 1024×1024 transparente com a bola centralizada na zona segura de 66%;
  `icon.png` 1024×1024 com fundo para o ícone legado).
- `flutter_launcher_icons` como dev_dependency; config no `pubspec.yaml` (bloco `flutter_launcher_icons:`
  com `android: true`, `ios: false`, `adaptive_icon_background: "#<cor>"`, `adaptive_icon_foreground`,
  `image_path`). Rodar: `.toolchain/bin/dart run flutter_launcher_icons`.
- Receita no justfile: `icon:` que roda o comando acima.

## Escopo
- Alterar: `pubspec.yaml`, `pubspec.lock`, `assets/app_icon/`, `android/app/src/main/res/`,
  `android/app/src/main/AndroidManifest.xml` (só se o gerador exigir), `justfile`.
- NÃO alterar: `lib/`, `test/`, `assets/icons/`, `assets/illustrations/`.

## Critério de pronto
- `just gate` verde e `just svg-gate` verde.
- `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` existe e aponta foreground/background.
- No relatório: dimensões dos PNGs gerados e a cor de fundo usada.
