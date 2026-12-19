import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:codm_stats/models/match_record.dart';
import 'package:codm_stats/repositories/match_repository.dart';

MatchRecord record(String id, String map) => MatchRecord(
  id: id,
  date: DateTime(2026, 12, 11),
  mode: MatchRecord.modeForMap(map),
  map: map,
  score: '3-1',
  kills: 20,
  deaths: 10,
  assists: 4,
  impact: 180,
  accuracy: 30,
  outcome: 'VITÓRIA',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saveAll persists selected records atomically and preserves print paths', () async {
    final preferences = await SharedPreferences.getInstance();
    final repository = MatchRepository(preferences);
    await repository.save(record('existing', 'RAID'));

    final first = MatchRecord(
      id: 'batch-1',
      date: DateTime(2026, 12, 11),
      mode: 'CONTROLE',
      map: 'RAID',
      score: '3-1',
      kills: 25,
      deaths: 10,
      assists: 5,
      impact: 180,
      accuracy: 30,
      outcome: 'VITÓRIA',
      printPartida: '/documents/match_prints/batch-1.jpg',
    );
    final second = MatchRecord(
      id: 'batch-2',
      date: DateTime(2026, 12, 11),
      mode: 'LOCALIZAR E DESTRUIR',
      map: 'FIRING RANGE',
      score: '9-3',
      kills: 18,
      deaths: 11,
      assists: 3,
      impact: 170,
      accuracy: 27,
      outcome: 'VITÓRIA',
      printPartida: '/documents/match_prints/batch-2.png',
    );

    expect(await repository.saveAll([first, second]), isTrue);
    final saved = repository.getAll();
    expect(saved.map((item) => item.id), ['batch-1', 'batch-2', 'existing']);
    expect(saved[0].printPartida, first.printPartida);
    expect(saved[1].printPartida, second.printPartida);
  });

  test('saveAll replaces matching IDs and preserves complete history beyond 20 records', () async {
    final preferences = await SharedPreferences.getInstance();
    final repository = MatchRepository(preferences);
    for (var i = 0; i < 25; i++) {
      await repository.save(record('old-$i', 'RAID'));
    }

    final replacement = record('old-0', 'RAID');
    final newest = List.generate(3, (i) => record('new-$i', 'RAID'));
    expect(await repository.saveAll([replacement, ...newest]), isTrue);

    final saved = repository.getAll();
    // 25 originals, with old-0 replaced in place at the front, plus 3 new IDs.
    expect(saved, hasLength(28));
    expect(saved.where((item) => item.id == 'old-0'), hasLength(1));
    expect(saved.take(3).map((item) => item.id), ['old-0', 'new-0', 'new-1']);
    expect(saved.any((item) => item.id == 'old-24'), isTrue);
  });

  test('deleteAll removes every match record', () async {
    final preferences = await SharedPreferences.getInstance();
    final repository = MatchRepository(preferences);
    await repository.save(record('delete-1', 'RAID'));
    await repository.save(record('delete-2', 'SUMMIT'));

    expect(repository.getAll(), hasLength(2));
    expect(await repository.deleteAll(), isTrue);
    expect(repository.getAll(), isEmpty);
  });
}
