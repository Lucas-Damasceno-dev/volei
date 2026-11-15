import 'drill_model.dart';

/// Exercício padrão reproduzindo exatamente o protótipo Editor-v2.dc.html.
const defaultDrill = Drill(
  id: 'drill_recepcao_ataque',
  title: 'Recepção + ataque de entrada',
  duration: '8 min',
  reps: '3 × 10 rep.',
  level: 'Intermediário',
  focus: 'Recepção · Ataque',
  items: [
    DrillItem(id: 'tec', type: 'coach', x: 168, y: 28, txt: 'T'),
    DrillItem(id: 'cart', type: 'cart', x: 214, y: 28),
    DrillItem(id: 'ball', type: 'ball', x: 188, y: 40),
    DrillItem(id: 'hoop', type: 'hoop', x: 302, y: 28),
    DrillItem(id: 'rec', type: 'pa', x: 90, y: 300, txt: 'R'),
    DrillItem(id: 'lev', type: 'pa', x: 282, y: 332, txt: 'L'),
    DrillItem(id: 'atk', type: 'pa', x: 44, y: 262, txt: 'A'),
    DrillItem(id: 'c1', type: 'cone', x: 58, y: 218),
    DrillItem(id: 'c2', type: 'cone', x: 74, y: 178),
    DrillItem(id: 'h1', type: 'hurdle', x: 120, y: 398),
    DrillItem(id: 'h2', type: 'hurdle', x: 168, y: 398),
    DrillItem(id: 'lad', type: 'ladder', x: 276, y: 398),
  ],
  steps: [
    DrillStep(
      name: 'Início',
      note: 'Técnico com o carrinho do outro lado; atacante atrás dos cones.',
      moves: [],
    ),
    DrillStep(
      name: 'Saque',
      note: 'Técnico saca na zona 5; levantador infiltra da 1 para a 2/3.',
      moves: [
        DrillMove(itemId: 'ball', kind: 'ball', to: DrillPoint(92, 284)),
        DrillMove(itemId: 'lev', kind: 'run', to: DrillPoint(238, 106)),
      ],
    ),
    DrillStep(
      name: 'Recepção',
      note: 'Recepção na mão do levantador.',
      moves: [DrillMove(itemId: 'ball', kind: 'ball', to: DrillPoint(230, 90))],
    ),
    DrillStep(
      name: 'Levant.',
      note: 'Bola alta na entrada; atacante faz a passada entre os cones.',
      moves: [
        DrillMove(itemId: 'ball', kind: 'ball', to: DrillPoint(92, 78)),
        DrillMove(itemId: 'atk', kind: 'run', to: DrillPoint(92, 108)),
      ],
    ),
    DrillStep(
      name: 'Ataque',
      note:
          'Ataque na diagonal mirando o alvo; receptor sobe para a cobertura.',
      moves: [
        DrillMove(itemId: 'ball', kind: 'ball', to: DrillPoint(300, 26)),
        DrillMove(itemId: 'rec', kind: 'run', to: DrillPoint(142, 220)),
      ],
    ),
  ],
);
