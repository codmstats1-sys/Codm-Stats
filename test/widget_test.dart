import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:codm_stats/main.dart';

void main() {
  testWidgets('abre a estrutura nativa e exibe as cinco abas', (tester) async {
    // Use a phone-sized viewport so the full avatar picker is visible.
    tester.view.physicalSize = const Size(1080, 2400);
    // 1080 px at 2.75 DPR is a phone-sized logical viewport (~393 x 873).
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(CodmStatsApp(preferences: preferences));
    await tester.pumpAndSettle();

    expect(find.byWidgetPredicate((widget) =>
      widget is MaterialApp && widget.title == 'CODM STATS'), findsOneWidget);
    expect(find.text('PARTIDAS'), findsNWidgets(2));
    expect(find.text('PERFIL'), findsOneWidget);

    expect(find.text('ANÁLISE'), findsOneWidget);
    expect(find.text('BACKUPS'), findsOneWidget);
    expect(find.text('SOBRE'), findsOneWidget);

    // Open the Profile tab before checking its dimensions.
    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();

    // Header and Profile layout must retain the official HTML dimensions and grid.
    expect(tester.getSize(find.byKey(const Key('codm-header'))).height,
      closeTo((1080 / 2.75) * 445 / 1997, 1));
    expect(find.byKey(const Key('codm-header-instagram')), findsOneWidget);
    expect(find.byKey(const Key('codm-header-language')), findsOneWidget);
    expect(tester.getSize(find.byKey(const Key('profile-avatar-image'))), const Size(44, 44));
    expect(tester.getSize(find.byKey(const Key('profile-ring-wins'))), const Size(72, 72));
    expect(tester.getSize(find.byKey(const Key('profile-ring-kd'))), const Size(72, 72));
    expect(tester.getSize(find.byKey(const Key('profile-ring-impact'))), const Size(72, 72));
    final profileRingsRow = tester.widget<Row>(find.byKey(const Key('profile-rings-row')));
    expect(profileRingsRow.children.whereType<SizedBox>().map((item) => item.width).toList(), [20, 20]);
    for (final ringKey in ['profile-ring-wins', 'profile-ring-kd', 'profile-ring-impact']) {
      final strokes = find.descendant(
        of: find.byKey(Key(ringKey)),
        matching: find.byType(CircularProgressIndicator),
      );
      expect(strokes, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        expect(tester.widget<CircularProgressIndicator>(strokes.at(i)).strokeWidth, 4.0);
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
    expect(find.text('Abaixo de 1,30'), findsOneWidget);
    expect(find.text('1,30–1,59'), findsOneWidget);
    expect(find.text('1,60 ou mais'), findsOneWidget);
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


    // Bring the final competitive card into the tree before testing its badge.
    await tester.scrollUntilVisible(
      find.byKey(const Key('competitive-goal-card')),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final goalStrokes = find.descendant(
      of: find.byKey(const Key('competitive-goal-card')),
      matching: find.byType(CircularProgressIndicator),
    );
    expect(goalStrokes, findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      expect(tester.widget<CircularProgressIndicator>(goalStrokes.at(i)).strokeWidth, 3.0);
    }
    // The PREMIUM badge opens the informational modal defined by the HTML source.
    final premiumBadge = find.text('PREMIUM');
    await tester.ensureVisible(premiumBadge);
    await tester.pumpAndSettle();
    await tester.tap(premiumBadge);
    await tester.pumpAndSettle();
    expect(find.text('CODM STATS — INFORMAÇÕES'), findsOneWidget);
    expect(find.text('Conheça os recursos disponíveis no CODM STATS.'), findsOneWidget);
    await tester.tap(find.text('FECHAR'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // The competitive panel follows the HTML order: last five + recent K/D,
    // a three-card trend row, and the goal card.
    await tester.scrollUntilVisible(
      find.byKey(const Key('competitive-goal-card')),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('competitive-top-row')), findsOneWidget);
    expect(find.byKey(const Key('competitive-last-five')), findsOneWidget);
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
      'id': 'analysis-' + index.toString(),
      'dateISO': '2026-12-' + (9-index).toString().padLeft(2, '0'),
      'mode': 'CONTROLE',
      'map': index.isEven ? 'RAID' : 'STANDOFF',
      'score': '3-1',
      'k': 18 + index, 'd': 7 + (index % 2), 'a': 4,
      'acc': 28.5 + index, 'impact': 165 + index,
      'o': index.isEven ? 'VITÓRIA' : 'DERROTA',
      'camposEmBranco': <String>[],
    });
    SharedPreferences.setMockInitialValues({'matches': jsonEncode(records)});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(CodmStatsApp(preferences: preferences));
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

    await tester.scrollUntilVisible(find.byKey(const Key('analysis-recent-matches')), 220,
      scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('analysis-recent-matches')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mantém as dimensões responsivas oficiais em celulares estreitos', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(CodmStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const Key('codm-header'))).height,
      closeTo(360 * 445 / 1997, 1));
    expect(tester.getSize(find.byKey(const Key('profile-avatar-image'))), const Size(40, 40));
    expect(tester.getSize(find.byKey(const Key('profile-ring-wins'))), const Size(68, 68));
    expect(tester.getSize(find.byKey(const Key('profile-ring-kd'))), const Size(68, 68));
    expect(tester.getSize(find.byKey(const Key('profile-ring-impact'))), const Size(68, 68));
    expect(tester.takeException(), isNull);
  });

  testWidgets('perfil termina no cartão da fase competitiva e não mostra seções abaixo', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(CodmStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('competitive-goal-card')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('competitive-goal-card')), findsOneWidget);
    expect(find.byType(ProfileMapSection), findsNothing);
    expect(find.byType(ProfileRecentMatches), findsNothing);
    expect(find.text('DESEMPENHO POR MAPAS'), findsNothing);
    expect(find.text('ÚLTIMAS PARTIDAS'), findsNothing);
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
    await tester.pumpWidget(CodmStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ENTENDA CADA INDICADOR'));
    await tester.pumpAndSettle();

    expect(find.text('K/D NORMAL'), findsWidgets);
    expect(find.text('KD DE IMPACTO'), findsWidgets);
    expect(find.textContaining('(baixas + assistências) ÷ mortes'), findsOneWidget);
    expect(find.textContaining('média dos valores de Impacto preenchidos ÷ 100'), findsOneWidget);
    expect(find.textContaining('vitórias ÷ partidas × 100'), findsOneWidget);
    expect(find.text('0,00–1,49'), findsOneWidget);
    expect(find.text('1,50–1,69'), findsOneWidget);
    expect(find.text('1,70 ou mais'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

}
    final metricsRow = find.byKey(const Key('profile-main-metrics-row'));
    expect(metricsRow, findsOneWidget);
    expect(tester.widget<Row>(metricsRow).children.whereType<Expanded>().length, 4);
    expect(find.byKey(const Key('profile-secondary-metrics')), findsOneWidget);

    // Exercise the profile's expandable indicator panel.
    expect(find.text('ENTENDA CADA INDICADOR'), findsOneWidget);
    await tester.tap(find.text('ENTENDA CADA INDICADOR'));
    await tester.pumpAndSettle();
    expect(find.text('Abaixo de 1,30'), findsOneWidget);
    expect(find.text('1,30–1,59'), findsOneWidget);
    expect(find.text('1,60 ou mais'), findsOneWidget);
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


    // Bring the final competitive card into the tree before testing its badge.
    await tester.scrollUntilVisible(
      find.byKey(const Key('competitive-goal-card')),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final goalStrokes = find.descendant(
      of: find.byKey(const Key('competitive-goal-card')),
      matching: find.byType(CircularProgressIndicator),
    );
    expect(goalStrokes, findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      expect(tester.widget<CircularProgressIndicator>(goalStrokes.at(i)).strokeWidth, 3.5);
    }
    // The PREMIUM badge opens the informational modal defined by the HTML source.
    final premiumBadge = find.text('PREMIUM');
    await tester.ensureVisible(premiumBadge);
    await tester.pumpAndSettle();
    await tester.tap(premiumBadge);
    await tester.pumpAndSettle();
    expect(find.text('CODM STATS — INFORMAÇÕES'), findsOneWidget);
    expect(find.text('Conheça os recursos disponíveis no CODM STATS.'), findsOneWidget);
    await tester.tap(find.text('FECHAR'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // The competitive panel follows the HTML order: last five + recent K/D,
    // a three-card trend row, and the goal card.
    await tester.scrollUntilVisible(
      find.byKey(const Key('competitive-goal-card')),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('competitive-top-row')), findsOneWidget);
    expect(find.byKey(const Key('competitive-last-five')), findsOneWidget);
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
      'id': 'analysis-' + index.toString(),
      'dateISO': '2026-12-' + (9-index).toString().padLeft(2, '0'),
      'mode': 'CONTROLE',
      'map': index.isEven ? 'RAID' : 'STANDOFF',
      'score': '3-1',
      'k': 18 + index, 'd': 7 + (index % 2), 'a': 4,
      'acc': 28.5 + index, 'impact': 165 + index,
      'o': index.isEven ? 'VITÓRIA' : 'DERROTA',
      'camposEmBranco': <String>[],
    });
    SharedPreferences.setMockInitialValues({'matches': jsonEncode(records)});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(CodmStatsApp(preferences: preferences));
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

    await tester.scrollUntilVisible(find.byKey(const Key('analysis-recent-matches')), 220,
      scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('analysis-recent-matches')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mantém as dimensões responsivas oficiais em celulares estreitos', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(CodmStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const Key('codm-header'))).height,
      closeTo(360 * 445 / 1997, 1));
    expect(tester.getSize(find.byKey(const Key('profile-avatar-image'))), const Size(40, 40));
    expect(tester.getSize(find.byKey(const Key('profile-ring-wins'))), const Size(68, 68));
    expect(tester.getSize(find.byKey(const Key('profile-ring-kd'))), const Size(68, 68));
    expect(tester.getSize(find.byKey(const Key('profile-ring-impact'))), const Size(68, 68));
    expect(tester.takeException(), isNull);
  });

  testWidgets('perfil termina no cartão da fase competitiva e não mostra seções abaixo', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(CodmStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('competitive-goal-card')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('competitive-goal-card')), findsOneWidget);
    expect(find.byType(ProfileMapSection), findsNothing);
    expect(find.byType(ProfileRecentMatches), findsNothing);
    expect(find.text('DESEMPENHO POR MAPAS'), findsNothing);
    expect(find.text('ÚLTIMAS PARTIDAS'), findsNothing);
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
    await tester.pumpWidget(CodmStatsApp(preferences: preferences));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ENTENDA CADA INDICADOR'));
    await tester.pumpAndSettle();

    expect(find.text('K/D NORMAL'), findsWidgets);
    expect(find.text('KD DE IMPACTO'), findsWidgets);
    expect(find.textContaining('(baixas + assistências) ÷ mortes'), findsOneWidget);
    expect(find.textContaining('média dos valores de Impacto preenchidos ÷ 100'), findsOneWidget);
    expect(find.textContaining('vitórias ÷ partidas × 100'), findsOneWidget);
    expect(find.text('0,00–1,49'), findsOneWidget);
    expect(find.text('1,50–1,69'), findsOneWidget);
    expect(find.text('1,70 ou mais'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

}
