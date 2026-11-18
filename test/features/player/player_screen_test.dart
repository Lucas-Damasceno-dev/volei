import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/core/rating/rating.dart';
import 'package:volei/data/data.dart';
import 'package:volei/features/player/player.dart';
import 'package:volei/ui/widgets.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';

Future<void> seedEduardo(AppDatabase db) async {
  await db
      .into(db.players)
      .insert(
        PlayersCompanion.insert(
          id: 'p-edu',
          nome: 'Eduardo',
          apelido: const Value('Edu'),
          posicao: 'outsideHitter',
          mao: 'right',
          convidado: const Value(true),
          notas: Value(
            PlayerRepository.encodeRatings(const {
              Skill.serve: 3,
              Skill.reception: 4,
              Skill.set: 2,
              Skill.attack: 3,
              Skill.block: 2,
              Skill.dig: 4,
            }),
          ),
          elo: const Value(1200.0),
          jogos: const Value(0),
        ),
      );
}

late AppDatabase currentTestDb;

Widget createPlayerTestApp({
  VoleiColors colors = VoleiColors.night,
  ProviderContainer? container,
  AppDatabase? db,
  String? playerId,
  VoidCallback? onBack,
  VoidCallback? onSave,
  VoidCallback? onInviteToApp,
  VoidCallback? onPrivacyTap,
  VoidCallback? onChangePhoto,
}) {
  final targetDb = db ?? currentTestDb;
  final app = MaterialApp(
    locale: testLocale,
    localizationsDelegates: testDelegates,
    supportedLocales: testSupportedLocales,
    theme: buildTheme(colors),
    home: Scaffold(
      body: PlayerScreen(
        playerId: playerId,
        onBack: onBack,
        onSave: onSave,
        onInviteToApp: onInviteToApp,
        onPrivacyTap: onPrivacyTap,
        onChangePhoto: onChangePhoto,
      ),
    ),
  );

  final c = container ?? ProviderContainer(overrides: [dbOverride(targetDb)]);
  if (container == null) {
    addTearDown(c.dispose);
  }
  return UncontrolledProviderScope(container: c, child: app);
}

void _setMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(420, 920);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  setUp(() async {
    currentTestDb = memoryDb();
    await seedEduardo(currentTestDb);
  });

  tearDown(() async {
    await currentTestDb.close();
  });

  group('PlayerScreen', () {
    testWidgets('renderiza estado inicial fiel ao protótipo Jogador-v2', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createPlayerTestApp());
      await tester.pumpAndSettle();

      // Header
      expect(find.text(ptL10n.playerKickerGuest), findsOneWidget);
      expect(find.text('EDU'), findsOneWidget);

      // Avatar inicial e botão de foto
      expect(find.text('ED'), findsOneWidget);
      expect(find.byIcon(Icons.camera_alt_rounded), findsOneWidget);

      // Campos de identificação
      expect(find.text(ptL10n.playerNameLabel), findsOneWidget);
      expect(find.text('Eduardo'), findsOneWidget);
      expect(find.text(ptL10n.playerNicknameLabel), findsOneWidget);
      expect(find.text('Edu'), findsOneWidget);

      // Tipo e banner de convidado
      expect(find.text(ptL10n.playerTypeSection), findsOneWidget);
      expect(find.text(ptL10n.playerTypeApp), findsOneWidget);
      expect(find.text(ptL10n.playerTypeGuest), findsOneWidget);
      expect(find.text(ptL10n.playerGuestNotice), findsOneWidget);
      expect(find.text(ptL10n.playerInviteToApp), findsOneWidget);

      // Posição preferida e mão
      expect(find.text(ptL10n.playerPreferredPositionSection), findsOneWidget);
      expect(find.text(ptL10n.playerPositionSetter), findsOneWidget);
      expect(find.text(ptL10n.playerPositionOutside), findsOneWidget);
      expect(find.text(ptL10n.playerPositionLibero), findsOneWidget);
      expect(find.text(ptL10n.playerHandRight), findsOneWidget);
      expect(find.text(ptL10n.playerHandLeft), findsOneWidget);

      // Fundamentos e scouts
      expect(find.text(ptL10n.playerSkillsSection), findsOneWidget);
      expect(find.text(ptL10n.playerScoutHint), findsOneWidget);
      expect(find.text(ptL10n.playerSkillServe), findsOneWidget);
      expect(find.text(ptL10n.playerSkillReception), findsOneWidget);
      expect(find.text(ptL10n.playerSkillSet), findsOneWidget);
      expect(find.text(ptL10n.playerSkillAttack), findsOneWidget);
      expect(find.text(ptL10n.playerSkillBlock), findsOneWidget);
      expect(find.text(ptL10n.playerSkillDig), findsOneWidget);
      expect(find.text('(3,2)'), findsOneWidget);
      expect(find.text('(3,8)'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
      expect(find.text('(2,9)'), findsOneWidget);
      expect(find.text('(2,1)'), findsOneWidget);
      expect(find.text('(3,6)'), findsOneWidget);
      expect(find.text(ptL10n.playerSkillsFootnote), findsOneWidget);

      // Card de privacidade
      expect(find.text(ptL10n.playerPrivacyTitle), findsOneWidget);
      expect(find.text(ptL10n.playerPrivacySubtitle), findsOneWidget);
      expect(find.text(ptL10n.playerPrivacyAction), findsOneWidget);

      // Botão Salvar inicial
      expect(find.text(ptL10n.playerSave), findsOneWidget);
    });

    testWidgets(
      'alternar tipo de jogador atualiza kicker e aviso de convidado',
      (tester) async {
        _setMobileViewport(tester);
        await tester.pumpWidget(createPlayerTestApp());
        await tester.pumpAndSettle();

        // Inicialmente é convidado
        expect(find.text(ptL10n.playerKickerGuest), findsOneWidget);
        expect(find.text(ptL10n.playerGuestNotice), findsOneWidget);
        expect(find.text(ptL10n.playerInviteToApp), findsOneWidget);

        // Muda para 'Tem o app'
        final appOption = find.text(ptL10n.playerTypeApp);
        await tester.ensureVisible(appOption);
        await tester.tap(appOption);
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.playerKickerMember), findsOneWidget);
        expect(find.text(ptL10n.playerGuestNotice), findsNothing);
        expect(find.text(ptL10n.playerInviteToApp), findsNothing);

        // Retorna para convidado
        final guestOption = find.text(ptL10n.playerTypeGuest);
        await tester.ensureVisible(guestOption);
        await tester.tap(guestOption);
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.playerKickerGuest), findsOneWidget);
        expect(find.text(ptL10n.playerGuestNotice), findsOneWidget);
        expect(find.text(ptL10n.playerInviteToApp), findsOneWidget);
      },
    );

    testWidgets('editar apelido e nome atualiza heading e iniciais do avatar', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createPlayerTestApp());
      await tester.pumpAndSettle();

      // Digita novo apelido no TextField
      final nicknameFinder = find.widgetWithText(TextField, 'Edu');
      await tester.ensureVisible(nicknameFinder);
      await tester.enterText(nicknameFinder, 'Dudu');
      await tester.pumpAndSettle();

      expect(find.text('DUDU'), findsOneWidget);
      expect(find.text('DU'), findsOneWidget); // Iniciais do avatar
    });

    testWidgets('selecionar posição preferida e mão dominante', (tester) async {
      _setMobileViewport(tester);
      final container = ProviderContainer(
        overrides: [dbOverride(currentTestDb)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(createPlayerTestApp(container: container));
      await tester.pumpAndSettle();

      // Troca para Levantador
      final setterFinder = find.text(ptL10n.playerPositionSetter);
      await tester.ensureVisible(setterFinder);
      await tester.tap(setterFinder);
      await tester.pumpAndSettle();
      expect(
        container.read(playerControllerProvider).position,
        PlayerPosition.setter,
      );

      // Troca para Canhoto
      final leftHandFinder = find.text(ptL10n.playerHandLeft);
      await tester.ensureVisible(leftHandFinder);
      await tester.tap(leftHandFinder);
      await tester.pumpAndSettle();
      expect(
        container.read(playerControllerProvider).dominantHand,
        DominantHand.left,
      );
    });

    testWidgets('alterar nota de fundamento atualiza o estado', (tester) async {
      _setMobileViewport(tester);
      final container = ProviderContainer(
        overrides: [dbOverride(currentTestDb)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(createPlayerTestApp(container: container));
      await tester.pumpAndSettle();

      // Saque começa com nota 3. Vamos clicar na nota 5 de Saque.
      final saqueDot5Finder = find.byKey(const ValueKey('skill_serve_5'));
      await tester.ensureVisible(saqueDot5Finder);
      await tester.tap(saqueDot5Finder);
      await tester.pumpAndSettle();

      expect(container.read(playerControllerProvider).ratings[Skill.serve], 5);
    });

    testWidgets('fluxo de salvar: exibe Salvo ✓ e volta a SALVAR ao editar', (
      tester,
    ) async {
      _setMobileViewport(tester);
      var saveCalled = false;
      await tester.pumpWidget(
        createPlayerTestApp(onSave: () => saveCalled = true),
      );
      await tester.pumpAndSettle();

      final saveButton = find.text(ptL10n.playerSave);
      expect(saveButton, findsOneWidget);
      expect(find.text(ptL10n.playerSaved), findsNothing);

      // Clica em Salvar (está na bottom bar fixa)
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(saveCalled, isTrue);
      expect(find.text(ptL10n.playerSaved), findsOneWidget);
      expect(find.text(ptL10n.playerSave), findsNothing);

      // Ao alterar qualquer opção (ex.: mudar posição), estado salvo reseta
      final middleFinder = find.text(ptL10n.playerPositionMiddle);
      await tester.ensureVisible(middleFinder);
      await tester.tap(middleFinder);
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.playerSave), findsOneWidget);
      expect(find.text(ptL10n.playerSaved), findsNothing);
    });

    testWidgets('aciona callbacks de navegação e ações', (tester) async {
      _setMobileViewport(tester);
      var backCalled = false;
      var inviteCalled = false;
      var privacyCalled = false;
      var photoCalled = false;

      await tester.pumpWidget(
        createPlayerTestApp(
          onBack: () => backCalled = true,
          onInviteToApp: () => inviteCalled = true,
          onPrivacyTap: () => privacyCalled = true,
          onChangePhoto: () => photoCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      // Botão voltar
      final backFinder = find.bySemanticsLabel(ptL10n.playerBack);
      await tester.tap(backFinder);
      await tester.pumpAndSettle();
      expect(backCalled, isTrue);

      // Botão convidar para o app
      final inviteFinder = find.text(ptL10n.playerInviteToApp);
      await tester.ensureVisible(inviteFinder);
      await tester.tap(inviteFinder);
      await tester.pumpAndSettle();
      expect(inviteCalled, isTrue);

      // Card de privacidade
      final privacyFinder = find.text(ptL10n.playerPrivacyTitle);
      await tester.ensureVisible(privacyFinder);
      await tester.tap(privacyFinder);
      await tester.pumpAndSettle();
      expect(privacyCalled, isTrue);

      // Botão trocar foto
      final photoFinder = find.bySemanticsLabel(ptL10n.playerChangePhoto);
      await tester.ensureVisible(photoFinder);
      await tester.tap(photoFinder);
      await tester.pumpAndSettle();
      expect(photoCalled, isTrue);
    });

    testWidgets('renderiza corretamente no Modo Sol sem exceções', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createPlayerTestApp(colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text('EDU'), findsOneWidget);
      expect(find.text(ptL10n.playerSave), findsOneWidget);
      expect(find.text(ptL10n.playerGuestNotice), findsOneWidget);
    });

    testWidgets('com banco vazio exibe estado vazio com link para turmaSetup', (
      tester,
    ) async {
      _setMobileViewport(tester);
      final emptyDb = memoryDb();
      addTearDown(emptyDb.close);

      await tester.pumpWidget(createPlayerTestApp(db: emptyDb));
      await tester.pumpAndSettle();

      expect(find.byType(UnderConstruction), findsOneWidget);
      expect(find.text(ptL10n.playerEmptyTitle.toUpperCase()), findsOneWidget);
      expect(find.text(ptL10n.playerEmptyAction), findsOneWidget);
    });

    testWidgets(
      'gravação de notas e posição persiste no banco e recarrega em novo ProviderScope',
      (tester) async {
        _setMobileViewport(tester);
        final db = memoryDb();
        addTearDown(db.close);
        await seedEduardo(db);

        // 1. Abre no primeiro ProviderScope
        await tester.pumpWidget(createPlayerTestApp(db: db));
        await tester.pumpAndSettle();

        // 2. Altera a posição para Levantador
        final setterFinder = find.text(ptL10n.playerPositionSetter);
        await tester.ensureVisible(setterFinder);
        await tester.tap(setterFinder);
        await tester.pumpAndSettle();

        // 3. Altera a nota de Saque para 5
        final saqueDot5 = find.byKey(const ValueKey('skill_serve_5'));
        await tester.ensureVisible(saqueDot5);
        await tester.tap(saqueDot5);
        await tester.pumpAndSettle();

        // 4. Clica em salvar
        final saveBtn = find.text(ptL10n.playerSave);
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();
        expect(find.text(ptL10n.playerSaved), findsOneWidget);

        // 5. Recria o ProviderScope com o MESMO banco
        await tester.pumpWidget(Container());
        await tester.pumpAndSettle();

        await tester.pumpWidget(createPlayerTestApp(db: db));
        await tester.pumpAndSettle();

        // 6. Confirma que os dados persistidos continuam na tela
        expect(find.text('EDU'), findsOneWidget);
        // O jogador no banco agora tem posição setter e saque 5
        final playerInDb = await PlayerRepository(db).getPlayer('p-edu');
        expect(playerInDb, isNotNull);
        expect(playerInDb!.posicao, equals(PlayerPosition.setter.name));
        final ratings = PlayerRepository.parseRatings(playerInDb.notas);
        expect(ratings[Skill.serve], equals(5));
      },
    );

    testWidgets(
      'elenco: busca, cadastro de novo atleta, troca de ativo e exclusão em 2 toques',
      (tester) async {
        _setMobileViewport(tester);
        final db = memoryDb();
        addTearDown(db.close);
        await seedEduardo(db);
        await PlayerRepository(db).createPlayer(
          PlayersCompanion.insert(
            id: 'p-bruno',
            nome: 'Bruno',
            apelido: const Value('Bruno'),
            posicao: 'setter',
            mao: 'right',
            convidado: const Value(false),
            elo: const Value(1250.0),
          ),
        );

        await tester.pumpWidget(createPlayerTestApp(db: db));
        await tester.pumpAndSettle();

        // Abre sheet do elenco pelo botão do cabeçalho
        await tester.tap(find.byKey(const Key('player_open_roster_btn')));
        await tester.pumpAndSettle();

        expect(
          find.text(ptL10n.playerRosterTitle.toUpperCase()),
          findsOneWidget,
        );
        expect(find.byKey(const Key('player_delete_p-bruno')), findsOneWidget);

        // Cadastra novo atleta "Mariana" como convidada
        await tester.tap(find.byKey(const Key('player_roster_add_toggle')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('player_roster_add_name')),
          'Mariana',
        );
        await tester.tap(find.byKey(const Key('player_roster_add_submit')));
        await tester.pumpAndSettle();

        // Busca por Mariana e seleciona
        await tester.enterText(
          find.byKey(const Key('player_roster_search')),
          'Mari',
        );
        await tester.pumpAndSettle();
        expect(find.text('Mariana'), findsWidgets);
        expect(find.byKey(const Key('player_delete_p-bruno')), findsNothing);

        // Limpa busca e exclui Bruno em 2 toques
        await tester.enterText(
          find.byKey(const Key('player_roster_search')),
          '',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('player_delete_p-bruno')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const Key('player_delete_confirm_p-bruno')),
        );
        await tester.pumpAndSettle();

        expect(await PlayerRepository(db).getPlayer('p-bruno'), isNull);
        expect(find.byKey(const Key('player_delete_p-bruno')), findsNothing);

        // Toca em Mariana para editar no perfil
        await tester.tap(find.text('Mariana').last);
        await tester.pumpAndSettle();
        expect(find.text('MARIANA'), findsOneWidget);
      },
    );
  });
}
