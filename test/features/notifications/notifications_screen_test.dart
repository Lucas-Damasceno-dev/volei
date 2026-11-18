import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/features/notifications/notifications.dart';

import '../../helpers/l10n.dart';

Widget createTestApp({
  VoleiColors colors = VoleiColors.night,
  Widget? home,
  List<NotificationItem>? initialItems,
  VoidCallback? onBack,
  VoidCallback? onOpenSettings,
  void Function(NotificationItem item)? onAction,
  void Function(NotificationItem item)? onNotificationTap,
}) {
  return ProviderScope(
    overrides: [
      notificationsInitialItemsProvider.overrideWithValue(
        initialItems ?? defaultNotifications,
      ),
    ],
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home:
          home ??
          Scaffold(
            body: NotificationsScreen(
              onBack: onBack,
              onOpenSettings: onOpenSettings,
              onAction: onAction,
              onNotificationTap: onNotificationTap,
            ),
          ),
    ),
  );
}

void _setMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(420, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  group('NotificationsScreen', () {
    testWidgets('renderiza estado inicial fiel ao protótipo com 3 não lidas', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Header
      expect(find.text('3 NÃO LIDAS'), findsOneWidget);
      expect(find.text('NOTIFICAÇÕES'), findsOneWidget);
      expect(find.text('Marcar lidas'), findsOneWidget);
      expect(find.bySemanticsLabel('Voltar'), findsOneWidget);

      // Filtros
      expect(find.text('Todas'), findsOneWidget);
      expect(find.text('Turma'), findsOneWidget);
      expect(find.text('Jogos'), findsOneWidget);
      expect(find.text('Sistema'), findsOneWidget);

      // Grupos
      expect(find.text('HOJE'), findsOneWidget);
      expect(find.text('ONTEM'), findsOneWidget);
      expect(find.text('ESTA SEMANA'), findsOneWidget);

      // Itens de hoje
      expect(find.text('Lista de qui 19/11 abriu'), findsOneWidget);
      expect(find.text('09:12'), findsOneWidget);
      expect(find.text('Confirmar presença'), findsOneWidget);

      expect(find.text('Você saiu da espera!'), findsOneWidget);
      expect(find.text('08:40'), findsOneWidget);

      expect(find.text('Feedback #1021 resolvido'), findsOneWidget);
      expect(find.text('07:05'), findsOneWidget);
      expect(find.text('Ver resposta'), findsOneWidget);

      // Itens de ontem e esta semana
      expect(find.text('Laranja venceu 4 seguidas'), findsOneWidget);
      expect(find.text('22:31'), findsOneWidget);
      expect(find.text('Ver sugestão'), findsOneWidget);

      expect(find.text('Novo treino: ter 17 · 19:00'), findsOneWidget);
      expect(find.text('18:02'), findsOneWidget);

      expect(find.text('Recorde da turma'), findsOneWidget);
      expect(find.text('seg'), findsOneWidget);

      // Marcadores de não lidas: exatamente 3
      expect(find.bySemanticsLabel('não lida'), findsNWidgets(3));

      // Link inferior
      expect(find.text('Escolher o que notificar →'), findsOneWidget);
    });

    testWidgets('botão Marcar lidas zera todas as pendências', (tester) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      expect(find.text('3 NÃO LIDAS'), findsOneWidget);
      expect(find.bySemanticsLabel('não lida'), findsNWidgets(3));

      await tester.tap(find.text('Marcar lidas'));
      await tester.pumpAndSettle();

      expect(find.text('TUDO LIDO'), findsOneWidget);
      expect(find.bySemanticsLabel('não lida'), findsNothing);
    });

    testWidgets(
      'filtro por categoria atualiza visibilidade dos grupos e itens',
      (tester) async {
        _setMobileViewport(tester);
        await tester.pumpWidget(createTestApp());
        await tester.pumpAndSettle();

        // Filtra por 'Turma'
        await tester.tap(find.text('Turma'));
        await tester.pumpAndSettle();

        expect(find.text('HOJE'), findsOneWidget);
        expect(find.text('ONTEM'), findsOneWidget);
        expect(find.text('ESTA SEMANA'), findsNothing);

        expect(find.text('Lista de qui 19/11 abriu'), findsOneWidget);
        expect(find.text('Você saiu da espera!'), findsOneWidget);
        expect(find.text('Novo treino: ter 17 · 19:00'), findsOneWidget);
        expect(find.text('Feedback #1021 resolvido'), findsNothing);
        expect(find.text('Laranja venceu 4 seguidas'), findsNothing);

        // Filtra por 'Jogos'
        await tester.tap(find.text('Jogos'));
        await tester.pumpAndSettle();

        expect(find.text('HOJE'), findsNothing);
        expect(find.text('ONTEM'), findsOneWidget);
        expect(find.text('ESTA SEMANA'), findsOneWidget);

        expect(find.text('Laranja venceu 4 seguidas'), findsOneWidget);
        expect(find.text('Recorde da turma'), findsOneWidget);
        expect(find.text('Lista de qui 19/11 abriu'), findsNothing);

        // Filtra por 'Sistema'
        await tester.tap(find.text('Sistema'));
        await tester.pumpAndSettle();

        expect(find.text('HOJE'), findsOneWidget);
        expect(find.text('ONTEM'), findsNothing);
        expect(find.text('ESTA SEMANA'), findsNothing);

        expect(find.text('Feedback #1021 resolvido'), findsOneWidget);
        expect(find.text('Recorde da turma'), findsNothing);

        // Volta para 'Todas'
        await tester.tap(find.text('Todas'));
        await tester.pumpAndSettle();

        expect(find.text('HOJE'), findsOneWidget);
        expect(find.text('ONTEM'), findsOneWidget);
        expect(find.text('ESTA SEMANA'), findsOneWidget);
        expect(find.text('Feedback #1021 resolvido'), findsOneWidget);
        expect(find.text('Recorde da turma'), findsOneWidget);
      },
    );

    testWidgets('estado vazio exibe mensagem quando não há itens no filtro', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(
        createTestApp(
          initialItems: const [
            NotificationItem(
              id: '99',
              group: NotificationGroup.today,
              category: NotificationCategory.sistema,
              glyph: '!',
              colorSelector: _testColorSelector,
              title: 'Aviso único',
              body: 'Mensagem do sistema',
              when: '10:00',
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Filtro turma deve ficar vazio
      await tester.tap(find.text('Turma'));
      await tester.pumpAndSettle();

      expect(find.text('Nada por aqui nesse filtro.'), findsOneWidget);
      expect(find.text('Aviso único'), findsNothing);
    });

    testWidgets(
      'ação inline atualiza para estado concluído e marca como lida',
      (tester) async {
        _setMobileViewport(tester);
        NotificationItem? actionItem;

        await tester.pumpWidget(
          createTestApp(
            onAction: (item) {
              actionItem = item;
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('3 NÃO LIDAS'), findsOneWidget);
        expect(find.text('Confirmar presença'), findsOneWidget);

        // Clica na ação da notificação 1
        await tester.tap(find.text('Confirmar presença'));
        await tester.pumpAndSettle();

        expect(find.text('Presença confirmada ✓'), findsOneWidget);
        expect(find.text('Confirmar presença'), findsNothing);
        expect(find.text('2 NÃO LIDAS'), findsOneWidget);
        expect(actionItem?.id, equals('1'));
      },
    );

    testWidgets('executar ação na notificação 3 muda para Aberto', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Ver resposta'), findsOneWidget);

      await tester.tap(find.text('Ver resposta'));
      await tester.pumpAndSettle();

      expect(find.text('Aberto'), findsOneWidget);
      expect(find.text('2 NÃO LIDAS'), findsOneWidget);
    });

    testWidgets('callback onBack é disparado ao tocar no botão voltar', (
      tester,
    ) async {
      _setMobileViewport(tester);
      var backCalled = false;
      await tester.pumpWidget(
        createTestApp(
          onBack: () {
            backCalled = true;
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Voltar'));
      await tester.pumpAndSettle();

      expect(backCalled, isTrue);
    });

    testWidgets(
      'callback onOpenSettings é disparado ao tocar no link inferior',
      (tester) async {
        _setMobileViewport(tester);
        var settingsCalled = false;
        await tester.pumpWidget(
          createTestApp(
            onOpenSettings: () {
              settingsCalled = true;
            },
          ),
        );
        await tester.pumpAndSettle();

        final linkFinder = find.text('Escolher o que notificar →');
        await tester.tap(linkFinder);
        await tester.pumpAndSettle();

        expect(settingsCalled, isTrue);
      },
    );

    testWidgets('callback onNotificationTap é disparado ao tocar no cartão', (
      tester,
    ) async {
      _setMobileViewport(tester);
      NotificationItem? tappedItem;
      await tester.pumpWidget(
        createTestApp(
          onNotificationTap: (item) {
            tappedItem = item;
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Você saiu da espera!'));
      await tester.pumpAndSettle();

      expect(tappedItem?.id, equals('2'));
    });

    testWidgets('renderiza no Modo Sol sem quebrar ou dar overflow', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp(colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text('3 NÃO LIDAS'), findsOneWidget);
      expect(find.text('NOTIFICAÇÕES'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('alvos de toque atendem a restrição mínima de 44 px', (
      tester,
    ) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Botão Voltar
      final backSize = tester.getSize(find.bySemanticsLabel('Voltar'));
      expect(backSize.width, greaterThanOrEqualTo(44));
      expect(backSize.height, greaterThanOrEqualTo(44));

      // Botão Marcar lidas
      final readAllFinder = find.ancestor(
        of: find.text('Marcar lidas'),
        matching: find.byType(Material),
      );
      final readAllSize = tester.getSize(readAllFinder.first);
      expect(readAllSize.height, greaterThanOrEqualTo(44));

      // Filtro chips
      final filterChip = find.ancestor(
        of: find.text('Todas'),
        matching: find.byType(Material),
      );
      final filterSize = tester.getSize(filterChip.first);
      expect(filterSize.height, greaterThanOrEqualTo(44));

      // Botão de ação
      final actionButton = find.ancestor(
        of: find.text('Confirmar presença'),
        matching: find.byType(Material),
      );
      final actionSize = tester.getSize(actionButton.first);
      expect(actionSize.height, greaterThanOrEqualTo(44));

      // Link inferior
      final linkFinder = find.ancestor(
        of: find.text('Escolher o que notificar →'),
        matching: find.byType(Material),
      );
      final linkSize = tester.getSize(linkFinder.first);
      expect(linkSize.height, greaterThanOrEqualTo(44));
    });
  });
}

Color _testColorSelector(VoleiColors c) => c.teamA;
