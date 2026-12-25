import 'package:flutter_test/flutter_test.dart';
import 'package:rival/models/match_record.dart';
import 'package:rival/services/rival_stats_calculator.dart';

void main() {
  group('Formatação de KD', () {
    test('mantém ponto decimal em qualquer idioma e precisão', () {
      expect(RivalStatsCalculator.formatKd(1.5), '1.50');
      expect(RivalStatsCalculator.formatKd(1.69), '1.69');
      expect(RivalStatsCalculator.formatKd(2.57), '2.57');
      expect(RivalStatsCalculator.formatKd(1.5, decimals: 1), '1.5');
      expect(RivalStatsCalculator.formatKd(-0.25), '-0.25');
    });
  });

  group('KD normal', () {
    test('uses kills plus assists divided by deaths', () {
      expect(
        RivalStatsCalculator.normalKd(kills: 20, assists: 10, deaths: 10),
        3.0,
      );
    });

    test('uses a minimum denominator of one when deaths are zero', () {
      expect(
        RivalStatsCalculator.normalKd(kills: 20, assists: 10, deaths: 0),
        30.0,
      );
    });

    test('applies the approved profile ranges', () {
      expect(RivalStatsCalculator.kdLevel(1.29), IndicatorLevel.bad);
      expect(RivalStatsCalculator.kdLevel(1.30), IndicatorLevel.medium);
      expect(RivalStatsCalculator.kdLevel(1.49), IndicatorLevel.medium);
      expect(RivalStatsCalculator.kdLevel(1.50), IndicatorLevel.good);
      expect(RivalStatsCalculator.kdLevel(null), IndicatorLevel.noData);
    });
  });

  test('formats impact KD with the decimal after the first digit', () {
    expect(RivalStatsCalculator.impactKd(180).toStringAsFixed(2), '1.80');
    expect(RivalStatsCalculator.impactKd(183).toStringAsFixed(2), '1.83');
  });

  group('Impact', () {
    test('applies the approved ranges', () {
      // KD de Impacto exibido: 0,00–1,39 vermelho; 1,40–1,59 amarelo; 1,60+ verde.
      // A função recebe o Impacto bruto antes da divisão por 100.
      expect(RivalStatsCalculator.impactLevel(0), IndicatorLevel.noData);
      expect(RivalStatsCalculator.impactLevel(139.99), IndicatorLevel.bad);
      expect(RivalStatsCalculator.impactLevel(140), IndicatorLevel.medium);
      expect(RivalStatsCalculator.impactLevel(159.99), IndicatorLevel.medium);
      expect(RivalStatsCalculator.impactLevel(160), IndicatorLevel.good);
      expect(RivalStatsCalculator.impactLevel(200), IndicatorLevel.good);
      expect(RivalStatsCalculator.impactLevel(201), IndicatorLevel.good);
      expect(RivalStatsCalculator.impactLevel(250), IndicatorLevel.good);
      expect(RivalStatsCalculator.impactLevel(null), IndicatorLevel.noData);
    });
  });

  test('groups map performance across modes', () {
    final records = [
      MatchRecord(
        id: '1', date: DateTime(2026, 1, 1), mode: 'DOMINAÇÃO',
        map: 'RAID', score: '3-1', kills: 20, deaths: 10, assists: 5,
        accuracy: 30, impact: 180, outcome: 'VITÓRIA',
      ),
      MatchRecord(
        id: '2', date: DateTime(2026, 1, 2), mode: 'PONTO ESTRATÉGICO',
        map: 'RAID', score: '3-0', kills: 10, deaths: 5, assists: 5,
        accuracy: 25, impact: 175, outcome: 'DERROTA',
      ),
    ];

    final result = RivalStatsCalculator.byMap(records);
    expect(result, hasLength(1));
    expect(result.single.map, 'RAID');
    expect(result.single.matches, 2);
    expect(result.single.kills, 30);
    expect(result.single.deaths, 15);
    expect(result.single.assists, 10);
    // O KD por mapa do HTML usa somente baixas / mortes; assistências não entram.
    expect(result.single.mapKd, closeTo(2.0, 0.000001));
  });

  test('matches HTML averaging and win-rate rounding rules', () {
    expect(RivalStatsCalculator.averageImpact([null, 0, 150, 250]), 200);
    expect(RivalStatsCalculator.averageAccuracy([null, 50, 101]), 76);
    expect(RivalStatsCalculator.averageAccuracy([null, -1]), 0);
    expect(RivalStatsCalculator.roundedWinRate(wins: 1, total: 2), 50);
    expect(RivalStatsCalculator.roundedWinRate(wins: 2, total: 3), 67);
    expect(RivalStatsCalculator.roundedWinRate(wins: 0, total: 0), 0);
  });

  test('serializes and restores a match record', () {
    final original = MatchRecord(
      id: 'match-1',
      date: DateTime(2026, 12, 3, 13, 30),
      mode: 'DOMINAÇÃO',
      map: 'RAID',
      score: '250-100',
      kills: 25,
      deaths: 10,
      assists: 8,
      impact: 185,
      accuracy: 22.5,
      printPartida: 'data:image/png;base64,AAA',
      printIncompleto: 'data:image/png;base64,BBB',
    );

    final restored = MatchRecord.fromJson(original.toJson());
    expect(restored.id, original.id);
    expect(restored.date, original.date);
    expect(restored.kills, original.kills);
    expect(restored.impact, original.impact);
    expect(restored.accuracy, original.accuracy);
    expect(restored.printPartida, original.printPartida);
    expect(restored.printIncompleto, original.printIncompleto);
  });
  test('serializes legacy date, calculated KD and incomplete date', () {
    final record = MatchRecord(
      id: 'legacy-date',
      date: DateTime(2026, 12, 3),
      mode: 'CONTROLE',
      map: 'RAID',
      score: '3-1',
      kills: 20,
      deaths: 10,
      assists: 5,
      outcome: 'VITÓRIA',
    );
    final legacy = record.toLegacyJson();
    expect(legacy['dateISO'], '2026-12-03');
    expect(legacy['date'], '03/12/2026');
    expect(legacy['kd'], '2.50');
    expect(legacy['o'], 'VITÓRIA');

    final incomplete = MatchRecord(
      id: 'incomplete-date',
      date: DateTime(2026, 12, 3),
      mode: '',
      map: '',
      score: '-',
      kills: 0,
      deaths: 0,
      assists: 0,
      missingFields: const ['map', 'o', 'date'],
    ).toLegacyJson();
    expect(incomplete['dateISO'], '');
    expect(incomplete['date'], '');
  });

  test('only counts complete matches with official map score and result rules', () {
    final valid = MatchRecord(
      id: 'valid', date: DateTime(2026, 12, 3), mode: 'CONTROLE',
      map: 'RAID', score: '3-1', kills: 20, deaths: 10, assists: 5,
      accuracy: 22.5, impact: 185, outcome: 'VITÓRIA',
    );
    expect(valid.isComplete, isTrue);

    final invalidScore = MatchRecord(
      id: 'invalid', date: DateTime(2026, 12, 3), mode: 'CONTROLE',
      map: 'RAID', score: '250-100', kills: 20, deaths: 10, assists: 5,
      accuracy: 22.5, impact: 185, outcome: 'VITÓRIA',
    );
    expect(invalidScore.isComplete, isFalse);

    final missingResult = MatchRecord(
      id: 'missing', date: DateTime(2026, 12, 3), mode: 'CONTROLE',
      map: 'RAID', score: '3-1', kills: 20, deaths: 10, assists: 5,
      accuracy: 22.5, impact: 185,
    );
    expect(missingResult.isComplete, isFalse);
  });

  test('matches official map-to-mode and score validation rules', () {
    expect(MatchRecord.modeForMap('RAID'), 'CONTROLE');
    expect(MatchRecord.modeForMap('CROSSROADS STRIKE'), 'CONTROLE');
    expect(MatchRecord.modeForMap('HACIENDA'), 'ZONA DE CONFLITO');
    expect(MatchRecord.modeForMap('FIRING RANGE'), 'LOCALIZAR E DESTRUIR');

    expect(MatchRecord.isValidScoreForMap('HACIENDA', '250-180'), isTrue);
    expect(MatchRecord.isValidScoreForMap('HACIENDA', '249-180'), isFalse);
    expect(MatchRecord.isValidScoreForMap('RAID', '3-2'), isTrue);
    expect(MatchRecord.isValidScoreForMap('RAID', '4-2'), isFalse);
    // Tempo normal: vencedor chega a 9 com pelo menos 2 rounds de vantagem.
    expect(MatchRecord.isValidScoreForMap('FIRING RANGE', '5-9'), isTrue);
    expect(MatchRecord.isValidScoreForMap('FIRING RANGE', '9-7'), isTrue);
    expect(MatchRecord.isValidScoreForMap('FIRING RANGE', '9-8'), isFalse);
    // Prorrogação: diferença exata de 2, placar entre 10-8 e 20-18.
    expect(MatchRecord.isValidScoreForMap('FIRING RANGE', '10-8'), isTrue);
    expect(MatchRecord.isValidScoreForMap('FIRING RANGE', '10-7'), isFalse);
    expect(MatchRecord.isValidScoreForMap('FIRING RANGE', '20-18'), isTrue);
    expect(MatchRecord.isValidScoreForMap('FIRING RANGE', '20-19'), isFalse);
    expect(MatchRecord.isValidScoreForMap('FIRING RANGE', '21-19'), isFalse);
  });

}
