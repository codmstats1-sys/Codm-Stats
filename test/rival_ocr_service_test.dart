import 'package:flutter_test/flutter_test.dart';
import 'package:rival/services/rival_ocr_service.dart';

void main() {
  group('RIVAL OCR map detection', () {
    test('translates Portuguese map aliases', () {
      expect(RivalOcrService.detectMap('MAPA: INCURSÃO'), 'RAID');
      expect(RivalOcrService.detectMap('ESTANDE DE TIRO'), 'FIRING RANGE');
    });

    test('normalizes CROSSROADS STRIKE prints to the single CROSSROADS map', () {
      expect(RivalOcrService.detectMap('CROSSROADS STRIKE'), 'CROSSROADS');
      expect(RivalOcrService.detectMap('CROSSROADS'), 'CROSSROADS');
    });

    test('detects known map names and returns null for unknown text', () {
      expect(RivalOcrService.detectMap('HACIENDA'), 'HACIENDA');
      expect(RivalOcrService.detectMap('PLAYER MVP 25 10 4'), isNull);
    });
  });

  group('highlighted blue player row detection', () {
    test('selects the lighter highlighted background, not the MVP or first row', () {
      // Valores medidos nos dois relatórios antigos/novos já enviados:
      // um print destaca a 3ª linha e o outro destaca a 1ª linha.
      expect(
        RivalOcrService.selectHighlightedBlueRow(
          [190.5, 184.0, 240.5, 174.0, 168.0],
        ),
        3,
      );
      expect(
        RivalOcrService.selectHighlightedBlueRow(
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
        RivalOcrService.selectHighlightedBlueRow(
          [185.1, 185.4, 181.5, 174.0, 229.5],
        ),
        5,
      );
    });

    test('returns null when no row has a clear background highlight', () {
      expect(
        RivalOcrService.selectHighlightedBlueRow(
          [190.0, 185.0, 188.0, 174.0, 168.0],
        ),
        isNull,
      );
    });
  });

  group('RIVAL OCR outcome detection', () {
    test('recognizes victory in Portuguese, English and Spanish', () {
      expect(RivalOcrService.detectOutcome('VITÓRIA'), 'VITÓRIA');
      expect(RivalOcrService.detectOutcome('VICTORY'), 'VITÓRIA');
      expect(RivalOcrService.detectOutcome('VICTORIA'), 'VITÓRIA');
    });

    test('recognizes defeat and does not guess on ambiguous text', () {
      expect(RivalOcrService.detectOutcome('DERROTA'), 'DERROTA');
      expect(RivalOcrService.detectOutcome('DERROTA208:250'), 'DERROTA');
      expect(RivalOcrService.detectOutcome('VITÓRIA250:226'), 'VITÓRIA');
      expect(RivalOcrService.detectOutcome('DEFEAT'), 'DERROTA');
      expect(RivalOcrService.detectOutcome('MVP 25 KILLS 8 DEATHS'), isNull);
      expect(RivalOcrService.detectOutcome('VICTORY DEFEAT'), isNull);
    });
  });
  group('RIVAL OCR score detection', () {
    test('converts detailed report score separator to form format', () {
      expect(RivalOcrService.detectScore('DERROTA247:250'), '247-250');
      expect(RivalOcrService.detectScore('VITÓRIA 250:226'), '250-226');
      expect(RivalOcrService.detectScore('VITÓRIA 3:1'), '3-1');
    });

    test('reads the one-digit Search and Destroy score from the report header', () {
      expect(RivalOcrService.detectScore('RELATÓRIO DETALHADO DERROTA5:9'), '5-9');
      expect(RivalOcrService.detectScore('DERROTA S:9'), '5-9');
      expect(RivalOcrService.detectScore('DEFEAT 5 : 9'), '5-9');
    });

    test('Search and Destroy parser never accepts a score above 20', () {
      expect(RivalOcrService.detectSearchDestroyScore('5:9'), '5-9');
      expect(RivalOcrService.detectSearchDestroyScore('S:9'), '5-9');
      expect(RivalOcrService.detectSearchDestroyScore('20:19'), '20-19');
      expect(RivalOcrService.detectSearchDestroyScore('21:15'), isNull);
      expect(RivalOcrService.detectSearchDestroyScore('215'), isNull);
    });

    test('reads three-digit Hardpoint scores from the full header region', () {
      expect(RivalOcrService.detectScore('DERROTA 247:250'), '247-250');
      expect(RivalOcrService.detectScore('DEFEAT 250 : 249'), '250-249');
      expect(RivalOcrService.detectScore('250:247'), '250-247');
      expect(RivalOcrService.detectScore('250:247', maxScore: 20), isNull);
    });

    test('does not guess when score is missing or tied', () {
      expect(RivalOcrService.detectScore('DERROTA'), isNull);
      expect(RivalOcrService.detectScore('VITÓRIA 3:3'), isNull);
    });
  });

}

