# Ilustrações do App de Vôlei ("Night Court")

Ilustrações vetoriais (SVG puro, viewBox 0 0 320 240, fundo transparente) projetadas para compatibilidade total com `flutter_svg`, seguindo o design system "Night Court" (tema dark-first, superfícies `#15181D`/`#1D2128`, bordas `#262B33`, Time A laranja `#FF7A2F`, Time B azul `#4D8DFF`, quadra `#D47A3F`/`#1E3D6E` e bola de vôlei clássica estilo Mikasa simplificada tricolor `#FFD43B`/`#2F6BFF`/`#F3F2EF` com contorno e costuras `#0B0D10` de 1.5).

## Índice de Arquivos

| Arquivo | O que mostra | Onde será usado no app |
| :--- | :--- | :--- |
| `onboarding_hero.svg` | Quadra de vôlei em perspectiva isométrica diagonal com rede central, bola oficial de vôlei tricolor no ar e dois atletas estilizados em ação clara (Time A atacante laranja saltando com braço armado acima da rede vs Time B bloqueador azul do outro lado da rede em salto vertical com as duas mãos estendidas acima da borda superior da rede, ficando a rede entre os dois). | Tela de boas-vindas / primeiro acesso (`Onboarding-v2.dc.html`). |
| `empty_court.svg` | Quadra com piso esportivo e linhas tracejadas sutis, rede vazia, cones de demarcação e bola oficial de vôlei em repouso no primeiro plano com aura suave, transmitindo clima sereno de espera ("ainda não começou"). | Estado vazio de partidas / turmas sem jogos agendados (`Inicio-v2.dc.html`, `Turma-v2.dc.html` e `Estados-v2.dc.html`). |
| `empty_stats.svg` | Card de dashboard com grid tracejado, 4 barras verticais vazadas/fantasmas (ataques, bloqueios, saques, defesas), linha de tendência ascendente até meta MVP e bola de vôlei em primeiro plano com badge interativo de scout. | Estado vazio de desempenho e histórico quando o jogador ou turma ainda não possui dados registrados (`Stats-v2.dc.html`, `Confrontos-v2.dc.html`). |
| `offline.svg` | Smartphone estilizado com sinal Wi-Fi riscado no visor, cofre/disquete de proteção com checkmark verde `#3DDC84` confirmando armazenamento local seguro, mini quadra ativa e bola de vôlei descansando ao lado. | Estado de conexão offline e aviso de sincronização pendente segura no dispositivo (`Estados-v2.dc.html`, `Config-v2.dc.html`). |
| `feedback_sent.svg` | Aviãozinho clássico de papel em origami vista 3/4 (#A1A7B3/#D5D8DE/#F3F2EF) apontando para cima-direita com rastro dinâmico tracejado curvado saindo da bola padrão, selo de confirmação com check verde `#3DDC84` e partículas festivas esportivas. | Confirmação de envio bem-sucedido de mensagem, avaliação, reporte ou feedback com áudio/imagem (`Feedback-v2.dc.html`). |
| `waitlist.svg` | Três figuras humanas estilizadas com níveis de opacidade progressivos em fila de espera sobre o piso, a figura da frente vestindo laranja subindo com seta dinâmica verde `#3DDC84` em direção a uma vaga aberta destacada na quadra com bola de vôlei. | Fila e lista de espera de turmas cheias, convocações de jogadores substitutos e controle de presença (`Turma-v2.dc.html`, `Fila-v2.dc.html`). |
| `team_draw.svg` | Divisão central pela rede com pisos coloridos em perspectiva (laranja à esquerda e azul à direita), vórtice superior com arcos giratórios ao redor da bola de vôlei e atletas caindo dinamicamente pelos rastros para seus respectivos lados da quadra. | Sorteio ao vivo e divisão balanceada de equipes por Elo ou capitães (`Escolha-v2.dc.html`, `Pelada-v2.dc.html`). |

## Conformidade Técnica
- **ViewBox:** `0 0 320 240` (sem dimensões fixas `width`/`height` na raiz).
- **Bola de Vôlei:** Desenho clássico padronizado estilo Mikasa simplificado em todos os SVGs: 3 gomos/painéis curvos que se encontram no centro, com faixas de bordas paralelas, cores amarelo `#FFD43B`, azul `#2F6BFF` e branco `#F3F2EF`, e contorno/costuras `#0B0D10` de 1.5.
- **Atletas:** Mesmas proporções anatômicas padronizadas (cabeça `r=7.5`, tronco `16x24 rx=4`, shorts `16x9` em `#3A3F48` com contorno `#0B0D10` de 1.5, traço `3.5-4`).
- **Compatibilidade:** `flutter_svg` nativo (atributos inline, sem `<style>`, sem atributos `style=`, sem classes, sem `<text>`, sem `<filter>`).
- **Sombras:** Formas escuras semitransparentes com opacidade (`fill="#000000" opacity="0.25-0.35"`).
- **Tamanho:** Todos os arquivos abaixo de 7 KB (requisito máximo: 20 KB).
