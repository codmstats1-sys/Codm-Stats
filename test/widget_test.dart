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

    await tester.tap(find.text('ANÁLISE'));
    await tester.pumpAndSettle();
    expect(find.text('DESEMPENHO POR MAPAS'), findsOneWidget);
  });
}
