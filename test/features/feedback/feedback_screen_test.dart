import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/feedback_repository.dart';
import 'package:volei/features/feedback/feedback.dart';

import '../../helpers/db.dart';
import '../../helpers/l10n.dart';

Widget _buildTestApp({
  required AppDatabase db,
  VoleiColors colors = VoleiColors.night,
  bool autoTimers = false,
  VoidCallback? onBack,
}) {
  return ProviderScope(
    overrides: [
      feedbackAutoTimersProvider.overrideWithValue(autoTimers),
      dbOverride(db),
    ],
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home: Scaffold(body: FeedbackScreen(onBack: onBack)),
    ),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  group('FeedbackScreen', () {
    testWidgets(
      '(a) renderiza tela inicial com banco vazio e exibe estado vazio útil em Meus Envios',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        await tester.pumpWidget(_buildTestApp(db: db));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 50));

        // Cabeçalho
        expect(find.text(ptL10n.feedbackKicker), findsOneWidget);
        expect(find.text(ptL10n.feedbackTitle), findsOneWidget);

        // Tipos de feedback
        expect(find.text(ptL10n.feedbackKindBug), findsOneWidget);
        expect(find.text(ptL10n.feedbackKindIdea), findsOneWidget);
        expect(find.text(ptL10n.feedbackKindPraise), findsOneWidget);
        expect(find.text(ptL10n.feedbackKindOther), findsOneWidget);

        // Prompt e placeholder inicial do tipo Bug
        expect(find.text(ptL10n.feedbackKindBugPrompt), findsOneWidget);
        expect(find.text(ptL10n.feedbackKindBugPlaceholder), findsOneWidget);

        // Anexos iniciais limpos
        expect(find.text(ptL10n.feedbackAttachmentsTitle), findsOneWidget);
        expect(find.text(ptL10n.feedbackAddImageText), findsOneWidget);
        expect(find.text(ptL10n.feedbackRecordAudio), findsOneWidget);

        // Informações do aparelho
        expect(find.text(ptL10n.feedbackIncludeDeviceInfo), findsOneWidget);
        expect(find.text(ptL10n.feedbackDeviceInfoSubtitle), findsOneWidget);

        // Botão de envio desabilitado inicialmente (sem texto/anexo)
        expect(
          find.text('Escreva, anexe uma imagem ou grave um áudio'),
          findsOneWidget,
        );

        // Histórico "MEUS ENVIOS" vazio mostra o estado vazio útil
        expect(find.text(ptL10n.feedbackMySubmissions), findsOneWidget);
        expect(find.text(ptL10n.feedbackEmptyTitle), findsOneWidget);
        expect(find.text(ptL10n.feedbackEmptyMessage), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      '(b) exibe feedbacks pré-existentes carregados do banco drift antes do pump',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        final repo = FeedbackRepository(db);
        await repo.submitFeedback(
          id: '1038',
          tipo: 'sug',
          texto: 'Poder escolher a cor dos times',
          images: const [],
          status: 'in_analysis',
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
        );
        await repo.submitFeedback(
          id: '1021',
          tipo: 'bug',
          texto: 'Placar não girou a rotação no side-out',
          images: const ['img1.png'],
          status: 'resolved',
          createdAt: DateTime.now().subtract(const Duration(days: 10)),
        );

        await tester.pumpWidget(_buildTestApp(db: db));
        await tester.pumpAndSettle();

        expect(find.text(ptL10n.feedbackMySubmissions), findsOneWidget);
        expect(find.text('Poder escolher a cor dos times'), findsOneWidget);
        expect(find.textContaining('#1038'), findsOneWidget);
        expect(find.text('em análise'), findsOneWidget);

        expect(
          find.text('Placar não girou a rotação no side-out'),
          findsOneWidget,
        );
        expect(find.textContaining('#1021'), findsOneWidget);
        expect(find.text('resolvido'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      '(c) gravação de feedback persiste no banco e reaparece ao recriar ProviderScope com o mesmo db',
      (tester) async {
        final db = memoryDb();
        addTearDown(db.close);

        await tester.pumpWidget(_buildTestApp(db: db));
        await tester.pumpAndSettle();

        // Digita um texto
        await tester.enterText(find.byType(TextField), 'Erro no rodízio');
        await tester.pumpAndSettle();

        expect(find.text('ENVIAR · texto'), findsOneWidget);

        // Envia
        await tester.tap(find.text('ENVIAR · texto'));
        await tester.pumpAndSettle();

        // Confirmação de sucesso
        expect(find.text(ptL10n.feedbackSuccessTitle), findsOneWidget);
        expect(find.text(ptL10n.feedbackSendAnother), findsOneWidget);

        // Histórico reativo atualizado com novo envio
        expect(find.text('Erro no rodízio'), findsOneWidget);
        expect(find.text('enviado'), findsOneWidget);

        // Recria ProviderScope com o MESMO banco para provar persistência
        await tester.pumpWidget(_buildTestApp(db: db));
        await tester.pumpAndSettle();

        expect(find.text('Erro no rodízio'), findsOneWidget);
        expect(find.text('enviado'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      },
    );

    testWidgets('alternar tipo de feedback atualiza prompt e placeholder', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);

      await tester.pumpWidget(_buildTestApp(db: db));
      await tester.pumpAndSettle();

      // Clica em "Ideia"
      await tester.tap(find.text(ptL10n.feedbackKindIdea));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.feedbackKindIdeaPrompt), findsOneWidget);
      expect(find.text(ptL10n.feedbackKindIdeaPlaceholder), findsOneWidget);

      // Clica em "Elogio"
      await tester.tap(find.text(ptL10n.feedbackKindPraise));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.feedbackKindPraisePrompt), findsOneWidget);
      expect(find.text(ptL10n.feedbackKindPraisePlaceholder), findsOneWidget);

      // Clica em "Outro"
      await tester.tap(find.text(ptL10n.feedbackKindOther));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.feedbackKindOtherPrompt), findsOneWidget);
      expect(find.text(ptL10n.feedbackKindOtherPlaceholder), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });

    testWidgets('adicionar imagem habilita envio e remover imagem desabilita', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);

      await tester.pumpWidget(_buildTestApp(db: db));
      await tester.pumpAndSettle();

      // Inicialmente desabilitado
      expect(
        find.text('Escreva, anexe uma imagem ou grave um áudio'),
        findsOneWidget,
      );

      // Adiciona imagem
      await tester.tap(find.text(ptL10n.feedbackAddImageText));
      await tester.pumpAndSettle();

      expect(find.text('galeria 1'), findsOneWidget);
      expect(find.text('ENVIAR · 1 imagem'), findsOneWidget);

      // Remove a imagem
      await tester.tap(find.text('×'));
      await tester.pumpAndSettle();

      expect(find.text('galeria 1'), findsNothing);
      expect(
        find.text('Escreva, anexe uma imagem ou grave um áudio'),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });

    testWidgets('fluxo de gravação e descarte de áudio', (tester) async {
      final db = memoryDb();
      addTearDown(db.close);

      await tester.pumpWidget(_buildTestApp(db: db));
      await tester.pumpAndSettle();

      // Inicia gravação
      await tester.tap(find.text(ptL10n.feedbackRecordAudio));
      await tester.pumpAndSettle();

      expect(find.textContaining('GRAVANDO'), findsOneWidget);
      expect(find.textContaining('toque p/ parar'), findsOneWidget);

      // Para gravação tocando no container de gravação
      await tester.tap(find.textContaining('GRAVANDO'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Áudio · 0:01'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);

      // Descarta áudio
      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.feedbackRecordAudio), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });

    testWidgets('toggle de informações do aparelho', (tester) async {
      final db = memoryDb();
      addTearDown(db.close);

      await tester.pumpWidget(_buildTestApp(db: db));
      await tester.pumpAndSettle();

      final toggle = find.text(ptL10n.feedbackIncludeDeviceInfo);
      expect(toggle, findsOneWidget);

      await tester.tap(toggle);
      await tester.pumpAndSettle();

      await tester.tap(toggle);
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });

    testWidgets('renderiza sem erros no Modo Sol (VoleiColors.sun)', (
      tester,
    ) async {
      final db = memoryDb();
      addTearDown(db.close);

      await tester.pumpWidget(_buildTestApp(db: db, colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.feedbackTitle), findsOneWidget);
      expect(find.text(ptL10n.feedbackEmptyTitle), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });

    testWidgets('botão voltar chama callback quando fornecido', (tester) async {
      final db = memoryDb();
      addTearDown(db.close);

      var backCalled = false;
      await tester.pumpWidget(
        _buildTestApp(db: db, onBack: () => backCalled = true),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();

      expect(backCalled, isTrue);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });
  });
}
