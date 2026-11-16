# Fazer `test/features/training/training_screen_test.dart` passar (treinos ligados ao banco)

## Objetivo
As telas de treino (training, drill_editor, drill_player) já foram ligadas ao banco drift nesta
branch. Só `test/features/training/training_screen_test.dart` falha/trava; o resto do gate passa.
Deixe `just gate` verde sem afrouxar o que os testes verificam.

## Diagnóstico já feito
- Rodar isolado: `LD_LIBRARY_PATH=$PWD/.sqlite/lib .toolchain/bin/flutter test test/features/training/training_screen_test.dart --timeout 60s`
- "alternar para aba Biblioteca": já corrigido (faltava desmontar a árvore no fim:
  `await tester.pumpWidget(const SizedBox()); await tester.pump(Duration.zero);` — o stream do drift
  deixa um Timer pendente). Aplique o mesmo padrão onde houver "A Timer is still pending".
- "alternar para aba Presença...": `Expected exactly one "Chamada · terça 17 · toque para marcar"`, 0
  encontrados. Duas causas prováveis: (1) a data está fixa no teste — calcule a esperada a partir da
  ocorrência criada (ou da data usada pelo código), nunca de um dia fixo; (2) dados inseridos com
  `tester.runAsync` só chegam à tela após `await tester.pump()` adicional e, se necessário,
  `await tester.runAsync(() => Future<void>.delayed(Duration.zero))` antes do pump.
- Depois de corrigir um, rode o arquivo de novo: outros testes posteriores podem ter o mesmo problema.

## Escopo
- Alterar: `test/features/training/`, e `lib/features/training/` só se o bug for do código (descreva).
- NÃO alterar: `lib/core/`, `lib/data/`, `lib/ui/`, `lib/app/`, `test/helpers/`, outras features, `pubspec.yaml`.

## Critério de pronto
- O arquivo passa isolado em < 60 s e `just gate` fica verde, sem `skip` e sem remover asserções.
