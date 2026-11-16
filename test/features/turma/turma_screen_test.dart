import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/features/turma/turma.dart';

import '../../helpers/l10n.dart';

Widget _buildTestApp({
  VoleiColors colors = VoleiColors.night,
  VoidCallback? onBuildTeams,
  VoidCallback? onSettings,
  VoidCallback? onAddGuest,
}) {
  return ProviderScope(
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home: Scaffold(
        body: TurmaScreen(
          onBuildTeams: onBuildTeams,
          onSettings: onSettings,
          onAddGuest: onAddGuest,
        ),
      ),
    ),
  );
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  VoleiColors colors = VoleiColors.night,
  VoidCallback? onBuildTeams,
  VoidCallback? onSettings,
  VoidCallback? onAddGuest,
}) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    _buildTestApp(
      colors: colors,
      onBuildTeams: onBuildTeams,
      onSettings: onSettings,
      onAddGuest: onAddGuest,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('TurmaScreen', () {
    testWidgets('renderiza tela inicial com layout e dados do protótipo', (
      tester,
    ) async {
      await _pumpScreen(tester);

      // Cabeçalho
      expect(find.text('VQ'), findsOneWidget);
      expect(find.text('VÔLEI DE QUINTA'), findsOneWidget);
      expect(find.text('22 membros · 9 fixos · você é admin'), findsOneWidget);
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);

      // Card de Informações e Regras
      expect(find.text('QUANDO'), findsOneWidget);
      expect(find.text('Toda quinta · 19:30–21:30'), findsOneWidget);
      expect(find.text('ONDE'), findsOneWidget);
      expect(find.text('Ginásio [LOCAL]'), findsOneWidget);
      expect(find.text('LISTA ABRE'), findsOneWidget);
      expect(find.text('48 h antes (ter 19:30)'), findsOneWidget);
      expect(find.text('VAGAS'), findsOneWidget);
      expect(find.text('18 + espera automática'), findsOneWidget);
      expect(
        find.text(
          'Membros fixos têm vaga garantida até 24 h antes; depois disso a vaga vai para a espera.',
        ),
        findsOneWidget,
      );

      // Card de Status
      expect(find.text('LISTA ABERTA'), findsOneWidget);
      expect(find.text('QUI 19 NOV'), findsOneWidget);
      expect(find.text('18'), findsWidgets);
      expect(find.text('/18'), findsOneWidget);
      expect(find.text('2 na espera'), findsOneWidget);

      // Botões de Ação
      expect(find.text('Entrar na espera'), findsOneWidget);
      expect(find.text('Montar times'), findsOneWidget);

      // Seção de Confirmados
      expect(find.text('CONFIRMADOS'), findsOneWidget);
      expect(find.text('+ convidado'), findsOneWidget);
      expect(find.text('Bruno'), findsOneWidget);
      expect(find.text('Rafael'), findsOneWidget);
      expect(find.text('Rui'), findsOneWidget);
      // 9 fixos com badge 'F'
      expect(find.text('F'), findsNWidgets(9));

      // Seção de Lista de Espera
      expect(
        find.text('LISTA DE ESPERA · SOBE SOZINHA QUANDO ABRE VAGA'),
        findsOneWidget,
      );
      expect(find.text('1º'), findsOneWidget);
      expect(find.text('Bia'), findsOneWidget);
      expect(find.text('2º'), findsOneWidget);
      expect(find.text('Davi'), findsOneWidget);

      // Próximas Datas
      expect(find.text('PRÓXIMAS DATAS'), findsOneWidget);
      expect(find.text('26/11'), findsOneWidget);
      expect(find.text('03/12'), findsOneWidget);
      expect(find.text('10/12'), findsOneWidget);
      expect(find.text('17/12'), findsOneWidget);
      expect(find.text('abre ter'), findsOneWidget);
      expect(find.text('cancelada'), findsOneWidget);
      expect(find.text('agendada'), findsNWidgets(2));
    });

    testWidgets('entrar na espera adiciona "Você" e atualiza status', (
      tester,
    ) async {
      await _pumpScreen(tester);

      await tester.tap(find.text('Entrar na espera'));
      await tester.pumpAndSettle();

      expect(find.text('Na espera'), findsOneWidget);
      expect(find.text('3 na espera'), findsOneWidget);
      expect(find.text('3º'), findsOneWidget);
      expect(find.text('Você'), findsOneWidget);
      expect(find.text('Lista cheia: você entrou na espera'), findsOneWidget);
    });

    testWidgets('desistência de confirmado promove o primeiro da espera', (
      tester,
    ) async {
      await _pumpScreen(tester);

      // Rui desiste tocando no seu chip
      await tester.ensureVisible(find.text('Rui'));
      await tester.tap(find.text('Rui'));
      await tester.pumpAndSettle();

      // Rui saiu dos confirmados
      expect(find.text('Rui'), findsNothing);

      // Bia foi promovida da espera para confirmados
      expect(find.text('Bia'), findsOneWidget);
      expect(find.text('1 na espera'), findsOneWidget);
      expect(find.text('1º'), findsOneWidget);
      expect(find.text('Davi'), findsOneWidget);

      // Nota informativa
      expect(
        find.text('Rui desistiu → Bia saiu da espera e foi avisado'),
        findsOneWidget,
      );
    });

    testWidgets(
      'promoção em cadeia da espera até promover "Você" para confirmados',
      (tester) async {
        await _pumpScreen(tester);

        // Usuário entra na espera
        await tester.tap(find.text('Entrar na espera'));
        await tester.pumpAndSettle();
        expect(find.text('Na espera'), findsOneWidget);

        // 1ª desistência: Rui -> Bia sobe
        await tester.ensureVisible(find.text('Rui'));
        await tester.tap(find.text('Rui'));
        await tester.pumpAndSettle();

        // 2ª desistência: Ana -> Davi sobe
        await tester.ensureVisible(find.text('Ana'));
        await tester.tap(find.text('Ana'));
        await tester.pumpAndSettle();

        // 3ª desistência: Pedro -> Você sobe!
        await tester.ensureVisible(find.text('Pedro'));
        await tester.tap(find.text('Pedro'));
        await tester.pumpAndSettle();

        // Agora "Você" está confirmado!
        expect(find.text('Vou ✓ (toque p/ sair)'), findsOneWidget);
        expect(
          find.text('Pedro desistiu → Você saiu da espera e foi avisado'),
          findsOneWidget,
        );
        expect(find.text('Ninguém na espera'), findsOneWidget);
      },
    );

    testWidgets(
      'usuário confirmado desiste tocando no botão ou no próprio chip',
      (tester) async {
        await _pumpScreen(tester);

        // Entra na espera e é promovido
        await tester.tap(find.text('Entrar na espera'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Rui'));
        await tester.tap(find.text('Rui'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Ana'));
        await tester.tap(find.text('Ana'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Pedro'));
        await tester.tap(find.text('Pedro'));
        await tester.pumpAndSettle();

        expect(find.text('Vou ✓ (toque p/ sair)'), findsOneWidget);

        // Agora toca para sair
        await tester.tap(find.text('Vou ✓ (toque p/ sair)'));
        await tester.pumpAndSettle();

        expect(find.text('Confirmar presença'), findsOneWidget);
        expect(find.text('Você saiu da lista'), findsOneWidget);
      },
    );

    testWidgets('tocar em uma data futura alterna o cancelamento da pelada', (
      tester,
    ) async {
      await _pumpScreen(tester);

      // Inicialmente 10/12 está cancelada
      expect(find.text('cancelada'), findsOneWidget);

      // Toca em 10/12 para reativar
      await tester.ensureVisible(find.text('10/12'));
      await tester.tap(find.text('10/12'));
      await tester.pumpAndSettle();

      // Agora não há nenhuma data cancelada
      expect(find.text('cancelada'), findsNothing);
      expect(find.text('agendada'), findsNWidgets(3));

      // Toca em 26/11 para cancelar
      await tester.ensureVisible(find.text('26/11'));
      await tester.tap(find.text('26/11'));
      await tester.pumpAndSettle();

      expect(find.text('cancelada'), findsOneWidget);
    });

    testWidgets('callbacks opcionais respondem a toques', (tester) async {
      var buildTeamsCalled = false;
      var settingsCalled = false;
      var addGuestCalled = false;

      await _pumpScreen(
        tester,
        onBuildTeams: () => buildTeamsCalled = true,
        onSettings: () => settingsCalled = true,
        onAddGuest: () => addGuestCalled = true,
      );

      await tester.tap(find.text('Montar times'));
      await tester.pumpAndSettle();
      expect(buildTeamsCalled, isTrue);

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(settingsCalled, isTrue);

      await tester.ensureVisible(find.text('+ convidado'));
      await tester.tap(find.text('+ convidado'));
      await tester.pumpAndSettle();
      expect(addGuestCalled, isTrue);
    });

    testWidgets('funciona no Modo Sol sem erros ou overflow', (tester) async {
      await _pumpScreen(tester, colors: VoleiColors.sun);

      expect(find.text('VÔLEI DE QUINTA'), findsOneWidget);
      expect(find.text('QUI 19 NOV'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
