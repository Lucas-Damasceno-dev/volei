# Conquistas e Medalhas SVG — App de Vôlei ("Night Court")

Coleção de medalhas e insígnias vetoriais esportivas para o sistema de conquistas, pelada social e rankings de temporada do aplicativo de vôlei.

## Padrões Visuais & Técnicos
- **ViewBox**: `0 0 96 96` (otimizado para exibição em 48 px em listas e 96 px em detalhes/modais).
- **Identidade "Night Court"**: Fundo escuro (#0B0D10 / #15181D / #1D2128), borda estrutural (#262B33), acentos cromáticos por fundamento/raridade e acabamento esportivo flat geométrico.
- **Compatibilidade Flutter**: 100% puro compatível com `flutter_svg` (atributos inline, gradientes lineares, sem tags `<style>`, `<filter>` ou scripts).
- **Sem textos ou numerais**: Comunicação 100% icônica e geométrica.

---

## Catálogo de Medalhas

### 1. `wall.svg` — Muralha
- **Arquivo**: `assets/badges/wall.svg`
- **Fundamento / Tema**: Bloqueios (#4D8DFF — Azul Time B).
- **O que mostra**: Dois antebraços e mãos geométricas em postura rígida de bloqueio acima da borda superior da rede de vôlei (com faixa branca e malha azul), repelindo a bola adversária com vetor de deflexão e faísca de shut down.
- **Onde será usado no app**:
  - Perfil do atleta: estatística de bloqueios e insígnia de especialidade.
  - Tela de ranking da temporada: líder em bloqueios.
  - Card pós-partida: premiação de "Maior Paredão da Pelada".

---

### 2. `streak.svg` — Sequência de Fogo
- **Arquivo**: `assets/badges/streak.svg`
- **Fundamento / Tema**: Vitórias seguidas (#FF7A2F — Laranja Time A).
- **O que mostra**: Labareda estilizada em camadas concêntricas (laranja vívido e núcleo amarelo dourado #FFD43B) com bola de vôlei integrada ao fogo e partículas de brasa ascendentes.
- **Onde será usado no app**:
  - Tela da fila de espera da pelada: indicador visual de time em sequência ("Regra das 2 vitórias").
  - Perfil do jogador: histórico da maior sequência invicta da temporada.
  - Card de resumo de rodada compartilhável para WhatsApp.

---

### 3. `attendance.svg` — Presença 100%
- **Arquivo**: `assets/badges/attendance.svg`
- **Fundamento / Tema**: Assiduidade / Fidelidade (#3DDC84 — Verde Sucesso).
- **O que mostra**: Calendário esportivo com cabeçalho verde, anéis de fixação brancos, grade sutil de datas e uma grande marca de check (✓) com núcleo de alto contraste.
- **Onde será usado no app**:
  - Tela da turma recorrente: status de assiduidade mensal e semestral.
  - Lista de presença: prioridade de vaga para membros fixos assíduos.
  - Galeria de conquistas do usuário.

---

### 4. `mvp.svg` — MVP da Partida
- **Arquivo**: `assets/badges/mvp.svg`
- **Fundamento / Tema**: Destaque individual (#FFC24B — Dourado / Ouro).
- **O que mostra**: Coroa régia facetada de três pontas com gema azul safira sobreposta a uma bola de vôlei dourada, acompanhada por estrelas de honra nas laterais.
- **Onde será usado no app**:
  - Votação pós-partida: badge atribuído ao jogador eleito o MVP da pelada.
  - Card de destaque individual pós-jogo.
  - Histórico de partidas e vitrines de conquistas no perfil.

---

### 5. `ace.svg` — Ás do Saque
- **Arquivo**: `assets/badges/ace.svg`
- **Fundamento / Tema**: Saque direto / Ace (#FF7A2F — Laranja veloz).
- **O que mostra**: Bola de vôlei voando em trajetória veloz descendente, impulsionada por três esteiras de velocidade aerodinâmicas e ondas de choque frontais supersônicas.
- **Onde será usado no app**:
  - Estatísticas de fundamentos: maior pontuador em saques diretos da sessão.
  - Ranking de temporada: "Mestre do Saque".
  - Destaques da rodada no feed da turma.

---

### 6. `first_game.svg` — Primeiro Jogo (Estreia)
- **Arquivo**: `assets/badges/first_game.svg`
- **Fundamento / Tema**: Estreia / Boas-vindas (#A1A7B3 / #F3F2EF — Prata / Platina).
- **O que mostra**: Bola de vôlei em tons de platina metálica e branco puro, coroada por um reluzente reflexo de lente em cruz de 4 pontas ("debut flare") e microbrilhos.
- **Onde será usado no app**:
  - Conquista de onboarding automático ao concluir a primeira partida no app.
  - Modal comemorativo pós-primeira partida.
  - Perfil de novato na turma.

---

### 7. `golden_libero.svg` — Líbero de Ouro
- **Arquivo**: `assets/badges/golden_libero.svg`
- **Fundamento / Tema**: Recepção / Defesa perfeita (#FFC24B — Dourado).
- **O que mostra**: Plataforma simétrica de manchete de vôlei (dois antebraços dourados unidos, punhos firmes e mãos entrelaçadas) realizando a recepção perfeita, com a bola subindo suavemente ao levantador sob arcos defensivos.
- **Onde será usado no app**:
  - Ranking de melhor passador/líbero da temporada.
  - Troféu de destaque defensivo da pelada social.
  - Perfil do atleta na aba de fundamentos.

---

### 8. `dream_duo.svg` — Dupla Imbatível
- **Arquivo**: `assets/badges/dream_duo.svg`
- **Fundamento / Tema**: Química e parceria (#C084FC — Roxo).
- **O que mostra**: Duas figuras atléticas geométricas em camisas contrastantes unidas por um aperto de mãos/high-five central com faísca de sinergia, bola compartilhada e arco de coesão.
- **Onde será usado no app**:
  - Módulo de "Histórico de Confrontos": seção "Melhores Parceiros" (química de duplas).
  - Sorteio de capitães e sugestão de times equilibrados por duplas entrosadas.
  - Conquista compartilhada entre parceiros frequentes.

---

### 9. `locked.svg` — Estado Bloqueado
- **Arquivo**: `assets/badges/locked.svg`
- **Fundamento / Tema**: Genérico Bloqueado (#262B33 e #A1A7B3).
- **O que mostra**: Escudo base escurecido e sóbrio em tom de borda da aplicação, contendo um cadeado robusto em metal fosco com alça curva e orifício de chave central.
- **Onde será usado no app**:
  - Grid de conquistas da temporada para medalhas ainda não desbloqueadas pelo jogador.
  - Indicador de pré-requisito em progresso na tela de conquistas.
