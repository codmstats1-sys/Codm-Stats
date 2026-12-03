class MatchRecord {
  const MatchRecord({
    required this.id,
    required this.date,
    required this.mode,
    required this.map,
    required this.score,
    required this.kills,
    required this.deaths,
    required this.assists,
    this.points,
    this.objectiveTime,
    this.impact,
    this.accuracy,
    this.outcome = '',
    this.missingFields = const [],
    this.printPartida,
    this.printIncompleto,
  });

  final String id;
  final DateTime date;
  final String mode;
  final String map;
  final String score;
  final int kills;
  final int deaths;
  final int assists;
  final int? points;
  final String? objectiveTime;
  final int? impact;
  final double? accuracy;
  final String outcome;
  final List<String> missingFields;
  final Object? printPartida;
  final Object? printIncompleto;

  // A partida só entra nos indicadores quando os campos obrigatórios
  // registrados pelo formulário/HTML estão completos e têm valores.
  bool get isComplete =>
      missingFields.isEmpty &&
      map.trim().isNotEmpty &&
      score.trim().isNotEmpty &&
      kills >= 0 &&
      deaths >= 0 &&
      assists >= 0 &&
      accuracy != null &&
      accuracy! >= 0 &&
      impact != null &&
      impact! >= 0 &&
      outcome.trim().isNotEmpty &&
      date.millisecondsSinceEpoch > 0;

  factory MatchRecord.fromJson(Map<String, Object?> json) {
    final isoValue = json['dateISO'];
    final dateValue =
        isoValue is String && isoValue.isNotEmpty ? isoValue : json['date'];
    return MatchRecord(
      id: json['id'] as String? ?? '',
      date: _parseDate(dateValue) ?? DateTime.fromMillisecondsSinceEpoch(0),
      mode: json['mode'] as String? ?? '',
      map: json['map'] as String? ?? '',
      score: json['score'] as String? ?? '',
      kills: ((json['kills'] ?? json['k']) as num?)?.toInt() ?? 0,
      deaths: ((json['deaths'] ?? json['d']) as num?)?.toInt() ?? 0,
      assists: ((json['assists'] ?? json['a']) as num?)?.toInt() ?? 0,
      points: (json['points'] as num?)?.toInt(),
      objectiveTime: json['objectiveTime'] as String?,
      impact: (json['impact'] as num?)?.toInt(),
      accuracy: ((json['accuracy'] ?? json['acc']) as num?)?.toDouble(),
      outcome: json['outcome'] as String? ?? json['o'] as String? ?? '',
      missingFields: ((json['missingFields'] ?? json['camposEmBranco']) as List?)
              ?.map((value) => value.toString())
              .toList() ??
          const [],
      printPartida: json['printPartida'],
      printIncompleto: json['printIncompleto'],
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is! String || value.trim().isEmpty) return null;
    final iso = DateTime.tryParse(value);
    if (iso != null) return iso;
    final br = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$')
        .firstMatch(value.trim());
    if (br == null) return null;
    return DateTime(
      int.parse(br.group(3)!),
      int.parse(br.group(2)!),
      int.parse(br.group(1)!),
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'mode': mode,
        'map': map,
        'score': score,
        'kills': kills,
        'deaths': deaths,
        'assists': assists,
        'points': points,
        'objectiveTime': objectiveTime,
        'impact': impact,
        'accuracy': accuracy,
        'outcome': outcome,
        'missingFields': missingFields,
        'printPartida': printPartida,
        'printIncompleto': printIncompleto,
      };

  Map<String, Object?> toLegacyJson() {
    final hasDate = !missingFields.contains('date') &&
        date.millisecondsSinceEpoch > 0;
    final iso = hasDate ? date.toIso8601String().split('T').first : '';
    final br = hasDate
        ? '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year.toString().padLeft(4, '0')}'
        : '';
    return {
      'id': id,
      'dateISO': iso,
      'date': br,
      'mode': mode,
      'map': map,
      'score': score,
      'k': kills,
      'd': deaths,
      'a': assists,
      'acc': accuracy ?? 0,
      'impact': impact ?? 0,
      'o': outcome,
      'kd': ((kills + assists) / (deaths > 0 ? deaths : 1))
          .toStringAsFixed(2),
      'camposEmBranco': missingFields,
      if (printPartida != null) 'printPartida': printPartida,
      if (printIncompleto != null) 'printIncompleto': printIncompleto,
    };
  }
}
