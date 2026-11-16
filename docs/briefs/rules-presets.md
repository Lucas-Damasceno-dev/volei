# Presets de regras de partida no domínio (`lib/core/match`)

## Objetivo
Peladas raramente jogam o oficial (melhor de 5 a 25). Adicionar ao domínio presets nomeados e campos de
formato, mantendo `projectMatch` correto para cada um. Só domínio + testes (a UI de escolha vem depois).

## Contexto
- `lib/core/match/match.dart`: `MatchRules` (setsToWin, pointsPerSet, tieBreakPoints, minLead),
  log de eventos e `projectMatch`. Testes em `test/core/match/match_test.dart` (imite o estilo).
- Domínio puro: sem Flutter, sem banco.

## Requisitos
1. `MatchRules` ganha `playersPerSide` (padrão 6), `libero` (bool, padrão true), `rotation` (bool,
   padrão true) e `capPoints` (int?, teto opcional: ex. 15 com cap 17 encerra em 17 mesmo sem 2 de vantagem).
   Mantenha os padrões atuais (o comportamento existente não muda).
2. `toJson()`/`fromJson()` em `MatchRules` (a coluna `Matches.regras` guarda JSON); `fromJson` tolera
   campos ausentes usando os padrões.
3. Presets como constantes estáticas + lista `MatchRules.presets` com id e rótulo-chave (sem texto de UI;
   só um `id` estável): `official6x6` (melhor de 5, 25, tie 15), `pelada25` (1 set a 25),
   `pelada21` (1 set a 21), `pelada15` (1 set a 15, cap 17), `quarteto4x4` (4 por lado, sem líbero,
   1 set a 21), `dupla2x2` (2 por lado, sem líbero, sem rotação, melhor de 3: 21/21/15).
4. `projectMatch` encerra set e jogo conforme a regra (inclui `capPoints`); `setsToWin = 1` encerra no
   primeiro set.

## Escopo
- Alterar: `lib/core/match/`, `test/core/match/`.
- NÃO alterar: qualquer outro caminho.

## Critério de pronto
- `just gate-mod match` verde; testes cobrindo: encerramento de cada preset, cap, set único,
  round-trip JSON e JSON parcial.
