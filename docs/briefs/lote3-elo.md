# Atualizar Elo e jogos dos jogadores ao finalizar a partida

## Objetivo
O motor de Elo (`lib/core/rating/rating.dart`) está pronto e testado, mas nada o chama. Ao finalizar uma
partida com resultado (não ao anular nem ao "salvar para continuar"), recalcular o Elo de cada jogador
dos dois times e incrementar `jogos`, persistindo no banco.

## Contexto
- `lib/features/match_admin/match_admin_controller.dart` → `endMatch(String status)`.
- Partida: tabela `matches` (`id`, `regras` JSON, `times` JSON, `status`); leia como `times` é gravado
  (procure quem cria a partida em `lib/features/scout/scout_provider.dart`) para obter os ids dos jogadores
  de cada lado. Placar final: `projectMatch` de `lib/core/match/match.dart` sobre os eventos de
  `MatchEventRepository.getEvents`.
- Elo: funções em `lib/core/rating/rating.dart` (`expectedScore`, `winProbability`, `kFactor`, ...);
  persistir com `PlayerRepository.updateEloAndGames(id:, newElo:, gamesPlayed:)`.
- Jogadores genéricos/sem id do banco (scout sem elenco) NÃO são atualizados.
- Se `times` não tiver ids de jogadores, descreva em "Dúvidas e riscos" e atualize só o que for possível
  (não altere `lib/data/` nem o scout).

## Escopo
- Alterar: `lib/features/match_admin/`, `test/features/match_admin/`.
- NÃO alterar: `lib/core/`, `lib/data/`, `lib/app/`, `lib/ui/`, outras features, `pubspec.yaml`,
  `test/helpers/`, `test/app_test.dart`.

## Testes (obrigatório)
- Use `test/helpers/screen.dart` (`testScreen`, `pumpScreen(seed: ...)`, `settle`) e/ou teste do
  controller com `ProviderContainer` + `dbOverride(memoryDb())` (`test/helpers/db.dart`; mantenha um
  listener ativo no provider, Riverpod 3 pausa providers sem ouvinte).
- Casos: vitória do lado A sobe o Elo dos jogadores de A e desce os de B, `jogos` +1 para todos;
  anular não altera; jogador sem id do banco é ignorado.

## Critério de pronto
- `just gate-feature match_admin` verde.
