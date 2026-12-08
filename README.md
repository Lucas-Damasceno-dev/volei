# volei

[![CI](https://github.com/Lucas-Damasceno-dev/volei/actions/workflows/ci.yml/badge.svg)](https://github.com/Lucas-Damasceno-dev/volei/actions/workflows/ci.yml)

App Flutter de vôlei de quadra (Android primeiro, *local-first* com Drift/SQLite schema v5), projetado para uso real em quadra com o Design System **v3 — Kinetic Arena Broadcast** ([`docs/design/README.md`](docs/design/README.md)): visual *dark-first* (`Barlow Condensed` + `Inter`, cápsula de navegação flutuante e placar *split-color*) com **Modo Sol** de alto contraste para leitura sob luz direta.

Inclui **modo demo em 1 toque** (na tela inicial e em Configurações) para carregar um ambiente completo de demonstração no banco local e explorar imediatamente:
- Turma recorrente, presença com lista de espera, sorteio equilibrado em N times e fila "quem ganha fica" (regra das 2 vitórias isolada por sessão)
- Rotação FIVB 7.4, scout rápido/por rali com persistência de toques e eleição automática de MVP
- Estatísticas e confrontos reais, gestão de elenco, biblioteca de 35+ treinos, editor tático com exportação PNG, sinais em quadra (wakelock + sons/vibração) e exportação JSON (LGPD)

Documentação técnica: [`docs/PLANO.md`](docs/PLANO.md) · [`docs/briefs/HANDOFF.md`](docs/briefs/HANDOFF.md).

## Instalação no Android (Obtainium & Releases)
Instale e atualize o APK diretamente pelo **Obtainium** adicionando o repositório:
- `https://github.com/Lucas-Damasceno-dev/volei`

O workflow [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml) publica automaticamente uma GitHub Release com `volei-<tag>-release.apk` sempre que uma tag `v*` é enviada (ou via *Actions → Run workflow* com `publish_release=true`):
```bash
# 1. Atualize `version:` em pubspec.yaml (ex.: 0.1.1+2 -> 0.1.2+3)
# 2. Commite e envie a tag:
git tag v0.1.2 && git push origin main --tags
```

## Assinatura Release (Opcional)
Sem configuração adicional, [`android/app/build.gradle.kts`](android/app/build.gradle.kts) usa fallback seguro para a chave `debug` quando `android/key.properties` não existe — garantindo que builds locais e no CI funcionem sem secrets. Para assinar releases de forma consistente (permitindo atualizações diretas no Android sem desinstalar):

1. Gere uma keystore com `keytool` e converta para Base64:
   ```bash
   keytool -genkey -v -keystore release-keystore.jks -alias volei \
     -keyalg RSA -keysize 2048 -validity 10000
   base64 -w0 release-keystore.jks
   ```
2. Cadastre os 4 secrets no GitHub (*Settings → Secrets and variables → Actions*):
   - `ANDROID_KEYSTORE_B64`: conteúdo da `.jks` em Base64
   - `ANDROID_KEYSTORE_PASSWORD`: senha da keystore (`storePassword`)
   - `ANDROID_KEY_ALIAS`: alias da chave (`keyAlias`, ex.: `volei`)
   - `ANDROID_KEY_PASSWORD`: senha da chave (`keyPassword`)

Para builds locais assinados, crie `android/key.properties` (já ignorado pelo `.gitignore`) com `storeFile`, `storePassword`, `keyAlias` e `keyPassword`.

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
