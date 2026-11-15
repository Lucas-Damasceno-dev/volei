import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/core/rating/rating.dart';
import 'package:volei/features/player/player.dart';

Widget createPlayerTestApp({
  VoleiColors colors = VoleiColors.night,
  ProviderContainer? container,
  VoidCallback? onBack,
  VoidCallback? onSave,
  VoidCallback? onInviteToApp,
  VoidCallback? onPrivacyTap,
  VoidCallback? onChangePhoto,
}) {
  final app = MaterialApp(
    theme: buildTheme(colors),
    home: Scaffold(
      body: PlayerScreen(
        onBack: onBack,
        onSave: onSave,
        onInviteToApp: onInviteToApp,
        onPrivacyTap: onPrivacyTap,
        onChangePhoto: onChangePhoto,
      ),
    ),
  );

  if (container != null) {
    return UncontrolledProviderScope(container: container, child: app);
  }
  return ProviderScope(child: app);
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
  group('PlayerScreen', () {
    testWidgets('renderiza estado inicial fiel ao protótipo Jogador-v2', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createPlayerTestApp());
      await tester.pumpAndSettle();

      // Header
      expect(find.text(PlayerStrings.kickerGuest), findsOneWidget);
      expect(find.text('EDU'), findsOneWidget);

      // Avatar inicial e botão de foto
      expect(find.text('ED'), findsOneWidget);
      expect(find.byIcon(Icons.camera_alt_rounded), findsOneWidget);

      // Campos de identificação
      expect(find.text(PlayerStrings.nameLabel), findsOneWidget);
      expect(find.text('Eduardo'), findsOneWidget);
      expect(find.text(PlayerStrings.nicknameLabel), findsOneWidget);
      expect(find.text('Edu'), findsOneWidget);

      // Tipo e banner de convidado
      expect(find.text(PlayerStrings.typeSection), findsOneWidget);
      expect(find.text(PlayerStrings.typeApp), findsOneWidget);
      expect(find.text(PlayerStrings.typeGuest), findsOneWidget);
      expect(find.text(PlayerStrings.guestNotice), findsOneWidget);
      expect(find.text(PlayerStrings.inviteToApp), findsOneWidget);

      // Posição preferida e mão
      expect(find.text(PlayerStrings.preferredPositionSection), findsOneWidget);
      expect(find.text(PlayerStrings.positionSetter), findsOneWidget);
      expect(find.text(PlayerStrings.positionOutside), findsOneWidget);
      expect(find.text(PlayerStrings.positionLibero), findsOneWidget);
      expect(find.text(PlayerStrings.handRight), findsOneWidget);
      expect(find.text(PlayerStrings.handLeft), findsOneWidget);

      // Fundamentos e scouts
      expect(find.text(PlayerStrings.skillsSection), findsOneWidget);
      expect(find.text(PlayerStrings.scoutHint), findsOneWidget);
      expect(find.text(PlayerStrings.skillServe), findsOneWidget);
      expect(find.text(PlayerStrings.skillReception), findsOneWidget);
      expect(find.text(PlayerStrings.skillSet), findsOneWidget);
      expect(find.text(PlayerStrings.skillAttack), findsOneWidget);
      expect(find.text(PlayerStrings.skillBlock), findsOneWidget);
      expect(find.text(PlayerStrings.skillDig), findsOneWidget);
      expect(find.text('(3,2)'), findsOneWidget);
      expect(find.text('(3,8)'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
      expect(find.text('(2,9)'), findsOneWidget);
      expect(find.text('(2,1)'), findsOneWidget);
      expect(find.text('(3,6)'), findsOneWidget);
      expect(find.text(PlayerStrings.skillsFootnote), findsOneWidget);

      // Card de privacidade
      expect(find.text(PlayerStrings.privacyTitle), findsOneWidget);
      expect(find.text(PlayerStrings.privacySubtitle), findsOneWidget);
      expect(find.text(PlayerStrings.privacyAction), findsOneWidget);

      // Botão Salvar inicial
      expect(find.text(PlayerStrings.save), findsOneWidget);
    });

    testWidgets(
      'alternar tipo de jogador atualiza kicker e aviso de convidado',
      (tester) async {
        _setMobileViewport(tester);
        await tester.pumpWidget(createPlayerTestApp());
        await tester.pumpAndSettle();

        // Inicialmente é convidado
        expect(find.text(PlayerStrings.kickerGuest), findsOneWidget);
        expect(find.text(PlayerStrings.guestNotice), findsOneWidget);
        expect(find.text(PlayerStrings.inviteToApp), findsOneWidget);

        // Muda para 'Tem o app'
        final appOption = find.text(PlayerStrings.typeApp);
        await tester.ensureVisible(appOption);
        await tester.tap(appOption);
        await tester.pumpAndSettle();

        expect(find.text(PlayerStrings.kickerMember), findsOneWidget);
        expect(find.text(PlayerStrings.guestNotice), findsNothing);
        expect(find.text(PlayerStrings.inviteToApp), findsNothing);

        // Retorna para convidado
        final guestOption = find.text(PlayerStrings.typeGuest);
        await tester.ensureVisible(guestOption);
        await tester.tap(guestOption);
        await tester.pumpAndSettle();

        expect(find.text(PlayerStrings.kickerGuest), findsOneWidget);
        expect(find.text(PlayerStrings.guestNotice), findsOneWidget);
        expect(find.text(PlayerStrings.inviteToApp), findsOneWidget);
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
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(createPlayerTestApp(container: container));
      await tester.pumpAndSettle();

      // Troca para Levantador
      final setterFinder = find.text(PlayerStrings.positionSetter);
      await tester.ensureVisible(setterFinder);
      await tester.tap(setterFinder);
      await tester.pumpAndSettle();
      expect(
        container.read(playerControllerProvider).position,
        PlayerPosition.setter,
      );

      // Troca para Canhoto
      final leftHandFinder = find.text(PlayerStrings.handLeft);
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
      final container = ProviderContainer();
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

      final saveButton = find.text(PlayerStrings.save);
      expect(saveButton, findsOneWidget);
      expect(find.text(PlayerStrings.saved), findsNothing);

      // Clica em Salvar (está na bottom bar fixa)
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(saveCalled, isTrue);
      expect(find.text(PlayerStrings.saved), findsOneWidget);
      expect(find.text(PlayerStrings.save), findsNothing);

      // Ao alterar qualquer opção (ex.: mudar posição), estado salvo reseta
      final middleFinder = find.text(PlayerStrings.positionMiddle);
      await tester.ensureVisible(middleFinder);
      await tester.tap(middleFinder);
      await tester.pumpAndSettle();

      expect(find.text(PlayerStrings.save), findsOneWidget);
      expect(find.text(PlayerStrings.saved), findsNothing);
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
      final backFinder = find.bySemanticsLabel(PlayerStrings.back);
      await tester.tap(backFinder);
      await tester.pumpAndSettle();
      expect(backCalled, isTrue);

      // Botão convidar para o app
      final inviteFinder = find.text(PlayerStrings.inviteToApp);
      await tester.ensureVisible(inviteFinder);
      await tester.tap(inviteFinder);
      await tester.pumpAndSettle();
      expect(inviteCalled, isTrue);

      // Card de privacidade
      final privacyFinder = find.text(PlayerStrings.privacyTitle);
      await tester.ensureVisible(privacyFinder);
      await tester.tap(privacyFinder);
      await tester.pumpAndSettle();
      expect(privacyCalled, isTrue);

      // Botão trocar foto
      final photoFinder = find.bySemanticsLabel(PlayerStrings.changePhoto);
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
      expect(find.text(PlayerStrings.save), findsOneWidget);
      expect(find.text(PlayerStrings.guestNotice), findsOneWidget);
    });
  });
}
