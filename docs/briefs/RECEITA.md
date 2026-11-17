# Receita para workers (agy-delegate) — volei

Máquina: 11 GB RAM, `/tmp` é tmpfs. Cada `flutter test` ≈ 1 GB.

## Lançamento
- **Máx. 3 workers Flutter simultâneos.** Tarefas de 1–2 telas; `--timeout 40`.
- Gate do worker = só as features dele (segundos, não minutos):
  `--test "just gate-feature <f1> <f2>"`. O gate completo (`just gate`) roda só o orquestrador,
  no repo, depois do `apply`.
- Base: `--link .toolchain --link .sqlite --setup "just deps" --model gemini-3.8-flash-high --effort high`.
- Ids não podem ser reutilizados (mesmo após `discard`): use sufixo novo.
- Brief: escreva o arquivo com a ferramenta de arquivo (nunca gerado por shell) e confira que não está vazio.

## Testes de tela (cole no brief)
- Use `test/helpers/screen.dart`: `testScreen(...)` (desmonta a árvore no fim), `pumpScreen(tester, tela,
  seed: (db) => ...)` (banco em memória + locale pt + tema), `settle(tester)` no lugar de `pumpAndSettle`.
- Gravações no banco durante o teste: `await tester.runAsync(() => repo.metodo(...))` e depois `settle`.
- Textos: `ptL10n.<chave>` (`test/helpers/l10n.dart`).
- `just` aplica `--timeout 60s --concurrency 2`: teste travado vira falha em 1 min.

## Design (obrigatório em brief que mexe em tela)
- Cite a prancheta: "Visual: siga `docs/design/v2/<Tela>-v2.dc.html`" (snapshot do canvas "Vôlei App — UI").
  Layout, textos, cores e hierarquia vêm dela; dados de exemplo do protótipo viram dados reais do banco.
- Elemento novo sem prancheta: use os tokens de `docs/design/README.md` e o padrão visual da tela vizinha.
- Desvio necessário → listar em "Dúvidas e riscos" do relatório.
- Revisão do orquestrador: captura PNG da tela (golden em scratchpad, fontes reais) comparada à prancheta.

## Integração
- Aplicar um por vez. Conflitos em `lib/l10n/app_{pt,en}.arb` + gerados: união de chaves
  (`git show :2:`/`:3:` + merge JSON) e `.toolchain/bin/flutter gen-l10n`; `test/app_test.dart` à mão.
- Status `agent_error`/`timeout` com diff bom → `just gate-feature` no worktree → `apply --force`.
