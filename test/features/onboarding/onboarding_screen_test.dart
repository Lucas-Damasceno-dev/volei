import '../../helpers/l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/features/onboarding/onboarding.dart';

Widget _buildTestApp({
  VoleiColors colors = VoleiColors.night,
  VoidCallback? onDone,
  ValueChanged<OnboardingUseMode>? onDoneWithMode,
  VoidCallback? onBack,
}) {
  return ProviderScope(
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home: Scaffold(
        body: OnboardingScreen(
          onDone: onDone,
          onDoneWithMode: onDoneWithMode,
          onBack: onBack,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('renderiza passo 0 (apresentação) com elementos do protótipo', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Cabeçalho e progresso
    expect(find.bySemanticsLabel('Passo 1 de 3'), findsOneWidget);
    expect(find.text(ptL10n.onboardingBack), findsNothing);

    // Conteúdo do passo 0
    expect(find.text(ptL10n.onboardingHeroTitle), findsOneWidget);
    expect(find.text(ptL10n.onboardingFeature1Num), findsOneWidget);
    expect(find.text(ptL10n.onboardingFeature1Text), findsOneWidget);
    expect(find.text(ptL10n.onboardingFeature2Num), findsOneWidget);
    expect(find.text(ptL10n.onboardingFeature2Text), findsOneWidget);
    expect(find.text(ptL10n.onboardingFeature3Num), findsOneWidget);
    expect(find.text(ptL10n.onboardingFeature3Text), findsOneWidget);

    // Botão de ação e aviso
    expect(find.text(ptL10n.onboardingBtnStart), findsOneWidget);
    expect(find.text(ptL10n.onboardingDisclaimer), findsOneWidget);
  });

  testWidgets('avalia avanço do passo 0 para o passo 1 ao tocar em COMEÇAR', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text(ptL10n.onboardingBtnStart));
    await tester.pumpAndSettle();

    // Agora estamos no passo 1
    expect(find.bySemanticsLabel('Passo 2 de 3'), findsOneWidget);
    expect(find.text(ptL10n.onboardingBack), findsOneWidget);
    expect(find.text(ptL10n.onboardingUseTitle), findsOneWidget);
    expect(find.text(ptL10n.onboardingUseSubtitle), findsOneWidget);

    // 3 opções presentes
    expect(find.text(ptL10n.onboardingUseCreateTitle), findsOneWidget);
    expect(find.text(ptL10n.onboardingUseJoinTitle), findsOneWidget);
    expect(find.text(ptL10n.onboardingUseSoloTitle), findsOneWidget);

    // Campo de código não deve estar visível por padrão
    expect(find.text(ptL10n.onboardingInviteCodeLabel), findsNothing);
    expect(find.text(ptL10n.onboardingBtnContinue), findsOneWidget);
  });

  testWidgets('botão Voltar no passo 1 retorna para o passo 0', (tester) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Avança para passo 1
    await tester.tap(find.text(ptL10n.onboardingBtnStart));
    await tester.pumpAndSettle();
    expect(find.text(ptL10n.onboardingUseTitle), findsOneWidget);

    // Toca em voltar
    await tester.tap(find.text(ptL10n.onboardingBack));
    await tester.pumpAndSettle();

    // Retornou ao passo 0
    expect(find.text(ptL10n.onboardingHeroTitle), findsOneWidget);
    expect(find.bySemanticsLabel('Passo 1 de 3'), findsOneWidget);
  });

  testWidgets('selecionar Entrar com convite exibe campo e aceita digitação', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Avança para passo 1
    await tester.tap(find.text(ptL10n.onboardingBtnStart));
    await tester.pumpAndSettle();

    // Seleciona "Entrar com convite"
    await tester.tap(find.text(ptL10n.onboardingUseJoinTitle));
    await tester.pumpAndSettle();

    // Deve exibir o campo de código de convite
    expect(find.text(ptL10n.onboardingInviteCodeLabel), findsOneWidget);
    final fieldFinder = find.byType(TextField);
    expect(fieldFinder, findsOneWidget);

    // Digita no campo
    await tester.enterText(fieldFinder, 'VQ-99AA');
    await tester.pumpAndSettle();

    expect(find.text('VQ-99AA'), findsOneWidget);

    // Seleciona outra opção e o campo desaparece
    await tester.tap(find.text(ptL10n.onboardingUseSoloTitle));
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.onboardingInviteCodeLabel), findsNothing);
  });

  testWidgets('avanço para passo 2 exibe permissões e interage com botões', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Passo 0 -> Passo 1
    await tester.tap(find.text(ptL10n.onboardingBtnStart));
    await tester.pumpAndSettle();

    // Passo 1 -> Passo 2
    await tester.tap(find.text(ptL10n.onboardingBtnContinue));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Passo 3 de 3'), findsOneWidget);
    expect(find.text(ptL10n.onboardingPermsTitle), findsOneWidget);
    expect(find.text(ptL10n.onboardingPermsSubtitle), findsOneWidget);
    expect(find.text(ptL10n.onboardingPermNotifTitle), findsOneWidget);
    expect(find.text(ptL10n.onboardingPermMicTitle), findsOneWidget);
    expect(find.text(ptL10n.onboardingBtnDone), findsOneWidget);

    // Dois botões "Permitir" e dois "Agora não"
    expect(find.text(ptL10n.onboardingBtnAllow), findsNWidgets(2));
    expect(find.text(ptL10n.onboardingBtnLater), findsNWidgets(2));

    // Permite notificações
    await tester.tap(find.text(ptL10n.onboardingBtnAllow).first);
    await tester.pumpAndSettle();

    // Notificações virou "Permitido ✓", microfone ainda "Permitir"
    expect(find.text(ptL10n.onboardingBtnAllowed), findsOneWidget);
    expect(find.text(ptL10n.onboardingBtnAllow), findsOneWidget);

    // Clica em "Agora não" no microfone
    await tester.tap(find.text(ptL10n.onboardingBtnLater).last);
    await tester.pumpAndSettle();

    // Mantém estado
    expect(find.text(ptL10n.onboardingBtnAllowed), findsOneWidget);
  });

  testWidgets('tocar em TUDO PRONTO dispara callback onDone', (tester) async {
    var doneCalled = false;

    await tester.pumpWidget(
      _buildTestApp(
        onDone: () {
          doneCalled = true;
        },
      ),
    );
    await tester.pumpAndSettle();

    // Passo 0 -> 1 -> 2
    await tester.tap(find.text(ptL10n.onboardingBtnStart));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ptL10n.onboardingBtnContinue));
    await tester.pumpAndSettle();

    // Toca em TUDO PRONTO
    await tester.tap(find.text(ptL10n.onboardingBtnDone));
    await tester.pumpAndSettle();

    expect(doneCalled, isTrue);
  });

  testWidgets(
    'tocar em TUDO PRONTO dispara callback onDoneWithMode com o modo selecionado',
    (tester) async {
      OnboardingUseMode? capturedMode;

      await tester.pumpWidget(
        _buildTestApp(
          onDoneWithMode: (mode) {
            capturedMode = mode;
          },
        ),
      );
      await tester.pumpAndSettle();

      // Passo 0 -> 1 -> 2
      await tester.tap(find.text(ptL10n.onboardingBtnStart));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ptL10n.onboardingBtnContinue));
      await tester.pumpAndSettle();

      // Toca em TUDO PRONTO
      await tester.tap(find.text(ptL10n.onboardingBtnDone));
      await tester.pumpAndSettle();

      expect(capturedMode, equals(OnboardingUseMode.create));
    },
  );

  testWidgets('renderiza perfeitamente no Modo Sol (VoleiColors.sun)', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp(colors: VoleiColors.sun));
    await tester.pumpAndSettle();

    expect(find.text(ptL10n.onboardingHeroTitle), findsOneWidget);

    // Passo 1 no Modo Sol
    await tester.tap(find.text(ptL10n.onboardingBtnStart));
    await tester.pumpAndSettle();
    expect(find.text(ptL10n.onboardingUseTitle), findsOneWidget);

    // Passo 2 no Modo Sol
    await tester.tap(find.text(ptL10n.onboardingBtnContinue));
    await tester.pumpAndSettle();
    expect(find.text(ptL10n.onboardingPermsTitle), findsOneWidget);
  });

  testWidgets('verifica altura mínima dos alvos de toque (>= 44px)', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Botão COMEÇAR (56px)
    final startButton = find.ancestor(
      of: find.text(ptL10n.onboardingBtnStart),
      matching: find.byType(Material),
    );
    expect(
      tester.getSize(startButton.first).height,
      greaterThanOrEqualTo(44.0),
    );

    // Passo 1
    await tester.tap(find.text(ptL10n.onboardingBtnStart));
    await tester.pumpAndSettle();

    // Botão Voltar (>= 44px)
    final backFinder = find.ancestor(
      of: find.text(ptL10n.onboardingBack),
      matching: find.byType(Container),
    );
    expect(tester.getSize(backFinder.first).height, greaterThanOrEqualTo(44.0));

    // Cards de opção de uso (>= 44px, protótipo usa min-height 76px)
    final optionCards = find.ancestor(
      of: find.text(ptL10n.onboardingUseCreateTitle),
      matching: find.byType(Material),
    );
    expect(
      tester.getSize(optionCards.first).height,
      greaterThanOrEqualTo(44.0),
    );

    // Botão CONTINUAR (56px)
    final continueButton = find.ancestor(
      of: find.text(ptL10n.onboardingBtnContinue),
      matching: find.byType(Material),
    );
    expect(
      tester.getSize(continueButton.first).height,
      greaterThanOrEqualTo(44.0),
    );

    // Passo 2
    await tester.tap(find.text(ptL10n.onboardingBtnContinue));
    await tester.pumpAndSettle();

    // Botões Permitir e Agora não (>= 44px)
    final allowButtons = find.ancestor(
      of: find.text(ptL10n.onboardingBtnAllow),
      matching: find.byType(Material),
    );
    expect(
      tester.getSize(allowButtons.first).height,
      greaterThanOrEqualTo(44.0),
    );

    final laterButtons = find.ancestor(
      of: find.text(ptL10n.onboardingBtnLater),
      matching: find.byType(Material),
    );
    expect(
      tester.getSize(laterButtons.first).height,
      greaterThanOrEqualTo(44.0),
    );

    // Botão TUDO PRONTO (56px)
    final doneButton = find.ancestor(
      of: find.text(ptL10n.onboardingBtnDone),
      matching: find.byType(Material),
    );
    expect(tester.getSize(doneButton.first).height, greaterThanOrEqualTo(44.0));
  });

  testWidgets(
    'controller reset restaura todos os campos aos valores iniciais',
    (tester) async {
      late WidgetRef capturedRef;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: testLocale,
            localizationsDelegates: testDelegates,
            supportedLocales: testSupportedLocales,
            theme: buildTheme(VoleiColors.night),
            home: Consumer(
              builder: (context, ref, _) {
                capturedRef = ref;
                return const Scaffold(body: OnboardingScreen());
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final notifier = capturedRef.read(onboardingControllerProvider.notifier);

      // Modifica o estado
      notifier.setStep(2);
      notifier.selectUse(OnboardingUseMode.join);
      notifier.setInviteCode('ABC-123');
      notifier.setPermission('notif', true);
      notifier.setPermission('mic', false);
      await tester.pumpAndSettle();

      var state = capturedRef.read(onboardingControllerProvider);
      expect(state.step, equals(2));
      expect(state.use, equals(OnboardingUseMode.join));
      expect(state.inviteCode, equals('ABC-123'));
      expect(state.notifAllowed, isTrue);
      expect(state.micAllowed, isFalse);

      // Reseta
      notifier.reset();
      await tester.pumpAndSettle();

      state = capturedRef.read(onboardingControllerProvider);
      expect(state.step, equals(0));
      expect(state.use, equals(OnboardingUseMode.create));
      expect(state.inviteCode, isEmpty);
      expect(state.notifAllowed, isNull);
      expect(state.micAllowed, isNull);
    },
  );
}
