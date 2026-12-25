import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:rival/i18n/app_strings.dart';
import 'package:rival/widgets/match_batch_queue.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rival/services/rival_ocr_service.dart';
import 'package:rival/main.dart';
import 'package:rival/theme/rival_theme.dart';
import 'package:rival/models/match_record.dart';
import 'package:rival/repositories/match_repository.dart';

void main() {
  test('anéis do Perfil preservam a paleta original do HTML', () {
    expect(RivalColors.indicatorBad, const Color(0xFFC62828));
    expect(RivalColors.indicatorMedium, const Color(0xFFFFD600));
    expect(RivalColors.indicatorGood, const Color(0xFF00CB53));
  });

  test('arte oficial de mapa desconhecido está empacotada e íntegra', () async {
    final encoded = await rootBundle.loadString('assets/maps/unknown-map.jpg.b64');
    final image = base64Decode(encoded.trim());
    expect(image.length, greaterThan(10000));
    expect(image.take(3).toList(), [0xFF, 0xD8, 0xFF]);
  });

  test('todos os textos traduzidos são exibidos em letras maiúsculas', () {
    for (final language in AppStrings.supported) {
      final strings = AppStrings(language);
      for (final key in [
        'matches', 'profile', 'analysis', 'backups', 'about',
        'save', 'history', 'maps', 'backupDescription', 'backupHint', 'backupExport', 'backupRestore', 'legalTitle', 'privacyTitle', 'connectionTitle',
        'batchSubtitle', 'deleteWarning', 'independence', 'incompleteMatches', 'accumulatedKd',
      ]) {
        final value = strings.call(key);
        expect(value, value.toUpperCase(),
          reason: 'A chave $key deve estar em maiúsculas no idioma $language.');
      }
    }
  });

  test('resultados de partida e conclusão da análise são localizados em PT EN ES', () {
    expect(AppStrings('pt').outcomeName('VITÓRIA'), 'VITÓRIA');
    expect(AppStrings('pt').outcomeName('DERROTA'), 'DERROTA');
    expect(AppStrings('en').outcomeName('VITÓRIA'), 'WIN');
    expect(AppStrings('en').outcomeName('DERROTA'), 'LOSS');
    expect(AppStrings('es').outcomeName('VITÓRIA'), 'VICTORIA');
    expect(AppStrings('es').outcomeName('DERROTA'), 'DERROTA');
    expect(AppStrings('pt').call('batchCompleteHint'),
      'ANÁLISE CONCLUÍDA · 100%. CONFIRA CADA PARTIDA ANTES DE SALVAR.');
    expect(AppStrings('en').call('batchCompleteHint'),
      'ANALYSIS COMPLETE · 100%. REVIEW EACH MATCH BEFORE SAVING.');
    expect(AppStrings('es').call('batchCompleteHint'),
      'ANÁLISIS COMPLETADO · 100%. REVISA CADA PARTIDA ANTES DE GUARDAR.');
  });

  test('mensagens da fila de capturas estão traduzidas em PT EN ES', () {
    expect(AppStrings('pt').format('batchImagesAdded', {'count': '2'}),
      '2 CAPTURAS ADICIONADAS À FILA.');
    expect(AppStrings('en').format('batchImagesAdded', {'count': '2'}),
      '2 SCREENSHOTS ADDED TO THE QUEUE.');
    expect(AppStrings('es').format('batchImagesAdded', {'count': '2'}),
      '2 CAPTURAS AÑADIDAS A LA COLA.');

    expect(AppStrings('pt').call('batchClosedPreserved'),
      'ANÁLISE ENCERRADA. AS CAPTURAS QUE AGUARDAM ANÁLISE FORAM MANTIDAS.');
    expect(AppStrings('en').call('batchClosedPreserved'),
      'ANALYSIS CLOSED. SCREENSHOTS WAITING TO BE ANALYZED WERE KEPT.');
    expect(AppStrings('es').call('batchClosedPreserved'),
      'ANÁLISIS CERRADO. SE CONSERVARON LAS CAPTURAS PENDIENTES DE ANÁLISIS.');
  });

  test('mensagens do leitor substituem todos os placeholders em PT EN ES', () {
    final samples = <String, Map<String, String>>{
      'batchAnalyzingPrint': {'current': '2', 'total': '5'},
      'batchProgressCount': {'completed': '2', 'total': '5'},
      'batchImagesAdded': {'count': '3'},
      'batchImagesAddedWithSkipped': {'added': '3', 'skipped': '1'},
    };
    for (final language in AppStrings.supported) {
      final strings = AppStrings(language);
      for (final sample in samples.entries) {
        final formatted = strings.format(sample.key, sample.value);
        expect(formatted, isNot(contains('{')),
          reason: '${sample.key} deixou uma chave aberta em $language.');
        expect(formatted, isNot(contains('}')),
          reason: '${sample.key} deixou uma chave fechada em $language.');
      }
    }

    expect(AppStrings('pt').format('batchAnalyzingPrint',
      {'current': '2', 'total': '5'}), 'ANALISANDO CAPTURA 2 DE 5...');
    expect(AppStrings('en').format('batchAnalyzingPrint',
      {'current': '2', 'total': '5'}), 'ANALYZING SCREENSHOT 2 OF 5...');
    expect(AppStrings('es').format('batchAnalyzingPrint',
      {'current': '2', 'total': '5'}), 'ANALIZANDO CAPTURA 2 DE 5...');
    expect(AppStrings('pt').format('batchProgressCount',
      {'completed': '2', 'total': '5'}),
      'PROGRESSO GERAL: 2 DE 5 CAPTURAS CONCLUÍDAS.');
    expect(AppStrings('en').format('batchProgressCount',
      {'completed': '2', 'total': '5'}),
      'OVERALL PROGRESS: 2 OF 5 SCREENSHOTS COMPLETED.');
    expect(AppStrings('es').format('batchProgressCount',
      {'completed': '2', 'total': '5'}),
      'PROGRESO GENERAL: 2 DE 5 CAPTURAS COMPLETADAS.');
  });

  test('tempo desde a inclusão do mapa é localizado e respeita singular/plural', () {
    final now = DateTime(2026, 12, 18, 12);
    final oneHourAgo = DateTime(2026, 12, 18, 11);
    final twoDaysAgo = DateTime(2026, 12, 16, 12);
    expect(AppStrings('pt').mapAddedLabel(oneHourAgo, now), 'ADICIONADO HÁ 1 HORA');
    expect(AppStrings('en').mapAddedLabel(oneHourAgo, now), 'ADDED 1 HOUR AGO');
    expect(AppStrings('es').mapAddedLabel(twoDaysAgo, now), 'AÑADIDO HACE 2 DÍAS');
  });

  test('timestamp inicial do mapa é preservado em novos registros e persistência', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = MatchRepository(preferences);
    final first = MatchRecord(
      id: 'first', date: DateTime(2026, 12, 10), mode: 'CONTROLE',
      map: 'RAID', score: '3-1', kills: 20, deaths: 10, assists: 5,
      impact: 180, accuracy: 30, outcome: 'VITÓRIA',
    );
    expect(await repository.save(first), isTrue);
    final firstStamp = repository.getAll().single.mapAddedAt;
    expect(firstStamp, isNotNull);

    final second = MatchRecord(
      id: 'second', date: DateTime(2026, 12, 18), mode: 'CONTROLE',
      map: 'RAID', score: '3-1', kills: 22, deaths: 11, assists: 6,
      impact: 185, accuracy: 32, outcome: 'VITÓRIA',
    );
    expect(await repository.save(second), isTrue);
    final records = MatchRepository(preferences).getAll();
    expect(records, hasLength(2));
    expect(records.every((record) => record.mapAddedAt == firstStamp), isTrue);
    expect(records.firstWhere((record) => record.id == 'first').mapAddedAt,
      firstStamp);
  });

  testWidgets('exibe as seis barras solicitadas e mantém o Perfil sem alteração', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(RivalStatsApp(preferences: preferences));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('section-title-bar-matches')), findsOneWidget);
    await tester.ensureVisible(find.text('REGISTRO MANUAL'));
    await tester.pumpAndSettle();
    expect(find.text('REGISTRO MANUAL'), findsOneWidget);
    expect(find.byKey(const ValueKey('manual-group-INFORMAÇÕES DA PARTIDA')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('section-title-bar-history')), 220,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('section-title-bar-history')), findsOneWidget);

    await tester.tap(find.text('ANÁLISE'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('section-title-bar-analysis')), findsOneWidget);

    await tester.tap(find.text('BACKUPS'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('section-title-bar-backups')), findsOneWidget);

    await tester.tap(find.text('SOBRE'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('section-title-bar-about')), findsOneWidget);
    final aboutTitleFinder = find.text('AVISO DE INDEPENDÊNCIA');
    final aboutTitle = tester.widget<Text>(aboutTitleFinder);
    expect(aboutTitle.style?.color, Colors.white);
    final aboutTile = tester.widget<ExpansionTile>(find.ancestor(
      of: aboutTitleFinder, matching: find.byType(ExpansionTile)).first);
    expect(aboutTile.iconColor, Colors.white);
    expect(aboutTile.collapsedIconColor, Colors.white);

    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('section-title-bar-profile')), findsNothing);
  });

  testWidgets('abre a estrutura nativa e exibe as cinco abas', (tester) async {
    // Use a phone-sized viewport so the full avatar picker is visible.
    tester.view.physicalSize = const Size(1080, 2400);
    // 1080 px at 2.75 DPR is a phone-sized logical viewport (~393 x 873).
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(RivalStatsApp(preferences: preferences));
    await tester.pumpAndSettle();

    final mainContentFade = tester.widget<FadeTransition>(
      find.byType(FadeTransition).first,
    );
    expect(mainContentFade.opacity.value, 1.0,
      reason: 'O conteúdo da aba inicial deve estar visível sem exigir toque na navegação.');

    final appShell = tester.widget<MaterialApp>(find.byType(MaterialApp).first);
    expect(appShell.title, 'RIVAL',
      reason: 'O título nativo do aplicativo deve ser RIVAL.');
    expect(find.textContaining('RIVAL COMPETITIVE PERFORMANCE'), findsNothing);
    expect(find.text('PARTIDAS'), findsNWidgets(2));

    expect(find.text('PERFIL'), findsOneWidget);

    expect(find.text('ANÁLISE'), findsOneWidget);
    expect(find.text('BACKUPS'), findsOneWidget);
    expect(find.text('SOBRE'), findsOneWidget);

    // O toque não deve pintar um retângulo atrás do ícone; o destaque ciano
    // do item selecionado continua vindo da cor do próprio ícone/rótulo.
    final navInkWell = tester.widget<InkWell>(find.ancestor(
      of: find.byKey(const Key('nav-icon-0')),
      matching: find.byType(InkWell),
    ));
    expect(navInkWell.splashColor, Colors.transparent);
    expect(navInkWell.highlightColor, Colors.transparent);
    expect(navInkWell.hoverColor, Colors.transparent);
    expect(navInkWell.focusColor, Colors.transparent);

    // Open the Profile tab before checking its dimensions.
    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();

    // Header and Profile layout must retain the official HTML dimensions and grid.
    final headerHeight = tester.getSize(find.byKey(const Key('codm-header'))).height;
    expect(headerHeight, 64);
    expect(find.byKey(const Key('codm-header-instagram')), findsOneWidget);
    expect(find.byKey(const Key('codm-header-language')), findsOneWidget);
    final controlsPadding = tester.widget<Padding>(
      find.byKey(const Key('codm-header-controls')),
    );
    expect(controlsPadding.padding, const EdgeInsets.only(right: 6, bottom: 4));
    expect(
      tester.widget<Align>(
        find.ancestor(
          of: find.byKey(const Key('codm-header-controls')),
          matching: find.byType(Align),
        ).first,
      ).alignment,
      Alignment.bottomRight,
    );
    expect(find.byKey(const Key('codm-main-scroll')), findsOneWidget);
    expect(tester.getTopLeft(find.byKey(const Key('codm-header'))).dy, 0);
    await tester.drag(find.byKey(const Key('codm-main-scroll')), const Offset(0, -360));
    await tester.pumpAndSettle();
    // O sliver pode sair da árvore quando fica fora da área de cache;
    // sua ausência confirma que o cabeçalho rolou para fora da tela.
    expect(find.byKey(const Key('codm-header')), findsNothing,
      reason: 'O banner deve desaparecer para cima conforme a rolagem da tela.');
    await tester.drag(find.byKey(const Key('codm-main-scroll')), const Offset(0, 420));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('codm-header')), findsOneWidget,
      reason: 'O banner deve reaparecer quando a tela volta ao topo.');
    expect(tester.getTopLeft(find.byKey(const Key('codm-header'))).dy, 0);
    expect(tester.getSize(find.byKey(const Key('profile-avatar-image'))), const Size(44, 44));
    expect(find.byKey(const Key('profile-ring-win-rate')), findsOneWidget);
    for (final ringKey in ['profile-ring-kd', 'profile-ring-impact', 'profile-ring-win-rate']) {
      expect(find.byKey(Key('profile-ring-glow-$ringKey')), findsOneWidget,
        reason: 'Os três anéis do Perfil devem ter pintura de brilho neon.');
    }
    expect(tester.getSize(find.byKey(const Key('profile-ring-kd'))), const Size(72, 72));
    expect(tester.getSize(find.byKey(const Key('profile-ring-impact'))), const Size(72, 72));
    final profileRingsRow = tester.widget<Row>(find.byKey(const Key('profile-rings-row')));
    expect(profileRingsRow.children.whereType<SizedBox>().map((item) => item.width).toList(), [18, 12]);
    for (final ringKey in ['profile-ring-kd', 'profile-ring-impact']) {
      final strokes = find.descendant(
        of: find.byKey(Key(ringKey)),
        matching: find.byType(CircularProgressIndicator),
      );
      expect(strokes, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        expect(tester.widget<CircularProgressIndicator>(strokes.at(i)).strokeWidth, 5.0);
      }
    }
    final metricsRow = find.byKey(const Key('profile-main-metrics-row'));
    expect(metricsRow, findsOneWidget);
    expect(tester.widget<Row>(metricsRow).children.whereType<Expanded>().length, 4);
    expect(find.byKey(const Key('profile-secondary-metrics')), findsOneWidget);

    // Exercise the profile's expandable indicator panel.
    expect(find.text('ENTENDA CADA INDICADOR'), findsOneWidget);
    expect(find.byKey(const Key('profile-indicator-info-animation')), findsOneWidget);
    await tester.tap(find.text('ENTENDA CADA INDICADOR'));
    await tester.pumpAndSettle();
    expect(find.text('0.00–1.29'), findsOneWidget);
    expect(find.text('1.30–1.49'), findsOneWidget);
    expect(find.text('1.50 OU MAIS'), findsOneWidget);
    expect(find.text('0.00–1.39'), findsOneWidget);
    expect(find.text('1.40–1.59'), findsOneWidget);
    expect(find.text('1.60 OU MAIS'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Guard the official avatar roster: exactly nine approved assets.
    // Open the avatar picker by tapping the currently selected profile avatar.
    final profileAvatar = find.byWidgetPredicate((widget) =>
      widget is Image &&
      widget.image is AssetImage &&
      (widget.image as AssetImage).assetName == 'assets/profile_avatars/1.webp');
    final profileAvatarImage = tester.widget<Image>(profileAvatar);
    expect(profileAvatarImage.fit, BoxFit.cover);
    expect(profileAvatarImage.alignment, Alignment.center);
    expect(find.ancestor(
      of: profileAvatar,
      matching: find.byType(Transform),
    ), findsNothing,
      reason: 'O avatar limpo do Perfil usa object-fit: cover, centralizado e sem zoom adicional.');
    await tester.tap(profileAvatar);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('avatar-picker-title')), findsOneWidget);
    expect(find.text('ESCOLHA UM DOS 9 AVATARES DISPONÍVEIS'), findsOneWidget);
    expect(find.byKey(const Key('avatar-picker-close')), findsOneWidget);
    final pickerTitle = tester.widget<RichText>(
      find.byKey(const Key('avatar-picker-title')));
    final titleSpans = pickerTitle.text as TextSpan;
    expect(titleSpans.children!.last.style!.color, const Color(0xFF00F52B));
    final firstAvatarCard = find.byKey(const Key('avatar-option-1'));
    final firstCardSize = tester.getSize(firstAvatarCard);
    expect(firstCardSize.width / firstCardSize.height, closeTo(.92, .03));
    final urbanTrackerCard = tester.widget<Material>(firstAvatarCard);
    final urbanTrackerShape = urbanTrackerCard.shape as BeveledRectangleBorder;
    expect(urbanTrackerShape.side.color, const Color(0xFFC58A4A),
      reason: 'Urban Tracker nunca pode ter borda verde, mesmo quando selecionada.');

    // Inspect all nine assets while the picker remains open.
    for (var id = 1; id <= 9; id++) {
      final avatarAsset = find.descendant(
        of: find.byType(GridView),
        matching: find.byWidgetPredicate((widget) =>
        widget is Image &&
        widget.image is AssetImage &&
        (widget.image as AssetImage).assetName == 'assets/avatars/$id.jpg'));

      expect(avatarAsset, findsOneWidget, reason: 'Avatar $id deve estar disponível uma única vez.');
    }
    expect(find.descendant(of: find.byType(GridView), matching: find.byType(Image)), findsNWidgets(9));
    await tester.tap(find.descendant(
      of: find.byType(GridView),
      matching: find.byWidgetPredicate((widget) =>
      widget is Image &&
      widget.image is AssetImage &&
      (widget.image as AssetImage).assetName == 'assets/avatars/9.jpg')));

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);


    final goalStrokes = find.descendant(
      of: find.byKey(const Key('competitive-goal-card')),
      matching: find.byType(CircularProgressIndicator),
    );
    expect(goalStrokes, findsNWidgets(2));
    expect(find.byKey(const Key('goal-ring-completion-led')), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      expect(tester.widget<CircularProgressIndicator>(goalStrokes.at(i)).strokeWidth, 5.6);
    }
    // The INFO badge opens the informational modal defined by the HTML source.
    final infoBadge = find.text('INFO');
    await tester.ensureVisible(infoBadge);
    await tester.pumpAndSettle();
    await tester.tap(infoBadge);
    await tester.pumpAndSettle();
    expect(find.text('RIVAL INFORMAÇÕES'), findsOneWidget);
    expect(find.text('CONHEÇA OS RECURSOS DISPONÍVEIS NO RIVAL.'), findsOneWidget);
    await tester.tap(find.text('FECHAR'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // The competitive panel follows the HTML order: last five + recent K/D,
    // a three-card trend row, and the goal card.
    expect(find.byKey(const Key('competitive-top-row')), findsOneWidget);
    expect(find.byKey(const Key('competitive-last-five')), findsOneWidget);
    expect(find.byKey(const Key('competitive-view-all')), findsNothing);
    expect(find.text('VER TODAS'), findsNothing);
    expect(find.byKey(const Key('competitive-recent-kd')), findsOneWidget);
    expect(find.byKey(const Key('competitive-stats-grid')), findsOneWidget);
    expect(find.byKey(const Key('competitive-goal-card')), findsOneWidget);

    await tester.tap(find.text('ANÁLISE'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('analysis-maps')), 220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('analysis-maps')), findsOneWidget);
  });


  testWidgets('análise reproduz os grupos do HTML e apresenta estatísticas com histórico', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final records = List.generate(6, (index) => {
      'id': 'analysis-$index',
      'dateISO': '2026-12-${(9-index).toString().padLeft(2, '0')}',
      'mode': 'CONTROLE',
      'map': index.isEven ? 'RAID' : 'STANDOFF',
      'score': '3-1',
      'k': 18 + index, 'd': 7 + (index % 2), 'a': 4,
      'acc': 28.5 + index, 'impact': 165 + index,
      'o': index.isEven ? 'VITÓRIA' : 'DERROTA',
      'camposEmBranco': <String>[],
    });
    records.add({
      'id': 'analysis-incomplete-map',
      'dateISO': '2026-12-02',
      'mode': 'LOCALIZAR E DESTRUIR',
      'map': 'FIRING RANGE',
      'score': '9-7',
      'k': 12, 'd': 8, 'a': 3,
      'acc': 0, 'impact': 0,
      'o': '',
      'camposEmBranco': <String>['impact', 'accuracy', 'o'],
    });
    SharedPreferences.setMockInitialValues({'matches': jsonEncode(records)});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(RivalStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ANÁLISE'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('analysis-overview')), 220,
      scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('analysis-overview')), findsOneWidget);
    expect(find.text('ÍNDICE DE DESEMPENHO COMPETITIVO'), findsNothing);
    await tester.tap(find.byKey(const Key('analysis-overview')));
    await tester.pumpAndSettle();
    expect(find.text('ÍNDICE DE DESEMPENHO COMPETITIVO'), findsOneWidget);

    await tester.scrollUntilVisible(find.byKey(const Key('analysis-individual')), 220,
      scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.byKey(const Key('analysis-individual')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('analysis-individual')), findsOneWidget);
    expect(find.text('PARTICIPAÇÃO NO COMBATE'), findsNothing);
    await tester.tap(find.byKey(const Key('analysis-individual')));
    await tester.pumpAndSettle();
    expect(find.text('PARTICIPAÇÃO NO COMBATE'), findsOneWidget);
    expect(find.text('PARTIDAS DE DESTAQUE E ALERTA'), findsOneWidget);
    expect(find.byKey(const Key('analysis-highlights-grid')), findsOneWidget);

    await tester.scrollUntilVisible(find.byKey(const Key('analysis-maps')), 220,
      scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('analysis-maps')), findsOneWidget);
    expect(find.text('RAID'), findsWidgets);
    expect(find.text('STANDOFF'), findsWidgets);
    expect(find.byKey(const Key('analysis-map-kd-bars-RAID')), findsOneWidget);
    expect(tester.getSize(find.byKey(const Key('analysis-map-card-RAID'))).height, 90);
    expect(find.byKey(const Key('analysis-map-kd-bars-STANDOFF')), findsOneWidget);
    expect(find.byKey(const Key('analysis-map-card-FIRING RANGE')), findsOneWidget);
    expect(find.byKey(const Key('analysis-map-incomplete-FIRING RANGE')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('analysis-map-card-FIRING RANGE')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('analysis-map-card-FIRING RANGE')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('analysis-map-details-FIRING RANGE')), findsOneWidget);
    expect(find.textContaining('1 partida(s) incompleta(s)'), findsOneWidget);
    expect(find.byKey(const Key('analysis-map-kd-bar-RAID-0')), findsOneWidget);
    expect(find.byKey(const Key('analysis-map-kd-bar-STANDOFF-0')), findsOneWidget);
    expect(find.byType(AnimatedBuilder), findsWidgets,
      reason: 'Os cards de mapa devem manter animações HUD e neon ativas.');

    await tester.scrollUntilVisible(find.byKey(const Key('analysis-recent-matches')), 220,
      scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('analysis-recent-matches')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('analysis-card-analysis-0')));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    final analysisCard = find.byKey(const Key('analysis-card-analysis-0'));
    final analysisCardSpacing = tester.widget<Padding>(
      find.byKey(const Key('match-card-spacing-analysis-analysis-0')));
    expect(analysisCardSpacing.padding, const EdgeInsets.only(bottom: 14));
    expect(matchCardVictoryBaseColor, const Color(0xFF00B85A));
    expect(matchCardVictoryPeakColor, const Color(0xFF39F28B));
    expect(matchCardDefeatBaseColor, const Color(0xFF8A0303));
    expect(matchCardDefeatPeakColor, const Color(0xFFC1121F));
    expect(find.descendant(of: analysisCard, matching: find.text('18 KILLS')), findsOneWidget);
    expect(find.descendant(of: analysisCard, matching: find.text('7 DEATHS')), findsOneWidget);
    expect(find.descendant(of: analysisCard, matching: find.text('4 ASSISTS')), findsOneWidget);
    final analysisDeathIcon = tester.widget<Image>(
      find.byKey(const Key('match-death-icon-analysis-analysis-0')));
    expect(analysisDeathIcon.width, 12);
    expect(analysisDeathIcon.color, isNull,
      reason: 'O ícone oficial ciano não deve receber filtro branco.');
    expect(find.descendant(of: analysisCard, matching: find.text('K/D')), findsOneWidget);
    expect(find.descendant(of: analysisCard, matching: find.text('3.14')), findsOneWidget);
    expect(find.byKey(const Key('analysis-edit-analysis-0')), findsNothing);
    expect(find.byKey(const Key('analysis-view-analysis-0')), findsOneWidget);
    final analysisThumb = find.byKey(const Key('analysis-map-analysis-0'));
    expect(analysisThumb, findsOneWidget);
    expect(tester.getSize(analysisThumb).width, 64,
      reason: 'A miniatura da Análise deve usar a mesma largura do Histórico.');
    expect(tester.getTopLeft(analysisThumb).dx,
      closeTo(tester.getTopLeft(analysisCard).dx, 0.1),
      reason: 'A miniatura da Análise deve preencher a lateral esquerda do card.');
    final viewButton = tester.widget<IconButton>(
      find.byKey(const Key('analysis-view-analysis-0')));
    final viewIcon = viewButton.icon as Icon;
    expect(viewIcon.color, Colors.white);
    expect(viewIcon.icon, Icons.visibility_rounded);
    await tester.tap(find.byKey(const Key('analysis-view-analysis-0')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('analysis-match-view-dialog')), findsOneWidget);
    expect(find.byKey(const Key('analysis-match-view-close')), findsOneWidget);
    final detailsDialog = find.byKey(const Key('analysis-match-view-dialog'));
    expect(find.descendant(of: detailsDialog,
      matching: find.textContaining('ADICIONADO HÁ')), findsOneWidget);
    expect(find.byKey(const Key('analysis-edit-analysis-0')), findsNothing);
    await tester.tap(find.byKey(const Key('analysis-match-view-close')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('histórico usa o card completo compartilhado e mantém editar/excluir', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final records = [{
      'id': 'history-card-1',
      'dateISO': '2026-12-10',
      'mode': 'ZONA DE CONFLITO',
      'map': 'SUMMIT',
      'score': '250-213',
      'k': 22, 'd': 14, 'a': 6,
      'acc': 23.5, 'impact': 180,
      'o': 'VITÓRIA',
      'camposEmBranco': <String>[],
    }, {
      'id': 'history-unknown-map',
      'dateISO': '2026-12-18',
      'mode': 'LOCALIZAR E DESTRUIR',
      'map': 'DESCONHECIDO',
      'score': '5-3',
      'k': 18, 'd': 9, 'a': 4,
      'acc': 21.5, 'impact': 175,
      'o': 'DERROTA',
      'camposEmBranco': <String>[],
    }];
    SharedPreferences.setMockInitialValues({'matches': jsonEncode(records)});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(RivalStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-icon-0')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('HISTÓRICO'), 220,
      scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();

    final historyCard = find.byKey(const Key('history-card-history-card-1'));
    expect(historyCard, findsOneWidget);
    await tester.ensureVisible(historyCard);
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history-map-history-card-1')), findsOneWidget);
    final historyThumb = find.byKey(const Key('history-map-history-card-1'));
    expect(tester.getSize(historyThumb).width, 64);
    expect(tester.getTopLeft(historyThumb).dx,
      closeTo(tester.getTopLeft(historyCard).dx, 0.1),
      reason: 'A miniatura deve começar na borda esquerda interna do card, sem faixa vazia.');
    expect(find.textContaining('250-213'), findsOneWidget);
    expect(find.text('22 KILLS'), findsOneWidget);
    expect(find.text('14 DEATHS'), findsOneWidget);
    expect(find.text('6 ASSISTS'), findsOneWidget);
    final kdLabel = tester.widget<Text>(find.descendant(
      of: historyCard, matching: find.text('K/D')));
    expect(kdLabel.style?.fontSize, 10,
      reason: 'O rótulo K/D deve seguir o refinamento compacto GO561.');
    final deathIcon = tester.widget<Image>(find.descendant(
      of: historyCard, matching: find.byType(Image)).first);
    expect(deathIcon.width, 12,
      reason: 'O ícone de mortes oficial deve manter tamanho compacto no card.');
    expect(deathIcon.color, isNull,
      reason: 'O ícone oficial ciano não deve receber filtro branco.');
    final resultLabel = tester.widget<Text>(find.descendant(
      of: historyCard, matching: find.text('VITÓRIA')));
    expect(resultLabel.style?.fontSize, 15);
    expect(find.byKey(const Key('history-delete-all')), findsOneWidget);
    final monthDelete = find.byKey(const Key('history-month-delete-2026-12'));
    expect(monthDelete, findsOneWidget);
    expect(tester.getSize(monthDelete), const Size(34, 40));
    expect(find.descendant(
      of: monthDelete, matching: find.byIcon(Icons.delete_rounded)),
      findsOneWidget);
    expect(find.byTooltip('EXCLUIR MÊS'), findsOneWidget);
    final editAction = find.byKey(const Key('history-edit-history-card-1'));
    final deleteAction = find.byKey(const Key('history-delete-history-card-1'));
    expect(editAction, findsOneWidget);
    expect(deleteAction, findsOneWidget);
    expect(tester.getSize(editAction), const Size(34, 40));
    expect(tester.getSize(deleteAction), const Size(34, 40));
    expect(tester.getTopLeft(editAction).dy,
      greaterThan(tester.getTopLeft(historyCard).dy + 20),
      reason: 'Os controles devem ficar alinhados na região inferior do card.');
    expect(tester.getTopLeft(editAction).dy,
      lessThan(tester.getBottomLeft(historyCard).dy - 35),
      reason: 'Os controles devem ficar ligeiramente acima da borda inferior do card.');
    final killsStat = tester.widget<Text>(find.descendant(
      of: historyCard, matching: find.text('22 KILLS')));
    expect(killsStat.style?.color, Colors.white);
    final deathsStat = tester.widget<Text>(find.descendant(
      of: historyCard, matching: find.text('14 DEATHS')));
    expect(deathsStat.style?.color, Colors.white);
    final metricImages = tester.widgetList<Image>(
      find.descendant(of: historyCard, matching: find.byType(Image)))
      .where((icon) => icon.width == 12 && icon.height == 12)
      .toList();
    expect(metricImages.length, greaterThanOrEqualTo(5),
      reason: 'O card deve exibir os cinco ícones oficiais das métricas.');
    final whiteMetricFilters = tester.widgetList<ColorFiltered>(
      find.descendant(of: historyCard, matching: find.byType(ColorFiltered)));
    expect(whiteMetricFilters.length, greaterThanOrEqualTo(4),
      reason: 'Os ícones de Baixas, Mortes, Assistências e Precisão devem ser brancos nos cards estatísticos.');
    expect(whiteMetricFilters, isNotEmpty,
      reason: 'Os ícones estatísticos devem receber tratamento branco nos cards.');
    expect(kdLabel.style?.color, Colors.white);
    expect(kdLabel.style?.fontWeight, FontWeight.w900);
    final kdValue = tester.widget<Text>(find.descendant(
      of: historyCard, matching: find.text('2.00')));
    expect(kdValue.style?.color, Colors.white);
    expect(kdValue.style?.fontWeight, FontWeight.w900);
    expect(kdValue.style?.shadows, isNotEmpty);
    expect(resultLabel.style?.color, matchCardVictoryPeakColor);

    final unknownCard = find.byKey(const Key('history-card-history-unknown-map'));
    await tester.ensureVisible(unknownCard);
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 250));
    });
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history-map-history-unknown-map')), findsOneWidget);
    expect(find.byKey(const Key('map-thumbnail-DESCONHECIDO')), findsOneWidget,
      reason: 'O registro desconhecido deve exibir sua miniatura.');
    expect(tester.takeException(), isNull);
  });


  testWidgets('excluir mês remove somente as partidas daquele mês', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final records = [{
      'id': 'delete-december-1',
      'dateISO': '2026-12-10',
      'mode': 'ZONA DE CONFLITO',
      'map': 'SUMMIT',
      'score': '250-213',
      'k': 22, 'd': 14, 'a': 6,
      'acc': 23.5, 'impact': 180, 'o': 'VITÓRIA',
      'camposEmBranco': <String>[],
    }, {
      'id': 'delete-december-2',
      'dateISO': '2026-12-11',
      'mode': 'ZONA DE CONFLITO',
      'map': 'RAID',
      'score': '250-200',
      'k': 20, 'd': 12, 'a': 5,
      'acc': 22.5, 'impact': 175, 'o': 'VITÓRIA',
      'camposEmBranco': <String>[],
    }, {
      'id': 'keep-november-1',
      'dateISO': '2026-11-10',
      'mode': 'ZONA DE CONFLITO',
      'map': 'TAKEOFF',
      'score': '250-210',
      'k': 18, 'd': 13, 'a': 4,
      'acc': 20.5, 'impact': 170, 'o': 'DERROTA',
      'camposEmBranco': <String>[],
    }];
    SharedPreferences.setMockInitialValues({'matches': jsonEncode(records)});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(RivalStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-icon-0')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('HISTÓRICO'), 220,
      scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();

    final decemberDelete = find.byKey(
      const Key('history-month-delete-2026-12'));
    expect(decemberDelete, findsOneWidget);
    await tester.tap(decemberDelete);
    await tester.pumpAndSettle();
    expect(find.textContaining('Excluir as 2 partidas'), findsOneWidget);
    await tester.tap(find.byKey(
      const Key('history-month-delete-confirm')));
    await tester.pumpAndSettle();

    final remaining = MatchRepository(preferences).getAll();
    expect(remaining.map((record) => record.id), ['keep-november-1']);
    expect(find.byKey(const Key('history-month-delete-2026-12')), findsNothing);
    expect(find.text('NOVEMBRO 2026'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('leitor de partidas usa linguagem profissional e mantém a animação', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: MatchBatchQueue(strings: AppStrings('pt')),
        ),
      ),
    ));
    await tester.pump();

    expect(find.text('LEITOR DE PARTIDAS'), findsOneWidget);
    expect(find.textContaining('IMPORTE CAPTURAS DE PARTIDAS'), findsOneWidget);
    expect(find.text('SELECIONE AS CAPTURAS'), findsNothing);
    expect(find.text('JPG, PNG · MÚLTIPLA SELEÇÃO'), findsNothing);
    expect(find.text('IMPORTAR CAPTURAS'), findsOneWidget);
    expect(find.text('0/20'), findsOneWidget);
    expect(find.text('CAPTURAS SELECIONADAS'), findsOneWidget);
    expect(find.text('LIMITE DE 20 CAPTURAS POR LOTE DE ANÁLISE.'), findsOneWidget);
    expect(find.byKey(const Key('matches-batch-upload-zone')), findsNothing);
    expect(find.textContaining('RIVAL COMPETITIVE PERFORMANCE'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('registro manual mostra títulos e rótulos completos em tela estreita', (tester) async {
    tester.view.physicalSize = const Size(921, 2048);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(RivalStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-icon-0')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -520));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('INFORMAÇÕES DA PARTIDA'));
    await tester.pumpAndSettle();
    expect(find.text('INFORMAÇÕES DA PARTIDA'), findsOneWidget);
    expect(find.text('DESEMPENHO DO JOGADOR'), findsOneWidget);
    expect(find.text('ESTATÍSTICAS DA PARTIDA'), findsOneWidget);
    expect(find.text('RESULTADO'), findsOneWidget);
    expect(find.text('ASSISTÊNCIAS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('seletores de mapa e resultado usam altura compacta', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(RivalStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-icon-0')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -520));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('manual-entry-map')));
    await tester.pumpAndSettle();
    final mapField = tester.widget<DropdownButtonFormField<String>>(
      find.byKey(const Key('manual-entry-map')));
    expect(mapField.decoration.isDense, isTrue);
    expect(mapField.decoration.contentPadding,
      const EdgeInsets.symmetric(horizontal: 8, vertical: 7));
    expect(find.byKey(const Key('manual-entry-result-win')), findsOneWidget);
    expect(find.byKey(const Key('manual-entry-result-loss')), findsOneWidget);
    final scoreField = tester.widget<TextField>(find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.hintText == '250-200'));
    expect(scoreField.decoration?.contentPadding,
      const EdgeInsets.symmetric(horizontal: 10, vertical: 8));
    expect(tester.takeException(), isNull);
  });

  testWidgets('mantém as dimensões responsivas oficiais em celulares estreitos', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(RivalStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const Key('codm-header'))).height, 64);
    expect(tester.getSize(find.byKey(const Key('profile-avatar-image'))), const Size(40, 40));
    expect(find.byKey(const Key('profile-ring-win-rate')), findsOneWidget);
    expect(tester.getSize(find.byKey(const Key('profile-ring-kd'))), const Size(68, 68));
    expect(tester.getSize(find.byKey(const Key('profile-ring-impact'))), const Size(68, 68));
    expect(tester.takeException(), isNull);
  });

  testWidgets('meta de KD usa salvar meta e ações azul-marinho', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(RivalStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('EDITAR META'));
    await tester.pumpAndSettle();

    expect(find.text('META DE KD'), findsOneWidget);
    expect(find.text('SALVAR'), findsOneWidget);
    expect(find.text('EDITAR META DE KD'), findsNothing);
    expect(find.text('SALVAR META'), findsNothing);
    expect(find.text('SALVAR PARTIDA'), findsNothing);
    final saveGoal = tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'SALVAR'));
    final cancel = tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'CANCELAR'));
    expect(saveGoal.style?.backgroundColor?.resolve({}), const Color(0xFF0B1D35));
    expect(saveGoal.style?.foregroundColor?.resolve({}), Colors.white);
    expect(cancel.style?.backgroundColor?.resolve({}), const Color(0xFF0B1D35));
    expect(cancel.style?.foregroundColor?.resolve({}), Colors.white);
    expect(tester.takeException(), isNull);
  });

  testWidgets('perfil termina no cartão da fase competitiva e não mostra seções abaixo', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(RivalStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('competitive-goal-card')), findsOneWidget);
    expect(find.byType(ProfileMapSection), findsNothing);
    expect(find.byType(ProfileRecentMatches), findsNothing);
    expect(find.text('DESEMPENHO POR MAPAS'), findsNothing);
    expect(find.text('ÚLTIMAS PARTIDAS'), findsNothing);
    expect(find.byKey(const Key('profile-scroll')), findsOneWidget);
    expect(find.byKey(const Key('profile-edit-recent-0')), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('indicadores do perfil mostram as três explicações completas', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(RivalStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ENTENDA CADA INDICADOR'));
    await tester.pumpAndSettle();

    expect(find.text('K/D NORMAL'), findsWidgets);
    expect(find.text('KD DE IMPACTO'), findsWidgets);
    expect(find.textContaining('(BAIXAS + ASSISTÊNCIAS) ÷ MORTES'), findsOneWidget);
    expect(find.textContaining('MÉDIA DOS VALORES DE IMPACTO PREENCHIDOS ÷ 100'), findsOneWidget);
    expect(find.textContaining('VITÓRIAS ÷ PARTIDAS × 100'), findsOneWidget);
    expect(find.text('0.00–1.29'), findsOneWidget);
    expect(find.text('1.30–1.49'), findsOneWidget);
    expect(find.text('1.50 OU MAIS'), findsOneWidget);
    expect(find.text('0.00–1.39'), findsOneWidget);
    expect(find.text('1.40–1.59'), findsOneWidget);
    expect(find.text('1.60 OU MAIS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('meta de KD concluída mantém 100% preto em negrito e anel mais espesso', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final records = [{
      'id': 'goal-complete',
      'dateISO': '2026-12-09',
      'mode': 'CONTROLE',
      'map': 'RAID',
      'score': '3-1',
      'k': 30, 'd': 10, 'a': 0,
      'acc': 30, 'impact': 180, 'o': 'VITÓRIA',
      'camposEmBranco': <String>[],
    }];
    SharedPreferences.setMockInitialValues({'matches': jsonEncode(records)});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(RivalStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();

    final goalRing = find.byKey(const Key('goal-ring-completion-led'));
    final completionFinder = find.descendant(of: goalRing, matching: find.text('100%'));
    expect(completionFinder, findsOneWidget);
    final completion = tester.widget<Text>(completionFinder);
    expect(completion.style?.color, const Color(0xFFFFFFFF));
    expect(completion.style?.fontWeight, FontWeight.w900);
    final strokes = find.descendant(
      of: goalRing,
      matching: find.byType(CircularProgressIndicator),
    );
    expect(strokes, findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      expect(tester.widget<CircularProgressIndicator>(strokes.at(i)).strokeWidth, 5.6);
    }
    expect(tester.takeException(), isNull);
  });





  testWidgets('registro manual recebe a data atual automaticamente', (tester) async {
    // Mantém o formulário completo e as ações inferiores dentro da área visível do teste.
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: MatchEntryScreen(
          strings: AppStrings('pt'),
          records: const [],
          onSave: (_) async {},
          onSaveBatch: (_) async => true,
          onEdit: (_) async {},
          onDelete: (_) async {},
          onDeleteAll: () async => true,
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final dateButton = find.byKey(const Key('manual-entry-date'));
    await tester.ensureVisible(dateButton);
    await tester.pumpAndSettle();
    expect(find.text('REGISTRO MANUAL'), findsOneWidget);
    final now = DateTime.now();
    final expectedDate = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    expect(find.text(expectedDate), findsOneWidget);
    final dateWidget = tester.widget<FilledButton>(dateButton);
    final saveButton = tester.widget<OutlinedButton>(find.byKey(const Key('manual-entry-save')));
    expect(dateWidget.style?.backgroundColor?.resolve({}), const Color(0xFF0B1D35));
    expect(dateWidget.style?.foregroundColor?.resolve({}), Colors.white);
    expect(saveButton.style?.backgroundColor?.resolve({}), const Color(0xFF020B15));
    expect(saveButton.style?.foregroundColor?.resolve({}), Colors.white);
    expect(saveButton.style?.side?.resolve({})?.color, const Color(0xFF15506A));
    expect(tester.takeException(), isNull);
  });

  testWidgets('fila de prints em lote é apresentada na aba Partidas', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: MatchBatchQueue(strings: AppStrings('pt')),
      ),
    ));
    await tester.pump();

    expect(find.byKey(const Key('matches-batch-queue')), findsOneWidget);
    expect(find.byKey(const Key('matches-batch-select')), findsOneWidget);
    expect(find.text('LEITOR DE PARTIDAS'), findsOneWidget);
    expect(find.text('0/20'), findsOneWidget);
    expect(find.text('CAPTURAS SELECIONADAS'), findsOneWidget);
    expect(find.text('LIMITE DE 20 CAPTURAS POR LOTE DE ANÁLISE.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });


  testWidgets('mensagem de conclusão da fila acompanha a troca de idioma', (tester) async {
    var language = 'pt';
    late StateSetter updateLanguage;
    final image = XFile.fromData(
      Uint8List.fromList([1, 2, 3]),
      name: 'match-language.jpg',
      mimeType: 'image/jpeg',
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            updateLanguage = setState;
            return SingleChildScrollView(
              child: MatchBatchQueue(
                strings: AppStrings(language),
                pickImages: () async => [image],
                analyzeImage: (_) async => const RivalOcrResult(
                  fullText: 'RAID 3:1',
                  lines: [],
                  detectedMap: 'RAID',
                  detectedOutcome: 'VITÓRIA',
                  detectedScore: '3-1',
                  highlightedBlueRow: 1,
                  rowDetectionConfident: true,
                  kills: 25,
                  deaths: 10,
                  assists: 5,
                  impact: 180,
                  accuracy: 30,
                ),
              ),
            );
          },
        ),
      ),
    ));
    await tester.pump();

    await tester.tap(find.byKey(const Key('matches-batch-select')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('matches-batch-analyze')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('matches-batch-analyze')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('matches-batch-analyze')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('matches-batch-analyze')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(
      'ANÁLISE CONCLUÍDA · 100%. CONFIRA CADA PARTIDA ANTES DE SALVAR.'),
      findsOneWidget);

    updateLanguage(() => language = 'en');
    await tester.pump();

    expect(find.text(
      'ANALYSIS COMPLETE · 100%. REVIEW EACH MATCH BEFORE SAVING.'),
      findsOneWidget);
    expect(find.textContaining('CONFIRA CADA PARTIDA'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fila apresenta resultado editável e salva somente os prints selecionados', (tester) async {
    // Mantém o formulário completo e as ações inferiores dentro da área visível do teste.
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final saved = <MatchRecord>[];
    final image = XFile.fromData(
      Uint8List.fromList([1, 2, 3]),
      name: 'match.jpg',
      mimeType: 'image/jpeg',
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: MatchBatchQueue(
            strings: AppStrings('pt'),
            pickImages: () async => [image],
            analyzeImage: (_) async => const RivalOcrResult(
              fullText: 'RAID 3:1',
              lines: [],
              detectedMap: 'RAID',
              detectedOutcome: 'VITÓRIA',
              detectedScore: '3-1',
              highlightedBlueRow: 1,
              rowDetectionConfident: true,
              kills: 25,
              deaths: 10,
              assists: 5,
              impact: 180,
              accuracy: 30,
            ),
            onSaveBatch: (records) async { saved.addAll(records); return true; },
            preservePrint: (_, record) async => '/mock/${record.id}.jpg',
          ),
        ),
      ),
    ));
    await tester.pump();

    await tester.tap(find.byKey(const Key('matches-batch-select')));
    await tester.pump();
    expect(find.byKey(const Key('matches-batch-analyze')), findsOneWidget);

    await tester.tap(find.byKey(const Key('matches-batch-analyze')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const Key('matches-batch-result-0')), findsOneWidget);
    expect(find.text('RAID  ·  3-1'), findsOneWidget);
    final readyStatus = tester.widget<Text>(
      find.byKey(const Key('matches-batch-status-0')));
    expect(readyStatus.data, 'PRONTO PARA CONFERÊNCIA');
    expect(readyStatus.maxLines, 2);
    expect(readyStatus.overflow, TextOverflow.visible);
    expect(find.textContaining('BAIXAS: 25'), findsOneWidget);
    expect(find.text('PRECISÃO: 30.0%'), findsOneWidget,
      reason: 'O percentual deve vir imediatamente após o rótulo PRECISÃO, sem marcador redundante.');
    expect(find.byTooltip('AMPLIAR CAPTURA'), findsOneWidget);
    expect(find.byTooltip('EDITAR'), findsOneWidget);
    final editActionIcon = tester.widget<Icon>(find.descendant(
      of: find.byTooltip('EDITAR'),
      matching: find.byIcon(Icons.edit_rounded),
    ));
    expect(editActionIcon.color, const Color(0xFF00DFFF));
    expect(find.byTooltip('EXCLUIR'), findsOneWidget);
    expect(find.byKey(const Key('matches-batch-save-selected')), findsOneWidget);
    final mapScoreLine = tester.widget<Text>(
      find.byKey(const Key('matches-batch-map-score-0')));
    expect(mapScoreLine.style?.color, Colors.white);
    expect(mapScoreLine.style?.fontWeight, FontWeight.w900);
    final batchSaveButton = tester.widget<FilledButton>(
      find.byKey(const Key('matches-batch-save-selected')));
    expect(batchSaveButton.style?.backgroundColor?.resolve({}),
      const Color(0xFF163A63));
    expect(batchSaveButton.style?.foregroundColor?.resolve({}), Colors.white);
    expect(batchSaveButton.style?.textStyle?.resolve({})?.fontWeight,
      FontWeight.w900);

    await tester.ensureVisible(find.byTooltip('EDITAR'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('EDITAR'));
    await tester.pumpAndSettle();
    expect(find.text('CONFERIR E EDITAR PARTIDA'), findsOneWidget);
    final batchDate = tester.widget<OutlinedButton>(find.byKey(const Key('batch-edit-date')));
    final batchCancel = tester.widget<OutlinedButton>(find.byKey(const Key('batch-edit-cancel')));
    final batchApply = tester.widget<FilledButton>(find.byKey(const Key('batch-edit-apply')));
    expect(batchDate.style?.backgroundColor?.resolve({}), const Color(0xFF061C2B));
    expect(batchDate.style?.foregroundColor?.resolve({}), Colors.white);
    expect(batchCancel.style?.foregroundColor?.resolve({}), Colors.white);
    expect(batchCancel.style?.side?.resolve({})?.color, const Color(0xFF00DCEB));
    expect(batchApply.style?.backgroundColor?.resolve({}), const Color(0xFF00DCEB));
    expect(batchApply.style?.foregroundColor?.resolve({}), const Color(0xFF00131D));
    final mapValue = tester.widget<Text>(
      find.byKey(const Key('batch-edit-map-item-RAID')));
    final resultValue = tester.widget<Text>(
      find.byKey(const Key('batch-edit-result-selected-win')));
    expect(mapValue.style?.fontSize, 12);
    expect(mapValue.style?.color, Colors.white);
    expect(mapValue.style?.fontWeight, FontWeight.w900);
    expect(resultValue.style?.fontSize, 17);
    expect(resultValue.style?.color, const Color(0xFF20D889));
    expect(resultValue.style?.fontWeight, FontWeight.w900);
    await tester.tap(find.byKey(const Key('batch-edit-result')));
    await tester.pumpAndSettle();
    final resultLossValue = tester.widget<Text>(
      find.byKey(const Key('batch-edit-result-item-loss')));
    expect(resultLossValue.style?.fontSize, 12);
    expect(resultLossValue.style?.color, const Color(0xFFFF465F));
    await tester.tap(find.byKey(const Key('batch-edit-result-item-loss')));
    await tester.pumpAndSettle();
    final scoreField = tester.widget<TextField>(
      find.byKey(const Key('batch-edit-score')));
    expect(scoreField.style?.color, Colors.white);
    expect(scoreField.style?.fontWeight, FontWeight.w900);
    expect(scoreField.style?.fontSize, 20);
    await tester.tap(find.byKey(const Key('batch-edit-cancel')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('matches-batch-save-selected')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('matches-batch-save-selected')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(saved, hasLength(1));
    expect(saved.single.map, 'RAID');
    expect(saved.single.kills, 25);
    expect(saved.single.printPartida, startsWith('/mock/'));
    expect(find.text('SALVA'), findsOneWidget);

    final closeAnalyzed = find.byKey(const Key('matches-batch-close-analyzed'));
    expect(closeAnalyzed, findsOneWidget);
    await tester.tap(closeAnalyzed);
    await tester.pump();
    expect(find.byKey(const Key('matches-batch-result-0')), findsNothing);
    expect(find.text('RAID  ·  3-1'), findsNothing);
    expect(find.byKey(const Key('matches-batch-count')), findsOneWidget);
    expect(find.text('0/20'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });


  testWidgets('fila analisa e salva dois prints TAKEOFF como Zona de Conflito', (tester) async {
    // Mantém o formulário completo e as ações inferiores dentro da área visível do teste.
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final saved = <MatchRecord>[];
    final images = [
      XFile.fromData(Uint8List.fromList([1, 2, 3]), name: 'takeoff-1.jpg', mimeType: 'image/jpeg'),
      XFile.fromData(Uint8List.fromList([4, 5, 6, 7]), name: 'takeoff-2.jpg', mimeType: 'image/jpeg'),
    ];

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: MatchBatchQueue(
            strings: AppStrings('pt'),
            pickImages: () async => images,
            analyzeImage: (_) async => const RivalOcrResult(
              fullText: 'TAKEOFF 47:250',
              lines: [],
              detectedMap: 'TAKEOFF',
              detectedOutcome: 'VITÓRIA',
              detectedScore: '47-250',
              highlightedBlueRow: 1,
              rowDetectionConfident: true,
              kills: 25,
              deaths: 10,
              assists: 5,
              impact: 180,
              accuracy: 30,
            ),
            onSaveBatch: (records) async { saved.addAll(records); return true; },
            preservePrint: (_, record) async => '/mock/${record.id}.jpg',
          ),
        ),
      ),
    ));
    await tester.pump();

    await tester.tap(find.byKey(const Key('matches-batch-select')));
    await tester.pumpAndSettle();
    final queueCount = tester.widget<Text>(find.byKey(const Key('matches-batch-count')));
    expect(queueCount.data, '2/20', reason: 'As duas imagens selecionadas devem entrar na fila.');

    await tester.tap(find.byKey(const Key('matches-batch-analyze')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const Key('matches-batch-result-0')), findsOneWidget);
    expect(find.byKey(const Key('matches-batch-result-1')), findsOneWidget);
    expect(find.text('TAKEOFF  ·  47-250'), findsNWidgets(2));

    final saveButton = find.byKey(const Key('matches-batch-save-selected'));
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(saved, hasLength(2));
    for (final record in saved) {
      expect(record.map, 'TAKEOFF');
      expect(record.mode, 'ZONA DE CONFLITO');
      expect(MatchRecord.isValidScoreForMap(record.map, record.score), isTrue);
      expect(record.missingFields, isEmpty);
      final now = DateTime.now();
      expect(record.date.year, now.year);
      expect(record.date.month, now.month);
      expect(record.date.day, now.day);
    }
    expect(tester.takeException(), isNull);
  });


  test('nomes dos modos são traduzidos sem alterar português', () {
    expect(AppStrings('pt').modeName('ZONA DE CONFLITO'), 'ZONA DE CONFLITO');
    expect(AppStrings('en').modeName('ZONA DE CONFLITO'), 'HARDPOINT');
    expect(AppStrings('es').modeName('ZONA DE CONFLITO'), 'PUNTO CALIENTE');
    expect(AppStrings('en').modeName('LOCALIZAR E DESTRUIR'), 'SEARCH & DESTROY');
    expect(AppStrings('es').modeName('LOCALIZAR E DESTRUIR'), 'BUSCAR Y DESTRUIR');
  });

  testWidgets('BACKUPS e SOBRE reproduzem a estrutura e o conteúdo do HTML', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(RivalStatsApp(preferences: preferences));
    await tester.pumpAndSettle();

    await tester.tap(find.text('BACKUPS'));
    await tester.pumpAndSettle();
    expect(find.text('Exporte seus registros para um arquivo ou restaure um backup anterior.'.toUpperCase()), findsOneWidget);
    expect(find.text('EXPORTAR BACKUP'), findsOneWidget);
    expect(find.text('RESTAURAR BACKUP'), findsOneWidget);
    final exportButton = tester.widget<FilledButton>(find.byKey(const Key('backup-export-button')));
    final restoreButton = tester.widget<FilledButton>(find.byKey(const Key('backup-restore-button')));
    expect(exportButton.style?.backgroundColor?.resolve({}), const Color(0xFF0B1D35));
    expect(restoreButton.style?.backgroundColor?.resolve({}), const Color(0xFF0B1D35));
    expect(exportButton.style?.foregroundColor?.resolve({}), Colors.white);
    expect(restoreButton.style?.foregroundColor?.resolve({}), Colors.white);

    await tester.tap(find.text('SOBRE'));
    await tester.pumpAndSettle();
    expect(find.text('AVISO DE INDEPENDÊNCIA'), findsOneWidget);
    expect(find.text('PRIVACIDADE E USO DE DADOS'), findsOneWidget);
    expect(find.text('CONEXÃO COM A INTERNET'), findsOneWidget);
    expect(find.text('VERSÃO DO APLICATIVO'), findsOneWidget);
    final versionTitle = find.text('VERSÃO DO APLICATIVO');
    await tester.ensureVisible(versionTitle);
    await tester.tap(versionTitle);
    await tester.pumpAndSettle();
    expect(find.text('NOME: RIVAL'), findsOneWidget);
    expect(find.text('VERSÃO: 1.0.0'), findsOneWidget);
    expect(find.textContaining('COMPILAÇÃO'), findsNothing);
    expect(AppStrings('pt').call('appVersionInfo'), contains('1.0.0'));
    expect(AppStrings('en').call('appVersionTitle'), 'APP VERSION');
    expect(find.text('NÚMERO DA COMPILAÇÃO: 1'), findsNothing);
    expect(AppStrings('es').call('appVersionTitle'), 'VERSIÓN DE LA APLICACIÓN');

    final legalTitle = find.text('AVISO DE INDEPENDÊNCIA');
    await tester.ensureVisible(legalTitle);
    await tester.tap(legalTitle);
    await tester.pumpAndSettle();
    expect(find.textContaining('INDEPENDENTE E NÃO OFICIAL'), findsOneWidget);
    expect(AppStrings('pt').call('legalP3'), contains('NÃO COLETA DADOS DE JOGO DIRETAMENTE'));

    final privacyTitle = find.text('PRIVACIDADE E USO DE DADOS');
    await tester.ensureVisible(privacyTitle);
    await tester.tap(privacyTitle);
    await tester.pumpAndSettle();
    final privacyP1 = find.byWidgetPredicate((widget) => widget is RichText && widget.text.toPlainText().contains('NO PRÓPRIO APARELHO'));
    expect(privacyP1, findsOneWidget);
    expect(AppStrings('pt').call('privacyP2'), contains('APENAS NO SEU APARELHO'));

    final connectionTitle = find.text('CONEXÃO COM A INTERNET');
    await tester.ensureVisible(connectionTitle);
    await tester.tap(connectionTitle);
    await tester.pumpAndSettle();
    expect(AppStrings('pt').call('connectionP1'), contains('EXIGE CONEXÃO COM A INTERNET PARA FUNCIONAR'));
    expect(tester.takeException(), isNull);
  });


test('GO605 keeps match-card animation on thin perimeter strokes only', () {
  final source = File('lib/main.dart').readAsStringSync();
  final painterStart = source.indexOf('class _MatchCardNeonPainter');
  final painterEnd = source.indexOf('class _MatchCardStaticBorderPainter');
  expect(painterStart, greaterThanOrEqualTo(0));
  expect(painterEnd, greaterThan(painterStart));
  final painter = source.substring(painterStart, painterEnd);
  expect(painter, contains('canvas.clipRRect'));
  expect(painter, contains('..strokeWidth = 1.0'));
  expect(painter, contains('..strokeWidth = 1.25'));
  expect(painter, isNot(contains('Path.combine')));
  expect(painter, isNot(contains('MaskFilter.blur')));
  expect(painter, isNot(contains('PaintingStyle.fill')));
  expect(painter, contains('canvas.restore()'));
});


test('GO601 uses animated outcome colors for match result labels', () {
  final source = File('lib/main.dart').readAsStringSync();
  expect(source, contains('final resultColor = !complete ? Colors.white'));
  expect(source, contains('won ? matchCardVictoryPeakColor : matchCardDefeatPeakColor'));
  expect(source, contains('style: TextStyle(color: resultColor'));
});
}