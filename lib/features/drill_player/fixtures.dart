import '../drill_editor/drill_model.dart';
import 'strings.dart';

/// Exercício padrão reproduzindo fielmente o protótipo Execucao-v2.dc.html.
const defaultPlayerDrill = Drill(
  id: 'drill_recepcao_ataque_exec',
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
      name: 'Posição inicial',
      note: 'atacante atrás dos cones',
      moves: [],
    ),
    DrillStep(
      name: 'Saque',
      note: 'técnico saca na zona 5',
      moves: [
        DrillMove(itemId: 'ball', kind: 'ball', to: DrillPoint(92, 284)),
        DrillMove(itemId: 'lev', kind: 'run', to: DrillPoint(238, 106)),
      ],
    ),
    DrillStep(
      name: 'Recepção',
      note: 'passe na mão do levantador',
      moves: [DrillMove(itemId: 'ball', kind: 'ball', to: DrillPoint(230, 90))],
    ),
    DrillStep(
      name: 'Levantamento',
      note: 'bola alta na entrada + passada',
      moves: [
        DrillMove(itemId: 'ball', kind: 'ball', to: DrillPoint(92, 78)),
        DrillMove(itemId: 'atk', kind: 'run', to: DrillPoint(92, 108)),
      ],
    ),
    DrillStep(
      name: 'Ataque',
      note: 'diagonal no alvo, receptor cobre',
      moves: [
        DrillMove(itemId: 'ball', kind: 'ball', to: DrillPoint(300, 26)),
        DrillMove(itemId: 'rec', kind: 'run', to: DrillPoint(142, 220)),
      ],
    ),
  ],
);

const initialSecondsLeft = 312;
const initialSet = 2;
const initialRep = 6;
const defaultMaxSets = 3;
const defaultMaxReps = 10;
const defaultBlockWeights = [15.0, 35.0, 30.0, 10.0];
const defaultActiveBlockProgress = 0.45;
const defaultBlockKicker = DrillPlayerStrings.blockProgress;
const defaultExerciseKicker = DrillPlayerStrings.exerciseCounter;
const defaultNextTitle = DrillPlayerStrings.nextDrillTitle;
const defaultNextDuration = DrillPlayerStrings.nextDrillDuration;
