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

    expect(find.text('CODM STATS'), findsOneWidget);
    expect(find.text('PARTIDAS'), findsNWidgets(2));
    expect(find.text('PERFIL'), findsOneWidget);

    expect(find.text('ANÁLISE'), findsOneWidget);
    expect(find.text('BACKUPS'), findsOneWidget);
    expect(find.text('SOBRE'), findsOneWidget);

    // Open the Profile tab before checking its dimensions.
    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();

    // Profile layout must retain the official HTML dimensions and grid.
    expect(tester.getSize(find.byKey(const Key('profile-avatar-image'))), const Size(52, 52));
    expect(tester.getSize(find.byKey(const Key('profile-ring-wins'))).width, closeTo(72, 1));
    expect(tester.getSize(find.byKey(const Key('profile-ring-wins'))).height, 72);
    expect(tester.getSize(find.byKey(const Key('profile-ring-kd'))).width, closeTo(72, 1));
    expect(tester.getSize(find.byKey(const Key('profile-ring-kd'))).height, 72);
    expect(tester.getSize(find.byKey(const Key('profile-ring-impact'))).width, closeTo(72, 1));
    expect(tester.getSize(find.byKey(const Key('profile-ring-impact'))).height, 72);
    expect(find.byKey(const Key('profile-main-metrics')), findsOneWidget);
    final firstMetricsRow = find.byKey(const Key('profile-main-metrics-row-1'));
    final secondMetricsRow = find.byKey(const Key('profile-main-metrics-row-2'));
    expect(firstMetricsRow, findsOneWidget);
    expect(secondMetricsRow, findsOneWidget);
    expect(tester.getTopLeft(secondMetricsRow).dy,
        greaterThan(tester.getTopLeft(firstMetricsRow).dy));
    expect(tester.getSize(firstMetricsRow).width,
        closeTo(tester.getSize(secondMetricsRow).width, 0.1));
    expect(find.byKey(const Key('profile-secondary-metrics')), findsOneWidget);

    // Exercise the profile's expandable indicator panel.
    expect(find.text('ENTENDA CADA INDICADOR'), findsOneWidget);
    await tester.tap(find.text('ENTENDA CADA INDICADOR'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Guard the official avatar roster: exactly nine approved assets.
    // Open the avatar picker by tapping the currently selected profile avatar.
    final profileAvatar = find.byWidgetPredicate((widget) =>
      widget is Image &&
      widget.image is AssetImage &&
      (widget.image as AssetImage).assetName == 'assets/avatars/1.jpg');
    await tester.tap(profileAvatar);
    await tester.pumpAndSettle();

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


    // The PREMIUM badge opens the informational modal defined by the HTML source.
    await tester.scrollUntilVisible(
      find.text('PREMIUM'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('PREMIUM'));
    await tester.pumpAndSettle();
    expect(find.text('CODM STATS — INFORMAÇÕES'), findsOneWidget);
    expect(find.text('Registre e acompanhe suas partidas.'), findsOneWidget);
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
    expect(find.text('DESEMPENHO POR MAPAS'), findsOneWidget);
  });

  testWidgets('reduz os anéis para 68 px em celulares estreitos', (tester) async {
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
    expect(tester.getSize(find.byKey(const Key('profile-ring-wins'))), const Size(68, 68));
    expect(tester.getSize(find.byKey(const Key('profile-ring-kd'))), const Size(68, 68));
    expect(tester.getSize(find.byKey(const Key('profile-ring-impact'))), const Size(68, 68));
    expect(tester.takeException(), isNull);
  });
}
