import 'dart:ui' as ui;

import 'package:home_widget/home_widget.dart';

import '../models/match_record.dart';

class RivalHomeWidgetSnapshot {
  const RivalHomeWidgetSnapshot({
    required this.title,
    required this.kd,
    required this.delta,
    required this.results,
  });

  final String title;
  final String kd;
  final String delta;
  final List<String> results;
}

class RivalHomeWidgetService {
  const RivalHomeWidgetService._();

  static const providerName = 'RivalHomeWidgetProvider';

  static String get deviceLanguage {
    final code = ui.PlatformDispatcher.instance.locale.languageCode.toLowerCase();
    return const ['pt', 'en', 'es'].contains(code) ? code : 'pt';
  }

  static RivalHomeWidgetSnapshot buildSnapshot({
    required List<MatchRecord> records,
    required String language,
  }) {
    // The home widget summarizes already-saved match records. Do not reuse
    // MatchRecord.isComplete here: that getter also enforces the current
    // map/mode score catalog, which can exclude valid historical matches
    // when CODM adds maps or the score rules evolve. The widget only needs
    // a persisted, dated record with no unresolved fields and a known result.
    final ordered = records.where((record) =>
      record.missingFields.isEmpty &&
      record.date.millisecondsSinceEpoch > 0 &&
      record.map.trim().isNotEmpty &&
      record.score.trim().isNotEmpty &&
      _hasKnownOutcome(record.outcome)
    ).toList()
      ..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        return byDate != 0 ? byDate : b.id.compareTo(a.id);
      });
    final recent = ordered.take(5).toList(growable: false);
    final previous = ordered.skip(5).take(5).toList(growable: false);
    final currentKd = _kd(ordered);
    final delta = ordered.length >= 10 ? _kd(recent) - _kd(previous) : null;

    return RivalHomeWidgetSnapshot(
      title: switch (language) {
        'en' => 'LAST 5 MATCHES',
        'es' => 'ÚLTIMOS 5 PARTIDOS',
        _ => 'ÚLTIMAS 5 PARTIDAS',
      },
      kd: ordered.isEmpty ? '—' : currentKd.toStringAsFixed(2),
      delta: delta == null
          ? '—'
          : '${delta > 0 ? '+' : ''}${delta.toStringAsFixed(2)}',
      results: List<String>.generate(
        5,
        (index) => index >= recent.length
            ? '—'
            : _resultLetter(recent[index].outcome, language),
        growable: false,
      ),
    );
  }

  static bool _hasKnownOutcome(String outcome) => RegExp(
    r'^(VIT[ÓO]RIA|VICTORIA|VICTORY|DERROTA|DEFEAT|DEFEATED|LOSS)
    final ka = records.fold<int>(0, (sum, r) => sum + r.kills + r.assists);
    final deaths = records.fold<int>(0, (sum, r) => sum + r.deaths);
    return ka / (deaths > 0 ? deaths : 1);
  }

  static String _resultLetter(String outcome, String language) {
    final value = outcome.trim().toUpperCase();
    final isWin = RegExp(
      r'VIT[ÓO]RIA|VICTORIA|VICTORY|\bWIN\b',
      caseSensitive: false,
    ).hasMatch(value);
    if (isWin) return language == 'en' ? 'W' : 'V';
    final isLoss = RegExp(
      r'DERROTA|DEFEAT|\bLOSS\b',
      caseSensitive: false,
    ).hasMatch(value);
    if (isLoss) return language == 'en' ? 'L' : 'D';
    return '—';
  }

  static Future<void> sync({
    required List<MatchRecord> records,
    required String language,
  }) async {
    final snapshot = buildSnapshot(records: records, language: language);
    try {
      await HomeWidget.saveWidgetData<String>('rival_widget_title', snapshot.title);
      await HomeWidget.saveWidgetData<String>('rival_widget_kd', snapshot.kd);
      await HomeWidget.saveWidgetData<String>('rival_widget_delta', snapshot.delta);
      for (var i = 0; i < 5; i++) {
        final result = snapshot.results[i];
        await HomeWidget.saveWidgetData<String>('rival_widget_result_$i', result);
        await HomeWidget.saveWidgetData<String>(
          'rival_widget_result_state_$i',
          result == '—'
              ? 'empty'
              : (result == 'V' || result == 'W' ? 'win' : 'loss'),
        );
      }
      await HomeWidget.updateWidget(name: providerName);
    } catch (_) {
      // Launcher/plugin failure must never block the RIVAL match workflow.
    }
  }
}
,
    caseSensitive: false,
  ).hasMatch(outcome.trim());

  static double _kd(List<MatchRecord> records) {
    final ka = records.fold<int>(0, (sum, r) => sum + r.kills + r.assists);
    final deaths = records.fold<int>(0, (sum, r) => sum + r.deaths);
    return ka / (deaths > 0 ? deaths : 1);
  }

  static String _resultLetter(String outcome, String language) {
    final value = outcome.trim().toUpperCase();
    final isWin = RegExp(
      r'VIT[ÓO]RIA|VICTORIA|VICTORY|\bWIN\b',
      caseSensitive: false,
    ).hasMatch(value);
    if (isWin) return language == 'en' ? 'W' : 'V';
    final isLoss = RegExp(
      r'DERROTA|DEFEAT|\bLOSS\b',
      caseSensitive: false,
    ).hasMatch(value);
    if (isLoss) return language == 'en' ? 'L' : 'D';
    return '—';
  }

  static Future<void> sync({
    required List<MatchRecord> records,
    required String language,
  }) async {
    final snapshot = buildSnapshot(records: records, language: language);
    try {
      await HomeWidget.saveWidgetData<String>('rival_widget_title', snapshot.title);
      await HomeWidget.saveWidgetData<String>('rival_widget_kd', snapshot.kd);
      await HomeWidget.saveWidgetData<String>('rival_widget_delta', snapshot.delta);
      for (var i = 0; i < 5; i++) {
        final result = snapshot.results[i];
        await HomeWidget.saveWidgetData<String>('rival_widget_result_$i', result);
        await HomeWidget.saveWidgetData<String>(
          'rival_widget_result_state_$i',
          result == '—'
              ? 'empty'
              : (result == 'V' || result == 'W' ? 'win' : 'loss'),
        );
      }
      await HomeWidget.updateWidget(name: providerName);
    } catch (_) {
      // Launcher/plugin failure must never block the RIVAL match workflow.
    }
  }
}
