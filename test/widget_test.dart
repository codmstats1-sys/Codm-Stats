import 'package:flutter_test/flutter_test.dart';
import 'package:codm_stats/main.dart';

void main() {
  testWidgets('abre a estrutura nativa e navega entre as cinco abas', (tester) async {
    await tester.pumpWidget(const CodmStatsApp());

    expect(find.text('CODM STATS'), findsOneWidget);
    expect(find.text('Partidas'), findsOneWidget);
    expect(find.text('Perfil'), findsOneWidget);
    expect(find.text('Análise'), findsOneWidget);
    expect(find.text('Backups'), findsOneWidget);
    expect(find.text('Sobre'), findsOneWidget);

    await tester.tap(find.text('Análise'));
    await tester.pumpAndSettle();
    expect(find.text('MÓDULO EM MIGRAÇÃO'), findsOneWidget);
  });
}
