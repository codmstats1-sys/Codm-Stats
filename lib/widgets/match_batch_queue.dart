import 'dart:io';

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

class _MatchBatchQueueState extends State<MatchBatchQueue> {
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
      _notice = 'Análise concluída · 100%. Confira cada partida antes de salvar.';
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
                TextButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context, initialDate: date,
                      firstDate: DateTime(2018), lastDate: DateTime.now());
                    if (picked != null) setDialogState(() => date = picked);
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text('${date.day.toString().padLeft(2,'0')}/${date.month.toString().padLeft(2,'0')}/${date.year}'),
                ),
                _editField(map, widget.strings('map')),
                _editField(score, widget.strings('score')),
                Row(children: [
                  Expanded(child: _editField(kills, widget.strings('kills'), numeric: true)),
                  const SizedBox(width: 6),
                  Expanded(child: _editField(deaths, widget.strings('deaths'), numeric: true)),
                  const SizedBox(width: 6),
                  Expanded(child: _editField(assists, widget.strings('assists'), numeric: true)),
                ]),
                _editField(impact, widget.strings('impact'), numeric: true),
                _editField(accuracy, widget.strings('accuracy'), numeric: true),
                DropdownButtonFormField<String>(
                  initialValue: outcome.isEmpty ? null : outcome,
                  dropdownColor: const Color(0xFF102B3D),
                  decoration: InputDecoration(labelText: widget.strings('result')),
                  items: [
                    DropdownMenuItem(value: 'VITÓRIA', child: Text(widget.strings('win'))),
                    DropdownMenuItem(value: 'DERROTA', child: Text(widget.strings('loss'))),
                  ],
                  onChanged: (value) => setDialogState(() => outcome = value ?? ''),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext),
              child: Text(widget.strings('cancel'))),
            FilledButton(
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

  Widget _editField(TextEditingController controller, String label, {bool numeric = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: controller,
        keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        style: const TextStyle(color: Color(0xFFE5F8FF), fontSize: 13),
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
    final extension = RegExp(r'^\\.(jpg|jpeg|png|webp|heic)

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final percent = (_progress * 100).round();
    return Container(
      key: const Key('matches-batch-queue'),
      margin: const EdgeInsets.only(top: 12, bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF071A28),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1B5269)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s('batchTitle'), style: const TextStyle(
            color: Color(0xFFE5F8FF), fontSize: 13, fontWeight: FontWeight.w900,
            letterSpacing: .35,
          )),
          const SizedBox(height: 5),
          Text(s('batchSubtitle'), style: const TextStyle(
            color: Color(0xFF8AA4B5), fontSize: 10, height: 1.4,
          )),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('matches-batch-select'),
            onPressed: _processing || _saving ? null : _addImages,
            icon: const Icon(Icons.collections_outlined, size: 17),
            label: Text(_queue.isEmpty ? s('batchSelect') : s('batchAdd')),
          ),
          Text(
            '${_queue.length}/$_maxImages ${s('batchQueueCount')}',
            key: const Key('matches-batch-count'),
            style: const TextStyle(color: Color(0xFF8AA4B5), fontSize: 10),
          ),
          if (_queue.isNotEmpty) ...[
            const SizedBox(height: 9),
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
                        Text(_statusText(item), maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: _statusColor(item), fontSize: 8,
                            fontWeight: FontWeight.w800)),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              key: const Key('matches-batch-analyze'),
              onPressed: _processing || _saving ? null : _analyzeQueue,
              icon: const Icon(Icons.bolt, size: 17),
              label: Text(_processing ? s('batchProcessing') : s('batchAnalyze')),
            ),
            if (_queue.any((item) => item.record != null || item.status == _BatchImageStatus.failed)) ...[
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: Text(s('batchReviewTitle'),
                  style: const TextStyle(color: Color(0xFFE5F8FF), fontSize: 12,
                    fontWeight: FontWeight.w900))),
                Text('$_selectedCount ${s('batchSelected')}',
                  style: const TextStyle(color: Color(0xFF00CFFF), fontSize: 10)),
              ]),
              const SizedBox(height: 8),
              ..._queue.asMap().entries.where((entry) =>
                entry.value.record != null || entry.value.status == _BatchImageStatus.failed)
                .map((entry) => _resultCard(entry.key, entry.value)),
              FilledButton.icon(
                key: const Key('matches-batch-save-selected'),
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
              style: const TextStyle(color: Color(0xFF8AA4B5), fontSize: 10)),
          ],
        ],
      ),
    );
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
          Text('${record.map.isEmpty ? s('unknownMap') : record.map}  ·  ${record.score.isEmpty ? '—' : record.score}',
            style: const TextStyle(color: Color(0xFF00CFFF), fontSize: 12, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Wrap(spacing: 10, runSpacing: 4, children: [
            _metric(s('kills'), record.kills.toString()),
            _metric(s('deaths'), record.deaths.toString()),
            _metric(s('assists'), record.assists.toString()),
            _metric(s('impact'), record.impact?.toString() ?? '—'),
            _metric(s('accuracy'), record.accuracy == null ? '—' : '${record.accuracy}%'),
            _metric(s('result'), record.outcome.isEmpty ? '—' : record.outcome),
          ]),
          if (record.missingFields.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 6),
              child: Text('${s('batchMissing')}: ${record.missingFields.join(', ')}',
                style: const TextStyle(color: Color(0xFFFFC857), fontSize: 9))),
        ] else if (item.error != null)
          Text(item.error!, style: const TextStyle(color: Color(0xFFFF626C), fontSize: 10)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, children: [
          TextButton.icon(onPressed: () => _showImage(item),
            icon: const Icon(Icons.zoom_in, size: 15), label: Text(s('batchViewPrint'))),
          if (record != null)
            TextButton.icon(onPressed: item.saved || _saving ? null : () => _editItem(item),
              icon: const Icon(Icons.edit_outlined, size: 15), label: Text(s('edit'))),
          TextButton.icon(onPressed: _saving || _processing ? null : () => _deleteItem(item),
            icon: const Icon(Icons.delete_outline, size: 15), label: Text(s('delete'))),
        ]),
      ]),
    );
  }

  Widget _metric(String label, String value) => Text('$label: $value',
    style: const TextStyle(color: Color(0xFFB8CEDA), fontSize: 10));
}
)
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
        // Compatibilidade com consumidores antigos; a tela principal usa saveAll.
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
        } catch (_) {
          // Preserva o erro original e tenta reverter todos os arquivos copiados.
        }
      }
      if (!mounted) return;
      setState(() {
        _saving = false;
        _notice = 'Falha ao salvar o lote. Os itens continuam selecionados para nova tentativa.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final percent = (_progress * 100).round();
    return Container(
      key: const Key('matches-batch-queue'),
      margin: const EdgeInsets.only(top: 12, bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF071A28),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1B5269)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s('batchTitle'), style: const TextStyle(
            color: Color(0xFFE5F8FF), fontSize: 13, fontWeight: FontWeight.w900,
            letterSpacing: .35,
          )),
          const SizedBox(height: 5),
          Text(s('batchSubtitle'), style: const TextStyle(
            color: Color(0xFF8AA4B5), fontSize: 10, height: 1.4,
          )),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('matches-batch-select'),
            onPressed: _processing || _saving ? null : _addImages,
            icon: const Icon(Icons.collections_outlined, size: 17),
            label: Text(_queue.isEmpty ? s('batchSelect') : s('batchAdd')),
          ),
          Text(
            '${_queue.length}/$_maxImages ${s('batchQueueCount')}',
            key: const Key('matches-batch-count'),
            style: const TextStyle(color: Color(0xFF8AA4B5), fontSize: 10),
          ),
          if (_queue.isNotEmpty) ...[
            const SizedBox(height: 9),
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
                        Text(_statusText(item), maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: _statusColor(item), fontSize: 8,
                            fontWeight: FontWeight.w800)),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              key: const Key('matches-batch-analyze'),
              onPressed: _processing || _saving ? null : _analyzeQueue,
              icon: const Icon(Icons.bolt, size: 17),
              label: Text(_processing ? s('batchProcessing') : s('batchAnalyze')),
            ),
            if (_queue.any((item) => item.record != null || item.status == _BatchImageStatus.failed)) ...[
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: Text(s('batchReviewTitle'),
                  style: const TextStyle(color: Color(0xFFE5F8FF), fontSize: 12,
                    fontWeight: FontWeight.w900))),
                Text('$_selectedCount ${s('batchSelected')}',
                  style: const TextStyle(color: Color(0xFF00CFFF), fontSize: 10)),
              ]),
              const SizedBox(height: 8),
              ..._queue.asMap().entries.where((entry) =>
                entry.value.record != null || entry.value.status == _BatchImageStatus.failed)
                .map((entry) => _resultCard(entry.key, entry.value)),
              FilledButton.icon(
                key: const Key('matches-batch-save-selected'),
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
              style: const TextStyle(color: Color(0xFF8AA4B5), fontSize: 10)),
          ],
        ],
      ),
    );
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
          Text('${record.map.isEmpty ? s('unknownMap') : record.map}  ·  ${record.score.isEmpty ? '—' : record.score}',
            style: const TextStyle(color: Color(0xFF00CFFF), fontSize: 12, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Wrap(spacing: 10, runSpacing: 4, children: [
            _metric(s('kills'), record.kills.toString()),
            _metric(s('deaths'), record.deaths.toString()),
            _metric(s('assists'), record.assists.toString()),
            _metric(s('impact'), record.impact?.toString() ?? '—'),
            _metric(s('accuracy'), record.accuracy == null ? '—' : '${record.accuracy}%'),
            _metric(s('result'), record.outcome.isEmpty ? '—' : record.outcome),
          ]),
          if (record.missingFields.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 6),
              child: Text('${s('batchMissing')}: ${record.missingFields.join(', ')}',
                style: const TextStyle(color: Color(0xFFFFC857), fontSize: 9))),
        ] else if (item.error != null)
          Text(item.error!, style: const TextStyle(color: Color(0xFFFF626C), fontSize: 10)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, children: [
          TextButton.icon(onPressed: () => _showImage(item),
            icon: const Icon(Icons.zoom_in, size: 15), label: Text(s('batchViewPrint'))),
          if (record != null)
            TextButton.icon(onPressed: item.saved || _saving ? null : () => _editItem(item),
              icon: const Icon(Icons.edit_outlined, size: 15), label: Text(s('edit'))),
          TextButton.icon(onPressed: _saving || _processing ? null : () => _deleteItem(item),
            icon: const Icon(Icons.delete_outline, size: 15), label: Text(s('delete'))),
        ]),
      ]),
    );
  }

  Widget _metric(String label, String value) => Text('$label: $value',
    style: const TextStyle(color: Color(0xFFB8CEDA), fontSize: 10));
}
