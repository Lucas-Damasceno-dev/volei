# Design

Snapshot dos protótipos de UI (canvas no claude.ai). Cada `.dc.html` é uma tela de celular 390×844:
markup HTML com estilos inline + uma classe JS (`renderVals()`) com dados de exemplo e interações.

v2.1 · "Night Court" (dark-first + Modo Sol), organizado por área (mesma ordem do canvas):

- **Início e turma**: `Inicio` · `Turma` (recorrente, vagas, espera) · `Escolha` (sorteio verificável / capitães) · `Pelada` (equilíbrio Elo) · `Fila` (regra das 2 vitórias) · `Notificacoes`
- **Jogo**: `Scout` (rali, erro nosso/deles, Modo Sol) · `Partida` (histórico editável, ajuste, pausa, substituição, encerrar) · `Rotacao`
- **Treinos**: `Treinos` · `Editor` (itens, corridas, bola em arco, ímã) · `Execucao` · `Solo` (treino sozinho, com/sem equipamento, modo apartamento)
- **Desempenho e regras**: `Stats` · `Confrontos` (times e com/contra) · `Regras` (quiz, busca, quadra/praia)
- **Conta e sistema**: `Onboarding` · `Jogador` (perfil, notas, convidado sem app) · `Config` (tema, notificações, regras da turma, privacidade, LGPD) · `Feedback` (texto, imagem, áudio) · `Estados` (primeiro uso, sem jogos, offline)

Arquivos: `v2/<Tela>-v2.dc.html`. Navegação inferior: Início · Turma · Jogo · Treinos · Stats.

Tokens: fundo #0B0D10 · superfície #15181D · borda #262B33 · texto #F3F2EF · secundário #A1A7B3 ·
time A #FF7A2F · time B #4D8DFF · sucesso #3DDC84 · alerta #FFC24B · erro #FF5A5F ·
fontes Barlow Condensed (display/números) + Inter (texto).

Rolagem: barras de rolagem escondidas (padrão mobile); no Flutter usar `ScrollConfiguration` sem scrollbar fixa e física de rolagem nativa.
