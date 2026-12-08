# AGENTS.md — volei

Guia operacional para sessões de agentes neste repositório Flutter.

## Ambiente e Quality Gate
- Toolchain NixOS: `just toolchain` (restaura `.toolchain` + `.sqlite`), `just deps` (`flutter pub get`), `just gate` (`format + analyze + test`), `just gate-feature <f>` (gate rápido por feature para workers `agy-delegate`).
- Workers `agy-delegate`: sempre usar `--tier simple` (`gemini-4-hydrogen-xhigh`, pool Pro) e `--link .toolchain --link .sqlite --link .dart_tool`.

## Design System (v3 — Kinetic Arena Broadcast)
- Fonte de verdade: `lib/app/theme.dart` (`VoleiColors.night` + `VoleiColors.sun` + `kineticDisplay`), `lib/app/shell.dart` (cápsula flutuante), `lib/ui/widgets.dart` (`CourtLinesBackdrop`, `SplitMatchupCard`) e `docs/design/README.md`.
- Protótipos de referência no Google Stitch: `projects/14051745803483073776`.
- Regra obrigatória: todo glow/sombra deve ser condicional a `c.isDark`; **Modo Sol** (`VoleiColors.sun`, `borderWidth: 2`) nunca quebra contraste.

## Padrão de Entrega para Teste no Celular (GitHub Release + Obtainium)
O usuário testa o app no celular via **Obtainium** apontando para o repositório público `https://github.com/Lucas-Damasceno-dev/volei`.

Sempre que concluir mudanças prontas para teste no aparelho (após `just gate` verde e autorização de commit/push):
1. **Incrementar `version:`** em `pubspec.yaml` (`X.Y.Z+N` — sempre incrementar `+N` para permitir atualização direta no Android sem desinstalar).
2. **Commitar e publicar tag `vX.Y.Z`:**
   ```bash
   git add -A && git commit -m "<mensagem>"
   git tag vX.Y.Z
   git push origin main --tags
   ```
3. **Publicação automática:** o workflow `.github/workflows/build-apk.yml` compila o APK release e publica a GitHub Release com `volei-vX.Y.Z-release.apk` (também acionável manualmente via `workflow_dispatch` com `publish_release=true`).
4. **Confirmar ao usuário:** informar o número da tag/release assim que o workflow `Build Android APK` concluir, para ele atualizar direto pelo Obtainium.
