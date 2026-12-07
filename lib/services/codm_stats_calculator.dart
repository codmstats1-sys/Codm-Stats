import '../models/match_record.dart';

enum IndicatorLevel { bad, medium, good, noData }

class MapPerformance {
  const MapPerformance({
    required this.map,
    required this.matches,
    required this.kills,
    required this.deaths,
    required this.assists,
    required this.normalKd,
  });

  final String map;
  final int matches;
  final int kills;
  final int deaths;
  final int assists;
  final double? normalKd;
}

class CodmStatsCalculator {
  const CodmStatsCalculator._();

  /// Regra confirmada: KD normal = (baixas + assistências) / mortes.
  /// Replica a regra do HTML: mortes zero usa denominador mínimo 1.
  static double? normalKd({
    required int kills,
    required int assists,
    required int deaths,
  }) {
    if (kills < 0 || assists < 0 || deaths < 0) return null;
    return (kills + assists) / (deaths > 0 ? deaths : 1);
  }

  static IndicatorLevel kdLevel(double? kd) {
    if (kd == null) return IndicatorLevel.noData;
    if (kd < 1.50) return IndicatorLevel.bad;
    if (kd < 1.70) return IndicatorLevel.medium;
    return IndicatorLevel.good;
  }

  static IndicatorLevel impactLevel(num? impact) {
    if (impact == null || impact <= 0 || impact > 200) {
      return IndicatorLevel.noData;
    }
    // Reproduz as faixas do HTML oficial: <1,30 vermelho; 1,30–1,59 amarelo; >=1,60 verde.
    if (impact < 130) return IndicatorLevel.bad;
    if (impact < 160) return IndicatorLevel.medium;
    return IndicatorLevel.good;
  }

  /// Consolida o desempenho por mapa, sem separar por modo.
  static List<MapPerformance> byMap(Iterable<MatchRecord> records) {
    final grouped = <String, List<MatchRecord>>{};
    for (final record in records.where((item) => item.isComplete)) {
      grouped.putIfAbsent(record.map, () => []).add(record);
    }

    final result = grouped.entries.map((entry) {
      final matches = entry.value;
      final kills = matches.fold<int>(0, (sum, m) => sum + m.kills);
      final deaths = matches.fold<int>(0, (sum, m) => sum + m.deaths);
      final assists = matches.fold<int>(0, (sum, m) => sum + m.assists);
      return MapPerformance(
        map: entry.key,
        matches: matches.length,
        kills: kills,
        deaths: deaths,
        assists: assists,
        normalKd: normalKd(kills: kills, assists: assists, deaths: deaths),
      );
    }).toList();

    result.sort((a, b) => a.map.toLowerCase().compareTo(b.map.toLowerCase()));
    return result;
  }
}
