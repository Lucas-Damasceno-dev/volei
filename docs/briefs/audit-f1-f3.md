# Auditoria: o que falta para fechar F1–F3

## Objetivo
Produzir `docs/AUDITORIA-F1-F3.md`: para CADA item das fases F1, F2 e F3 de `docs/PLANO.md`
(seção "Fases"; leia também "Regras da pelada", "Placar — correções e interrupções", "Feedback",
"Rating e equilíbrio"), dizer se está **feito**, **parcial** ou **ausente** no código atual, com evidência
(caminho do arquivo e símbolo) e, para parcial/ausente, o que falta em 1–2 linhas.
Não altere código: é leitura e relatório.

## Contexto
- App Flutter em `lib/`: domínio puro em `lib/core/`, banco drift em `lib/data/`, telas em `lib/features/<f>/`,
  rotas em `lib/app/router.dart`, textos em `lib/l10n/app_pt.arb`. Protótipos em `docs/design/v2/*.dc.html`.
- Para decidir "feito", procure a regra no domínio/tela e um teste que a cubra (`test/`).

## Formato do relatório
1. Tabela por fase: `| item do plano | status | evidência | falta |`.
2. Seção "Próximos lotes sugeridos": agrupe as lacunas em tarefas de 1–2 telas/módulos cada,
   independentes entre si quando possível, com título imperativo, arquivos envolvidos e um critério
   de pronto testável. Ordene por valor para o uso real (pelada de quinta) primeiro.
3. Seção "Riscos/bugs notados" (ex.: textos com dados fixos, telas sem estado vazio, rotas órfãs).

## Escopo
- Criar/alterar: SOMENTE `docs/AUDITORIA-F1-F3.md`.
- NÃO alterar nenhum outro arquivo.

## Critério de pronto
- O arquivo existe, cobre todos os itens de F1–F3 do PLANO e cada linha tem evidência ou "não encontrado".
