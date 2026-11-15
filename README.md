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
```
