import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../core/match/match.dart';
import '../core/match/teams.dart';
import '../core/queue/pelada_team.dart';
import '../core/queue/queue.dart';
import '../core/rating/rating.dart';
import '../core/turma/turma.dart';
import 'database/app_database.dart';
import 'repositories/match_event_repository.dart';
import 'repositories/pelada_session_repository.dart';
import 'repositories/player_repository.dart';

/// Popula e limpa dados realistas de demonstração no banco SQLite local.
///
/// Permite testar todas as telas (Início, Turma, Fila, Stats, Confrontos,
/// Temporada, Jogadores e Notificações) com 1 toque sem preenchimento manual.
class DemoDataSeeder {
  const DemoDataSeeder(this.db);

  final AppDatabase db;

  static const String demoTurmaId = 'demo_turma_quadra_central';
  static const String demoOccurrenceId = 'demo_occ_next';
  static const String demoSessionId = 'demo_session_1';

  /// Limpa dados anteriores e popula o banco com uma turma completa,
  /// 16 jogadores, lista de presença, 3 partidas finalizadas com scout e
  /// 1 sessão de fila ativa.
  Future<void> seedDemoData({DateTime? now}) async {
    final anchor = now ?? DateTime.now();

    await db.transaction(() async {
      await _clearUserTables();

      // 1. Turma
      const turmaCompanion = TurmasCompanion(
        id: Value(demoTurmaId),
        nome: Value('Quadra Central'),
        local: Value('Ginásio Municipal · Quadra 2'),
        weekday: Value(DateTime.thursday),
        hour: Value(20),
        minute: Value(0),
        capacity: Value(18),
        openHoursBefore: Value(48),
        fixedPriorityHours: Value(24),
      );
      await db.into(db.turmas).insert(turmaCompanion);

      // 2. Jogadores (16 no total; primeiros 9 fixos = convidado: false)
      final players = _demoPlayers;
      await db.batch((batch) {
        for (final p in players) {
          batch.insert(
            db.players,
            PlayersCompanion.insert(
              id: p.id,
              nome: p.nome,
              apelido: Value(p.apelido),
              posicao: p.posicao,
              mao: p.mao,
              convidado: Value(!p.fixo),
              notas: Value(PlayerRepository.encodeRatings(p.notas)),
              elo: Value(p.elo),
              jogos: Value(p.jogos),
            ),
          );
        }
      });

      // 3. Próxima ocorrência (próxima quinta às 20:00)
      const recurrence = Recurrence(
        weekday: DateTime.thursday,
        hour: 20,
        minute: 0,
        capacity: 18,
        openHoursBefore: 48,
        fixedPriorityHours: 24,
      );
      final nextDate = nextOccurrences(
        recurrence,
        from: anchor,
        count: 1,
      ).first;
      await db
          .into(db.occurrences)
          .insert(
            OccurrencesCompanion.insert(
              id: demoOccurrenceId,
              turmaId: demoTurmaId,
              data: nextDate,
              cancelada: const Value(false),
            ),
          );

      // 4. Presenças: 14 confirmados (incluindo p_voce) + 2 na espera
      await db.batch((batch) {
        for (var i = 0; i < players.length; i++) {
          final isConfirmed = i < 14;
          batch.insert(
            db.attendance,
            AttendanceCompanion.insert(
              id: 'demo_att_${i + 1}',
              occurrenceId: demoOccurrenceId,
              playerId: players[i].id,
              status: isConfirmed ? 'confirmed' : 'waiting',
              ordem: i + 1,
            ),
          );
        }
      });

      // 5. Times sorteados + sessão de fila ativa
      const laranjaIds = ['p_voce', 'p_bruno', 'p_bia', 'p_caio'];
      const azulIds = ['p_gui', 'p_rafa', 'p_mari', 'p_joao'];
      const verdeIds = ['p_thiago', 'p_camila', 'p_duda', 'p_leo'];
      const roxoIds = ['p_nina', 'p_vini', 'p_pedro', 'p_lara'];

      const peladaTeams = [
        PeladaTeam(
          id: 'team_laranja',
          name: 'Time Laranja',
          playerIds: laranjaIds,
        ),
        PeladaTeam(id: 'team_azul', name: 'Time Azul', playerIds: azulIds),
        PeladaTeam(id: 'team_verde', name: 'Time Verde', playerIds: verdeIds),
        PeladaTeam(id: 'team_roxo', name: 'Time Roxo', playerIds: roxoIds),
      ];

      const queueState = QueueState(
        playing: ['team_laranja', 'team_azul'],
        waiting: ['team_verde', 'team_roxo'],
        resting: null,
        streak: {'team_laranja': 3},
        winsToRest: 4,
      );

      final sessionRulesJson = jsonEncode(MatchRules.quarteto4x4.toJson());
      await db
          .into(db.peladaSessions)
          .insert(
            PeladaSessionsCompanion.insert(
              id: demoSessionId,
              occurrenceId: const Value(demoOccurrenceId),
              teams: PeladaSessionRepository.encodeTeams(peladaTeams),
              bench: const Value('[]'),
              queue: PeladaSessionRepository.encodeQueue(queueState),
              gameNumber: const Value(3),
              status: 'ativa',
              regras: Value(sessionRulesJson),
              createdAt: Value(anchor.subtract(const Duration(hours: 3))),
            ),
          );

      // 6. Três partidas finalizadas recentes (últimos 10 dias) com scout real
      final playerById = {for (final p in players) p.id: p};

      const rulesBestOf3 = MatchRules(
        id: 'demo_bo3',
        setsToWin: 2,
        pointsPerSet: 25,
        tieBreakPoints: 15,
        minLead: 2,
        playersPerSide: 4,
        libero: false,
      );
      const rulesSingleSet25 = MatchRules(
        id: 'pelada25',
        setsToWin: 1,
        pointsPerSet: 25,
        tieBreakPoints: 15,
        minLead: 2,
        playersPerSide: 4,
        libero: false,
      );

      final matchSpecs = [
        _DemoMatchSpec(
          id: 'demo_match_1',
          sessionId: null,
          createdAt: _recentInYear(anchor, const Duration(days: 7)),
          rules: rulesBestOf3,
          teams: const MatchTeams(
            homeName: 'Time Laranja',
            awayName: 'Time Azul',
            homePlayerIds: laranjaIds,
            awayPlayerIds: azulIds,
            homeTeamId: 'team_laranja',
            awayTeamId: 'team_azul',
          ),
          sets: const [(25, 21), (19, 25), (15, 12)],
          homeMvpFocusId: 'p_voce',
        ),
        _DemoMatchSpec(
          id: 'demo_match_2',
          sessionId: demoSessionId,
          createdAt: _recentInYear(anchor, const Duration(days: 3)),
          rules: rulesSingleSet25,
          teams: const MatchTeams(
            homeName: 'Time Laranja',
            awayName: 'Time Verde',
            homePlayerIds: laranjaIds,
            awayPlayerIds: verdeIds,
            homeTeamId: 'team_laranja',
            awayTeamId: 'team_verde',
          ),
          sets: const [(25, 20)],
          homeMvpFocusId: 'p_bia',
        ),
        _DemoMatchSpec(
          id: 'demo_match_3',
          sessionId: demoSessionId,
          createdAt: _recentInYear(anchor, const Duration(hours: 2)),
          rules: rulesSingleSet25,
          teams: const MatchTeams(
            homeName: 'Time Laranja',
            awayName: 'Time Roxo',
            homePlayerIds: laranjaIds,
            awayPlayerIds: roxoIds,
            homeTeamId: 'team_laranja',
            awayTeamId: 'team_roxo',
          ),
          sets: const [(25, 21)],
          homeMvpFocusId: 'p_voce',
        ),
      ];

      for (final spec in matchSpecs) {
        await db
            .into(db.matches)
            .insert(
              MatchesCompanion.insert(
                id: spec.id,
                regras: jsonEncode(spec.rules.toJson()),
                times: jsonEncode(spec.teams.toJson()),
                status: MatchStatus.finished,
                sessionId: Value(spec.sessionId),
                createdAt: Value(spec.createdAt),
              ),
            );

        final events = _buildMatchEvents(spec, playerById);
        await db.batch((batch) {
          for (final event in events) {
            final (tipo, payload) = MatchEventRepository.serialize(event);
            batch.insert(
              db.matchEvents,
              MatchEventsCompanion.insert(
                matchId: spec.id,
                seq: event.seq,
                tipo: tipo,
                payload: payload,
                createdAt: Value(spec.createdAt),
              ),
            );
          }
        });
      }

      // 7. Notificações entregues recentes
      await db.batch((batch) {
        batch.insert(
          db.appNotifications,
          AppNotificationsCompanion.insert(
            id: 'demo_notif_list_opened',
            kind: 'list_opened',
            payload: Value(
              jsonEncode({
                'turma': 'Quadra Central',
                'at': nextDate.toIso8601String(),
              }),
            ),
            createdAt: anchor.subtract(const Duration(hours: 5)),
          ),
        );
        batch.insert(
          db.appNotifications,
          AppNotificationsCompanion.insert(
            id: 'demo_notif_match_finished',
            kind: 'match_finished',
            payload: Value(
              jsonEncode({
                'home': 'Time Laranja',
                'away': 'Time Roxo',
                'score': '25–21',
                'mvp': 'Lucas',
              }),
            ),
            createdAt: anchor.subtract(const Duration(hours: 2)),
          ),
        );
      });
    });
  }

  /// Remove os dados de usuário preservando drills e preferências do app.
  Future<void> clearAllUserData() async {
    await db.transaction(_clearUserTables);
  }

  Future<void> _clearUserTables() async {
    await db.delete(db.matchEvents).go();
    await db.delete(db.matches).go();
    await db.delete(db.peladaSessions).go();
    await db.delete(db.attendance).go();
    await db.delete(db.occurrences).go();
    await db.delete(db.players).go();
    await db.delete(db.turmas).go();
    await db.delete(db.appNotifications).go();
  }
}

DateTime _recentInYear(DateTime anchor, Duration ago) {
  final candidate = anchor.subtract(ago);
  if (candidate.year == anchor.year) return candidate;
  final yearStart = DateTime(anchor.year, 1, 1, 12);
  return yearStart.add(Duration(hours: math.max(1, 10 - ago.inDays)));
}

List<MatchEvent> _buildMatchEvents(
  _DemoMatchSpec spec,
  Map<String, _DemoPlayerSeed> players,
) {
  final homeRoster = [for (final id in spec.teams.homePlayerIds) players[id]!];
  final awayRoster = [for (final id in spec.teams.awayPlayerIds) players[id]!];
  final mvpPlayer = players[spec.homeMvpFocusId] ?? homeRoster.first;

  final events = <MatchEvent>[];
  var seq = 1;

  for (var setIdx = 0; setIdx < spec.sets.length; setIdx++) {
    final (homePts, awayPts) = spec.sets[setIdx];
    final common = math.min(homePts, awayPts);

    for (var i = 0; i < common; i++) {
      events.add(
        RallyWon(
          seq,
          Side.home,
          touches: _touchesForRally(
            seq: seq,
            winner: Side.home,
            winners: homeRoster,
            losers: awayRoster,
            mvpFocus: mvpPlayer,
          ),
        ),
      );
      seq++;
      events.add(
        RallyWon(
          seq,
          Side.away,
          touches: _touchesForRally(
            seq: seq,
            winner: Side.away,
            winners: awayRoster,
            losers: homeRoster,
            mvpFocus: awayRoster.first,
          ),
        ),
      );
      seq++;
    }

    for (var i = common; i < homePts; i++) {
      events.add(
        RallyWon(
          seq,
          Side.home,
          touches: _touchesForRally(
            seq: seq,
            winner: Side.home,
            winners: homeRoster,
            losers: awayRoster,
            mvpFocus: mvpPlayer,
          ),
        ),
      );
      seq++;
    }

    for (var i = common; i < awayPts; i++) {
      events.add(
        RallyWon(
          seq,
          Side.away,
          touches: _touchesForRally(
            seq: seq,
            winner: Side.away,
            winners: awayRoster,
            losers: homeRoster,
            mvpFocus: awayRoster.first,
          ),
        ),
      );
      seq++;
    }
  }

  return events;
}

List<RallyTouchRecord> _touchesForRally({
  required int seq,
  required Side winner,
  required List<_DemoPlayerSeed> winners,
  required List<_DemoPlayerSeed> losers,
  required _DemoPlayerSeed mvpFocus,
}) {
  final zone = ((seq - 1) % 6) + 1;
  final slot = (seq ~/ 2) % winners.length;
  final attacker = seq % 3 == 0 ? winners[slot] : mvpFocus;
  final setter = winners.firstWhere(
    (p) => p.posicao == 'P',
    orElse: () => winners[1 % winners.length],
  );
  final defender = winners[(slot + 2) % winners.length];
  final loserServer = losers[seq % losers.length];

  // Rali com erro de saque ocasional (~10%) para popular estatísticas de saque
  if (seq % 10 == 0) {
    return [
      RallyTouchRecord(
        playerId: loserServer.id,
        playerName: loserServer.apelido,
        skill: 'serve',
        quality: '=',
      ),
    ];
  }

  // Ace direto periódico (~15%)
  if (seq % 7 == 0) {
    return [
      RallyTouchRecord(
        playerId: attacker.id,
        playerName: attacker.apelido,
        skill: 'serve',
        quality: '#',
      ),
      RallyTouchRecord(
        playerId: loserServer.id,
        playerName: loserServer.apelido,
        skill: 'reception',
        quality: '-',
      ),
    ];
  }

  // Bloqueio decisivo periódico (~18%)
  if (seq % 6 == 0) {
    final blocker = winners.firstWhere(
      (p) => p.posicao == 'C',
      orElse: () => defender,
    );
    return [
      RallyTouchRecord(
        playerId: loserServer.id,
        playerName: loserServer.apelido,
        skill: 'attack',
        quality: '=',
        zone: zone,
      ),
      RallyTouchRecord(
        playerId: blocker.id,
        playerName: blocker.apelido,
        skill: 'block',
        quality: '#',
      ),
    ];
  }

  // Rali completo: recepção + levantamento + ataque vencedor (ou defesa)
  return [
    RallyTouchRecord(
      playerId: loserServer.id,
      playerName: loserServer.apelido,
      skill: 'serve',
      quality: '+',
    ),
    RallyTouchRecord(
      playerId: defender.id,
      playerName: defender.apelido,
      skill: winner == Side.home && seq.isEven ? 'dig' : 'reception',
      quality: seq % 3 == 0 ? '#' : '+',
    ),
    RallyTouchRecord(
      playerId: setter.id,
      playerName: setter.apelido,
      skill: 'set',
      quality: seq % 4 == 0 ? '#' : '+',
    ),
    RallyTouchRecord(
      playerId: attacker.id,
      playerName: attacker.apelido,
      skill: 'attack',
      quality: '#',
      zone: zone,
    ),
  ];
}

class _DemoMatchSpec {
  const _DemoMatchSpec({
    required this.id,
    required this.sessionId,
    required this.createdAt,
    required this.rules,
    required this.teams,
    required this.sets,
    required this.homeMvpFocusId,
  });

  final String id;
  final String? sessionId;
  final DateTime createdAt;
  final MatchRules rules;
  final MatchTeams teams;
  final List<(int, int)> sets;
  final String homeMvpFocusId;
}

class _DemoPlayerSeed {
  const _DemoPlayerSeed({
    required this.id,
    required this.nome,
    required this.apelido,
    required this.posicao,
    required this.mao,
    required this.elo,
    required this.jogos,
    required this.fixo,
    required this.notas,
  });

  final String id;
  final String nome;
  final String apelido;
  final String posicao;
  final String mao;
  final double elo;
  final int jogos;
  final bool fixo;
  final Map<Skill, int> notas;
}

const List<_DemoPlayerSeed> _demoPlayers = [
  _DemoPlayerSeed(
    id: 'p_voce',
    nome: 'Você',
    apelido: 'Lucas',
    posicao: 'O',
    mao: 'right',
    elo: 1348,
    jogos: 18,
    fixo: true,
    notas: {
      Skill.serve: 4,
      Skill.reception: 3,
      Skill.set: 3,
      Skill.attack: 5,
      Skill.block: 4,
      Skill.dig: 3,
    },
  ),
  _DemoPlayerSeed(
    id: 'p_bruno',
    nome: 'Bruno Souza',
    apelido: 'Bruno',
    posicao: 'P',
    mao: 'right',
    elo: 1455,
    jogos: 24,
    fixo: true,
    notas: {
      Skill.serve: 4,
      Skill.reception: 4,
      Skill.set: 5,
      Skill.attack: 3,
      Skill.block: 3,
      Skill.dig: 4,
    },
  ),
  _DemoPlayerSeed(
    id: 'p_bia',
    nome: 'Beatriz Lima',
    apelido: 'Bia',
    posicao: 'Pt',
    mao: 'right',
    elo: 1438,
    jogos: 20,
    fixo: true,
    notas: {
      Skill.serve: 4,
      Skill.reception: 5,
      Skill.set: 3,
      Skill.attack: 5,
      Skill.block: 3,
      Skill.dig: 4,
    },
  ),
  _DemoPlayerSeed(
    id: 'p_caio',
    nome: 'Caio Mendes',
    apelido: 'Caio',
    posicao: 'C',
    mao: 'right',
    elo: 1310,
    jogos: 17,
    fixo: true,
    notas: {
      Skill.serve: 3,
      Skill.reception: 2,
      Skill.set: 2,
      Skill.attack: 4,
      Skill.block: 5,
      Skill.dig: 3,
    },
  ),
  _DemoPlayerSeed(
    id: 'p_gui',
    nome: 'Guilherme Rocha',
    apelido: 'Gui',
    posicao: 'P',
    mao: 'left',
    elo: 1380,
    jogos: 21,
    fixo: true,
    notas: {
      Skill.serve: 4,
      Skill.reception: 3,
      Skill.set: 5,
      Skill.attack: 3,
      Skill.block: 3,
      Skill.dig: 4,
    },
  ),
  _DemoPlayerSeed(
    id: 'p_rafa',
    nome: 'Rafael Costa',
    apelido: 'Rafa',
    posicao: 'Pt',
    mao: 'right',
    elo: 1412,
    jogos: 22,
    fixo: true,
    notas: {
      Skill.serve: 4,
      Skill.reception: 4,
      Skill.set: 3,
      Skill.attack: 5,
      Skill.block: 4,
      Skill.dig: 3,
    },
  ),
  _DemoPlayerSeed(
    id: 'p_mari',
    nome: 'Mariana Alves',
    apelido: 'Mari',
    posicao: 'L',
    mao: 'right',
    elo: 1365,
    jogos: 19,
    fixo: true,
    notas: {
      Skill.serve: 3,
      Skill.reception: 5,
      Skill.set: 4,
      Skill.attack: 2,
      Skill.block: 1,
      Skill.dig: 5,
    },
  ),
  _DemoPlayerSeed(
    id: 'p_thiago',
    nome: 'Thiago Nunes',
    apelido: 'Thiago',
    posicao: 'C',
    mao: 'right',
    elo: 1295,
    jogos: 16,
    fixo: true,
    notas: {
      Skill.serve: 3,
      Skill.reception: 2,
      Skill.set: 2,
      Skill.attack: 4,
      Skill.block: 5,
      Skill.dig: 2,
    },
  ),
  _DemoPlayerSeed(
    id: 'p_camila',
    nome: 'Camila Ferreira',
    apelido: 'Cami',
    posicao: 'Pt',
    mao: 'left',
    elo: 1325,
    jogos: 15,
    fixo: true,
    notas: {
      Skill.serve: 4,
      Skill.reception: 4,
      Skill.set: 3,
      Skill.attack: 4,
      Skill.block: 3,
      Skill.dig: 4,
    },
  ),
  _DemoPlayerSeed(
    id: 'p_joao',
    nome: 'João Pedro',
    apelido: 'JP',
    posicao: 'O',
    mao: 'right',
    elo: 1265,
    jogos: 11,
    fixo: false,
    notas: {
      Skill.serve: 3,
      Skill.reception: 3,
      Skill.set: 2,
      Skill.attack: 4,
      Skill.block: 4,
      Skill.dig: 3,
    },
  ),
  _DemoPlayerSeed(
    id: 'p_duda',
    nome: 'Eduarda Pires',
    apelido: 'Duda',
    posicao: 'Pt',
    mao: 'right',
    elo: 1280,
    jogos: 12,
    fixo: false,
    notas: {
      Skill.serve: 3,
      Skill.reception: 4,
      Skill.set: 3,
      Skill.attack: 4,
      Skill.block: 2,
      Skill.dig: 4,
    },
  ),
  _DemoPlayerSeed(
    id: 'p_leo',
    nome: 'Leonardo Dias',
    apelido: 'Léo',
    posicao: 'C',
    mao: 'right',
    elo: 1245,
    jogos: 9,
    fixo: false,
    notas: {
      Skill.serve: 3,
      Skill.reception: 2,
      Skill.set: 2,
      Skill.attack: 3,
      Skill.block: 4,
      Skill.dig: 3,
    },
  ),
  _DemoPlayerSeed(
    id: 'p_nina',
    nome: 'Marina Prado',
    apelido: 'Nina',
    posicao: 'L',
    mao: 'right',
    elo: 1230,
    jogos: 8,
    fixo: false,
    notas: {
      Skill.serve: 3,
      Skill.reception: 4,
      Skill.set: 3,
      Skill.attack: 2,
      Skill.block: 1,
      Skill.dig: 5,
    },
  ),
  _DemoPlayerSeed(
    id: 'p_vini',
    nome: 'Vinícius Gomes',
    apelido: 'Vini',
    posicao: 'P',
    mao: 'right',
    elo: 1215,
    jogos: 7,
    fixo: false,
    notas: {
      Skill.serve: 3,
      Skill.reception: 3,
      Skill.set: 4,
      Skill.attack: 2,
      Skill.block: 2,
      Skill.dig: 3,
    },
  ),
  _DemoPlayerSeed(
    id: 'p_pedro',
    nome: 'Pedro Henrique',
    apelido: 'PH',
    posicao: 'Pt',
    mao: 'right',
    elo: 1195,
    jogos: 5,
    fixo: false,
    notas: {
      Skill.serve: 3,
      Skill.reception: 3,
      Skill.set: 2,
      Skill.attack: 3,
      Skill.block: 2,
      Skill.dig: 3,
    },
  ),
  _DemoPlayerSeed(
    id: 'p_lara',
    nome: 'Larissa Teixeira',
    apelido: 'Lara',
    posicao: 'O',
    mao: 'left',
    elo: 1185,
    jogos: 4,
    fixo: false,
    notas: {
      Skill.serve: 3,
      Skill.reception: 2,
      Skill.set: 2,
      Skill.attack: 4,
      Skill.block: 3,
      Skill.dig: 2,
    },
  ),
];
