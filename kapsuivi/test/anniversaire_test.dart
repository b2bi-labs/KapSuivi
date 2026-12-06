// Indicateur d'anniversaire de la carte « Rappel patient » (spec memo-suivi,
// R4 et design §4.1) : fenêtre de ±7 jours, jour même, 29 février.
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/traitements/domain/anniversaire.dart';

void main() {
  final naissance = DateTime(1980, 6, 15);

  IndicateurAnniversaire? indicateur(DateTime aujourdhui,
          [DateTime? naiss]) =>
      indicateurAnniversaire(naiss ?? naissance, aujourdhui);

  test('le jour même : aujourd\'hui', () {
    final i = indicateur(DateTime(2026, 6, 15))!;
    expect(i.jours, 0);
    expect(i.passe, isFalse);
    expect(i.libelle, 'aujourd\'hui');
  });

  test('à venir : dans x jours, bornes incluses', () {
    expect(indicateur(DateTime(2026, 6, 14))!.libelle, 'dans 1 jour');
    expect(indicateur(DateTime(2026, 6, 10))!.libelle, 'dans 5 jours');
    expect(indicateur(DateTime(2026, 6, 8))!.libelle, 'dans 7 jours');
    expect(indicateur(DateTime(2026, 6, 7)), isNull); // 8 jours avant
  });

  test('passé : il y a x jours, bornes incluses', () {
    expect(indicateur(DateTime(2026, 6, 16))!.libelle, 'il y a 1 jour');
    expect(indicateur(DateTime(2026, 6, 22))!.libelle, 'il y a 7 jours');
    expect(indicateur(DateTime(2026, 6, 23)), isNull); // 8 jours après
  });

  test('hors fenêtre : pas d\'indicateur', () {
    expect(indicateur(DateTime(2026, 1, 1)), isNull);
    expect(indicateur(DateTime(2026, 11, 20)), isNull);
  });

  test('l\'heure du jour est sans effet', () {
    expect(indicateur(DateTime(2026, 6, 15, 23, 59))!.libelle, 'aujourd\'hui');
    expect(indicateur(DateTime(2026, 6, 14, 0, 1))!.libelle, 'dans 1 jour');
  });

  test('à cheval sur le changement d\'année', () {
    final noel = DateTime(1990, 12, 30);
    expect(indicateur(DateTime(2026, 1, 3), noel)!.libelle, 'il y a 4 jours');
    expect(indicateur(DateTime(2026, 12, 28), noel)!.libelle, 'dans 2 jours');
    final nouvelAn = DateTime(1990, 1, 2);
    expect(
        indicateur(DateTime(2026, 12, 30), nouvelAn)!.libelle, 'dans 3 jours');
    expect(
        indicateur(DateTime(2026, 1, 1), nouvelAn)!.libelle, 'dans 1 jour');
  });

  group('29 février', () {
    final bissextile = DateTime(2000, 2, 29);

    test('année bissextile : le 29', () {
      expect(indicateur(DateTime(2028, 2, 29), bissextile)!.libelle,
          'aujourd\'hui');
      expect(indicateur(DateTime(2028, 3, 1), bissextile)!.libelle,
          'il y a 1 jour');
    });

    test('année non bissextile : le 1er mars', () {
      expect(indicateur(DateTime(2026, 3, 1), bissextile)!.libelle,
          'aujourd\'hui');
      expect(indicateur(DateTime(2026, 2, 28), bissextile)!.libelle,
          'dans 1 jour');
      expect(indicateur(DateTime(2026, 3, 2), bissextile)!.libelle,
          'il y a 1 jour');
    });
  });

  test('un changement d\'heure ne décale pas les jours', () {
    // Passage à l'heure d'été (dernier dimanche de mars).
    final n = DateTime(1980, 3, 31);
    expect(indicateur(DateTime(2026, 3, 29), n)!.libelle, 'dans 2 jours');
    expect(indicateur(DateTime(2026, 3, 30), n)!.libelle, 'dans 1 jour');
  });
}
