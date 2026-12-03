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
    expect(find.text('PERFIL'), findsNWidgets(2));
    expect(find.text('ANÁLISE'), findsNWidgets(2));
    expect(find.text('BACKUPS'), findsNWidgets(2));
    expect(find.text('SOBRE'), findsNWidgets(2));

    await tester.tap(find.text('ANÁLISE'));
    await tester.pumpAndSettle();
    expect(find.text('DESEMPENHO POR MAPAS'), findsOneWidget);
  });
}
