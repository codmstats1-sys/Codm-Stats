import 'dart:async';
import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrLine {
  const OcrLine({required this.text, required this.left, required this.top, required this.right, required this.bottom});
  final String text;
  final int left;
  final int top;
  final int right;
  final int bottom;
  int get centerY => (top + bottom) ~/ 2;
}

class CodmOcrResult {
  const CodmOcrResult({required this.fullText, required this.lines, this.detectedMap, this.detectedOutcome});
  final String fullText;
  final List<OcrLine> lines;
  final String? detectedMap;
  final String? detectedOutcome;
}

class CodmOcrService {
  CodmOcrService() : _recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  final TextRecognizer _recognizer;

  Future<CodmOcrResult> recognizeFile(String path) async {
    final file = File(path);
    if (!await file.exists()) throw const FileSystemException('Imagem não encontrada.');
    final result = await _recognizer.processImage(InputImage.fromFilePath(path));
    final lines = <OcrLine>[];
    for (final block in result.blocks) {
      for (final line in block.lines) {
        final box = line.boundingBox;
        lines.add(OcrLine(text: line.text, left: box.left.round(), top: box.top.round(),
          right: box.right.round(), bottom: box.bottom.round()));
      }
    }
    lines.sort((a, b) {
      final vertical = a.centerY.compareTo(b.centerY);
      return vertical != 0 ? vertical : a.left.compareTo(b.left);
    });
    return CodmOcrResult(fullText: result.text, lines: lines,
      detectedMap: detectMap(result.text), detectedOutcome: detectOutcome(result.text));
  }

  static String? detectMap(String source) {
    final text = _normalize(source);
    const aliases = <String, List<String>>{
      'CROSSROADS STRIKE': ['CROSSROADS STRIKE'],
      'FIRING RANGE': ['FIRING RANGE', 'ESTANDE DE TIRO', 'ESTANDE TIRO'],
      'RAID': ['RAID', 'INCURSAO'],
      'CROSSROADS': ['CROSSROADS'],
      'STANDOFF': ['STANDOFF'], 'MELTDOWN': ['MELTDOWN'], 'SLUMS': ['SLUMS'],
      'TUNISIA': ['TUNISIA'], 'COASTAL': ['COASTAL'], 'HACIENDA': ['HACIENDA'],
      'SUMMIT': ['SUMMIT'], 'COMBINE': ['COMBINE'], 'ARSENAL': ['ARSENAL'],
      'TAKEOFF': ['TAKEOFF'],
    };
    for (final entry in aliases.entries) {
      if (entry.value.any((alias) => _hasPhrase(text, _normalize(alias)))) return entry.key;
    }
    return null;
  }

  static String? detectOutcome(String source) {
    final text = _normalize(source);
    final win = RegExp(r'\b(VICTORY|VICTORIA|VITORIA|VENCEU|WIN)\b').hasMatch(text);
    final loss = RegExp(r'\b(DEFEAT|DEFEATED|DERROTA|DERROTADO|LOSS|LOST)\b').hasMatch(text);
    if (win == loss) return null;
    return win ? 'VITÓRIA' : 'DERROTA';
  }

  static bool _hasPhrase(String text, String phrase) =>
      RegExp(r'(^| )' + RegExp.escape(phrase) + r'( |$)').hasMatch(text);

  static String _normalize(String value) => value.toUpperCase()
      .replaceAll(RegExp(r'[ÁÀÂÃÄ]'), 'A')
      .replaceAll(RegExp(r'[ÉÈÊË]'), 'E')
      .replaceAll(RegExp(r'[ÍÌÎÏ]'), 'I')
      .replaceAll(RegExp(r'[ÓÒÔÕÖ]'), 'O')
      .replaceAll(RegExp(r'[ÚÙÛÜ]'), 'U')
      .replaceAll(RegExp(r'[^A-Z0-9 ]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  Future<void> dispose() => _recognizer.close();
}
