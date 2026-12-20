import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../i18n/app_strings.dart';
import '../models/match_record.dart';
import '../services/codm_ocr_service.dart';

enum _BatchImageStatus { waiting, processing, complete, failed }

class _BatchImage {
  _BatchImage(this.file, this.bytes);
  final XFile file;
  final int bytes;
  _BatchImageStatus status = _BatchImageStatus.waiting;
  CodmOcrResult? result;
  MatchRecord? record;
  String? error;
  bool selected = false;
  bool saved = false;
}

class MatchBatchQueue extends StatefulWidget {
  const MatchBatchQueue({
    super.key,
    required this.strings,
    this.pickImages,
    this.analyzeImage,
    this.onSave,
    this.onSaveBatch,
    this.preservePrint,
  });

  final AppStrings strings;
  final Future<List<XFile>> Function()? pickImages;
  final Future<CodmOcrResult> Function(XFile file)? analyzeImage;
  final Future<void> Function(MatchRecord record)? onSave;
  final Future<bool> Function(List<MatchRecord> records)? onSaveBatch;
  final Future<String> Function(XFile file, MatchRecord record)? preservePrint;

  @override
  State<MatchBatchQueue> createState() => _MatchBatchQueueState();
}

class _MatchBatchQueueState extends State<MatchBatchQueue> with AutomaticKeepAliveClientMixin<MatchBatchQueue> {
  static const int _maxImages = 20;
  static const int _maxBytes = 15 * 1024 * 1024;
  final ImagePicker _picker = ImagePicker();
  CodmOcrService? _ocr;
  final List<_BatchImage> _queue = [];
  bool _processing = false;
  bool _saving = false;
  int _completedThisRun = 0;
  int _runTotal = 0;
  int _currentIndex = 0;
  String? _notice;

  double get _progress => _runTotal == 0
      ? 0.0
      : (_completedThisRun / _runTotal).clamp(0.0, 1.0).toDouble();

  int get _selectedCount => _queue.where((item) => item.selected && !item.saved && item.record != null).length;

  @override
  void didUpdateWidget(covariant MatchBatchQueue oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.strings.language != widget.strings.language &&
        _notice == oldWidget.strings('batchCompleteHint')) {
      _notice = widget.strings('batchCompleteHint');
    }
  }

  @override
  void dispose() {
    _ocr?.dispose();
    super.dispose();
  }

  Future<void> _addImages() async {
    if (_processing || _saving) return;
    try {
      final selected = widget.pickImages != null
          ? await widget.pickImages!()
          : await _picker.pickMultiImage(imageQuality: 100);
      if (!mounted || selected.isEmpty) return;

      var skipped = 0;
      var added = 0;
      for (final file in selected) {
        if (_queue.length >= _maxImages) {
          skipped++;
          continue;
        }
        final bytes = await file.length();
        if (bytes <= 0 || bytes > _maxBytes) {
          skipped++;
          continue;
        }
        final duplicate = _queue.any((item) =>
            item.file.name == file.name && item.bytes == bytes);
        if (duplicate) {
          skipped++;
          continue;
        }
        _queue.add(_BatchImage(file, bytes));
        added++;
      }
      if (!mounted) return;
      setState(() {
        _notice = skipped > 0
            ? '$added adicionada(s); $skipped ignorada(s). Limite: 20 imagens de até 15 MB.'
            : '$added imagem(ns) adicionada(s) à fila.';
      });
    } catch (error) {
      if (mounted) {
        setState(() => _notice = 'Não foi possível selecionar as imagens: $error');
      }
    }
  }

  void _clearAnalyzedResults() {
    if (_processing || _saving) return;
    setState(() {
      _queue.removeWhere((item) =>
          item.status == _BatchImageStatus.complete ||
          item.status == _BatchImageStatus.failed);
      _completedThisRun = 0;
      _runTotal = 0;
      _currentIndex = 0;
      _notice = 'Partidas analisadas fechadas. Prints aguardando análise foram preservados.';
    });
  }

  Future<void> _analyzeQueue() async {
    if (_processing || _saving) return;
    final pending = _queue
        .where((item) => item.status == _BatchImageStatus.waiting)
        .toList();
    if (pending.isEmpty) {
      setState(() => _notice = 'Não há imagens aguardando análise.');
      return;
    }

    setState(() {
      _processing = true;
      _completedThisRun = 0;
      _runTotal = pending.length;
      _currentIndex = 0;
      _notice = 'Preparando o leitor de prints...';
    });

    for (var index = 0; index < pending.length; index++) {
      if (!mounted) return;
      final item = pending[index];
      setState(() {
        _currentIndex = index + 1;
        item.status = _BatchImageStatus.processing;
        _notice = 'Analisando print ${index + 1} de ${pending.length}...';
      });
      try {
        final result = widget.analyzeImage != null
            ? await widget.analyzeImage!(item.file)
            : await (_ocr ??= CodmOcrService()).recognizeFile(item.file.path);
        item.result = result;
        item.record = _recordFromResult(item, result);
        item.selected = true;
        item.status = _BatchImageStatus.complete;
        item.error = null;
      } catch (error) {
        item.status = _BatchImageStatus.failed;
        item.error = error.toString();
      }
      if (!mounted) return;
      setState(() {
        _completedThisRun++;
        _notice = 'Progresso geral: $_completedThisRun de $_runTotal concluído(s).';
      });
    }

    if (!mounted) return;
    setState(() {
      _processing = false;
      _notice = widget.strings('batchCompleteHint');
    });
  }

  MatchRecord _recordFromResult(_BatchImage item, CodmOcrResult result) {
    final map = result.detectedMap ?? '';
    final score = result.detectedScore ?? '';
    final outcome = result.detectedOutcome ?? '';
    final trustedRow = result.rowDetectionConfident;
    final kills = trustedRow ? result.kills : null;
    final deaths = trustedRow ? result.deaths : null;
    final assists = trustedRow ? result.assists : null;
    final impact = trustedRow ? result.impact : null;
    final missing = <String>[
      if (map.isEmpty || MatchRecord.modeForMap(map).isEmpty) 'map',
      if (score.isEmpty || (map.isNotEmpty && MatchRecord.modeForMap(map).isNotEmpty &&
          !MatchRecord.isValidScoreForMap(map, score))) 'score',
      if (kills == null) 'k',
      if (deaths == null) 'd',
      if (assists == null) 'a',
      if (result.accuracy == null) 'acc',
      if (impact == null) 'impact',
      if (outcome.isEmpty) 'o',
    ];
    return MatchRecord(
      id: 'batch-${DateTime.now().microsecondsSinceEpoch}-${_queue.indexOf(item)}',
      date: DateTime.now(),
      mode: MatchRecord.modeForMap(map),
      map: map,
      score: score,
      kills: kills ?? 0,
      deaths: deaths ?? 0,
      assists: assists ?? 0,
      accuracy: result.accuracy,
      impact: impact,
      outcome: outcome,
      missingFields: missing,
      printPartida: item.file.path,
      printIncompleto: missing.isEmpty ? null : item.file.path,
    );
  }

  String _statusText(_BatchImage item) {
    switch (item.status) {
      case _BatchImageStatus.waiting: return widget.strings('batchWaiting');
      case _BatchImageStatus.processing: return widget.strings('batchAnalyzing');
      case _BatchImageStatus.complete: return widget.strings('batchReady');
      case _BatchImageStatus.failed: return widget.strings('batchFailed');
    }
  }

  Color _statusColor(_BatchImage item) {
    switch (item.status) {
      case _BatchImageStatus.waiting: return const Color(0xFF8AA4B5);
      case _BatchImageStatus.processing: return const Color(0xFF00CFFF);
      case _BatchImageStatus.complete: return const Color(0xFF31D68B);
      case _BatchImageStatus.failed: return const Color(0xFFFF626C);
    }
  }

  Future<void> _showImage(_BatchImage item) async {
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF061522),
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            InteractiveViewer(
              minScale: 0.8,
              maxScale: 5,
              child: Image.file(File(item.file.path), fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Padding(
                  padding: EdgeInsets.all(30),
                  child: Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48),
                )),
            ),
            Positioned(
              top: 4, right: 4,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editItem(_BatchImage item) async {
    final old = item.record;
    if (old == null || _processing || _saving) return;
    const maps = ['DESCONHECIDO','FIRING RANGE','SLUMS','RAID','STANDOFF','CROSSROADS',
      'MELTDOWN','HACIENDA','SUMMIT','COMBINE','ARSENAL','TUNISIA','TAKEOFF','COASTAL'];
    final map = TextEditingController(text: old.map);
    final score = TextEditingController(text: old.score);
    final kills = TextEditingController(text: old.kills.toString());
    final deaths = TextEditingController(text: old.deaths.toString());
    final assists = TextEditingController(text: old.assists.toString());
    final impact = TextEditingController(text: old.impact?.toString() ?? '');
    final accuracy = TextEditingController(text: old.accuracy?.toString() ?? '');
    var outcome = old.outcome;
    var date = old.date;
    final result = await showDialog<MatchRecord>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF0A2030),
          title: Text(widget.strings('batchEditTitle'),
            style: const TextStyle(color: Color(0xFFE5F8FF), fontSize: 15)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FilledButton.icon(
                  key: const Key('batch-edit-date'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0B1D35),
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context, initialDate: date,
                      firstDate: DateTime(2018), lastDate: DateTime.now(),
                      builder: (pickerContext, child) => Theme(
                        data: Theme.of(pickerContext).copyWith(
                          textButtonTheme: TextButtonThemeData(
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFF0B1D35),
                              foregroundColor: Colors.white,
                              textStyle: const TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                        child: child!,
                      ),
                    );
                    if (picked != null) setDialogState(() => date = picked);
                  },
                  icon: const Icon(Icons.calendar_today, color: Colors.white),
                  label: Text('${date.day.toString().padLeft(2,'0')}/${date.month.toString().padLeft(2,'0')}/${date.year}'),
                ),
                SizedBox(height: 54, child: DropdownButtonFormField<String>(
                  key: const Key('batch-edit-map'),
                  initialValue: maps.contains(map.text) ? map.text : null,
                  isExpanded: true,
                  style: const TextStyle(color: Colors.white, fontSize: 12,
                    fontWeight: FontWeight.w900),
                  dropdownColor: const Color(0xFF102B3D),
                  decoration: InputDecoration(labelText: widget.strings('map'),
                    labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                    floatingLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9)),
                  items: maps.map((value) => DropdownMenuItem(
                    value: value,
                    child: Text(value == 'DESCONHECIDO'
                      ? widget.strings('unknownMap') : value,
                      key: Key('batch-edit-map-item-$value'),
                      style: const TextStyle(color: Colors.white, fontSize: 12,
                        fontWeight: FontWeight.w900)),
                  )).toList(),
                  onChanged: (value) => setDialogState(() => map.text = value ?? ''),
                )),
                _editField(score, widget.strings('score'), key: const Key('batch-edit-score'), emphasis: true),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: _editField(kills, widget.strings('kills'), numeric: true)),
                  const SizedBox(width: 6),
                  Expanded(child: _editField(deaths, widget.strings('deaths'), numeric: true)),
                  const SizedBox(width: 6),
                  Expanded(child: _editField(assists, widget.strings('assists'), numeric: true)),
                ]),
                _editField(impact, widget.strings('impact'), numeric: true),
                _editField(accuracy, widget.strings('accuracy'), numeric: true),
                SizedBox(height: 54, child: DropdownButtonFormField<String>(
                  key: const Key('batch-edit-result'),
                  initialValue: outcome.isEmpty ? null : outcome,
                  isExpanded: true,
                  style: const TextStyle(color: Colors.white, fontSize: 12,
                    fontWeight: FontWeight.w900),
                  dropdownColor: const Color(0xFF102B3D),
                  decoration: InputDecoration(labelText: widget.strings('result'),
                    labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                    floatingLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9)),
                  items: [
                    DropdownMenuItem(value: 'VITÓRIA', child: Text(widget.strings('win'),
                      key: const Key('batch-edit-result-item-win'),
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900))),
                    DropdownMenuItem(value: 'DERROTA', child: Text(widget.strings('loss'),
                      key: const Key('batch-edit-result-item-loss'),
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900))),
                  ],
                  onChanged: (value) => setDialogState(() => outcome = value ?? ''),
                )),
              ],
            ),
          ),
          actions: [
            FilledButton(
              key: const Key('batch-edit-cancel'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0B1D35),
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontWeight: FontWeight.w900),
              ),
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(widget.strings('cancel')),
            ),
            FilledButton(
              key: const Key('batch-edit-apply'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0B1D35),
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontWeight: FontWeight.w900),
              ),
              onPressed: () {
                final normalizedMap = map.text.trim().toUpperCase();
                final mode = MatchRecord.modeForMap(normalizedMap);
                final parsedKills = int.tryParse(kills.text.trim());
                final parsedDeaths = int.tryParse(deaths.text.trim());
                final parsedAssists = int.tryParse(assists.text.trim());
                final parsedImpact = int.tryParse(impact.text.trim());
                final parsedAccuracy = double.tryParse(accuracy.text.trim().replaceAll(',', '.'));
                final normalizedScore = score.text.trim();
                final missing = <String>[
                  if (mode.isEmpty) 'map',
                  if (normalizedScore.isEmpty || (mode.isNotEmpty &&
                      !MatchRecord.isValidScoreForMap(normalizedMap, normalizedScore))) 'score',
                  if (parsedKills == null) 'k',
                  if (parsedDeaths == null) 'd',
                  if (parsedAssists == null) 'a',
                  if (parsedAccuracy == null || parsedAccuracy < 0 || parsedAccuracy > 100) 'acc',
                  if (parsedImpact == null || parsedImpact < 0 || parsedImpact > 200) 'impact',
                  if (outcome.isEmpty) 'o',
                ];
                Navigator.pop(dialogContext, MatchRecord(
                  id: old.id, date: date, mode: mode, map: normalizedMap,
                  score: normalizedScore, kills: parsedKills ?? 0,
                  deaths: parsedDeaths ?? 0, assists: parsedAssists ?? 0,
                  impact: parsedImpact, accuracy: parsedAccuracy,
                  outcome: outcome, missingFields: missing,
                  printPartida: old.printPartida,
                  printIncompleto: missing.isEmpty ? null : old.printPartida,
                ));
              },
              child: Text(widget.strings('batchApply')),
            ),
          ],
        ),
      ),
    );
    map.dispose(); score.dispose(); kills.dispose(); deaths.dispose();
    assists.dispose(); impact.dispose(); accuracy.dispose();
    if (result != null && mounted) {
      setState(() {
        item.record = result;
        item.selected = true;
      });
    }
  }

  Widget _editField(TextEditingController controller, String label, {
    bool numeric = false, bool emphasis = false, Key? key,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        key: key,
        controller: controller,
        keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        style: TextStyle(
          color: Colors.white,
          fontSize: emphasis ? 14 : 13,
          fontWeight: emphasis ? FontWeight.w900 : FontWeight.normal,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xFF8AA4B5), fontSize: 11),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF24546A))),
        ),
      ),
    );
  }

  Future<void> _deleteItem(_BatchImage item) async {
    if (_processing || _saving) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0A2030),
        title: Text(widget.strings('batchDeleteTitle')),
        content: Text(widget.strings('batchDeleteConfirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
            child: Text(widget.strings('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(context, true),
            child: Text(widget.strings('delete'))),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() {
        _queue.remove(item);
        _notice = widget.strings('batchRemoved');
      });
    }
  }

  MatchRecord _recordWithPrintPath(MatchRecord record, String path) {
    return MatchRecord(
      id: record.id,
      date: record.date,
      mode: record.mode,
      map: record.map,
      score: record.score,
      kills: record.kills,
      deaths: record.deaths,
      assists: record.assists,
      impact: record.impact,
      accuracy: record.accuracy,
      outcome: record.outcome,
      missingFields: record.missingFields,
      printPartida: path,
      printIncompleto: record.missingFields.isEmpty ? null : path,
    );
  }

  Future<String> _preservePrint(XFile file, MatchRecord record) async {
    if (widget.preservePrint != null) {
      return widget.preservePrint!(file, record);
    }
    final directory = await getApplicationDocumentsDirectory();
    final printsDirectory = Directory('${directory.path}/match_prints');
    if (!await printsDirectory.exists()) {
      await printsDirectory.create(recursive: true);
    }
    final rawExtension = file.name.contains('.')
        ? '.${file.name.split('.').last.toLowerCase()}'
        : '';
    final extension = RegExp(r'^\.(jpg|jpeg|png|webp|heic)$')
            .hasMatch(rawExtension)
        ? rawExtension
        : '.jpg';
    var target = File('${printsDirectory.path}/${record.id}$extension');
    if (await target.exists()) {
      target = File('${printsDirectory.path}/${record.id}-${DateTime.now().microsecondsSinceEpoch}$extension');
    }
    return (await File(file.path).copy(target.path)).path;
  }

  Future<void> _saveSelected() async {
    if (_saving || _processing ||
        (widget.onSaveBatch == null && widget.onSave == null)) return;
    final selected = _queue.where((item) =>
        item.selected && !item.saved && item.record != null).toList();
    if (selected.isEmpty) return;
    setState(() {
      _saving = true;
      _notice = widget.strings('batchSaving');
    });

    final copiedFiles = <File>[];
    try {
      final records = <MatchRecord>[];
      for (final item in selected) {
        final path = await _preservePrint(item.file, item.record!);
        if (widget.preservePrint == null) copiedFiles.add(File(path));
        records.add(_recordWithPrintPath(item.record!, path));
      }

      if (widget.onSaveBatch != null) {
        final persisted = await widget.onSaveBatch!(records);
        if (!persisted) throw StateError('Não foi possível persistir o lote.');
      } else {
        for (final record in records) {
          await widget.onSave!(record);
        }
      }

      if (!mounted) return;
      for (var index = 0; index < selected.length; index++) {
        selected[index]
          ..record = records[index]
          ..saved = true
          ..selected = false;
      }
      setState(() {
        _saving = false;
        _notice = '${records.length}/${selected.length} ${widget.strings('batchSavedCount')}';
      });
    } catch (_) {
      for (final file in copiedFiles) {
        try {
          if (await file.exists()) await file.delete();
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        _saving = false;
        _notice = 'Falha ao salvar o lote. Os itens continuam selecionados para nova tentativa.';
      });
    }
  }

  Widget _resultCard(int index, _BatchImage item) {
    final record = item.record;
    final s = widget.strings;
    return Container(
      key: Key('matches-batch-result-$index'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2030),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF1B5269)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Checkbox(
            value: item.selected,
            onChanged: item.saved || _saving ? null : (value) => setState(() => item.selected = value ?? false),
            activeColor: const Color(0xFF00CFFF),
          ),
          Expanded(child: Text('${s('batchPrint')} ${index + 1}',
            style: const TextStyle(color: Color(0xFFE5F8FF), fontWeight: FontWeight.w900))),
          Text(item.saved ? s('batchSaved') : (record?.isComplete == true ? s('complete') : s('incomplete')),
            style: TextStyle(color: item.saved ? const Color(0xFF31D68B) :
              (record?.isComplete == true ? const Color(0xFF31D68B) : const Color(0xFFFFC857)),
              fontSize: 9, fontWeight: FontWeight.w900)),
        ]),
        if (record != null) ...[
          Text('${record.map.isEmpty ? s('unknownMap') : record.map.toUpperCase()}  ·  ${record.score.isEmpty ? '—' : record.score}',
            key: Key('matches-batch-map-score-$index'),
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Wrap(spacing: 10, runSpacing: 4, children: [
            _metric(s('kills'), record.kills.toString()),
            _metric(s('deaths'), record.deaths.toString()),
            _metric(s('assists'), record.assists.toString()),
            _metric(s('impact'), record.impact?.toString() ?? '—'),
            _metric(s('accuracy'), record.accuracy == null ? '—' : '${record.accuracy}%', key: const Key('matches-batch-accuracy')),
            _metric(s('result'), record.outcome.isEmpty ? '—' : widget.strings.outcomeName(record.outcome)),
          ]),
          if (record.missingFields.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 6),
              child: Text('${s('batchMissing')}: ${record.missingFields.join(', ')}',
                style: const TextStyle(color: Color(0xFFFFC857), fontSize: 9))),
        ] else if (item.error != null)
          Text(item.error!.toUpperCase(), style: const TextStyle(color: Color(0xFFFF626C), fontSize: 10)),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            _BatchRoundAction(
              key: Key('matches-batch-view-print-${item.record?.id ?? index}'),
              tooltip: s('batchViewPrint'), icon: Icons.zoom_in_rounded,
              color: const Color(0xFF20DFFF), onPressed: () => _showImage(item),
            ),
            const SizedBox(width: 8),
            if (record != null) _BatchRoundAction(
              key: Key('matches-batch-edit-${record.id}'),
              tooltip: s('edit'), icon: Icons.edit_rounded,
              color: const Color(0xFF00DFFF),
              onPressed: item.saved || _saving ? null : () => _editItem(item),
            ),
            if (record != null) const SizedBox(width: 8),
            _BatchRoundAction(
              key: Key('matches-batch-delete-${record?.id ?? index}'),
              tooltip: s('delete'), icon: Icons.delete_rounded,
              color: const Color(0xFFFF4965),
              onPressed: _saving || _processing ? null : () => _deleteItem(item),
            ),
          ],
        ),
      ]),
    );
  }

  Widget _metric(String label, String value, {Key? key}) => Text('$label: $value',
    key: key,
    style: const TextStyle(color: Color(0xFFB8CEDA), fontSize: 10));

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final s = widget.strings;
    final percent = (_progress * 100).round();
    return Container(
      key: const Key('matches-batch-queue'),
      margin: const EdgeInsets.only(top: 12, bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF020D17), Color(0xFF031A29), Color(0xFF020B14)],
        ),
        border: Border.all(color: const Color(0xFF12DFFF).withValues(alpha: .82), width: 1.15),
        boxShadow: const [
          BoxShadow(color: Color(0x2200CFFF), blurRadius: 18),
          BoxShadow(color: Color(0x1600CFFF), blurRadius: 30, spreadRadius: -10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 2),
          const Icon(Icons.image_search_outlined,
            key: Key('matches-batch-header-icon'),
            color: Color(0xFF12DFFF), size: 48),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const _BatchTitleSlash(),
              const SizedBox(width: 10),
              Flexible(
                child: Text(s('batchTitle'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFF2FAFF), fontSize: 20,
                    fontWeight: FontWeight.w900, letterSpacing: .45,
                  )),
              ),
              const SizedBox(width: 10),
              const _BatchTitleSlash(),
            ],
          ),
          const SizedBox(height: 12),
          Text(s('batchSubtitle'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFE0EDF4), fontSize: 12, height: 1.45,
            )),
          const SizedBox(height: 22),
          CustomPaint(
            key: const Key('matches-batch-upload-zone'),
            painter: const _BatchDashedBorderPainter(),
            child: Container(
              constraints: const BoxConstraints(minHeight: 166),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
              decoration: BoxDecoration(
                color: const Color(0xFF031521).withValues(alpha: .76),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_photo_alternate_outlined,
                    color: Color(0xFF12DFFF), size: 58),
                  const SizedBox(height: 12),
                  Text(s('batchSelectPrompt'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFF0FAFF), fontSize: 16,
                      fontWeight: FontWeight.w900,
                    )),
                  const SizedBox(height: 6),
                  Text(s('batchFormats'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF9BB6C6), fontSize: 11,
                      fontWeight: FontWeight.w600, letterSpacing: .25,
                    )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          _BatchHolographicButton(
            key: const Key('matches-batch-select'),
            actionKey: const Key('matches-batch-select-action'),
            onPressed: _processing || _saving ? null : _addImages,
            icon: Icons.file_upload_outlined,
            label: _queue.isEmpty ? s('batchSelect') : s('batchAdd'),
          ),
          const SizedBox(height: 18),
          Container(
            key: const Key('matches-batch-count-panel'),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFF15516A), width: 1)),
            ),
            child: Row(
              children: [
                const Icon(Icons.layers_outlined,
                  color: Color(0xFF12DFFF), size: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s('batchQueueCount'),
                        style: const TextStyle(
                          color: Color(0xFFE5F8FF), fontSize: 10,
                          fontWeight: FontWeight.w800, letterSpacing: .25,
                        )),
                      const SizedBox(height: 2),
                      Text(
                        '${_queue.length}/$_maxImages',
                        key: const Key('matches-batch-count'),
                        style: const TextStyle(
                          color: Color(0xFF12DFFF), fontSize: 23,
                          fontWeight: FontWeight.w900, height: 1,
                        )),
                    ],
                  ),
                ),
                Container(width: 1, height: 48, color: const Color(0xFF12DFFF)),
                const SizedBox(width: 12),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(s('batchQueueLimit'),
                          key: const Key('matches-batch-limit'),
                          style: const TextStyle(
                            color: Color(0xFFE0EDF4), fontSize: 10,
                            fontWeight: FontWeight.w700, height: 1.35,
                          )),
                      ),
                      const SizedBox(width: 5),
                      const Icon(Icons.info_outline,
                        color: Color(0xFF9BB6C6), size: 19),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_queue.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 116,
              child: ListView.separated(
                key: const Key('matches-batch-thumbnails'),
                scrollDirection: Axis.horizontal,
                itemCount: _queue.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final item = _queue[index];
                  return SizedBox(
                    width: 88,
                    child: Column(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _showImage(item),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                width: 88,
                                child: Image.file(
                                  File(item.file.path), fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const ColoredBox(
                                    color: Color(0xFF102B3D),
                                    child: Center(child: Icon(
                                      Icons.image_not_supported_outlined,
                                      color: Color(0xFF7895A8), size: 25,
                                    )),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(_statusText(item),
                          key: Key('matches-batch-status-${_queue.indexOf(item)}'),
                          maxLines: 2, softWrap: true, textAlign: TextAlign.center,
                          overflow: TextOverflow.visible,
                          style: TextStyle(color: _statusColor(item), fontSize: 8,
                            height: 1.05, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            _BatchHolographicButton(
              key: const Key('matches-batch-analyze'),
              actionKey: const Key('matches-batch-analyze-action'),
              onPressed: _processing || _saving ? null : _analyzeQueue,
              icon: Icons.bolt,
              label: _processing ? s('batchProcessing') : s('batchAnalyze'),
              busy: _processing,
            ),
            if (_queue.any((item) => item.record != null || item.status == _BatchImageStatus.failed)) ...[
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: Text(s('batchReviewTitle'),
                  style: const TextStyle(color: Color(0xFFE5F8FF), fontSize: 12,
                    fontWeight: FontWeight.w900))),
                Text('$_selectedCount ${s('batchSelected')}',
                  style: const TextStyle(color: Color(0xFF00CFFF), fontSize: 10)),
                const SizedBox(width: 6),
                IconButton(
                  key: const Key('matches-batch-close-analyzed'),
                  tooltip: 'FECHAR PARTIDAS ANALISADAS',
                  onPressed: _processing || _saving ? null : _clearAnalyzedResults,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints.tightFor(width: 30, height: 30),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.close_rounded, color: Color(0xFFFF626C), size: 20),
                ),
              ]),
              const SizedBox(height: 8),
              ..._queue.asMap().entries.where((entry) =>
                entry.value.record != null || entry.value.status == _BatchImageStatus.failed)
                .map((entry) => _resultCard(entry.key, entry.value)),
              FilledButton.icon(
                key: const Key('matches-batch-save-selected'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF163A63),
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontWeight: FontWeight.w900),
                  padding: const EdgeInsets.all(14),
                ),
                onPressed: _selectedCount > 0 && !_saving && !_processing ? _saveSelected : null,
                icon: const Icon(Icons.save_alt, size: 17),
                label: Text(s('batchSaveSelected')),
              ),
            ],
          ],
          if (_processing || _completedThisRun > 0) ...[
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: Text(
                _processing ? '${s('batchCurrent')} $_currentIndex/$_runTotal' : s('batchFinished'),
                key: const Key('matches-batch-progress-label'),
                style: const TextStyle(color: Color(0xFF8AA4B5), fontSize: 10))),
              Text('$percent%', style: const TextStyle(color: Color(0xFF00CFFF),
                fontSize: 11, fontWeight: FontWeight.w900)),
            ]),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                key: const Key('matches-batch-progress'),
                value: _progress, minHeight: 6,
                backgroundColor: const Color(0xFF17364B),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00CFFF)),
              ),
            ),
          ],
          if (_notice != null) ...[
            const SizedBox(height: 8),
            Text(_notice!, key: const Key('matches-batch-notice'),
              style: const TextStyle(color: Color(0xFF8AA4B5), fontSize: 10))
          ],
        ],
      ),
    );
  }
}

}

class _BatchRoundAction extends StatelessWidget {
  const _BatchRoundAction({super.key, required this.tooltip, required this.icon,
    required this.color, required this.onPressed});
  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: SizedBox(width: 34, height: 34, child: Material(
      color: const Color(0xFF071B29),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color.withValues(alpha: .62), width: 1),
            boxShadow: [BoxShadow(color: color.withValues(alpha: .12), blurRadius: 7)],
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 17, color: onPressed == null ? color.withValues(alpha: .35) : color),
        ),
      ),
    )),
  );
}

class _BatchTitleSlash extends StatelessWidget {
  const _BatchTitleSlash();

  @override
  Widget build(BuildContext context) => Transform(
    transform: Matrix4.skewX(-.35),
    child: Container(width: 13, height: 24,
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF00DFFF), Color(0xFF008BAA)]),
      )));
}

class _BatchDashedBorderPainter extends CustomPainter {
  const _BatchDashedBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const radius = 17.0;
    const dash = 10.0;
    const gap = 6.0;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Offset.zero & size, const Radius.circular(radius)));
    final metric = path.computeMetrics().first;
    final paint = Paint()
      ..color = const Color(0xFF12DFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    for (double distance = 0; distance < metric.length; distance += dash + gap) {
      canvas.drawPath(metric.extractPath(
        distance, (distance + dash).clamp(0.0, metric.length).toDouble()), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BatchDashedBorderPainter oldDelegate) => false;
}

class _BatchHolographicButton extends StatefulWidget {
  const _BatchHolographicButton({
    super.key,
    required this.actionKey,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.busy = false,
  });

  final Key actionKey;
  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final bool busy;

  @override
  State<_BatchHolographicButton> createState() => _BatchHolographicButtonState();
}

class _BatchHolographicButtonState extends State<_BatchHolographicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3800),
  );

  @override
  void initState() {
    super.initState();
    if (!kDebugMode) _motion.repeat();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _motion,
    builder: (context, _) => LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite ? constraints.maxWidth : 320.0;
        final beamWidth = width * .19;
        final beamLeft = -beamWidth + (width + beamWidth) * _motion.value;
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF20CDFF).withValues(alpha: .62)),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF031E30), Color(0xFF051323), Color(0xFF032337)],
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x1900BEFF), blurRadius: 13),
              BoxShadow(color: Color(0x1900BEFF), blurRadius: 22, spreadRadius: -8),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Stack(
              children: [
                const Positioned.fill(child: CustomPaint(painter: _BatchHolographicScanlines())),
                Positioned(
                  left: beamLeft,
                  top: -8,
                  bottom: -8,
                  width: beamWidth,
                  child: IgnorePointer(
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.skewX(-.32),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0x0000CFFF), Color(0x1453E7FF),
                              Color(0xB85EEeff), Color(0x1453E7FF),
                              Color(0x0000CFFF),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: widget.actionKey,
                    onPressed: widget.onPressed,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: const Color(0xFFB8F6FF),
                      disabledForegroundColor: const Color(0xFFB8F6FF),
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    ),
                    icon: widget.busy
                      ? const SizedBox(
                          width: 19, height: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2, color: Color(0xFF12DFFF),
                          ),
                        )
                      : Transform.translate(
                          offset: Offset(0, -2 * _motion.value),
                          child: Icon(widget.icon, size: 21, color: const Color(0xFF12DFFF)),
                        ),
                    label: Text(
                      widget.label.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: .25),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _BatchHolographicScanlines extends CustomPainter {
  const _BatchHolographicScanlines();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x0D3FD7FF)
      ..strokeWidth = 1;
    for (double y = 11; y < size.height; y += 12) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BatchHolographicScanlines oldDelegate) => false;
}
