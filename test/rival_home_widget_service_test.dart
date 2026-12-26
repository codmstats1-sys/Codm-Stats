import 'package:flutter_test/flutter_test.dart';
import 'package:rival/models/match_record.dart';
import 'package:rival/services/rival_home_widget_service.dart';

MatchRecord widgetMatch({
  required String id,
  required int day,
  required int kills,
  required int deaths,
  required int assists,
  required String outcome,
}) => MatchRecord(
  id: id,
  date: DateTime(2026, 12, day),
  mode: 'CONTROLE',
  map: 'RAID',
  score: '3-1',
  kills: kills,
  deaths: deaths,
  assists: assists,
  impact: 180,
  accuracy: 25,
  outcome: outcome,
);

void main() {
  group('RIVAL Home Widget snapshot', () {
    test('uses latest five results and full-history KD', () {
      final records = List.generate(
        10,
        (i) => widgetMatch(
          id: 'm$i',
          day: i + 1,
          kills: i < 5 ? 20 : 10,
          deaths: 10,
          assists: 0,
          outcome: i.isEven ? 'VITÓRIA' : 'DERROTA',
        ),
      );
      final snapshot = RivalHomeWidgetService.buildSnapshot(
        records: records,
        language: 'pt',
      );
      expect(snapshot.title, 'ÚLTIMAS 5 PARTIDAS');
      expect(snapshot.kd, '1.50');
      expect(snapshot.results, ['D', 'V', 'D', 'V', 'D']);
      expect(snapshot.delta, '-1.00');
    });

    test('localizes title and result letters in English and Spanish', () {
      final records = [
        widgetMatch(
          id: '1',
          day: 1,
          kills: 20,
          deaths: 10,
          assists: 5,
          outcome: 'VICTORY',
        ),
        widgetMatch(
          id: '2',
          day: 2,
          kills: 10,
          deaths: 10,
          assists: 0,
          outcome: 'DEFEAT',
        ),
      ];
      final en = RivalHomeWidgetService.buildSnapshot(
        records: records,
        language: 'en',
      );
      final es = RivalHomeWidgetService.buildSnapshot(
        records: records,
        language: 'es',
      );
      expect(en.title, 'LAST 5 MATCHES');
      expect(en.results, ['L', 'W', '—', '—', '—']);
      expect(es.title, 'ÚLTIMOS 5 PARTIDOS');
      expect(es.results, ['D', 'V', '—', '—', '—']);
    });

    test('includes saved matches outside the current map score catalog', () {
      final record = MatchRecord(
        id: 'legacy-map',
        date: DateTime(2026, 12, 20),
        mode: 'ZONA DE CONFLITO',
        map: 'MAPA ADICIONADO RECENTEMENTE',
        score: '250-100',
        kills: 18,
        deaths: 9,
        assists: 6,
        impact: 180,
        accuracy: 25,
        outcome: 'VITÓRIA',
      );
      expect(record.isComplete, isFalse);
      final snapshot = RivalHomeWidgetService.buildSnapshot(
        records: [record],
        language: 'pt',
      );
      expect(snapshot.kd, '2.67');
      expect(snapshot.results, ['V', '—', '—', '—', '—']);
    });

    test('does not calculate trend before ten complete matches', () {
      final snapshot = RivalHomeWidgetService.buildSnapshot(
        records: [
          widgetMatch(
            id: '1',
            day: 1,
            kills: 20,
            deaths: 10,
            assists: 5,
            outcome: 'VITÓRIA',
          ),
        ],
        language: 'pt',
      );
      expect(snapshot.kd, '2.50');
      expect(snapshot.delta, '—');
      expect(snapshot.results, ['V', '—', '—', '—', '—']);
    });

    test('returns stable empty values without match history', () {
      final snapshot = RivalHomeWidgetService.buildSnapshot(
        records: const [],
        language: 'pt',
      );
      expect(snapshot.kd, '—');
      expect(snapshot.delta, '—');
      expect(snapshot.results, ['—', '—', '—', '—', '—']);
    });
  });
}
