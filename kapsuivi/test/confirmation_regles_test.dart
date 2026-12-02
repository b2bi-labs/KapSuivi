// Règles de déblocage de « Confirmer la restauration » (spec
// sauvegarde-restauration, Requirement 9.3 à 9.5).
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/sauvegarde/presentation/confirmation_restauration.dart';

void main() {
  bool possible({bool saine = true, bool ecart = false, bool reconnu = false, bool occupe = false}) =>
      confirmationPossible(saine: saine, ecart: ecart, ecartReconnu: reconnu, occupe: occupe);

  test('compteurs identiques et base saine : disponible', () {
    expect(possible(), isTrue);
  });

  test('compteurs différents : seulement après reconnaissance de l\'écart', () {
    expect(possible(ecart: true), isFalse);
    expect(possible(ecart: true, reconnu: true), isTrue);
  });

  test('base non saine : jamais, même avec écart reconnu', () {
    expect(possible(saine: false), isFalse);
    expect(possible(saine: false, ecart: true, reconnu: true), isFalse);
  });

  test('opération en cours : indisponible', () {
    expect(possible(occupe: true), isFalse);
  });
}
