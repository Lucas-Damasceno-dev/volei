import '../../helpers/l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/features/feedback/feedback.dart';

Widget _buildTestApp({
  VoleiColors colors = VoleiColors.night,
  bool autoTimers = false,
  VoidCallback? onBack,
}) {
  return ProviderScope(
    overrides: [feedbackAutoTimersProvider.overrideWithValue(autoTimers)],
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
  group('FeedbackScreen', () {
    testWidgets(
      'renderiza tela inicial de feedback com elementos do protótipo',
      (tester) async {
        await tester.pumpWidget(_buildTestApp());
        await tester.pumpAndSettle();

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

        // Anexos
        expect(find.text(ptL10n.feedbackAttachmentsTitle), findsOneWidget);
        expect(find.text('captura · Scout'), findsOneWidget);
        expect(find.text(ptL10n.feedbackAddImageText), findsOneWidget);
        expect(find.text(ptL10n.feedbackRecordAudio), findsOneWidget);

        // Informações do aparelho
        expect(find.text(ptL10n.feedbackIncludeDeviceInfo), findsOneWidget);
        expect(find.text(ptL10n.feedbackDeviceInfoSubtitle), findsOneWidget);

        // Botão de envio habilitado inicialmente (pois já tem a imagem da captura)
        expect(find.text('ENVIAR · 1 imagem'), findsOneWidget);

        // Histórico "MEUS ENVIOS"
        expect(find.text(ptL10n.feedbackMySubmissions), findsOneWidget);
        expect(find.text('Poder escolher a cor dos times'), findsOneWidget);
        expect(find.text('#1038 · 12 nov · texto'), findsOneWidget);
        expect(find.text('em análise'), findsOneWidget);

        expect(
          find.text('Placar não girou a rotação no side-out'),
          findsOneWidget,
        );
        expect(find.text('#1021 · 05 nov · texto + imagem'), findsOneWidget);
        expect(find.text('resolvido'), findsOneWidget);
      },
    );

    testWidgets('alternar tipo de feedback atualiza prompt e placeholder', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp());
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
    });

    testWidgets('remover imagem desabilita envio e adicionar reabilita', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Remove a imagem inicial 'captura · Scout'
      await tester.tap(find.text('×'));
      await tester.pumpAndSettle();

      expect(find.text('captura · Scout'), findsNothing);
      expect(find.text(ptL10n.feedbackCantSendHelp), findsOneWidget);

      // Adiciona nova imagem da galeria
      await tester.tap(find.text(ptL10n.feedbackAddImageText));
      await tester.pumpAndSettle();

      expect(find.text('galeria 1'), findsOneWidget);
      expect(find.text('ENVIAR · 1 imagem'), findsOneWidget);
    });

    testWidgets('digitar texto atualiza rótulo do botão de envio', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Digita no TextField
      await tester.enterText(find.byType(TextField), 'Erro na súmula');
      await tester.pumpAndSettle();

      expect(find.text('ENVIAR · texto + 1 imagem'), findsOneWidget);
    });

    testWidgets('fluxo de gravação e descarte de áudio', (tester) async {
      await tester.pumpWidget(_buildTestApp());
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
    });

    testWidgets('toggle de informações do aparelho', (tester) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      final toggle = find.text(ptL10n.feedbackIncludeDeviceInfo);
      expect(toggle, findsOneWidget);

      await tester.tap(toggle);
      await tester.pumpAndSettle();

      await tester.tap(toggle);
      await tester.pumpAndSettle();
    });

    testWidgets('envio bem-sucedido exibe confirmação e atualiza histórico', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Digita um texto
      await tester.enterText(find.byType(TextField), 'Erro no rodízio');
      await tester.pumpAndSettle();

      // Envia
      await tester.tap(find.text('ENVIAR · texto + 1 imagem'));
      await tester.pumpAndSettle();

      // Confirmação
      expect(find.text(ptL10n.feedbackSuccessTitle), findsOneWidget);
      expect(find.textContaining('Protocolo #1043.'), findsOneWidget);
      expect(find.text(ptL10n.feedbackSendAnother), findsOneWidget);

      // Histórico atualizado com novo envio
      expect(find.text('Erro no rodízio'), findsOneWidget);
      expect(find.text('#1043 · agora · texto + 1 imagem'), findsOneWidget);
      expect(find.text('enviado'), findsOneWidget);

      // Toca em enviar outro
      await tester.tap(find.text(ptL10n.feedbackSendAnother));
      await tester.pumpAndSettle();

      // Formulário volta a aparecer
      expect(find.text(ptL10n.feedbackTitle), findsOneWidget);
      expect(find.text('captura · Scout'), findsOneWidget);
      expect(find.text(ptL10n.feedbackSuccessTitle), findsNothing);
    });

    testWidgets('renderiza sem erros no Modo Sol (VoleiColors.sun)', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp(colors: VoleiColors.sun));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.feedbackTitle), findsOneWidget);
      expect(find.text('captura · Scout'), findsOneWidget);
      expect(find.text('ENVIAR · 1 imagem'), findsOneWidget);
    });

    testWidgets('botão voltar chama callback quando fornecido', (tester) async {
      var backCalled = false;
      await tester.pumpWidget(_buildTestApp(onBack: () => backCalled = true));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();

      expect(backCalled, isTrue);
    });
  });
}
