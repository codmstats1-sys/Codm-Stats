import '../models/match_record.dart';

enum IndicatorLevel { bad, medium, good, noData }

class MapPerformance {
  const MapPerformance({
    required this.map,
    required this.matches,
    required this.kills,
    required this.deaths,
    required this.assists,
    required this.mapKd,
  });

  final String map;
  final int matches;
  final int kills;
  final int deaths;
  final int assists;
  final double mapKd;
}

class RivalStatsCalculator {
  const RivalStatsCalculator._();

  /// Formatação única de KD: ponto decimal em todos os idiomas e telas.
  static String formatKd(num value, {int decimals = 2}) =>
      value.toStringAsFixed(decimals);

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
    if (kd < 1.30) return IndicatorLevel.bad;
    if (kd < 1.50) return IndicatorLevel.medium;
    return IndicatorLevel.good;
  }

  /// KD exibido por mapa no HTML: baixas / mortes (assistências não entram).
  static double mapKd({required int kills, required int deaths}) {
    if (kills < 0 || deaths < 0) return 0;
    return kills / (deaths > 0 ? deaths : 1);
  }

  /// Média de Impacto do HTML: somente valores numéricos finitos maiores que zero.
  /// Não impõe limite superior que não exista na regra da fonte.
  static double averageImpact(Iterable<num?> values) {
    final valid = values
        .where((value) => value != null && value.isFinite && value > 0)
        .map((value) => value!.toDouble())
        .toList();
    if (valid.isEmpty) return 0;
    return valid.reduce((a, b) => a + b) / valid.length;
  }

  /// Média de Precisão do HTML: valores numéricos finitos não negativos,
  /// arredondada para inteiro como Math.round().
  static int averageAccuracy(Iterable<num?> values) {
    final valid = values
        .where((value) => value != null && value.isFinite && value >= 0)
        .map((value) => value!.toDouble())
        .toList();
    if (valid.isEmpty) return 0;
    return (valid.reduce((a, b) => a + b) / valid.length).round();
  }

  /// Percentual arredondado antes de ser exibido e desenhado no anel do HTML.
  static int roundedWinRate({required int wins, required int total}) {
    if (total <= 0 || wins <= 0) return 0;
    return ((wins / total) * 100).round();
  }

  /// KD de impacto exibido no Perfil: média do Impacto dividida por 100.
  /// Ex.: média 180 => 1.80.
  static double impactKd(num averageImpact) => averageImpact / 100;

  static IndicatorLevel impactLevel(num? impact) {
    if (impact == null || !impact.isFinite || impact <= 0) {
      return IndicatorLevel.noData;
    }
    // KD de Impacto = média do Impacto / 100:
    // 0,00–1,39 vermelho; 1,40–1,59 amarelo; 1,60+ verde.
    if (impact < 140) return IndicatorLevel.bad;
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
        mapKd: mapKd(kills: kills, deaths: deaths),
      );
    }).toList();

    result.sort((a, b) => a.map.toLowerCase().compareTo(b.map.toLowerCase()));
    return result;
  }
}

// GO 222 final validation: HTML calculation parity.
