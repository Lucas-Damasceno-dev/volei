# Handoff — passo 2 (telas ligadas ao banco), 2026-11-16 ~01:10

Decisão do usuário: app abre VAZIO + onboarding cria turma (sem semente demo).
Contrato commitado em `cfa9629` (AppRoutes, session.dart, test/helpers/db.dart, briefs db-*.md).

## Estado dos workers (`agy-delegate list`)
| id | telas | estado ao sair |
|---|---|---|
| volei-db-a | turma, draw | ready (gate verde) |
| volei-db-b | turma_setup (nova), onboarding, home, router | ready |
| volei-db-e | stats, confrontos, player | ready — conferir se `confrontos` foi feito |
| volei-db-f | feedback, settings | ready |
| volei-db-c | training, drill_editor, drill_player | revise 2/2 rodando (gate travava: pumpAndSettle) |
| volei-db-d | scout, match_admin | gate rodando; testes do scout travavam |

## Como retomar
1. Revisar diff de cada `ready` (`agy-delegate diff <id> --stat`; checar asserções removidas).
2. Aplicar UM por vez: b primeiro (router), depois a, e, f, c, d.
   Conflitos esperados em `lib/l10n/app_{pt,en}.arb`, `app_localizations*.dart`, `test/app_test.dart`:
   ARB = união de chaves (`git show :2:` / `:3:` + json merge), depois `.toolchain/bin/flutter gen-l10n`;
   app_test = juntar à mão.
3. `just gate` no repo após cada apply (ou no fim) → commit com Co-Authored-By.
4. d/c com `tests_failed` por travamento: rodar o arquivo de teste com `--timeout 60s` para achar o culpado.

## Fora do volei (não commitado)
- `tools/agy-hub`: `AGY_HUB_SEEDER=off` (daemon.go) e worktrees/runtime em `~/.cache` (workspace, scheduler).
  Binário com seeder-off instalado; o de ~/.cache ainda NÃO (instalar + restart do daemon).
- `/etc/nixos/home/lucas/home.nix`: `Environment = [ "AGY_HUB_SEEDER=off" ]` → rodar `just homeup-fast`.
- Lição: `/tmp` é tmpfs (RAM). 6 workers Flutter + autopilots esgotaram RAM; earlyoom matou compiladores e
  deixou `flutter test` pendurados (matar órfãos > 8 min). Preferir ≤ 4 workers Flutter simultâneos.
