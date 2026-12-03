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

  factory MatchRecord.fromJson(Map<String, Object?> json) {
    return MatchRecord(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      mode: json['mode'] as String? ?? '',
      map: json['map'] as String? ?? '',
      score: json['score'] as String? ?? '',
      kills: (json['kills'] as num?)?.toInt() ?? 0,
      deaths: (json['deaths'] as num?)?.toInt() ?? 0,
      assists: (json['assists'] as num?)?.toInt() ?? 0,
      points: (json['points'] as num?)?.toInt(),
      objectiveTime: json['objectiveTime'] as String?,
      impact: (json['impact'] as num?)?.toInt(),
      accuracy: (json['accuracy'] as num?)?.toDouble(),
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
      };
}
