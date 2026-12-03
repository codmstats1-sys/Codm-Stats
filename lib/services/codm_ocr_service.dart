import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Linha reconhecida e sua posição na imagem.
class OcrLine {
  const OcrLine({
    required this.text,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final String text;
  final int left;
  final int top;
  final int right;
  final int bottom;

  int get centerY => (top + bottom) ~/ 2;
}

/// Resultado bruto: texto e coordenadas para análise posterior da linha
/// destacada. Não seleciona MVP nem primeira linha automaticamente.
class CodmOcrResult {
  const CodmOcrResult({
    required this.fullText,
    required this.lines,
    required this.detectedMap,
    required this.detectedOutcome,
  });

  final String fullText;
  final List<OcrLine> lines;
  final String? detectedMap;
  final String? detectedOutcome;
}

class CodmOcrService {
  CodmOcrService()
      : _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  final TextRecognizer _recognizer;

  Future<CodmOcrResult> recognizeFile(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      throw const FileSystemException('Imagem não encontrada.');
    }

    final result = await _recognizer.processImage(InputImage.fromFilePath(path));
    final lines = <OcrLine>[];
    for (final block in result.blocks) {
      for (final line in block.lines) {
        final box = line.boundingBox;
        lines.add(OcrLine(
          text: line.text,
          left: box.left.round(),
          top: box.top.round(),
          right: box.right.round(),
          bottom: box.bottom.round(),
        ));
      }
    }
    lines.sort((a, b) {
      final vertical = a.centerY.compareTo(b.centerY);
      return vertical != 0 ? vertical : a.left.compareTo(b.left);
    });
    return CodmOcrResult(
      fullText: result.text,
      lines: lines,
      detectedMap: detectMap(result.text),
      detectedOutcome: detectOutcome(result.text),
    );
  }


  /// Detecta mapas pelo texto reconhecido, incluindo nomes localizados.
  /// O valor null significa que o OCR não encontrou evidência suficiente.
  static String? detectMap(String source) {
    final text = _normalize(source);
    const aliases = <String, List<String>>{
      'RAID': ['RAID', 'INCURSAO'],
      'FIRING RANGE': ['FIRING RANGE', 'ESTANDE DE TIRO', 'ESTANDE TIRO'],
      'CROSSROADS STRIKE': ['CROSSROADS STRIKE'],
      'CROSSROADS': ['CROSSROADS'],
      'STANDOFF': ['STANDOFF'],
      'MELTDOWN': ['MELTDOWN'],
      'SLUMS': ['SLUMS'],
      'TUNISIA': ['TUNISIA'],
      'COASTAL': ['COASTAL'],
      'HACIENDA': ['HACIENDA'],
      'SUMMIT': ['SUMMIT'],
      'COMBINE': ['COMBINE'],
      'ARSENAL': ['ARSENAL'],
      'TAKEOFF': ['TAKEOFF'],
    };
    for (final entry in aliases.entries) {
      if (entry.value.any((alias) => text.contains(_normalize(alias)))) {
        return entry.key;
      }
    }
    return null;
  }

  /// Interpreta o resultado textual do placar. Nunca assume vitória/derrota
  /// quando a imagem não contém um indicador reconhecível.
  static String? detectOutcome(String source) {
    final text = _normalize(source);
    final hasWin = RegExp(r'\b(VICTORY|VICTO[R]?IA|VENCEU|WIN)\b').hasMatch(text);
    final hasLoss = RegExp(r'\b(DEFEAT|DEFEATED|DERROTA|DERROTADO|LOSS|LOST)\b').hasMatch(text);
    if (hasWin == hasLoss) return null;
    return hasWin ? 'VITÓRIA' : 'DERROTA';
  }

  static String _normalize(String value) => value
      .toUpperCase()
      .replaceAll(RegExp(r'[ÁÀÂÃÄ]'), 'A')
      .replaceAll(RegExp(r'[ÉÈÊË]'), 'E')
      .replaceAll(RegExp(r'[ÍÌÎÏ]'), 'I')
      .replaceAll(RegExp(r'[ÓÒÔÕÖ]'), 'O')
      .replaceAll(RegExp(r'[ÚÙÛÜ]'), 'U')
      .replaceAll(RegExp(r'[^A-Z0-9 ]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
\n  Future<void> dispose() => _recognizer.close();
}
