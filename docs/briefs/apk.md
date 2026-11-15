# Build Android funcionando (`just apk-debug`)

## Objetivo
Gerar o APK de debug do app no NixOS com o devShell `android` do flake.

## Contexto
- `flake.nix` (devShell android com androidenv), `justfile` (receitas run/apk), projeto Flutter em `android/`.

## Escopo
- Alterar: `flake.nix`, `flake.lock`, `justfile`, `android/`.
- NÃO alterar: `lib/`, `test/`, `pubspec.yaml`.

## Requisitos
1. Receita `apk-debug`: `nix develop .#android -c flutter build apk --debug`.
2. Ajustar `composeAndroidPackages` (platform/build-tools/NDK/cmake) às versões que o Gradle do projeto pede, para não tentar baixar para o /nix/store (somente-leitura); aceitar licenças; `ANDROID_HOME`/`JAVA_HOME` corretos.
3. Documentar no README como rodar no celular (`just run`).

## Critério de pronto
- `just apk-debug` gera `build/app/outputs/flutter-apk/app-debug.apk`.
