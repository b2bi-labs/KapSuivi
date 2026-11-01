import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/utils/text_utils.dart';

void main() {
  group('recherche par titre', () {
    test('normalisation : minuscules, sans accents, espaces réduits', () {
      expect(TextUtils.normaliserRecherche('  Épaule   Droite '),
          'epaule droite');
      expect(TextUtils.normaliserRecherche('Cœur'), 'coeur');
    });

    test('insensible à la casse et aux accents', () {
      expect(TextUtils.correspond('Score de Constant', 'constant'), isTrue);
      expect(TextUtils.correspond('Bilan épaule', 'EPAULE'), isTrue);
      expect(TextUtils.correspond('Genou', 'génou'), isTrue);
    });

    test('recherche partielle et absence de correspondance', () {
      expect(TextUtils.correspond('Corps face', 'face'), isTrue);
      expect(TextUtils.correspond('Corps face', 'dos'), isFalse);
    });

    test('requête vide ou blanche : tout correspond', () {
      expect(TextUtils.correspond('Quelconque', ''), isTrue);
      expect(TextUtils.correspond('Quelconque', '   '), isTrue);
    });
  });
}
