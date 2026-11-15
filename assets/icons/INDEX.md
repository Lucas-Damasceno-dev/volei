# Catálogo de Ícones SVG — App de Vôlei ("Night Court")

Este diretório contém os ícones vetoriais manuais e otimizados para Flutter (`flutter_svg`), seguindo a identidade visual "Night Court" e convenções de design do app.

## 1. Ícones do Aplicativo (`assets/icons/app/`)
Padrão Android Adaptive Icon (viewBox `0 0 108 108`, conteúdo crítico dentro do círculo central seguro de raio 33 / diâmetro 66):

- `ic_background.svg`: Fundo escuro sutil com gradiente linear `#15181D` → `#0B0D10`.
  - **Onde será usado:** Camada de background do Android Adaptive Icon (`res/mipmap-anydpi-v26/ic_launcher.xml`).
- `ic_foreground.svg`: Marca visual do aplicativo — bola de vôlei clássica ampliada ocupando ~55% da área segura central com 3 gomos curvos (amarelo `#FFD43B`, azul `#2F6BFF`, branco `#F3F2EF`, costuras `#0B0D10`), sombra suave, rede com traço fino e linha de ataque da quadra (`#FF7A2F`).
  - **Onde será usado:** Camada de foreground do Android Adaptive Icon e tela de abertura (Splash).
- `ic_monochrome.svg`: Silhueta em `#FFFFFF` com recorte em espaço negativo dos gomos da bola, fita de rede fina, malha e demarcação de quadra.
  - **Onde será usado:** Ícones temáticos do Android 13+ (Themed Icons).
- `ic_full.svg`: Composição completa do foreground integrado sobre o background "Night Court".
  - **Onde será usado:** Preview da aplicação, documentação, metadados da Play Store e ícone para plataformas legadas.

## 2. Itens do Editor de Treino (`assets/icons/editor/`)
Vista tática / top-down, viewBox `0 0 48 48`, cores da identidade com contorno escuro `#0B0D10` (stroke 2px) e sombras projetadas semitransparentes para alto contraste sobre o piso laranja da quadra (`#D47A3F`):

- `cone.svg`: Cone de treino em perspectiva 3/4 lateral, corpo cônico em triângulo laranja (`#FF7A2F`) com faixa branca horizontal (`#F3F2EF`) e base quadrada/achatada mais escura (`#A04008` / `#732D06`).
  - **Onde será usado:** Editor de exercícios (F3 – Treinos) como item de rota, drible e marcação de estacas.
- `hurdle.svg`: Mini-barreira de salto/agilidade amarela (`#FFC24B`) com apoios laterais e listras de alto contraste.
  - **Onde será usado:** Editor de exercícios para percursos de pliometria e condicionamento.
- `ladder.svg`: Escada de agilidade horizontal com tiras de nylon escuras e 5 degraus amarelos (`#FFC24B`).
  - **Onde será usado:** Editor de exercícios para delimitação de exercícios de agilidade e footwork.
- `target.svg`: Arco/alvo de precisão verde (`#3DDC84`) com miras e círculos concêntricos pontuados.
  - **Onde será usado:** Editor de exercícios como demarcação de alvo de recepção, levantamento, saque ou ataque.
- `ball.svg`: Bola de vôlei oficial com 3 gomos curvos clássicos (amarelo `#FFD43B`, azul `#2F6BFF` e branco `#F3F2EF`, costuras `#0B0D10`).
  - **Onde será usado:** Editor de exercícios e simulações para indicar posição de bola e início de trajetórias.
- `ball_cart.svg`: Carrinho de bolas com estrutura metálica escura, cesto de tecido e múltiplas bolas coloridas.
  - **Onde será usado:** Editor de exercícios para indicar a posição de abastecimento de bolas pelo treinador.
- `athlete_a.svg`: Atleta do Time A visto de cima com uniforme laranja (`#FF7A2F`), cabeça geométrica (`#15181D`) e indicador de orientação/direção.
  - **Onde será usado:** Prancheta tática, editor de exercícios e simulação de rotação do time principal.
- `athlete_b.svg`: Atleta do Time B visto de cima com uniforme azul (`#4D8DFF`), cabeça geométrica (`#15181D`) e indicador de orientação.
  - **Onde será usado:** Editor de exercícios e prancheta tática para representar oponentes ou time secundário.
- `coach.svg`: Treinador visto de cima com uniforme neutro (`#F3F2EF`), cabeça geométrica e prancheta tática lateral (`#D47A3F`).
  - **Onde será usado:** Editor de exercícios para indicar a posição e movimentação do técnico lançador.

## 3. Fundamentos do Vôlei (`assets/icons/skills/`)
Estilo traço (line-art), viewBox `0 0 24 24`, atributos universais `fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"`. Cabeça preenchida em `currentColor` (`r=2`), bola vazada com costura interna (`r=2.6`), separada do corpo por ≥ 1.5 de espaço:

- `serve.svg`: Saque — atleta em postura de saque com braço estendido acima da cabeça batendo na bola à frente.
  - **Onde será usado:** Scout de jogo (saques/aces), notas 1–5 no perfil do atleta e filtros de estatísticas.
- `reception.svg`: Recepção / Manchete — atleta com joelhos flexionados e braços estendidos unidos para baixo à frente recebendo a bola.
  - **Onde será usado:** Scout de passe/recepção, avaliação do líbero/passadores e filtros de treinos de passe.
- `set.svg`: Levantamento / Toque — atleta com as duas mãos elevadas acima da testa com a bola logo acima.
  - **Onde será usado:** Scout de levantamento, perfil de levantadores e catálogo de drills de distribuição.
- `attack.svg`: Ataque / Cortada — atleta em salto suspenso com braço armado atrás da cabeça e bola alta à frente.
  - **Onde será usado:** Scout de ataque/virada de bola, registro de pontos e rankings individuais.
- `block.svg`: Bloqueio — atleta com as duas mãos acima da cabeça interceptando a bola, com linha horizontal (rede) na altura do peito.
  - **Onde será usado:** Scout de bloqueio, toques de rede, estatísticas defensivas e treinos de meio de rede.
- `dig.svg`: Defesa / Mergulho — atleta em mergulho lateral com corpo quase horizontal e braço estendido sob a bola.
  - **Onde será usado:** Scout de defesa de campo, histórico de ralis e treinos de recuperação de bola.
