import 'dart:convert';
import 'dart:io';

import 'package:codm_stats/main.dart';
import 'package:codm_stats/repositories/match_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory documentsDirectory;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    documentsDirectory = await Directory.systemTemp.createTemp('codm-restore-test-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => documentsDirectory.path);
  });
  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), null);
    if (await documentsDirectory.exists()) await documentsDirectory.delete(recursive: true);
  });

  Map<String, Object?> matchForBackup(int index, {bool includePrints = true}) {
    if (index == 0) {
      final record = <String, Object?>{
        'id': 'backup-incomplete',
        'dateISO': '2026-11-29',
        'date': '29/11/2026',
        'map': 'DESCONHECIDO',
        'mode': '',
        'score': '9-6',
        'k': 15,
        'd': 7,
        'a': 3,
        'acc': 22.5,
        'impact': 154,
        'o': 'VITÓRIA',
        'kd': '2.57',
        'camposEmBranco': ['map'],
        'printPartida': 'data:image/webp;base64,AAECAw==',
        'printIncompleto': 'data:image/webp;base64,BAUGBw==',
      };
      if (!includePrints) {
        record.remove('printPartida');
        record.remove('printIncompleto');
      }
      return record;
    }
    return {
      'id': 'backup-$index',
      'dateISO': '2026-11-${(index + 1).toString().padLeft(2, '0')}',
      'date': '${(index + 1).toString().padLeft(2, '0')}/11/2026',
      'map': 'RAID',
      'mode': 'CONTROLE',
      'score': '3-1',
      'k': 18 + index,
      'd': 7,
      'a': 4,
      'acc': 28.5,
      'impact': 165,
      'o': index.isEven ? 'VITÓRIA' : 'DERROTA',
      'kd': '3.14',
      'camposEmBranco': <String>[],
    };
  }

  String backupJson({bool includeAll = true, bool includePrints = true}) {
    final matches = List.generate(includeAll ? 19 : 2,
        (index) => matchForBackup(index, includePrints: includePrints));
    return jsonEncode({
      'format': 'codm-stats-backup',
      'schemaVersion': 1,
      'exportedAt': '2026-11-29T14:38:28.976Z',
      'data': {
        'matches': jsonEncode(matches),
        'perfilNome': 'JOGADOR TESTE',
        'perfilAvatar': '1',
        'perfilRegiao': '',
        'idioma': 'pt',
      },
    });
  }

  test('restaura backup legado com 19 partidas e preserva prints Base64', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = MatchRepository(preferences);

    expect(await repository.restoreLegacyBackup(backupJson()), isTrue);

    final restored = repository.getAll();
    expect(restored, hasLength(19));
    expect(repository.profileName, 'JOGADOR TESTE');
    expect(repository.avatarId, 1);
    expect(repository.language, 'pt');
    expect(restored.first.id, 'backup-incomplete');
    expect(restored.first.isComplete, isFalse);
    expect(restored.first.missingFields, contains('map'));
    expect(restored.first.printPartida, isA<String>());
    expect(restored.first.printIncompleto, isA<String>());
    final completePrint = File(restored.first.printPartida! as String);
    final incompletePrint = File(restored.first.printIncompleto! as String);
    expect(await completePrint.exists(), isTrue);
    expect(await incompletePrint.exists(), isTrue);
    expect(await completePrint.readAsBytes(), [0, 1, 2, 3]);
    expect(await incompletePrint.readAsBytes(), [4, 5, 6, 7]);
    expect(restored.skip(1).every((record) => record.isComplete), isTrue);
  });

  test('backup inválido não substitui histórico já salvo', () async {
    SharedPreferences.setMockInitialValues({
      'matches': jsonEncode([matchForBackup(1)]),
      'perfilNome': 'PERFIL ANTERIOR',
    });
    final preferences = await SharedPreferences.getInstance();
    final repository = MatchRepository(preferences);
    final before = repository.getAll().single.id;

    final invalid = backupJson().replaceFirst('"schemaVersion":1', '"schemaVersion":99');
    expect(await repository.restoreLegacyBackup(invalid), isFalse);
    expect(repository.getAll().single.id, before);
    expect(repository.profileName, 'PERFIL ANTERIOR');
  });

  testWidgets('Partidas exibe o histórico depois de restaurar o backup', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = MatchRepository(preferences);

    expect(await repository.restoreLegacyBackup(
      backupJson(includePrints: false),
    ), isTrue);
    await tester.pumpWidget(CodmStatsApp(preferences: preferences));
    await tester.pumpAndSettle();

    final restoredCard = find.byKey(const Key('history-card-backup-incomplete'));
    await tester.scrollUntilVisible(restoredCard, 220,
      scrollable: find.byType(Scrollable).first);
    expect(restoredCard, findsOneWidget);
    expect(find.byKey(const Key('history-map-backup-incomplete')), findsOneWidget);
    expect(find.text('INCOMPLETA'), findsOneWidget);
    expect(find.textContaining('9-6'), findsOneWidget);
    expect(find.text('15 KILLS'), findsOneWidget);
    expect(find.descendant(of: restoredCard, matching: find.text('7 DEATHS')), findsOneWidget);
    expect(find.text('3 ASSISTS'), findsOneWidget);
    expect(find.byKey(const Key('history-edit-backup-incomplete')), findsOneWidget);
    expect(find.byKey(const Key('history-delete-backup-incomplete')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
