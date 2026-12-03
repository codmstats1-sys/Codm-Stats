import 'package:flutter_test/flutter_test.dart';
import 'package:codm_stats/services/codm_ocr_service.dart';

void main() {
  group('CODM OCR map detection', () {
    test('translates Portuguese map aliases', () {
      expect(CodmOcrService.detectMap('MAPA: INCURSÃO'), 'RAID');
      expect(CodmOcrService.detectMap('ESTANDE DE TIRO'), 'FIRING RANGE');
    });

    test('normalizes CROSSROADS STRIKE prints to the single CROSSROADS map', () {
      expect(CodmOcrService.detectMap('CROSSROADS STRIKE'), 'CROSSROADS');
      expect(CodmOcrService.detectMap('CROSSROADS'), 'CROSSROADS');
    });

    test('detects known map names and returns null for unknown text', () {
      expect(CodmOcrService.detectMap('HACIENDA'), 'HACIENDA');
      expect(CodmOcrService.detectMap('PLAYER MVP 25 10 4'), isNull);
    });
  });

  group('highlighted blue player row detection', () {
    test('selects the lighter highlighted background, not the MVP or first row', () {
      // Valores medidos nos dois relatórios antigos/novos já enviados:
      // um print destaca a 3ª linha e o outro destaca a 1ª linha.
      expect(
        CodmOcrService.selectHighlightedBlueRow(
          [190.5, 184.0, 240.5, 174.0, 168.0],
        ),
        3,
      );
      expect(
        CodmOcrService.selectHighlightedBlueRow(
          [249.0, 184.0, 181.0, 174.0, 168.0],
        ),
        1,
      );
    });

    test('detects the fifth highlighted row from the real TAKEOFF screenshot brightness', () {
      // Médias RGB somadas aproximadas da faixa vazia entre jogador e pontuação.
      // A quinta linha é claramente mais clara; a antiga segunda amostra
      // atravessava a coluna de impacto e distorcia essa comparação.
      expect(
        CodmOcrService.selectHighlightedBlueRow(
          [185.1, 185.4, 181.5, 174.0, 229.5],
        ),
        5,
      );
    });

    test('returns null when no row has a clear background highlight', () {
      expect(
        CodmOcrService.selectHighlightedBlueRow(
          [190.0, 185.0, 188.0, 174.0, 168.0],
        ),
        isNull,
      );
    });
  });

  group('CODM OCR outcome detection', () {
    test('recognizes victory in Portuguese, English and Spanish', () {
      expect(CodmOcrService.detectOutcome('VITÓRIA'), 'VITÓRIA');
      expect(CodmOcrService.detectOutcome('VICTORY'), 'VITÓRIA');
      expect(CodmOcrService.detectOutcome('VICTORIA'), 'VITÓRIA');
    });

    test('recognizes defeat and does not guess on ambiguous text', () {
      expect(CodmOcrService.detectOutcome('DERROTA'), 'DERROTA');
      expect(CodmOcrService.detectOutcome('DERROTA208:250'), 'DERROTA');
      expect(CodmOcrService.detectOutcome('VITÓRIA250:226'), 'VITÓRIA');
      expect(CodmOcrService.detectOutcome('DEFEAT'), 'DERROTA');
      expect(CodmOcrService.detectOutcome('MVP 25 KILLS 8 DEATHS'), isNull);
      expect(CodmOcrService.detectOutcome('VICTORY DEFEAT'), isNull);
    });
  });
  group('CODM OCR score detection', () {
    test('converts detailed report score separator to form format', () {
      expect(CodmOcrService.detectScore('DERROTA247:250'), '247-250');
      expect(CodmOcrService.detectScore('VITÓRIA 250:226'), '250-226');
      expect(CodmOcrService.detectScore('VITÓRIA 3:1'), '3-1');
    });

    test('reads the one-digit Search and Destroy score from the report header', () {
      expect(CodmOcrService.detectScore('RELATÓRIO DETALHADO DERROTA5:9'), '5-9');
      expect(CodmOcrService.detectScore('DERROTA S:9'), '5-9');
      expect(CodmOcrService.detectScore('DEFEAT 5 : 9'), '5-9');
    });

    test('Search and Destroy parser never accepts a score above 20', () {
      expect(CodmOcrService.detectSearchDestroyScore('5:9'), '5-9');
      expect(CodmOcrService.detectSearchDestroyScore('S:9'), '5-9');
      expect(CodmOcrService.detectSearchDestroyScore('20:19'), '20-19');
      expect(CodmOcrService.detectSearchDestroyScore('21:15'), isNull);
      expect(CodmOcrService.detectSearchDestroyScore('215'), isNull);
    });

    test('reads three-digit Hardpoint scores from the full header region', () {
      expect(CodmOcrService.detectScore('DERROTA 247:250'), '247-250');
      expect(CodmOcrService.detectScore('DEFEAT 250 : 249'), '250-249');
      expect(CodmOcrService.detectScore('250:247'), '250-247');
      expect(CodmOcrService.detectScore('250:247', maxScore: 20), isNull);
    });

    test('does not guess when score is missing or tied', () {
      expect(CodmOcrService.detectScore('DERROTA'), isNull);
      expect(CodmOcrService.detectScore('VITÓRIA 3:3'), isNull);
    });
  });

}

