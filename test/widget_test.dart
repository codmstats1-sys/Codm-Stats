import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:codm_stats/main.dart';

void main() {
  testWidgets('abre a estrutura nativa e exibe as cinco abas', (tester) async {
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

    // Exercise the profile's expandable indicator panel. This guards against
    // the ListTile/DecoratedBox Material assertion seen in the previous run.
    await tester.tap(find.text('PERFIL'));
    await tester.pumpAndSettle();
    expect(find.text('ENTENDA CADA INDICADOR'), findsOneWidget);
    await tester.tap(find.text('ENTENDA CADA INDICADOR'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Guard the official avatar roster: exactly nine assets, no Ghost/tenth slot.
    // Open the avatar picker by tapping the currently selected profile avatar.
    final profileAvatar = find.byWidgetPredicate((widget) =>
      widget is Image &&
      widget.image is AssetImage &&
      (widget.image as AssetImage).assetName == 'assets/avatars/1.jpg');
    await tester.tap(profileAvatar);
    await tester.pumpAndSettle();

    final selectedAvatar = find.descendant(
      of: find.byType(GridView),
      matching: find.byWidgetPredicate((widget) =>
        widget is Image &&
        widget.image is AssetImage &&
        (widget.image as AssetImage).assetName == 'assets/avatars/1.jpg'));
    await tester.tap(selectedAvatar);
    await tester.pumpAndSettle();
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

    await tester.tap(find.text('ANÁLISE'));
    await tester.pumpAndSettle();
    expect(find.text('DESEMPENHO POR MAPAS'), findsOneWidget);
  });
}
