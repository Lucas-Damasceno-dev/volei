# volei

[![CI](https://github.com/Lucas-Damasceno-dev/volei/actions/workflows/ci.yml/badge.svg)](https://github.com/Lucas-Damasceno-dev/volei/actions/workflows/ci.yml)

App Flutter de vôlei (Android primeiro, local-first com Drift/SQLite schema v5): turma e presença com espera, sorteio equilibrado em N times, fila "quem ganha fica" com regra das 2 vitórias isolada por sessão, rotação FIVB 7.4, scout rápido/por rali com persistência de toques, estatísticas e confrontos reais, gestão de elenco, biblioteca de 35+ treinos, sinais em quadra (wakelock + sons/vibração), preferências persistidas (tema, idioma, regras e onboarding), exportação JSON (LGPD) e editor tático com exportação PNG.
Plano completo em [`docs/PLANO.md`](docs/PLANO.md) e estado atual em [`docs/briefs/HANDOFF.md`](docs/briefs/HANDOFF.md).

## Ambiente (NixOS)
```bash
just toolchain   # cria .toolchain com o Flutter fixado pelo flake
just deps        # flutter pub get
just gen         # gera código Drift (build_runner)
just svg-gate    # valida SVGs em assets/
just gate        # format + analyze + test
just run         # roda no celular (devShell android)
just apk-debug   # gera build/app/outputs/flutter-apk/app-debug.apk
```

No celular: ative *Opções do desenvolvedor → Depuração USB*, conecte por USB e rode `just run`
(ou instale o APK: `nix develop .#android -c adb install build/app/outputs/flutter-apk/app-debug.apk`).
O primeiro build baixa as dependências do Gradle (~20 min).

## Releases & Obtainium
O workflow [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml) publica automaticamente uma GitHub Release com `volei-<tag>-release.apk` sempre que uma tag `v*` é enviada (ou via *Actions → Run workflow* com `publish_release=true`):
```bash
# 1. Atualize `version:` em pubspec.yaml (ex.: 0.1.1+2)
# 2. Commite e envie a tag:
git tag v0.1.1 && git push origin main --tags
```
No Obtainium, adicione `https://github.com/Lucas-Damasceno-dev/volei`.
