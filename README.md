# volei

[![CI](https://github.com/Lucas-Damasceno-dev/volei/actions/workflows/ci.yml/badge.svg)](https://github.com/Lucas-Damasceno-dev/volei/actions/workflows/ci.yml)

App Flutter de vôlei (Android primeiro, local-first): times equilibrados, rotação, scout ao vivo, estatísticas e treinos.
Plano completo em [`docs/PLANO.md`](docs/PLANO.md).

## Ambiente (NixOS)
```bash
just toolchain   # cria .toolchain com o Flutter fixado pelo flake
just deps        # flutter pub get
just gate        # format + analyze + test
just run         # roda no celular (devShell android)
just apk-debug   # gera build/app/outputs/flutter-apk/app-debug.apk
```

No celular: ative *Opções do desenvolvedor → Depuração USB*, conecte por USB e rode `just run`
(ou instale o APK: `nix develop .#android -c adb install build/app/outputs/flutter-apk/app-debug.apk`).
O primeiro build baixa as dependências do Gradle (~20 min).
