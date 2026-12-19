import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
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

  String? _stringValue(String key) {
    try {
      return _preferences.getString(key);
    } catch (_) {
      return null;
    }
  }

  int? _intValue(String key) {
    try {
      return _preferences.getInt(key);
    } catch (_) {
      return null;
    }
  }

  List<MatchRecord> getAll() {
    final raw = _preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final records = <MatchRecord>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        try {
          records.add(MatchRecord.fromJson(
            item.map((key, value) => MapEntry(key.toString(), value)),
          ));
        } catch (_) {
          // Um registro legado malformado não pode ocultar todo o histórico.
          // Os demais registros válidos continuam disponíveis para a tela.
          continue;
        }
      }
      return _ensureMapAddedAt(records);
    } catch (_) {
      // JSON inválido ou incompatível: não propagar erro para a inicialização.
      return const [];
    }
  }

  /// Backfills the first-observed timestamp for legacy maps once, then
  /// keeps that timestamp shared by every record for the same map.
  List<MatchRecord> _ensureMapAddedAt(List<MatchRecord> records) {
    final timestamps = <String, DateTime>{};
    for (final record in records) {
      final key = record.map.trim().toLowerCase();
      if (key.isEmpty) continue;
      final stamp = record.mapAddedAt;
      if (stamp != null) {
        final prior = timestamps[key];
        if (prior == null || stamp.isBefore(prior)) timestamps[key] = stamp;
      }
    }
    var changed = false;
    final now = DateTime.now();
    final normalized = <MatchRecord>[];
    for (final record in records) {
      final key = record.map.trim().toLowerCase();
      if (key.isEmpty) {
        normalized.add(record);
        continue;
      }
      final stamp = timestamps.putIfAbsent(key, () => now);
      if (record.mapAddedAt == null || record.mapAddedAt != stamp) {
        normalized.add(record.copyWith(mapAddedAt: stamp));
        changed = true;
      } else {
        normalized.add(record);
      }
    }
    if (changed) {
      _preferences.setString(storageKey,
        jsonEncode(normalized.map((item) => item.toLegacyJson()).toList()));
    }
    return normalized;
  }

  DateTime _mapTimestampFor(List<MatchRecord> records, String map,
      Map<String, DateTime> batchTimestamps) {
    final key = map.trim().toLowerCase();
    return batchTimestamps.putIfAbsent(key, () {
      for (final record in records) {
        if (record.map.trim().toLowerCase() == key &&
            record.mapAddedAt != null) return record.mapAddedAt!;
      }
      return DateTime.now();
    });
  }

  Future<bool> save(MatchRecord record) async {
    final existing = getAll();
    final records = existing.where((item) => item.id != record.id).toList();
    final stamped = record.copyWith(mapAddedAt: _mapTimestampFor(
      existing, record.map, <String, DateTime>{}));
    records.insert(0, stamped);
    // O HTML oficial limita o histórico principal às 20 partidas mais recentes.
    final payload = records.take(20).map((item) => item.toLegacyJson()).toList();
    return _preferences.setString(storageKey, jsonEncode(payload));
  }

  /// Persiste um lote em uma única gravação, sem duplicar IDs existentes.
  /// Mantém a ordem da fila (mais recente primeiro) e o limite oficial de 20.
  Future<bool> saveAll(List<MatchRecord> incoming) async {
    if (incoming.isEmpty) return true;
    final uniqueIncoming = <MatchRecord>[];
    final seenIds = <String>{};
    for (final record in incoming) {
      if (seenIds.add(record.id)) uniqueIncoming.add(record);
    }
    final incomingIds = uniqueIncoming.map((record) => record.id).toSet();
    final existing = getAll();
    final timestamps = <String, DateTime>{};
    final stampedIncoming = uniqueIncoming.map((record) => record.copyWith(
      mapAddedAt: _mapTimestampFor(existing, record.map, timestamps),
    )).toList();
    final merged = <MatchRecord>[
      ...stampedIncoming,
      ...existing.where((record) => !incomingIds.contains(record.id)),
    ];
    final payload = merged.take(20).map((record) => record.toLegacyJson()).toList();
    return _preferences.setString(storageKey, jsonEncode(payload));
  }

  Future<bool> deleteAll() async => _preferences.setString(storageKey, '[]');

  Future<bool> delete(String id) async {
    final records = getAll().where((item) => item.id != id);
    return _preferences.setString(
      storageKey,
      jsonEncode(records.map((item) => item.toLegacyJson()).toList()),
    );
  }

  String _imageExtension(String mimeOrPath) {
    final value = mimeOrPath.toLowerCase();
    if (value.contains('webp')) return '.webp';
    if (value.contains('png')) return '.png';
    if (value.contains('heic')) return '.heic';
    if (value.contains('gif')) return '.gif';
    return '.jpg';
  }

  String _imageMime(String path) {
    final extension = path.toLowerCase().split('.').last;
    switch (extension) {
      case 'png': return 'image/png';
      case 'webp': return 'image/webp';
      case 'heic': return 'image/heic';
      case 'gif': return 'image/gif';
      default: return 'image/jpeg';
    }
  }

  Future<String?> _printForBackup(Object? value) async {
    if (value == null) return null;
    final source = value.toString();
    if (source.isEmpty) return null;
    if (RegExp(r'^data:image/[^;]+;base64,').hasMatch(source)) return source;
    final file = File(source);
    if (!await file.exists()) {
      throw StateError('Print associado à partida não foi encontrado: $source');
    }
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) throw StateError('Print vazio: $source');
    return 'data:${_imageMime(source)};base64,${base64Encode(bytes)}';
  }

  /// Gera backup portátil: imagens locais são incorporadas como data URI Base64.
  Future<Map<String, Object?>> createLegacyBackup() async {
    final data = <String, String>{};
    final rawMatches = _stringValue(storageKey);
    if (rawMatches != null) {
      final decoded = jsonDecode(rawMatches);
      if (decoded is! List) throw const FormatException('Histórico inválido');
      final portableMatches = <Map<String, Object?>>[];
      for (final value in decoded) {
        if (value is! Map) continue;
        final record = Map<String, Object?>.from(value);
        record['printPartida'] = await _printForBackup(record['printPartida']);
        record['printIncompleto'] = await _printForBackup(record['printIncompleto']);
        if (record['printPartida'] == null) record.remove('printPartida');
        if (record['printIncompleto'] == null) record.remove('printIncompleto');
        portableMatches.add(record);
      }
      data['matches'] = jsonEncode(portableMatches);
    }
    for (final key in ['perfilNome', 'perfilRegiao', 'idioma']) {
      final value = _stringValue(key);
      if (value != null) data[key] = value;
    }
    final avatar = _stringValue(avatarKey) ?? _intValue(avatarKey)?.toString();
    if (avatar != null) data['perfilAvatar'] = avatar;

    return {
      'format': 'codm-stats-backup',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'data': data,
    };
  }

  Future<String> _restorePrintsToLocalFiles(String matchesJson) async {
    final decoded = jsonDecode(matchesJson);
    if (decoded is! List) throw const FormatException('Histórico inválido');
    var hasRecoverablePrint = false;
    for (final value in decoded) {
      if (value is! Map) continue;
      for (final field in ['printPartida', 'printIncompleto']) {
        final raw = value[field];
        if (raw is! String || raw.isEmpty) continue;
        if (RegExp(r'^data:image/[^;]+;base64,').hasMatch(raw) ||
            await File(raw).exists()) {
          hasRecoverablePrint = true;
        }
      }
    }
    if (!hasRecoverablePrint) {
      final normalized = decoded.map((value) {
        final record = Map<String, Object?>.from(value as Map);
        for (final field in ['printPartida', 'printIncompleto']) {
          final raw = record[field];
          if (raw is String && raw.isNotEmpty &&
              !RegExp(r'^data:image/[^;]+;base64,').hasMatch(raw)) {
            record.remove(field);
          }
        }
        return record;
      }).toList();
      return jsonEncode(normalized);
    }
    final directory = await getApplicationDocumentsDirectory();
    final printsDirectory = Directory('${directory.path}/match_prints');
    await printsDirectory.create(recursive: true);
    final createdFiles = <File>[];
    final restoredBySource = <String, String>{};
    try {
      final records = <Map<String, Object?>>[];
      var index = 0;
      for (final value in decoded) {
        if (value is! Map) throw const FormatException('Partida inválida');
        final record = Map<String, Object?>.from(value);
        for (final field in ['printPartida', 'printIncompleto']) {
          final raw = record[field];
          if (raw is! String || raw.isEmpty) continue;
          if (restoredBySource.containsKey(raw)) {
            record[field] = restoredBySource[raw];
            continue;
          }
          Uint8List? bytes;
          var extension = _imageExtension(raw);
          final dataUri = RegExp(r'^data:(image/[^;]+);base64,(.*)

  /// Valida o pacote inteiro antes de gravar, seguindo as regras do HTML.
  Future<bool> restoreLegacyBackup(String source) async {
    final createdPrintFiles = <File>[];
    final allowedKeys = ['matches', 'notas', 'perfilNome', 'perfilAvatar', 'perfilRegiao', 'idioma'];
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map || decoded['format'] != 'codm-stats-backup' ||
          decoded['schemaVersion'] != 1 || decoded['data'] is! Map) {
        return false;
      }
      final data = Map<String, dynamic>.from(decoded['data'] as Map);
      final updates = <String, String>{};

      for (final key in allowedKeys) {
        if (!data.containsKey(key)) continue;
        final value = data[key];
        if (value is! String) return false;
        updates[key] = value;
      }

      if (updates.containsKey('matches')) {
        final matches = jsonDecode(updates['matches']!);
        if (matches is! List || matches.length > 1000) return false;
        for (final item in matches) {
          if (item is! Map) return false;
          for (final field in ['k', 'd', 'a']) {
            final number = num.tryParse('${item[field] ?? ''}');
            if (number == null || !number.isFinite || number < 0 || number > 200) {
              return false;
            }
          }
          // Validar a conversão de cada registro antes de qualquer gravação.
          // Campos opcionais de imagem permanecem como strings Base64 originais.
          final record = MatchRecord.fromJson(Map<String, Object?>.from(item));
          if (record.id.isEmpty) return false;
        }
      }
      if (updates.containsKey('notas') && jsonDecode(updates['notas']!) is! List) {
        return false;
      }
      if (updates.containsKey('idioma') &&
          !const ['pt', 'es', 'en'].contains(updates['idioma'])) {
        return false;
      }

      if (updates.containsKey('matches')) {
        updates['matches'] = await _restorePrintsToLocalFiles(updates['matches']!);
        final restored = jsonDecode(updates['matches']!) as List;
        for (final item in restored) {
          if (item is Map) {
            for (final field in ['printPartida', 'printIncompleto']) {
              final path = item[field];
              if (path is String && path.contains('/match_prints/')) {
                createdPrintFiles.add(File(path));
              }
            }
          }
        }
      }

      const preferenceKeys = {
        'matches': storageKey,
        'perfilNome': profileNameKey,
        'perfilAvatar': avatarKey,
        'perfilRegiao': 'perfilRegiao',
        'idioma': languageKey,
        'notas': 'notas',
      };
      final before = <String, Object?>{};
      for (final entry in updates.entries) {
        final storage = preferenceKeys[entry.key]!;
        before[storage] = _preferences.get(storage);
      }
      try {
        for (final entry in updates.entries) {
          final storage = preferenceKeys[entry.key]!;
          final saved = await _preferences.setString(storage, entry.value);
          if (!saved) throw StateError('Could not persist backup field');
        }
      } catch (_) {
        for (final entry in before.entries) {
          final old = entry.value;
          if (old == null) {
            await _preferences.remove(entry.key);
          } else if (old is String) {
            await _preferences.setString(entry.key, old);
          } else if (old is int) {
            await _preferences.setInt(entry.key, old);
          } else if (old is double) {
            await _preferences.setDouble(entry.key, old);
          } else if (old is bool) {
            await _preferences.setBool(entry.key, old);
          } else if (old is List<String>) {
            await _preferences.setStringList(entry.key, old);
          }
        }
        for (final file in createdPrintFiles.toSet()) {
          try { if (await file.exists()) await file.delete(); } catch (_) {}
        }
        return false;
      }
      return true;
    } on FormatException {
      for (final file in createdPrintFiles.toSet()) {
        try { if (await file.exists()) await file.delete(); } catch (_) {}
      }
      return false;
    } on TypeError {
      for (final file in createdPrintFiles.toSet()) {
        try { if (await file.exists()) await file.delete(); } catch (_) {}
      }
      return false;
    } on StateError {
      for (final file in createdPrintFiles.toSet()) {
        try { if (await file.exists()) await file.delete(); } catch (_) {}
      }
      return false;
    } catch (_) {
      for (final file in createdPrintFiles.toSet()) {
        try { if (await file.exists()) await file.delete(); } catch (_) {}
      }
      return false;
    }
  }

  Future<bool> replaceAll(List<MatchRecord> records) {
    return _preferences.setString(
      storageKey,
      jsonEncode(_ensureMapAddedAt(records).take(20).map((item) => item.toLegacyJson()).toList()),
    );
  }

  String get profileName => _preferences.getString(profileNameKey) ?? '';
  Future<bool> saveProfileName(String value) =>
      _preferences.setString(profileNameKey, value);

  int get avatarId =>
      int.tryParse(_stringValue(avatarKey) ?? '') ?? _intValue(avatarKey) ?? 1;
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
, dotAll: true)
              .firstMatch(raw);
          if (dataUri != null) {
            extension = _imageExtension(dataUri.group(1)!);
            bytes = base64Decode(dataUri.group(2)!);
          } else {
            final legacyFile = File(raw);
            if (await legacyFile.exists()) {
              bytes = await legacyFile.readAsBytes();
              extension = _imageExtension(raw);
            }
          }
          // Backups antigos que continham apenas um caminho sem arquivo não
          // carregam os bytes necessários; remove a referência quebrada.
          if (bytes == null || bytes.isEmpty) {
            record.remove(field);
            continue;
          }
          final safeId = (record['id']?.toString() ?? 'match')
              .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
          final target = File('${printsDirectory.path}/restore_${DateTime.now().microsecondsSinceEpoch}_${index++}_${safeId}$extension');
          await target.writeAsBytes(bytes, flush: true);
          createdFiles.add(target);
          restoredBySource[raw] = target.path;
          record[field] = target.path;
        }
        records.add(record);
      }
      return jsonEncode(records);
    } catch (_) {
      for (final file in createdFiles) {
        try { if (await file.exists()) await file.delete(); } catch (_) {}
      }
      rethrow;
    }
  }

  /// Valida o pacote inteiro antes de gravar, seguindo as regras do HTML.
  Future<bool> restoreLegacyBackup(String source) async {
    final allowedKeys = ['matches', 'notas', 'perfilNome', 'perfilAvatar', 'perfilRegiao', 'idioma'];
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map || decoded['format'] != 'codm-stats-backup' ||
          decoded['schemaVersion'] != 1 || decoded['data'] is! Map) {
        return false;
      }
      final data = Map<String, dynamic>.from(decoded['data'] as Map);
      final updates = <String, String>{};

      for (final key in allowedKeys) {
        if (!data.containsKey(key)) continue;
        final value = data[key];
        if (value is! String) return false;
        updates[key] = value;
      }

      if (updates.containsKey('matches')) {
        final matches = jsonDecode(updates['matches']!);
        if (matches is! List || matches.length > 1000) return false;
        for (final item in matches) {
          if (item is! Map) return false;
          for (final field in ['k', 'd', 'a']) {
            final number = num.tryParse('${item[field] ?? ''}');
            if (number == null || !number.isFinite || number < 0 || number > 200) {
              return false;
            }
          }
          // Validar a conversão de cada registro antes de qualquer gravação.
          // Campos opcionais de imagem permanecem como strings Base64 originais.
          final record = MatchRecord.fromJson(Map<String, Object?>.from(item));
          if (record.id.isEmpty) return false;
        }
      }
      if (updates.containsKey('notas') && jsonDecode(updates['notas']!) is! List) {
        return false;
      }
      if (updates.containsKey('idioma') &&
          !const ['pt', 'es', 'en'].contains(updates['idioma'])) {
        return false;
      }

      const preferenceKeys = {
        'matches': storageKey,
        'perfilNome': profileNameKey,
        'perfilAvatar': avatarKey,
        'perfilRegiao': 'perfilRegiao',
        'idioma': languageKey,
        'notas': 'notas',
      };
      final before = <String, Object?>{};
      for (final entry in updates.entries) {
        final storage = preferenceKeys[entry.key]!;
        before[storage] = _preferences.get(storage);
      }
      try {
        for (final entry in updates.entries) {
          final storage = preferenceKeys[entry.key]!;
          final saved = await _preferences.setString(storage, entry.value);
          if (!saved) throw StateError('Could not persist backup field');
        }
      } catch (_) {
        for (final entry in before.entries) {
          final old = entry.value;
          if (old == null) {
            await _preferences.remove(entry.key);
          } else if (old is String) {
            await _preferences.setString(entry.key, old);
          } else if (old is int) {
            await _preferences.setInt(entry.key, old);
          } else if (old is double) {
            await _preferences.setDouble(entry.key, old);
          } else if (old is bool) {
            await _preferences.setBool(entry.key, old);
          } else if (old is List<String>) {
            await _preferences.setStringList(entry.key, old);
          }
        }
        return false;
      }
      return true;
    } on FormatException {
      return false;
    } on TypeError {
      return false;
    } on StateError {
      return false;
    }
  }

  Future<bool> replaceAll(List<MatchRecord> records) {
    return _preferences.setString(
      storageKey,
      jsonEncode(_ensureMapAddedAt(records).take(20).map((item) => item.toLegacyJson()).toList()),
    );
  }

  String get profileName => _preferences.getString(profileNameKey) ?? '';
  Future<bool> saveProfileName(String value) =>
      _preferences.setString(profileNameKey, value);

  int get avatarId =>
      int.tryParse(_stringValue(avatarKey) ?? '') ?? _intValue(avatarKey) ?? 1;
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
