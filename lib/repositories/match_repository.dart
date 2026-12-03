import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/match_record.dart';

/// Persiste no dispositivo, mantendo a chave de histórico usada pelo HTML.
class MatchRepository {
  MatchRepository(this._preferences);

  static const storageKey = 'matches';
  static const profileNameKey = 'perfilNome';
  static const avatarKey = 'perfilAvatar';
  static const languageKey = 'idioma';
  static const kdGoalKey = 'premiumKdGoalTarget';

  final SharedPreferences _preferences;

  List<MatchRecord> getAll() {
    final raw = _preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => MatchRecord.fromJson(
                item.map((key, value) => MapEntry(key.toString(), value)),
              ))
          .toList(growable: false);
    } on FormatException {
      return const [];
    }
  }

  Future<bool> save(MatchRecord record) async {
    final records = getAll().where((item) => item.id != record.id).toList();
    records.insert(0, record);
    // O HTML oficial limita o histórico principal às 20 partidas mais recentes.
    final payload = records.take(20).map((item) => item.toLegacyJson()).toList();
    return _preferences.setString(storageKey, jsonEncode(payload));
  }

  Future<bool> delete(String id) async {
    final records = getAll().where((item) => item.id != id);
    return _preferences.setString(
      storageKey,
      jsonEncode(records.map((item) => item.toLegacyJson()).toList()),
    );
  }

  Future<bool> replaceAll(List<MatchRecord> records) {
    return _preferences.setString(
      storageKey,
      jsonEncode(records.take(20).map((item) => item.toLegacyJson()).toList()),
    );
  }

  String get profileName => _preferences.getString(profileNameKey) ?? '';
  Future<bool> saveProfileName(String value) =>
      _preferences.setString(profileNameKey, value);

  int get avatarId => _preferences.getInt(avatarKey) ??
      int.tryParse(_preferences.getString(avatarKey) ?? '') ?? 1;
  Future<bool> saveAvatarId(int value) =>
      _preferences.setString(avatarKey, value.toString());

  String get language => _preferences.getString(languageKey) ?? 'pt';
  Future<bool> saveLanguage(String value) =>
      _preferences.setString(languageKey, value);

  double get kdGoal =>
      double.tryParse(_preferences.getString(kdGoalKey) ?? '') ?? 1.5;
  Future<bool> saveKdGoal(double value) =>
      _preferences.setString(kdGoalKey, value.toStringAsFixed(2));
}
