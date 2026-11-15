# Design

Snapshot dos protótipos de UI (canvas no claude.ai). Cada `.dc.html` é uma tela de celular 390×844:
markup HTML com estilos inline + uma classe JS (`renderVals()`) com dados de exemplo e interações.

v2.1 · "Night Court" (dark-first + Modo Sol no placar):
1. `Inicio-v2` — início · 2. `Pelada-v2` — sorteio equilibrado + Elo · 3. `Rotacao-v2` — rotação e sobreposição
4. `Scout-v2` — scout ao vivo · 5. `Stats-v2` — estatísticas · 6. `Treinos-v2` — sessões/biblioteca/presença
7. `Editor-v2` — editor de exercício (itens, corridas, bola em arco, ímã, passos) · 8. `Execucao-v2` — treino em andamento
9. `Regras-v2` — regras oficiais (quiz, busca, quadra/praia) · 2b. `Fila-v2` — fila "quem ganha fica" + regra das 2 vitórias · 4b. `Partida-v2` — histórico editável, ajuste, pausa, substituição, encerrar

Tokens: fundo #0B0D10 · superfície #15181D · borda #262B33 · texto #F3F2EF · secundário #A1A7B3 ·
time A #FF7A2F · time B #4D8DFF · sucesso #3DDC84 · alerta #FFC24B · erro #FF5A5F ·
fontes Barlow Condensed (display/números) + Inter (texto).
10. `Turma-v2` — turma recorrente (lista abre sozinha, vagas, espera com promoção automática, datas canceláveis)
11. `Escolha-v2` — montar times: sorteio ao vivo com código verificável / capitães (levantadores) escolhem em cobra com timer

12. `Feedback-v2` — bugs, ideias, elogios com texto, imagem e áudio; "Meus envios" com status (acesso: avatar no Início ou sacudir o celular)

Navegação: a aba "Pelada" virou **Turma** (Turma → Montar times → Fila → Jogo).
