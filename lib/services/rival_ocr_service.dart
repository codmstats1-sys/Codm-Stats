import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:typed_data';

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

class RivalOcrResult {
  const RivalOcrResult({
    required this.fullText,
    required this.lines,
    this.detectedMap,
    this.detectedOutcome,
    this.detectedScore,
    this.highlightedBlueRow,
    this.rowDetectionConfident = false,
    this.kills,
    this.deaths,
    this.assists,
    this.impact,
    this.accuracy,
  });
  final String fullText;
  final List<OcrLine> lines;
  final String? detectedMap;
  final String? detectedOutcome;
  final String? detectedScore;
  /// Linha 1–5 da tabela azul (esquerda); null quando não há certeza.
  final int? highlightedBlueRow;
  final bool rowDetectionConfident;
  final int? kills;
  final int? deaths;
  final int? assists;
  final int? impact;
  final double? accuracy;
}

class RivalOcrService {
  RivalOcrService() : _recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  final TextRecognizer _recognizer;

  Future<RivalOcrResult> recognizeFile(String path) async {
    final file = File(path);
    if (!await file.exists()) throw const FileSystemException('Imagem não encontrada.');
    final bytes = await file.readAsBytes();
    final result = await _recognizer.processImage(InputImage.fromFilePath(path));
    // O placar fica no cabeçalho superior esquerdo do relatório detalhado.
    // O OCR da imagem inteira pode separar "DERROTA" dos dígitos; quando isso
    // ocorrer, fazemos uma segunda leitura somente desse recorte.
    // Mapa e placar são lidos em regiões próprias do relatório.
    // Não inferir o limite do placar pelo mapa: o mesmo mapa pode aparecer
    // em modos diferentes, inclusive Zona de Conflito (Hardpoint).
    final detectedMap = await _readMapFromRegion(bytes) ?? detectMap(result.text);
    // Resultado (VITÓRIA/DERROTA) tem leitura própria no cabeçalho,
    // pois a leitura geral pode omitir essa palavra mesmo estando visível.
    final detectedOutcome = await _readOutcomeFromRegion(bytes) ?? detectOutcome(result.text);
    final headerScore = await _readHeaderScore(bytes, maxScore: 250);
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

    final row = await _findHighlightedBlueRow(bytes);
    final stats = row == null ? const <String, int?>{} : _readBlueRowStats(lines, row, await _imageSize(bytes));
    // Impacto recebe uma leitura dedicada do recorte da célula selecionada.
    // O OCR da imagem inteira pode confundir o 60 do relatório com apenas 5.
    final impactFromCrop = row == null ? null : await _readImpactFromRegion(bytes, row);
    final bma = stats['bma'];
    final detectedImpact = impactFromCrop ?? stats['impact'];
    final acc = _readAccuracy(lines, await _imageSize(bytes));
    return RivalOcrResult(
      fullText: result.text,
      lines: lines,
      detectedMap: detectedMap,
      detectedOutcome: detectedOutcome,
      detectedScore: headerScore,
      highlightedBlueRow: row,
      rowDetectionConfident: row != null,
      kills: bma == null ? null : bma ~/ 1000000,
      deaths: bma == null ? null : (bma ~/ 1000) % 1000,
      assists: bma == null ? null : bma % 1000,
      impact: detectedImpact,
      accuracy: acc,
    );
  }

  static Future<ui.Size> _imageSize(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final size = ui.Size(frame.image.width.toDouble(), frame.image.height.toDouble());
    frame.image.dispose();
    codec.dispose();
    return size;
  }

  /// Procura o nome amarelo somente na coluna de jogadores do time azul.
  /// Exclui medalhas/MVP e a tabela vermelha por usar uma faixa estreita do nome.
  /// Seleciona a linha azul pelo fundo destacado atrás do apelido.
  /// As cinco linhas têm fundos alternados; a selecionada fica visivelmente
  /// mais clara. Não usa MVP, posição da linha ou cor amarela do texto.
  static int? selectHighlightedBlueRow(List<double> brightness) {
    if (brightness.length != 5) return null;
    final ranked = List<int>.generate(5, (i) => i)
      ..sort((a, b) => brightness[b].compareTo(brightness[a]));
    final top = brightness[ranked[0]];
    final second = brightness[ranked[1]];
    if (top - second < 24 || top < second * 1.12) return null;
    return ranked[0] + 1;
  }

  static Future<int?> _findHighlightedBlueRow(Uint8List bytes) async {
    ui.Codec? codec;
    ui.Image? image;
    try {
      codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      image = frame.image;
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data == null) return null;

      final w = image.width;
      final h = image.height;
      final pixels = data.buffer.asUint8List();
      final brightness = <double>[];

      // Faixa vazia entre o fim da coluna de jogador e o início da
      // pontuação. Não amostrar a coluna de impacto: os números dessa coluna
      // alteram o brilho médio e podem esconder o fundo destacado.
      // Calibrado no print real de TAKEOFF enviado em 03/12/2026.
      final sampleRanges = <(double, double)>[
        (0.205, 0.22),
      ];

      for (var row = 0; row < 5; row++) {
        final rowTop = 0.337 + row * 0.102;
        final y0 = (h * (rowTop + 0.018)).round().clamp(0, h - 1);
        final y1 = (h * (rowTop + 0.084)).round().clamp(0, h - 1);
        var total = 0;
        var count = 0;

        for (final range in sampleRanges) {
          final x0 = (w * range.$1).round().clamp(0, w - 1);
          final x1 = (w * range.$2).round().clamp(0, w - 1);
          for (var y = y0; y <= y1; y += 1) {
            for (var x = x0; x <= x1; x += 1) {
              final p = (y * w + x) * 4;
              total += pixels[p] + pixels[p + 1] + pixels[p + 2];
              count++;
            }
          }
        }
        brightness.add(count == 0 ? 0 : total / count);
      }

      return selectHighlightedBlueRow(brightness);
    } finally {
      image?.dispose();
      codec?.dispose();
    }
  }

  /// Lê o Impacto isoladamente na célula da linha azul selecionada.
  /// O recorte evita que números de B/M/A, tempo ou outras linhas contaminem o valor.
  Future<int?> _readImpactFromRegion(Uint8List bytes, int row) async {
    final rowTop = 0.337 + (row - 1) * 0.102;
    final text = await _readRegionText(
      bytes,
      x: 0.415,
      y: rowTop + 0.012,
      width: 0.065,
      height: 0.078,
      scale: 10,
    );
    if (text == null) return null;
    final digits = text.replaceAll(RegExp(r'[^0-9]'), ' ');
    final matches = RegExp(r'\b(\d{1,3})\b').allMatches(digits).toList();
    if (matches.length != 1) return null;
    final value = int.tryParse(matches.single.group(1)!);
    return value != null && value >= 0 && value <= 200 ? value : null;
  }

  /// Extrai B/M/A e impacto apenas na linha azul já identificada.
  /// Codifica o trio em inteiro para transportar os três valores sem aceitar
  /// texto de outra linha/time. Faixas X relativas ao relatório horizontal.
  static Map<String, int?> _readBlueRowStats(
    List<OcrLine> lines,
    int row,
    ui.Size size,
  ) {
    final h = size.height;
    final w = size.width;
    final center = (h * (0.337 + (row - 1) * 0.102 + 0.05)).round();
    final tolerance = (h * 0.035).round();
    int? packed;
    int? impact;

    for (final line in lines) {
      if ((line.centerY - center).abs() > tolerance) continue;
      final x = line.left / w;
      final compact = line.text.replaceAll(RegExp(r'\s+'), '');
      final bmaMatch = RegExp(
        r'(\d{1,3})[/|](\d{1,3})[/|](\d{1,3})',
      ).firstMatch(compact);

      if (bmaMatch != null && x >= 0.22 && x <= 0.42) {
        final k = int.tryParse(bmaMatch.group(1)!);
        final d = int.tryParse(bmaMatch.group(2)!);
        final a = int.tryParse(bmaMatch.group(3)!);
        if (k != null && d != null && a != null &&
            k <= 200 && d <= 200 && a <= 200) {
          packed = k * 1000000 + d * 1000 + a;
        }

        // Caso o ML Kit agrupe B/M/A e impacto na mesma linha, lê o
        // primeiro número isolado que vem depois do trio.
        final suffix = compact.substring(bmaMatch.end);
        final suffixImpact = RegExp(r'(\d{1,3})').firstMatch(suffix);
        if (suffixImpact != null) {
          final value = int.tryParse(suffixImpact.group(1)!);
          if (value != null && value <= 200) impact = value;
        }
      }

      if (x >= 0.39 && x <= 0.52) {
        final match = RegExp(r'\b(\d{1,3})\b').firstMatch(line.text);
        if (match != null) {
          final value = int.tryParse(match.group(1)!);
          if (value != null && value <= 200) impact = value;
        }
      }
    }
    return {'bma': packed, 'impact': impact};
  }

  static double? _readAccuracy(List<OcrLine> lines, ui.Size size) {
    for (final line in lines) {
      if (line.left / size.width < 0.78 || line.centerY / size.height > 0.28) continue;
      final match = RegExp(r'(\d{1,3}(?:[.,]\d+)?)\s*%').firstMatch(line.text);
      if (match != null) {
        final value = double.tryParse(match.group(1)!.replaceAll(',', '.'));
        if (value != null && value >= 0 && value <= 100) return value;
      }
    }
    return null;
  }

  static String? detectMap(String source) {
    final text = _normalize(source);
    const aliases = <String, List<String>>{
      // Os prints podem mostrar "CROSSROADS STRIKE", mas o nome oficial
      // usado no formulário e nos registros é sempre apenas "CROSSROADS".
      'CROSSROADS': ['CROSSROADS STRIKE', 'CROSSROADS'],
      'FIRING RANGE': ['FIRING RANGE', 'ESTANDE DE TIRO', 'ESTANDE TIRO'],
      'RAID': ['RAID', 'INCURSAO'],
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

  /// Placar do cabeçalho do relatório. O jogo exibe dois pontos;
  /// o formulário usa hífen. Mantém a ordem azul:vermelho.
  static String? detectScore(String source, {int maxScore = 250}) {
    var normalized = source
        .toUpperCase()
        .replaceAll('：', ':')
        .replaceAll(RegExp(r'[–—−]'), '-')
        .replaceAll(RegExp(r'[;,.]'), ':');

    // Quando a etiqueta existe, procura o par logo depois dela. A região
    // recortada do cabeçalho também pode conter somente os dois números.
    final resultLabel = RegExp(
      r'(DERROTA|DEFEAT|VIT[ÓO]RIA|VICTORIA|VICTORY)',
    ).firstMatch(normalized);
    var tail = resultLabel == null
        ? normalized
        : normalized.substring(resultLabel.end);

    // Confusões frequentes do ML Kit nos algarismos do placar.
    tail = tail.trimLeft().replaceFirst(
      RegExp(r'^S(?=\s*[:xX|/\-]\s*[0-9OQ])'),
      '5',
    );
    tail = tail
        .replaceAll(RegExp(r'[OQ]'), '0')
        .replaceAll(RegExp(r'[IL|]'), '1');

    final match = RegExp(
      r'(\d{1,3})\s*[:xX|/\-]\s*(\d{1,3})',
    ).firstMatch(tail);
    if (match == null) return null;

    final left = int.tryParse(match.group(1)!);
    final right = int.tryParse(match.group(2)!);
    if (left == null || right == null || left == right) return null;
    if (left > maxScore || right > maxScore) return null;
    return '$left-$right';
  }

  Future<String?> _readMapFromRegion(Uint8List bytes) async {
    final mapText = await _readRegionText(
      bytes,
      x: 0.008,
      y: 0.175,
      width: 0.36,
      height: 0.075,
      scale: 7,
    );
    return mapText == null ? null : detectMap(mapText);
  }

  Future<String?> _readOutcomeFromRegion(Uint8List bytes) async {
    final outcomeText = await _readRegionText(
      bytes,
      x: 0.006,
      y: 0.075,
      width: 0.16,
      height: 0.105,
      scale: 8,
    );
    if (outcomeText == null || outcomeText.trim().isEmpty) return null;
    return detectOutcome(outcomeText);
  }

  Future<String?> _readHeaderScore(
    Uint8List bytes, {
    required int maxScore,
  }) async {
    // Região oficial do cabeçalho: inclui a etiqueta e todo o par numérico.
    // O recorte antigo (4,6% da largura) cortava parte dos placares 250:xxx.
    final headerText = await _readRegionText(
      bytes,
      x: 0.006,
      y: 0.075,
      width: 0.27,
      height: 0.105,
      scale: 7,
    );
    if (headerText == null || headerText.trim().isEmpty) return null;
    return detectScore(headerText, maxScore: maxScore);
  }

  Future<String?> _readRegionText(
    Uint8List bytes, {
    required double x,
    required double y,
    required double width,
    required double height,
    int scale = 6,
  }) async {
    ui.Codec? codec;
    ui.Image? source;
    ui.Image? cropImage;
    Directory? tempDir;
    try {
      codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      source = frame.image;

      final bounds = ui.Rect.fromLTWH(
        0, 0, source.width.toDouble(), source.height.toDouble(),
      );
      final sourceRect = ui.Rect.fromLTWH(
        source.width * x,
        source.height * y,
        source.width * width,
        source.height * height,
      ).intersect(bounds);
      if (sourceRect.width < 2 || sourceRect.height < 2) return null;

      final targetWidth =
          (sourceRect.width * scale).round().clamp(1, 4096).toInt();
      final targetHeight =
          (sourceRect.height * scale).round().clamp(1, 2048).toInt();
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawImageRect(
        source,
        sourceRect,
        ui.Rect.fromLTWH(
          0, 0, targetWidth.toDouble(), targetHeight.toDouble(),
        ),
        ui.Paint()..filterQuality = ui.FilterQuality.high,
      );
      final picture = recorder.endRecording();
      cropImage = await picture.toImage(targetWidth, targetHeight);
      picture.dispose();

      final png = await cropImage.toByteData(format: ui.ImageByteFormat.png);
      if (png == null) return null;

      tempDir = await Directory.systemTemp.createTemp('rival_ocr_region_');
      final cropFile = File('${tempDir.path}/region.png');
      await cropFile.writeAsBytes(png.buffer.asUint8List(), flush: true);

      final recognized = await _recognizer.processImage(
        InputImage.fromFilePath(cropFile.path),
      );
      return recognized.text;
    } catch (_) {
      return null;
    } finally {
      cropImage?.dispose();
      source?.dispose();
      codec?.dispose();
      if (tempDir != null) {
        try {
          await tempDir.delete(recursive: true);
        } catch (_) {}
      }
    }
  }

  /// Interpreta apenas o par numérico isolado do cabeçalho.
  /// Para Localizar e Destruir, nenhum lado pode ultrapassar 20.
  static String? detectSearchDestroyScore(
    String source, {
    int maxScore = 20,
  }) {
    var normalized = source
        .toUpperCase()
        .replaceAll(' ', '')
        .replaceAll('\n', '')
        .replaceAll('\r', '')
        .replaceAll('\t', '')
        .replaceAll('：', ':')
        .replaceAll(RegExp(r'[;,.]'), ':')
        .replaceAll(RegExp(r'[–—−]'), '-');

    // Confusões de OCR em algarismos grandes/coloridos.
    normalized = normalized.replaceFirst(
      RegExp(r'^S(?=[:X|/-])'),
      '5',
    );
    normalized = normalized
        .replaceAll('O', '0')
        .replaceAll('Q', '0')
        .replaceAll('I', '1')
        .replaceAll('L', '1');

    // Só aceita um par numérico separado; não tenta adivinhar números
    // quando o cabeçalho não foi reconhecido claramente.
    final match = RegExp(
      r'([0-9]{1,3})[:X|/-]([0-9]{1,3})',
    ).firstMatch(normalized);
    if (match == null) return null;

    final left = int.tryParse(match.group(1)!);
    final right = int.tryParse(match.group(2)!);
    if (left == null || right == null) return null;
    if (left == right || left > maxScore || right > maxScore) return null;
    return '$left-$right';
  }

  static String? detectOutcome(String source) {
    final text = _normalize(source);
    // O cabeçalho pode colar o resultado ao placar: DERROTA208:250.
    // O limite alfabético aceita dígitos imediatamente após a palavra.
    final win = RegExp(r'(^|[^A-Z])(VICTORY|VICTORIA|VITORIA|VENCEU|WIN)(?=$|[^A-Z])').hasMatch(text);
    final loss = RegExp(r'(^|[^A-Z])(DEFEAT|DEFEATED|DERROTA|DERROTADO|LOSS|LOST)(?=$|[^A-Z])').hasMatch(text);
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
