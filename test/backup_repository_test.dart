import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:codm_stats/repositories/match_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('gera backup no formato compatível com o HTML', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('matches', jsonEncode([
      {'id':'m1','dateISO':'2026-12-03','date':'2026-12-03','map':'RAID',
       'score':'250-100','k':20,'d':10,'a':5,'acc':22.5,'impact':185,'o':'V'}
    ]));
    await prefs.setString('perfilNome', 'Player');
    await prefs.setString('perfilAvatar', '4');
    await prefs.setString('idioma', 'en');
    await prefs.setString('notas', '[]');

    final backup = await MatchRepository(prefs).createLegacyBackup();
    expect(backup['format'], 'codm-stats-backup');
    expect(backup['schemaVersion'], 1);
    final data = backup['data'] as Map<String, Object?>;
    expect(data['perfilNome'], 'Player');
    expect(data['perfilAvatar'], '4');
    expect(data['idioma'], 'en');
    expect(data['matches'], isA<String>());
    expect(jsonDecode(data['matches']! as String), isA<List>());
  });

  test('restaura backup válido e rejeita formato inválido sem apagar dados', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('matches', '[]');
    final repository = MatchRepository(prefs);
    final payload = jsonEncode({
      'format':'codm-stats-backup',
      'schemaVersion':1,
      'exportedAt':'2026-12-03T12:00:00.000Z',
      'data': {
        'matches': jsonEncode([
          {'id':'m1','dateISO':'2026-12-03','date':'2026-12-03','map':'RAID',
           'score':'250-100','k':20,'d':10,'a':5,'acc':22.5,'impact':185,'o':'V',
           'camposEmBranco':[]}
        ]),
        'perfilNome':'Restored',
        'perfilAvatar':'8',
        'perfilRegiao':'BR',
        'idioma':'es',
        'notas':'[]'
      }
    });

    expect(await repository.restoreLegacyBackup(payload), isTrue);
    expect(repository.profileName, 'Restored');
    expect(repository.language, 'es');
    expect(repository.getAll().single.map, 'RAID');
    expect(prefs.getString('perfilRegiao'), 'BR');

    expect(await repository.restoreLegacyBackup('{"format":"wrong"}'), isFalse);
    expect(repository.profileName, 'Restored');
    expect(repository.getAll(), hasLength(1));
  });
  test('exporta os bytes dos prints no backup portátil', () async {
    final temp = await Directory.systemTemp.createTemp('codm-export-test-');
    addTearDown(() async { if (await temp.exists()) await temp.delete(recursive: true); });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => temp.path);
    addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), null));

    final image = File('${temp.path}/match.webp');
    await image.writeAsBytes([1, 2, 3, 4, 5]);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('matches', jsonEncode([
      {'id':'with-print','dateISO':'2026-12-03','date':'03/12/2026','map':'RAID',
       'score':'3-1','k':20,'d':10,'a':5,'printPartida':image.path}
    ]));
    final backup = await MatchRepository(prefs).createLegacyBackup();
    final data = backup['data'] as Map<String, String>;
    final records = jsonDecode(data['matches']!) as List;
    final printData = records.single['printPartida'] as String;
    expect(printData, startsWith('data:image/webp;base64,'));
    expect(base64Decode(printData.split(',').last), [1, 2, 3, 4, 5]);
  });

}
