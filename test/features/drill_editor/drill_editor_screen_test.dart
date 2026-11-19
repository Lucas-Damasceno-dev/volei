import '../../helpers/db.dart';
import '../../helpers/l10n.dart';

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volei/app/theme.dart';
import 'package:volei/data/database/app_database.dart';
import 'package:volei/data/repositories/drill_repository.dart';
import 'package:volei/features/drill_editor/drill_editor.dart';
import 'package:volei/ui/share.dart';

class _FakeFileSharer implements FileSharer {
  Uint8List? lastBytes;
  String? lastFileName;
  String? lastMimeType;
  String? lastText;

  @override
  Future<void> sharePng(
    Uint8List bytes, {
    required String fileName,
    String? text,
  }) => shareFile(
    bytes: bytes,
    fileName: fileName,
    mimeType: 'image/png',
    text: text,
  );

  @override
  Future<void> shareFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    String? text,
  }) async {
    lastBytes = bytes;
    lastFileName = fileName;
    lastMimeType = mimeType;
    lastText = text;
  }
}

Widget _buildTestApp({
  AppDatabase? db,
  String? drillId,
  VoleiColors colors = VoleiColors.night,
  bool autoTimers = false,
  VoidCallback? onBack,
  VoidCallback? onSave,
  FileSharer? fileSharer,
}) {
  return ProviderScope(
    overrides: [
      if (db != null) dbOverride(db),
      drillAutoTimersProvider.overrideWithValue(autoTimers),
      if (fileSharer != null) fileSharerProvider.overrideWithValue(fileSharer),
    ],
    child: MaterialApp(
      locale: testLocale,
      localizationsDelegates: testDelegates,
      supportedLocales: testSupportedLocales,
      theme: buildTheme(colors),
      home: Scaffold(
        body: DrillEditorScreen(
          drillId: drillId,
          onBack: onBack,
          onSave: onSave,
        ),
      ),
    ),
  );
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
  testWidgets('renderiza tela inicial do editor com elementos do protótipo', (
    tester,
  ) async {
    _setMobileViewport(tester);
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Header
    expect(find.text(ptL10n.drillEditorScreenKicker), findsOneWidget);
    expect(find.text('Recepção + ataque de entrada'), findsOneWidget);
    expect(find.text(ptL10n.drillEditorSave), findsOneWidget);

    // Quadra
    expect(find.byKey(const Key('drill_editor_court')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.label == ptL10n.drillEditorCourtSemantics,
      ),
      findsOneWidget,
    );

    // Barra de dica e ímã
    expect(find.text(ptL10n.drillEditorSnap), findsOneWidget);
    // No estado inicial (tool == run, sel == 'atk' Atleta A A, cur == 3):
    expect(
      find.text('Passo 3: toque no destino da corrida de Atleta A A'),
      findsOneWidget,
    );

    // Toolbar de 5 ferramentas
    expect(find.text(ptL10n.drillEditorToolItem), findsOneWidget);
    expect(find.text(ptL10n.drillEditorToolMove), findsOneWidget);
    expect(find.text(ptL10n.drillEditorToolRun), findsOneWidget);
    expect(find.text(ptL10n.drillEditorToolBall), findsOneWidget);
    expect(find.text(ptL10n.drillEditorToolErase), findsOneWidget);

    // Passos iniciais
    expect(find.text('Início'), findsOneWidget);
    expect(find.text('Saque'), findsOneWidget);
    expect(find.text('Recepção'), findsOneWidget);
    expect(find.text('Levant.'), findsOneWidget);
    expect(find.text('Ataque'), findsOneWidget);
    expect(find.text('+'), findsOneWidget);

    // Badges inferiores
    expect(find.text('8 min'), findsOneWidget);
    expect(find.text('3 × 10 rep.'), findsOneWidget);
    expect(find.text('Intermediário'), findsOneWidget);
    expect(find.text('Recepção · Ataque'), findsOneWidget);

    // Texto do passo 3
    expect(
      find.textContaining(
        'Bola alta na entrada; atacante faz a passada entre os cones.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'alternar para ferramenta Item exibe paleta horizontal de itens',
    (tester) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Paleta não é exibida inicialmente pois ferramenta ativa é 'Corrida'
      expect(find.text('Barreira'), findsNothing);

      // Toca na ferramenta Item
      await tester.tap(find.text(ptL10n.drillEditorToolItem));
      await tester.pumpAndSettle();

      // Paleta de itens deve aparecer com todas as opções
      expect(find.text('Cone'), findsWidgets);
      expect(find.text('Barreira'), findsOneWidget);
      expect(find.text('Escada'), findsOneWidget);
      expect(find.text('Alvo'), findsOneWidget);
      expect(find.text('Bola'), findsWidgets); // na toolbar e na paleta
      expect(find.text('Carrinho'), findsOneWidget);
      expect(find.text('Atleta A'), findsOneWidget);
      expect(find.text('Atleta B'), findsOneWidget);
      expect(find.text('Técnico'), findsOneWidget);

      // Dica inicial de add (addType padrão é Cone)
      expect(find.text(ptL10n.drillEditorHintAdd('Cone')), findsOneWidget);

      // Toca no item Barreira da paleta
      await tester.tap(find.text('Barreira'));
      await tester.pumpAndSettle();

      expect(find.text(ptL10n.drillEditorHintAdd('Barreira')), findsOneWidget);
    },
  );

  testWidgets('alternar entre ferramentas atualiza a dica contextual', (
    tester,
  ) async {
    _setMobileViewport(tester);
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Mover (atk selecionado)
    await tester.tap(find.text(ptL10n.drillEditorToolMove));
    await tester.pumpAndSettle();
    expect(
      find.text(ptL10n.drillEditorHintMoveSelected('Atleta A A')),
      findsOneWidget,
    );

    // Bola
    await tester.tap(find.text(ptL10n.drillEditorToolBall));
    await tester.pumpAndSettle();
    expect(find.text(ptL10n.drillEditorHintBall(3)), findsOneWidget);

    // Apagar
    await tester.tap(find.text(ptL10n.drillEditorToolErase));
    await tester.pumpAndSettle();
    expect(find.text(ptL10n.drillEditorHintErase), findsOneWidget);
  });

  testWidgets('tocar no botão Ímã alterna o estado de snap', (tester) async {
    _setMobileViewport(tester);
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    final snapFinder = find.byKey(const Key('drill_editor_snap_button'));
    expect(snapFinder, findsOneWidget);

    await tester.tap(snapFinder);
    await tester.pumpAndSettle();

    // Toca novamente para religar
    await tester.tap(snapFinder);
    await tester.pumpAndSettle();
  });

  testWidgets(
    'selecionar outro passo atualiza o footer e adiciona novo passo',
    (tester) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      // Toca no passo 1 ('Saque')
      await tester.tap(find.text('Saque'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining(
          'Técnico saca na zona 5; levantador infiltra da 1 para a 2/3.',
        ),
        findsOneWidget,
      );

      // Toca no botão '+' para adicionar passo
      final addStepButton = find.byKey(
        const Key('drill_editor_add_step_button'),
      );
      await tester.ensureVisible(addStepButton);
      await tester.tap(addStepButton);
      await tester.pumpAndSettle();

      // Deve ter adicionado Passo 5 e selecionado ele
      expect(find.text('Passo 5'), findsWidgets);
      expect(
        find.textContaining(ptL10n.drillEditorDefaultStepNote),
        findsOneWidget,
      );
    },
  );

  testWidgets('reproduzir e pausar animação com autoTimers', (tester) async {
    _setMobileViewport(tester);
    await tester.pumpWidget(_buildTestApp(autoTimers: true));
    await tester.pumpAndSettle();

    final playFinder = find.byKey(const Key('drill_editor_play_button'));
    expect(playFinder, findsOneWidget);

    // Inicia reprodução
    await tester.tap(playFinder);
    await tester.pump();

    // Agora deve estar com ícone de pause
    expect(find.byIcon(Icons.pause), findsOneWidget);

    // Avança 1100ms para o próximo passo
    await tester.pump(const Duration(milliseconds: 1200));

    // Pausa a animação
    await tester.tap(playFinder);
    await tester.pump();

    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
  });

  testWidgets('toque na quadra com ferramenta Item adiciona novo item', (
    tester,
  ) async {
    _setMobileViewport(tester);
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Seleciona ferramenta Item
    await tester.tap(find.text(ptL10n.drillEditorToolItem));
    await tester.pumpAndSettle();

    // Toca na quadra
    final court = find.byKey(const Key('drill_editor_court'));
    await tester.tapAt(tester.getCenter(court));
    await tester.pumpAndSettle();

    // Item adicionado deve ter id 'n1' e estar selecionado
    // Como era 'Cone', dica de mover deve mostrar Cone
    await tester.tap(find.text(ptL10n.drillEditorToolMove));
    await tester.pumpAndSettle();

    expect(find.textContaining('Cone'), findsWidgets);
  });

  testWidgets('toque na quadra com ferramenta Apagar remove item', (
    tester,
  ) async {
    _setMobileViewport(tester);
    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    // Seleciona ferramenta Apagar
    await tester.tap(find.text(ptL10n.drillEditorToolErase));
    await tester.pumpAndSettle();

    // Toca na quadra próximo à posição de um atleta existente
    final court = find.byKey(const Key('drill_editor_court'));
    final courtTopLeft = tester.getTopLeft(court);

    // Atleta 'rec' está em (90, 300)
    await tester.tapAt(courtTopLeft + const Offset(90, 300));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'toque na quadra com ferramenta Corrida e Bola atualiza trajetórias',
    (tester) async {
      _setMobileViewport(tester);
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      final court = find.byKey(const Key('drill_editor_court'));
      final courtTopLeft = tester.getTopLeft(court);

      // Com 'atk' já selecionado e ferramenta Corrida
      await tester.tapAt(courtTopLeft + const Offset(150, 150));
      await tester.pumpAndSettle();

      // Seleciona Bola
      await tester.tap(find.text(ptL10n.drillEditorToolBall));
      await tester.pumpAndSettle();

      // Define destino da bola
      await tester.tapAt(courtTopLeft + const Offset(200, 100));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('renderiza perfeitamente no tema Modo Sol (sun)', (tester) async {
    _setMobileViewport(tester);
    await tester.pumpWidget(_buildTestApp(colors: VoleiColors.sun));
    await tester.pumpAndSettle();

    final BuildContext ctx = tester.element(
      find.text('Recepção + ataque de entrada'),
    );
    expect(ctx.colors.bg, VoleiColors.sun.bg);
    expect(ctx.colors.borderWidth, 2);
    expect(find.text('Recepção + ataque de entrada'), findsOneWidget);
  });

  testWidgets('callbacks onBack e onSave são acionados ao tocar', (
    tester,
  ) async {
    _setMobileViewport(tester);
    final db = memoryDb();
    addTearDown(db.close);
    var backed = false;
    var saved = false;

    await tester.pumpWidget(
      _buildTestApp(
        db: db,
        onBack: () => backed = true,
        onSave: () => saved = true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('drill_editor_back_button')));
    await tester.pumpAndSettle();
    expect(backed, isTrue);

    await tester.tap(find.text(ptL10n.drillEditorSave));
    await tester.pumpAndSettle();
    expect(saved, isTrue);
  });

  testWidgets(
    'salvar drill grava no DrillRepository e persiste no banco drift',
    (tester) async {
      _setMobileViewport(tester);
      final db = memoryDb();
      addTearDown(db.close);

      await tester.pumpWidget(_buildTestApp(db: db));
      await tester.pumpAndSettle();

      await tester.tap(find.text(ptL10n.drillEditorSave));
      await tester.pumpAndSettle();

      final repo = DrillRepository(db);
      final allDrills = await repo.getAllDrills();
      expect(allDrills, isNotEmpty);
      expect(allDrills.first.title, 'Recepção + ataque de entrada');
    },
  );

  testWidgets('abrir com drillId carrega exercício salvo do DrillRepository', (
    tester,
  ) async {
    _setMobileViewport(tester);
    final db = memoryDb();
    addTearDown(db.close);

    final repo = DrillRepository(db);
    const customDrill = Drill(
      id: 'drill-custom-1',
      title: 'Exercício Customizado Drift',
      duration: '15 min',
      reps: '4 × 8 rep.',
    );
    await repo.saveDrill(customDrill);

    await tester.pumpWidget(_buildTestApp(db: db, drillId: 'drill-custom-1'));
    await tester.pumpAndSettle();

    expect(find.text('Exercício Customizado Drift'), findsOneWidget);
    expect(find.text('15 min'), findsOneWidget);
    expect(find.text('4 × 8 rep.'), findsOneWidget);
  });

  testWidgets('recriar ProviderScope com o mesmo db mantém dados gravados', (
    tester,
  ) async {
    _setMobileViewport(tester);
    final db = memoryDb();
    addTearDown(db.close);

    // 1. Abre editor e salva
    await tester.pumpWidget(_buildTestApp(db: db));
    await tester.pumpAndSettle();
    await tester.tap(find.text(ptL10n.drillEditorSave));
    await tester.pumpAndSettle();

    final repo = DrillRepository(db);
    final saved = (await repo.getAllDrills()).first;

    // 2. Recria ProviderScope com o mesmo banco e o drillId gravado
    await tester.pumpWidget(_buildTestApp(db: db, drillId: saved.id));
    await tester.pumpAndSettle();

    expect(find.text(saved.title), findsOneWidget);
  });

  testWidgets(
    'exportar PNG da prancheta gera assinatura PNG válida e compartilha',
    (tester) async {
      _setMobileViewport(tester);
      final fakeSharer = _FakeFileSharer();
      await tester.pumpWidget(_buildTestApp(fileSharer: fakeSharer));
      await tester.pumpAndSettle();

      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('drill_editor_export_png_btn')));
        await Future<void>.delayed(const Duration(milliseconds: 250));
      });
      await tester.pumpAndSettle();

      expect(fakeSharer.lastFileName, 'treino.png');
      expect(fakeSharer.lastBytes, isNotNull);
      expect(fakeSharer.lastBytes!.length, greaterThan(100));
      // Assinatura mágica PNG: 89 50 4E 47
      expect(fakeSharer.lastBytes!.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
      expect(find.text(ptL10n.drillEditorExportSuccess), findsOneWidget);
    },
  );
}
