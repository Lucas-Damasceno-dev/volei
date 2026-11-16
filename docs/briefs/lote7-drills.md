# Biblioteca pré-instalada com ≥ 30 exercícios

## Objetivo
`defaultDrills` em `lib/features/training/fixtures.dart` tem 8 exercícios; o plano exige ≥ 30.
Acrescentar 22+ exercícios reais de vôlei (quadra), cobrindo os filtros existentes.

## Contexto
- Modelo: `DrillFixture(name, min, tag, tagColorSelector, marks)` com marcas de miniatura
  (`DrillDotMark`, `DrillConeMark`, `DrillLineMark`) — imite os 8 existentes (coordenadas no mesmo sistema).
- Tags/filtros usados pela tela: confira os valores em `lib/features/training/training_screen.dart`
  (ex.: Recepção, Ataque, Bloqueio, Saque, Físico, Levantamento/Defesa se existirem). Use só tags que a
  tela já filtra.
- Catálogo é conteúdo do app (pode ficar em português no código, como os 8 atuais).

## Requisitos
1. ≥ 30 no total, nomes únicos, sem repetir exercício com outro nome; distribua: ≥ 4 por tag principal.
2. Exercícios plausíveis e conhecidos (ex.: manchete em dupla, toque na parede, saque por zonas, cortada
   na entrada/saída, bloqueio simples e duplo, defesa em W, 6x0 com rodízio, transição bloqueio→ataque,
   aquecimento com bola, físico de deslocamento lateral...). `min` entre 5 e 20.
3. Miniatura (`marks`) coerente com o exercício (2–8 marcas), dentro da área da miniatura.

## Escopo
- Alterar: `lib/features/training/fixtures.dart`, `test/features/training/`.
- NÃO alterar: qualquer outro caminho.

## Testes (obrigatório)
- Novo teste unitário: `defaultDrills.length >= 30`, nomes únicos, toda tag pertence ao conjunto de filtros
  da tela, cada tag principal com ≥ 4.
- Os testes existentes de training continuam verdes (se algum conta itens da biblioteca, ajuste o número,
  sem remover a verificação). Use `test/helpers/screen.dart` se escrever teste de tela.

## Critério de pronto
- `just gate-feature training` verde.
