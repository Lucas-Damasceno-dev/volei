# Formatador puro de texto para compartilhar no WhatsApp

## Objetivo
O organizador da pelada precisa colar no grupo do WhatsApp a lista de presença, os times sorteados, a fila e o
resultado de uma partida. Criar um módulo puro (sem Flutter, sem banco) que gera esses textos; os botões de
compartilhar nas telas virão em outro lote.

## Contexto
- Projeto Flutter; domínio puro fica em `lib/core/<modulo>/` com testes em `test/core/<modulo>/`
  (exemplo de estilo: `lib/core/turma/turma.dart` e `test/core/turma/turma_test.dart`).
- WhatsApp formata `*negrito*` e `_itálico_`; linhas separadas por `\n`.
- Os textos são em português (conteúdo do app; o lote das telas cuidará de l10n se precisar). Use os rótulos
  exatamente como nos exemplos abaixo.

## Requisitos
Crie `lib/core/share/share_text.dart` com funções puras de nível superior (tipos simples, nada de `BuildContext`):

1. `String attendanceText({required String turmaName, required DateTime date, required List<String> confirmed, required List<String> waitlist, int? capacity})`
   ```
   🏐 *Pelada de Quinta* — 20/11
   ✅ Confirmados (3/12)
   1. Ana
   2. Bruno
   3. Caio

   ⏳ Espera (1)
   1. Duda
   ```
   Data `dd/MM` com zero à esquerda. Sem `capacity` → `✅ Confirmados (3)`. Seção de espera omitida se vazia.
   Sem confirmados → linha `_Ninguém confirmado ainda_` no lugar da lista.
2. `String teamsText({required List<({String name, List<String> players})> teams, List<String> bench = const []})`
   ```
   🏐 *Times sorteados*

   *Time A* (6)
   • Ana
   • Bruno

   *Time B* (6)
   • Caio

   🪑 Banco: Duda, Edu
   ```
   Linha do banco omitida se vazio.
3. `String queueText({required List<({String name, List<String> players})> queue})` — `🔁 *Fila*` seguido de
   `1º Time C — Ana, Bruno` por time na ordem. Fila vazia → `🔁 *Fila*\n_Fila vazia_`.
4. `String matchResultText({required String homeName, required String awayName, required List<(int home, int away)> sets})`
   ```
   🏆 *Time A 2 × 1 Time B*
   Sets: 25-20 · 18-25 · 15-12
   ```
   Placar de sets calculado de `sets` (vence o set quem tem mais pontos); se empatar em sets (ex.: partida
   interrompida), use `🤝` em vez de `🏆`. Sem sets → só a linha do título com `0 × 0`.
5. Nenhum texto termina com `\n`; sem espaços no fim de linha.

## Escopo
- Alterar: `lib/core/share/` (novo), `test/core/share/` (novo).
- NÃO alterar: qualquer outro caminho; sem novas dependências no `pubspec.yaml` (formate a data à mão, sem `intl`).

## Testes (obrigatório)
`test/core/share/share_text_test.dart` com `package:test`/`flutter_test`: um teste por exemplo acima comparando o
texto exato, mais os casos de borda (sem capacidade, espera vazia, ninguém confirmado, banco vazio, fila vazia,
empate em sets, sem sets).

## Critério de pronto
- `just gate-mod share` verde.
