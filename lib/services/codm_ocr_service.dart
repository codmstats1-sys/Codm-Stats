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
  const CodmOcrResult({required this.fullText, required this.lines});

  final String fullText;
  final List<OcrLine> lines;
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
    return CodmOcrResult(fullText: result.text, lines: lines);
  }

  Future<void> dispose() => _recognizer.close();
}
