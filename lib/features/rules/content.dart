import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'strings.dart';

/// Modalidade de regra (Quadra ou Praia).
enum RulesKind {
  court,
  beach;

  String get label => switch (this) {
    RulesKind.court => RulesStrings.courtKind,
    RulesKind.beach => RulesStrings.beachKind,
  };

  String get prefix => switch (this) {
    RulesKind.court => 'quadra',
    RulesKind.beach => 'praia',
  };
}

/// Token semântico de cor para os badges dos capítulos de regra.
enum RuleBadgeColor {
  teamA,
  teamB,
  success,
  warning,
  purple;

  Color resolve(VoleiColors c) => switch (this) {
    RuleBadgeColor.teamA => c.teamA,
    RuleBadgeColor.teamB => c.teamB,
    RuleBadgeColor.success => c.success,
    RuleBadgeColor.warning => c.warning,
    RuleBadgeColor.purple => c.purple,
  };
}

/// Representa um capítulo de regras do vôlei (quadra ou praia).
@immutable
class RuleChapter {
  const RuleChapter({
    required this.number,
    required this.color,
    required this.title,
    required this.hook,
    required this.points,
    required this.practice,
    required this.keywords,
    required this.kind,
  });

  final int number;
  final RuleBadgeColor color;
  final String title;
  final String hook;
  final List<String> points;
  final String practice;
  final String keywords;
  final RulesKind kind;

  String get id => '${kind.prefix}$number';

  String get badgeLabel => switch (kind) {
    RulesKind.court => RulesStrings.courtBadge,
    RulesKind.beach => RulesStrings.beachBadge,
  };
}

/// Pergunta do quiz com alternativas, gabarito e explicação.
@immutable
class QuizQuestion {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.why,
    required this.reference,
  });

  final String question;
  final List<String> options;
  final int answerIndex;
  final String why;
  final String reference;
}

/// Remove acentos e diacríticos de uma string.
String removeDiacritics(String text) {
  const withDia = 'ÀÁÂÃÄÅàáâãäåÒÓÔÕÖØòóôõöøÈÉÊËèéêëÇçÌÍÎÏìíîïÙÚÛÜùúûüÿÑñ';
  const withoutDia = 'AAAAAAaaaaaaOOOOOOooooooEEEEeeeeCcIIIIiiiiUUUUuuuuyNn';
  var result = text;
  for (int i = 0; i < withDia.length; i++) {
    result = result.replaceAll(withDia[i], withoutDia[i]);
  }
  return result;
}

/// Normaliza texto para busca insensível a caixa e sem acentos.
String normalizeRulesText(String text) => removeDiacritics(text).toLowerCase();

/// Verifica se um capítulo corresponde à consulta de busca multi-palavra.
bool matchRuleSearch(RuleChapter chapter, String query) {
  final cleanQuery = normalizeRulesText(query.trim());
  if (cleanQuery.isEmpty) return true;

  final words = cleanQuery.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return true;

  final fullTarget = normalizeRulesText(
    '${chapter.number} ${chapter.title} ${chapter.hook} ${chapter.keywords} ${chapter.points.join(' ')}',
  );

  return words.every((w) => fullTarget.contains(w));
}

/// Capítulos oficiais de Vôlei de Quadra 6x6.
const courtChapters = <RuleChapter>[
  RuleChapter(
    number: 6,
    color: RuleBadgeColor.teamA,
    title: 'Pontuação',
    hook: 'Rally point, sets de 25, tie-break de 15',
    points: [
      'Todo rali vale ponto, não importa quem sacou.',
      'Set termina em 25 com 2 de vantagem; sem teto (26–24, 30–28…).',
      'Partida em melhor de 5; o 5º set vai a 15, também com 2 de vantagem.',
    ],
    practice: 'Placar 24–24 não é fim: o jogo segue até alguém abrir 2.',
    keywords: 'ponto set tie-break placar 25 15 vantagem',
    kind: RulesKind.court,
  ),
  RuleChapter(
    number: 7,
    color: RuleBadgeColor.teamB,
    title: 'Rotação e posições',
    hook: 'Quem fica onde na hora do saque',
    points: [
      'No saque, cada jogador está na sua zona: frente à frente do seu par do fundo, '
          'e na ordem certa com os vizinhos da mesma linha.',
      'Ao recuperar o saque, o time gira uma posição no sentido horário.',
      'Fora de posição no saque ou ordem errada = ponto para o adversário.',
    ],
    practice: 'Depois do saque, todos podem ir para qualquer lugar: a regra vale só no instante do contato do saque.',
    keywords: 'rotação posição sobreposição sentido horário zona ordem',
    kind: RulesKind.court,
  ),
  RuleChapter(
    number: 8,
    color: RuleBadgeColor.success,
    title: 'Bola dentro e fora',
    hook: 'A linha é da quadra',
    points: [
      'A bola é “dentro” se tocar o chão da quadra, incluindo as linhas.',
      'É “fora” se cair fora das linhas, tocar a antena, passar por fora das antenas, '
          'ou tocar teto/objetos/pessoas fora do jogo.',
    ],
    practice: 'Pegou um pedacinho da linha? Ponto de quem atacou.',
    keywords: 'linha dentro fora antena teto',
    kind: RulesKind.court,
  ),
  RuleChapter(
    number: 9,
    color: RuleBadgeColor.warning,
    title: 'Toques na bola',
    hook: '3 toques, sem conduzir',
    points: [
      'Cada time tem até 3 toques para devolver (o toque de bloqueio não conta).',
      'O mesmo jogador não pode tocar duas vezes seguidas (exceto depois de bloquear).',
      'A bola não pode ser segurada nem conduzida; no 1º toque do time, '
          'contatos seguidos numa mesma ação são tolerados.',
    ],
    practice: 'Recepção de manchete que bate nos dois braços em sequência: vale, se foi uma ação só.',
    keywords: 'toque três conduzir dois toques segurar carregada',
    kind: RulesKind.court,
  ),
  RuleChapter(
    number: 11,
    color: RuleBadgeColor.purple,
    title: 'Jogador na rede',
    hook: 'Rede e linha central',
    points: [
      'Tocar a rede entre as antenas durante a ação de jogar a bola é falta.',
      'Pode pisar na quadra adversária só se parte do pé continuar em contato com a linha central (ou sobre ela).',
      'Passar as mãos por cima da rede é permitido no bloqueio, '
          'desde que não atrapalhe o adversário antes do ataque dele.',
    ],
    practice: 'Pé inteiro do outro lado da linha central = invasão.',
    keywords: 'rede invasão linha central pé tocar',
    kind: RulesKind.court,
  ),
  RuleChapter(
    number: 12,
    color: RuleBadgeColor.teamA,
    title: 'Saque',
    hook: '8 segundos, um lançamento',
    points: [
      'Saque em até 8 segundos depois do apito.',
      'Atrás da linha de fundo; pisar na linha no momento do contato é falta.',
      'Só um lançamento: se a bola cair sem ser tocada, é falta.',
    ],
    practice: 'Saque viagem pode saltar à vontade, contanto que a impulsão saia de trás da linha.',
    keywords: 'saque 8 segundos apito linha de fundo',
    kind: RulesKind.court,
  ),
  RuleChapter(
    number: 13,
    color: RuleBadgeColor.teamB,
    title: 'Ataque',
    hook: 'Fundo ataca de trás dos 3 m',
    points: [
      'Jogador do fundo só pode atacar acima da rede se saltar de trás da linha de 3 m.',
      'Não pode atacar o saque do adversário quando a bola está na zona de frente e acima da rede.',
    ],
    practice: 'Pipe (ataque do fundo pelo meio): o pé de impulsão tem que estar atrás da linha de 3 m.',
    keywords: 'ataque fundo linha 3 m pipe atacar saque',
    kind: RulesKind.court,
  ),
  RuleChapter(
    number: 14,
    color: RuleBadgeColor.success,
    title: 'Bloqueio',
    hook: 'Só quem está na rede',
    points: [
      'Só jogadores da linha de frente podem completar um bloqueio.',
      'O toque de bloqueio não conta entre os 3 toques do time.',
      'É proibido bloquear o saque.',
    ],
    practice: 'Depois do bloqueio, o mesmo jogador pode dar o próximo toque.',
    keywords: 'bloqueio bloquear saque toque',
    kind: RulesKind.court,
  ),
  RuleChapter(
    number: 15,
    color: RuleBadgeColor.warning,
    title: 'Tempos e substituições',
    hook: '2 tempos e 6 trocas por set',
    points: [
      'Cada time tem até 2 pedidos de tempo de 30 s por set.',
      'Até 6 substituições por set; quem sai só volta no lugar de quem o substituiu.',
    ],
    practice: 'Trocas do líbero não contam nas 6 substituições.',
    keywords: 'tempo substituição troca pedido 30',
    kind: RulesKind.court,
  ),
  RuleChapter(
    number: 19,
    color: RuleBadgeColor.purple,
    title: 'Líbero',
    hook: 'Especialista do fundo',
    points: [
      'Usa uniforme de cor diferente e só joga no fundo.',
      'Não saca, não bloqueia e não ataca com a bola acima da rede.',
      'Se levantar de toque por cima dentro da zona de frente, o ataque não pode ser acima da rede.',
    ],
    practice: 'Quando o central vai para a zona 1 ele saca; o líbero entra no lugar dele depois que o time perde o saque.',
    keywords: 'líbero libero sacar uniforme fundo',
    kind: RulesKind.court,
  ),
];

/// Capítulos oficiais de Vôlei de Praia 2x2.
const beachChapters = <RuleChapter>[
  RuleChapter(
    number: 1,
    color: RuleBadgeColor.teamA,
    title: 'Pontuação',
    hook: 'Sets de 21, tie-break de 15',
    points: [
      'Melhor de 3 sets: os dois primeiros a 21, o 3º a 15, sempre com 2 de vantagem.',
    ],
    practice:
        'Cada set acaba mais rápido que na quadra, então cada erro pesa mais.',
    keywords: 'ponto set 21 15',
    kind: RulesKind.beach,
  ),
  RuleChapter(
    number: 2,
    color: RuleBadgeColor.teamB,
    title: 'Ordem de saque',
    hook: 'Sem rotação de posições',
    points: [
      'Não há posições fixas, mas a ordem de saque se mantém durante o set.',
    ],
    practice: 'O parceiro pode ficar onde quiser na hora do saque.',
    keywords: 'ordem saque rotação',
    kind: RulesKind.beach,
  ),
  RuleChapter(
    number: 3,
    color: RuleBadgeColor.warning,
    title: 'Toques',
    hook: 'Bloqueio conta como toque',
    points: [
      'O toque de bloqueio conta como um dos 3 toques do time.',
      'Largada com a ponta dos dedos (“largadinha”) é falta.',
    ],
    practice: 'Bloqueou? Sobram só 2 toques para devolver.',
    keywords: 'toque bloqueio largada dedos',
    kind: RulesKind.beach,
  ),
  RuleChapter(
    number: 4,
    color: RuleBadgeColor.success,
    title: 'Troca de lado',
    hook: 'A cada 7 pontos',
    points: [
      'As duplas trocam de lado a cada 7 pontos somados (a cada 5 no 3º set).',
    ],
    practice: 'Vento e sol mudam a cada troca: ajuste o saque.',
    keywords: 'troca lado 7 5 vento',
    kind: RulesKind.beach,
  ),
];

/// Banco de perguntas do Quiz de Regras.
const quizQuestions = <QuizQuestion>[
  QuizQuestion(
    question: 'A bola tocou só a linha. Dentro ou fora?',
    options: ['Dentro', 'Fora', 'Repete o ponto'],
    answerIndex: 0,
    why: 'As linhas fazem parte da quadra: qualquer contato com a linha é bola dentro.',
    reference: 'Regra 8 · Bola dentro e fora',
  ),
  QuizQuestion(
    question: 'O líbero pode sacar?',
    options: ['Sim', 'Não', 'Só no tie-break'],
    answerIndex: 1,
    why: 'Pelas regras FIVB o líbero não saca, não bloqueia e não ataca acima da rede. Algumas ligas nacionais têm exceções.',
    reference: 'Regra 19 · Líbero',
  ),
  QuizQuestion(
    question: 'Na quadra, o toque de bloqueio conta como um dos 3 toques?',
    options: ['Sim', 'Não'],
    answerIndex: 1,
    why: 'Na quadra não conta: depois do bloqueio o time ainda tem 3 toques. Na praia conta!',
    reference: 'Regra 14 · Bloqueio',
  ),
  QuizQuestion(
    question: 'Quantas substituições cada time pode fazer por set?',
    options: ['3', '6', 'Ilimitadas'],
    answerIndex: 1,
    why: 'São até 6 por set. As entradas e saídas do líbero não entram nessa conta.',
    reference: 'Regra 15 · Interrupções',
  ),
];
