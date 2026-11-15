# Revisão Crítica: Plano de Produto e Design do App de Vôlei

**Data:** 15 de novembro de 2026  
**Revisor:** Product Designer Sênior, Engenheiro Flutter & Conhecedor de Voleibol Competitivo  
**Artefatos:** `docs/PLANO.md`, `docs/design/README.md`, protótipos `docs/design/v2/*.dc.html`

---

## 1. Resumo em 5 linhas

1. **Crise de foco:** O projeto tenta unificar pelada casual, scout estatístico e prancheta tática, gerando dispersão e um escopo inflado para o MVP.
2. **Cronograma irrealista:** As fases F0–F2 acumulam complexidade excessiva (validação geométrica de sobreposição, 2-opt, motor de rali e sync em nuvem).
3. **Erros graves de vôlei:** A sobreposição viola a regra 7.4 da FIVB, o 4-2 traz escalação bizarra (4 ponteiros e 1 central) e o líbero saca indevidamente.
4. **UX hostil na quadra:** Tema escuro ilegível sob sol forte, botões < 44dp e scout com 5 toques por bola inviabilizam a operação real à beira da quadra.
5. **Risco no sync:** A sincronização Supabase com *Last-Write-Wins* corromperá a sequência temporal de ralis em cenários com múltiplos dispositivos.

---

## 2. Produto e Plano

### 2.1 Conflito de Personas
O plano mira quatro públicos divergentes:
- **Peladeiro:** Exige sorteio em 15 segundos, fila de espera ("quem ganha fica") e placar rápido.
- **Scout:** Busca precisão DataVolley e fluxo ágil para registrar ralis contínuos.
- **Técnico:** Quer planejamento de treinos, controle de presença e prancheta tática.
- **Atleta:** Foca em evolução de notas individuais e Elo.

Tentar atender a todos no MVP gera telas sobrecarregadas (ex.: `Scout-v2.dc.html`, que falha na ergonomia ao fundir placar e scout).

### 2.2 Escopo e Fases: O MVP é Realista?
**Não.** 
- **F0 + F1:** Acumulam fundação Flutter completa, validação espacial de sobreposição, heurística 2-opt e identificação de fraquezas táticas.
- **F2:** Soma placar ao vivo, scout duplo, métricas de side-out/break %, Elo adaptativo e gráficos.
- **F3:** Introduz um editor CAD vetorial com `CustomPainter` e interpolação temporal de passos.
- **F4 e F5:** Adicionam simulações estocásticas Monte Carlo e modelos 3D (`flutter_scene`).

### 2.3 O que Cortar Imediatamente
1. **F5 (3D):** Cortar. Modelos 3D têm custo proibitivo e valor utilitário nulo.
2. **Editor CustomPainter (F3):** Substituir por catálogo de cards estáticos pré-renderizados.
3. **Monte Carlo (F4):** Simular partidas sobre amostras amadoras minúsculas ($n < 20$ ralis) produz pura ilusão estatística.
4. **Scout Completo:** No MVP, manter apenas **Placar + Registro Rápido de Ponto/Erro**.

### 2.4 O que Falta Crucialmente
1. **Gestão de Fila na Pelada:** Peladas têm 15–24 pessoas. Falta gerenciar: Time A, B e fila, limite de vitórias e rodízio automático.
2. **Substituições Oficiais:** Falta controle regulamentar (limite de 6 por set).
3. **Compartilhamento:** Exportação de card do sorteio para WhatsApp.

### 2.5 Ordem Recomendada das Fases
- **F1 (MVP Pelada & Placar):** Times $\to$ Sorteio equilibrado (com fila de espera) $\to$ Placar com side-out automático $\to$ Registro rápido de ponto/erro.
- **F2 (Regras & Rotação):** Sistemas 5-1/6-2/4-2 $\to$ Validação FIVB 7.4 $\to$ Gestão de Líbero $\to$ Side-out% e Break%.
- **F3 (Scout Rali-First):** Transação de rali contínuo $\to$ Zonas de ataque $\to$ Gráficos de rendimento.
- **F4 (Treinos Práticos):** Banco de treinos prontos $\to$ Timer de sessão $\to$ Presença e mensalidades.
- **F5 (Nuvem):** Backup e sincronização Supabase.

---

## 3. Regras de Vôlei: Falhas e Simplificações Perigosas

### 3.1 A Regra de Sobreposição (FIVB 7.4) e o Bug do Protótipo
Em `Rotacao-v2.dc.html` (linhas 188–190):
```javascript
const ok = byZone[4][1] < byZone[5][1] && byZone[3][1] < byZone[6][1] && byZone[2][1] < byZone[1][1]
  && byZone[4][0] < byZone[3][0] && byZone[3][0] < byZone[2][0] 
  && byZone[5][0] < byZone[6][0] && byZone[6][0] < byZone[1][0];
```
**Erros críticos:**
1. **Restrições inexistentes na regra:** A regra FIVB 7.4 restringe apenas jogadores **adjacentes na linha** (4-3, 3-2, 5-6, 6-1) e cada **jogador da rede com seu respectivo par do fundo** (4-5, 3-6, 2-1). Não existe restrição entre 4 e 2, nem ordenação linear global no fundo (`5 < 6 < 1`). O código acusa falsa falta se o jogador 1 infiltrar lateralmente e ficar à esquerda do 6.
2. **Posição estática de recepção:** O protótipo usa coordenadas de recepção idênticas (`const recv = { 1: [305, 128], ... }`) para todas as rotações (R1 a R6). Na prática, a recepção na R1 (levantador escondido atrás do ponteiro) é geometricamente incomparável à R4. Manter posições fixas desrespeita a tática do esporte.

### 3.2 O Tratamento do Líbero
Em `Rotacao-v2.dc.html`:
```javascript
const isLibero = r[0] === 'C' && (zone === 5 || zone === 6 || zone === 1) && s.system !== '4-2';
```
- No vôlei oficial (FIVB), o líbero **nunca saca**.
- O código inclui `zone === 1` como troca automática. Quando o Central vai para a posição 1, é ele quem deve sacar. O líbero só assume o fundo após a perda do saque e recuperação (side-out).

### 3.3 Sistemas Táticos: Escalação Incorreta do 4-2
Em `Rotacao-v2.dc.html`:
```javascript
'4-2': [['P', 'Bruno'], ['Pt', 'Diego'], ['Pt', 'Edu'], ['P', 'Gui'], ['Pt', 'Hugo'], ['C', 'Caio']]
```
- A lista traz **2 Levantadores (P), 4 Ponteiros (Pt) e 1 Central (C)**.
- O sistema 4-2 tradicional joga com **2 Levantadores, 2 Ponteiros e 2 Centrais** em diagonais opostas. A escalação do protótipo é incorreta.

### 3.4 Scout de Toque Único vs. Dinâmica do Rali
Em `Scout-v2.dc.html`:
```javascript
let d = null;
if (s.qual === '=') d = 'them';
else if (s.qual === '#' && scoring.indexOf(s.fund) >= 0) d = 'us';
this.push(d, who + ' · ' + s.fund + ' ' + s.qual + ' → z' + s.zone);
```
- Tratar toques como eventos isolados que encerram pontos é um erro conceitual. Um ataque `#` que bate no bloqueio e volta para defesa continua o rali. Uma recepção perfeita (`#`) não é ponto, mas o app não oferece transição para o próximo toque (levantamento).
- O rali deve ser uma **transação sequencial de toques** finalizada por um evento terminal explícito.

### 3.5 Side-out, Break Point e Rotação Automática
- No vôlei, quando o time receptor vence o rali (side-out), ele **deve rodar 1 posição no sentido horário** antes de sacar. O app precisa automatizar essa transição no placar e alertar o novo sacador.

---

## 4. Algoritmos

### 4.1 Rating Híbrido ($w = \frac{n}{n+k}$) e Fundamentos Heterogêneos
Fórmula: $\text{Rating} = (1 - w) \cdot \text{Manual} + w \cdot \text{Scout}$, com $w = \frac{n}{n + k}$ e $k \approx 30$.
- **Frequências distintas:** Um passador acumula 40 recepções em um jogo ($n=40 \implies w \approx 0.57$), mas leva cinco jogos para atingir 30 bloqueios. O parâmetro $k$ precisa ser específico por fundamento ($k_{\text{rec}} = 60, k_{\text{bloq}} = 15$).
- **Incompatibilidade de escalas:** Mapear `#` a `=` linearmente de 5 a 1 infla levantadores (~4.2) e rebaixa atacantes de elite (média ~3.0 devido a erros e defesas adversárias normais do jogo). A conversão requer cálculo de eficácia líquida ($\% \text{positivas} - \% \text{erros}$).

### 4.2 Sorteio Guloso (Snake Draft) + 2-opt
Em `Pelada-v2.dc.html`:
```javascript
const miss = ['P', 'C', 'L'].filter((k) => !has(k)).map((k) => names[k].toLowerCase());
```
- Peladas raramente contam com líbero ou central fixo. Exigir `['P', 'C', 'L']` gera falsos avisos.
- **Prioridade Absoluta:** O 2-opt deve priorizar a distribuição de **Levantadores**. Ter 1 levantador por equipe é mais crítico para o equilíbrio do que igualar o Elo total.

### 4.3 Elo Individual por Resultado de Time
- Elo baseado apenas em vitória/derrota 6x6 sofre de *credit assignment* severo ("Elo Hell").
- O $K$-factor individual deve ser modulado pelo índice de eficiência apurado no scout do atleta.

### 4.4 Regra Anti-Hegemonia
- Sugerir trocas no time que acabou de vencer viola o princípio básico da pelada ("quem ganha fica"). O rebalanceamento deve atuar na formação dos times que aguardam na fila.

### 4.5 Simulador Monte Carlo
- Com dados amadores ($n < 20$ ralis por rotação), o erro amostral supera $\pm 25\%$, tornando as simulações estocásticas desprovidas de valor real.

---

## 5. Design/UX por Tela (8 Telas)

### 5.1 `Inicio-v2.dc.html` (Início)
- **Funciona:** Visual limpo, visão semanal com marcadores e avatar stack.
- **Confunde:** Foco exclusivo no agendamento; não permite abrir um placar avulso de imediato.
- **Quadra/Sol:** Chips de dias não selecionados (`#15181D` com borda `#262B33`) somem sob luz solar em quadras abertas.
- **Acessibilidade:** Textos secundários em `#A1A7B3` violam o contraste mínimo WCAG AA em fontes pequenas.

### 5.2 `Pelada-v2.dc.html` (Sorteio)
- **Funciona:** Troca de jogadores entre times via toque duplo (`swap()`); probabilidades nítidas.
- **Confunde:** Modo `6x6` ativo enquanto o seletor numérico permite colocar 5 atletas. Sem visão da fila de espera.
- **Quadra/Sol:** Cards com 46px de altura provocam toques acidentais em mãos suadas.
- **Acessibilidade:** Badge "sem levantador" (`#FF8A8E` em fundo avermelhado) tem contraste insuficiente (3.1:1).

### 5.3 `Rotacao-v2.dc.html` (Rotação e Tática)
- **Funciona:** Linhas tracejadas indicando movimentação base $\to$ recepção; seletor inferior R1–R6 com barras de side-out.
- **Confunde:** Números fixos das zonas colidem visualmente com os atletas na fase de recepção.
- **Quadra/Sol:** Botões de sistema (`5-1`, `6-2`, `4-2`) com 36px de altura violam o padrão mínimo de 48dp.

### 5.4 `Scout-v2.dc.html` (Scout ao Vivo)
- **Funciona:** Placar grande e contrastante; barra histórica de momentum; botão "DESFAZER".
- **Confunde:** Fluxo inviável: exige 5 toques por bola (Jogador $\to$ Fundamento $\to$ Qualidade $\to$ Zona $\to$ Registrar). Falta botão direto "Erro do Adversário".
- **Quadra/Sol:** Zonas de 32px sofrem com toques acidentais causados por suor.

### 5.5 `Stats-v2.dc.html` (Estatísticas)
- **Funciona:** Radar sobrepondo nota manual e scout; mapa de calor de ataque; treino sugerido contextual.
- **Confunde:** Radar com 6 eixos fixos colapsa para líberos e centrais (nota zero em ataque/levantamento). Períodos como "Temporada" são vagos para peladas.
- **Quadra/Sol:** Ideal para leitura pós-jogo, mas inadequada para consulta rápida no banco.

### 5.6 `Treinos-v2.dc.html` (Treinos)
- **Funciona:** Blocos cromáticos com minutagem total somada (90 min); lista de presença direta.
- **Confunde:** Card de sugestão empurra o cronograma para baixo da dobra. Falta controle de mensalidades na presença.
- **Quadra/Sol:** Abas estreitas sem suporte a gesto de arrasto lateral (*swipe*).

### 5.7 `Editor-v2.dc.html` (Editor de Exercício)
- **Funciona:** Paleta completa de materiais e atletas; divisão clara em passos de treino.
- **Confunde:** Definir trajetórias em alvos minúsculos sem zoom nem guias magnéticas (*snap*) gera traçados disformes.
- **Quadra/Sol:** Impraticável em quadra; requer concentração e uso com duas mãos.

### 5.8 `Execucao-v2.dc.html` (Treino em Andamento)
- **Funciona:** Cronômetro regressivo destacado; botão largo `+1` para séries e repetições.
- **Confunde:** Botão de pausa pequeno; ausência de alertas sonoros de contagem e falta de controle de tela ativa (*Wakelock*).
- **Quadra/Sol:** O celular colocado no banco apaga a tela após 30 segundos de inatividade tátil.

---

## 6. Editor de Exercício

### 6.1 Análise do Modelo de Dados
Modelo do `PLANO.md`:
```dart
Drill { items: List<Item>, steps: List<{name, note, moves: [{itemId, kind, to}]}> }
```
**Limitações graves:**
1. **Sem temporização relativa:** Não há suporte a atrasos (*delays*) entre ações no mesmo passo. O levantador corre ao mesmo tempo em que a bola é sacada.
2. **Apenas trajetórias retilíneas:** A bola de vôlei descreve arcos parabólicos. Trajetórias puramente lineares `{to: {x, y}}` produzem animações mecânicas irreais.
3. **Sem orientação corporal:** Desconsidera o ângulo dos ombros ($\theta$), essencial para postura de recepção e passada.
4. **Sem filas de rodízio:** Falta modelar fluxo contínuo de atletas (ex.: fila de ataque na 4 rodando para defesa na 6).

### 6.2 Interações de Toque
Em telas de 390dp, cones e bolas medem 10–14dp. Arrastar esses objetos com dedos de 48dp sem `InteractiveViewer` (zoom/pan) e sem *snap-to-grid* magnético gera frustração severa.

### 6.3 Necessidades Reais de Técnicos
Técnicos não desenham drills no celular durante o treino. Eles necessitam de uma **biblioteca de 50 exercícios consagrados pré-instalados** e capacidade de **exportação em PDF/PNG** para envio aos atletas.

---

## 7. Arquitetura Flutter

### 7.1 Domínio Puro em `core/`
Manter `core/` em Dart puro (sem SDK do Flutter) é excelente. Viabiliza testes unitários ultrarrápidos via `dart test`, blindando o quality gate.

### 7.2 A Falácia do "Last-Write-Wins" no Sync Supabase
- O plano assume que conflitos são raros por ser append-only.
- **Risco:** Em scout multi-dispositivo ou oscilação de 4G, o *Last-Write-Wins* por campo reordenará eventos concorrentes.
- Uma partida de vôlei é uma **máquina de estados sequencial**. Uma inversão na ordem de dois toques quebra a rotação e corrompe o placar.
- **Correção:** Adotar **Append-Only Event Sourcing** com sequence IDs atômicos e reconciliação determinística de ralis.

### 7.3 Excesso de Code Generation
Combinar `freezed`, `json_serializable`, `riverpod_generator` e `drift_dev` sobrecarrega o `build_runner`.
- **Solução:** Usar recursos nativos do **Dart 3** (records, pattern matching e classes imutáveis) no `core/`, restringindo code-gen ao `drift`.

### 7.4 Restauração de Estado com GoRouter
Para evitar perda da partida ativa caso o Android encerre o processo em segundo plano, o estado dos ralis deve ser persistido a cada toque no SQLite (Drift), reidratando a tela via `match_id` no GoRouter.

---

## 8. Top 10 Mudanças Priorizadas (Impacto × Esforço)

| # | Mudança Proposta | Impacto | Esforço | Justificativa |
|---|---|---|---|---|
| **1** | **Gestão de fila de espera ("quem ganha fica") na Pelada** | **Crítico** | Baixo | Atende a dinâmica de 95% das peladas brasileiras com mais de 12 jogadores. |
| **2** | **Redesenhar o Scout para rali contínuo com teclado rápido** | **Crítico** | Médio | Reduz de 5 para 1–2 toques por ação, viabilizando a operação real na quadra. |
| **3** | **Corrigir sobreposição conforme a Regra 7.4 da FIVB** | **Alto** | Médio | Elimina falsos erros de sobreposição que bloqueiam formações legítimas. |
| **4** | **Substituir Editor CustomPainter por Cards Estáticos** | **Alto** | Negativo (Poupa 4 semanas) | Técnicos preferem selecionar treinos prontos a desenhar cones em tela de 6". |
| **5** | **Adicionar Modo de Alto Contraste ("Modo Sol/Praia")** | **Alto** | Baixo | Garante legibilidade do placar e times em quadras externas sob sol forte. |
| **6** | **Implementar Wakelock e alertas sonoros no treino e jogo** | **Alto** | Mínimo | Evita que o celular apague a tela no banco durante as séries e sets. |
| **7** | **Ajustar escalas do scout por fundamento ($z$-scores)** | **Médio** | Baixo | Evita que atacantes com alto volume e erros naturais fiquem com notas distorcidas. |
| **8** | **Trocar Last-Write-Wins por Event Sourcing no sync de ralis** | **Alto** | Médio | Blinda a ordenação sequencial dos ralis e placar contra falhas de conexão. |
| **9** | **Aumentar touch targets do placar e times para $\ge 48\text{dp}$** | **Alto** | Baixo | Garante manuseio seguro com uma mão e dedos molhados de suor. |
| **10** | **Cortar F4 (Monte Carlo) e F5 (3D) do planejamento oficial** | **Médio** | Zero | Elimina dispersões de engenharia que não agregam valor nas fases iniciais. |

---
