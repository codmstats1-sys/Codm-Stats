import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../i18n/app_strings.dart';
import '../services/codm_ocr_service.dart';

enum _BatchImageStatus { waiting, processing, complete, failed }

class _BatchImage {
  _BatchImage(this.file, this.bytes);
  final XFile file;
  final int bytes;
  _BatchImageStatus status = _BatchImageStatus.waiting;
  CodmOcrResult? result;
  String? error;
}

class MatchBatchQueue extends StatefulWidget {
  const MatchBatchQueue({
    super.key,
    required this.strings,
    this.pickImages,
    this.analyzeImage,
  });

  final AppStrings strings;
  final Future<List<XFile>> Function()? pickImages;
  final Future<CodmOcrResult> Function(XFile file)? analyzeImage;

  @override
  State<MatchBatchQueue> createState() => _MatchBatchQueueState();
}

class _MatchBatchQueueState extends State<MatchBatchQueue> {
  static const int _maxImages = 20;
  static const int _maxBytes = 15 * 1024 * 1024;

  final ImagePicker _picker = ImagePicker();
  final CodmOcrService _ocr = CodmOcrService();
  final List<_BatchImage> _queue = [];
  bool _processing = false;
  int _completedThisRun = 0;
  int _runTotal = 0;
  int _currentIndex = 0;
  String? _notice;

  int get _completedCount => _queue.where((item) =>
      item.status == _BatchImageStatus.complete ||
      item.status == _BatchImageStatus.failed).length;

  double get _progress => _runTotal == 0
      ? 0.0
      : (_completedThisRun / _runTotal).clamp(0.0, 1.0).toDouble();

  @override
  void dispose() {
    _ocr.dispose();
    super.dispose();
  }

  Future<void> _addImages() async {
    if (_processing) return;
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
    if (_processing) return;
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
        item.result = await (widget.analyzeImage ??
            (file) => _ocr.recognizeFile(file.path))(item.file);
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
      _notice = 'Análise concluída · 100%. Confira os resultados na próxima etapa.';
    });
  }

  String _statusText(_BatchImage item) {
    switch (item.status) {
      case _BatchImageStatus.waiting:
        return 'AGUARDANDO';
      case _BatchImageStatus.processing:
        return 'ANALISANDO';
      case _BatchImageStatus.complete:
        return 'CONCLUÍDO';
      case _BatchImageStatus.failed:
        return 'FALHA';
    }
  }

  Color _statusColor(_BatchImage item) {
    switch (item.status) {
      case _BatchImageStatus.waiting:
        return const Color(0xFF8AA4B5);
      case _BatchImageStatus.processing:
        return const Color(0xFF00CFFF);
      case _BatchImageStatus.complete:
        return const Color(0xFF31D68B);
      case _BatchImageStatus.failed:
        return const Color(0xFFFF626C);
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
            onPressed: _processing ? null : _addImages,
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
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 88,
                              child: Image.file(
                                File(item.file.path),
                                fit: BoxFit.cover,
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
                        const SizedBox(height: 4),
                        Text(
                          _statusText(item),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _statusColor(item), fontSize: 8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              key: const Key('matches-batch-analyze'),
              onPressed: _processing ? null : _analyzeQueue,
              icon: const Icon(Icons.bolt, size: 17),
              label: Text(_processing ? s('batchProcessing') : s('batchAnalyze')),
            ),
          ],
          if (_processing || _completedThisRun > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: Text(
                  _processing
                      ? '${s('batchCurrent')} $_currentIndex/$_runTotal'
                      : s('batchFinished'),
                  key: const Key('matches-batch-progress-label'),
                  style: const TextStyle(color: Color(0xFF8AA4B5), fontSize: 10),
                )),
                Text('$percent%', style: const TextStyle(
                  color: Color(0xFF00CFFF), fontSize: 11,
                  fontWeight: FontWeight.w900,
                )),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                key: const Key('matches-batch-progress'),
                value: _progress,
                minHeight: 6,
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
}
