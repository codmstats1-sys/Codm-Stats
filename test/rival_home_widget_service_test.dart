import 'package:flutter_test/flutter_test.dart';
import 'package:codm_stats/models/match_record.dart';
import 'package:codm_stats/services/rival_home_widget_service.dart';

MatchRecord match({required String id, required int day, required int kills, required int deaths, required int assists, required String outcome}) => MatchRecord(
  id: id, date: DateTime(2026, 12, day), mode: 'CONTROLE', map: 'RAID', score: '3-1',
  kills: kills, deaths: deaths, assists: assists, impact: 180, accuracy: 25, outcome: outcome,
);

void main() {
  group('RIVAL Home Widget snapshot', () {
    test('uses latest five results and current full-history KD', () {
      final records = List.generate(10, (i) => match(id: 'm$i', day: i + 1, kills: i < 5 ? 20 : 10, deaths: 10, assists: 0, outcome: i.isEven ? 'VITÓRIA' : 'DERROTA'));
      final snapshot = RivalHomeWidgetService.buildSnapshot(records: records, language: 'pt');
      expect(snapshot.title, 'ÚLTIMAS 5 PARTIDAS');
      expect(snapshot.kd, '1.50');
      expect(snapshot.results, ['D', 'V', 'D', 'V', 'D']);
      expect(snapshot.delta, '-1.00');
    });
    test('localizes title and result letters in English and Spanish', () {
      final records = [match(id: '1', day: 1, kills: 20, deaths: 10, assists: 5, outcome: 'VICTORY'), match(id: '2', day: 2, kills: 10, deaths: 10, assists: 0, outcome: 'DEFEAT')];
      final en = RivalHomeWidgetService.buildSnapshot(records: records, language: 'en');
      final es = RivalHomeWidgetService.buildSnapshot(records: records, language: 'es');
      expect(en.title, 'LAST 5 MATCHES'); expect(en.results, ['L', 'W', '—', '—', '—']);
      expect(es.title, 'ÚLTIMOS 5 PARTIDOS'); expect(es.results, ['D', 'V', '—', '—', '—']);
    });
    test('does not invent a trend when fewer than ten complete matches exist', () {
      final records = [match(id: '1', day: 1, kills: 20, deaths: 10, assists: 5, outcome: 'VITÓRIA')];
      final snapshot = RivalHomeWidgetService.buildSnapshot(records: records, language: 'pt');
      expect(snapshot.kd, '2.50'); expect(snapshot.delta, '—'); expect(snapshot.results, ['V', '—', '—', '—', '—']);
    });
    test('returns stable no-data values for empty history', () {
      final snapshot = RivalHomeWidgetService.buildSnapshot(records: const [], language: 'pt');
      expect(snapshot.kd, '—'); expect(snapshot.delta, '—'); expect(snapshot.results, ['—', '—', '—', '—', '—']);
    });
  });
}