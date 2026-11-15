# Onda 5: persistência local com drift (camada de dados)

## Objetivo
Criar `lib/data/` com banco SQLite (drift) e repositórios Riverpod, para as telas deixarem de usar dados em memória (a integração nas telas será outra tarefa).

## Contexto
- Domínio em `lib/core/` (match: log de eventos; turma: Recurrence/Roster; rating: Skill). Modelo descrito em `docs/PLANO.md` ("Modelo de domínio", "Partida = event sourcing").
- Editor: `lib/features/drill_editor/drill_model.dart` (Drill com toJson/fromJson).

## Escopo
- Criar: `lib/data/`, `test/data/`, `build.yaml` se precisar. Alterar: `pubspec.yaml`, `pubspec.lock`, `justfile` (receita `gen` já existe).
- NÃO alterar: `lib/core/`, `lib/features/`, `lib/app/`, `test/core/`, `test/features/`.

## Requisitos
1. Dependências: drift, drift_flutter, path_provider; dev: drift_dev, build_runner. Código gerado (`*.g.dart`) commitado.
2. Tabelas: players (id, nome, apelido, posição, mão, convidado, notas por Skill em JSON, elo, jogos), turmas + recorrência, occurrences (data, cancelada), attendance (occurrence, player, status confirmado/espera, ordem), matches (id, regras, times, status ativa/pausada/finalizada/anulada), match_events (matchId, seq, tipo, payload JSON — append-only, índice único matchId+seq), drills (JSON), feedback (tipo, texto, anexos JSON, status).
3. Repositórios por agregado + providers Riverpod; `MatchEventRepository` converte `MatchEvent` (lib/core/match) ⇄ linha e devolve eventos em ordem de seq.
4. Banco em memória (`NativeDatabase.memory()`) nos testes: CRUD de cada repositório e round-trip de todos os tipos de MatchEvent + projectMatch sobre eventos lidos do banco.

## Critério de pronto
- `just gate` passa.
