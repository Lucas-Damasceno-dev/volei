import '../../helpers/l10n.dart';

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
    locale: testLocale,
    localizationsDelegates: testDelegates,
    supportedLocales: testSupportedLocales,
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
      final container = ProviderContainer();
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
  });
}
