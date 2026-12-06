// Fusion et tri du fil de suivi (spec suivi, design §3.2) et notes du dernier
// jour (carte Suivi du Mémo).
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/traitements/domain/fil_suivi.dart';

NoteFil note(String uuid, DateTime date, {String? texte = 'x'}) =>
    NoteFil(uuid: uuid, date: date, texte: texte);

EvenementBilan bilan(String uuid, DateTime date) =>
    EvenementBilan(bilanUuid: uuid, titre: 'Bilan $uuid', date: date);

EvenementMesure mesure(String uuid, DateTime date) => EvenementMesure(
      valeurUuid: uuid,
      bilanUuid: 'b',
      ligneeUuid: 'l',
      libelle: 'EVA',
      resume: '6 mm',
      date: date,
    );

void main() {
  group('fusionnerFil', () {
    test('ordre chronologique, le plus récent en bas', () {
      final fil = fusionnerFil([
        note('n2', DateTime(2026, 3, 3)),
        note('n1', DateTime(2026, 3, 1)),
      ], [
        bilan('b1', DateTime(2026, 3, 2)),
      ]);
      expect(fil.map((i) => i.cle), ['note:n1', 'bilan:b1', 'note:n2']);
    });

    test('à date égale, l\'événement passe avant la note', () {
      final d = DateTime(2026, 3, 1, 10);
      final fil = fusionnerFil([note('n', d)], [bilan('b', d), mesure('v', d)]);
      expect(fil.map((i) => i.cle), ['bilan:b', 'valeur:v', 'note:n']);
    });

    test('ordre stable à date et type égaux', () {
      final d = DateTime(2026, 3, 1);
      final a = fusionnerFil([note('b', d), note('a', d)], const []);
      final b = fusionnerFil([note('a', d), note('b', d)], const []);
      expect(a.map((i) => i.cle), ['note:a', 'note:b']);
      expect(b.map((i) => i.cle), ['note:a', 'note:b']);
    });

    test('notes envoyées dans la même seconde : l\'ordre d\'envoi prime', () {
      final d = DateTime(2026, 3, 1, 10);
      // Les uuid sont à l'envers de l'ordre d'écriture : seul `ordre` décide.
      final fil = fusionnerFil([
        NoteFil(uuid: 'z', date: d, texte: 'premier', ordre: 1),
        NoteFil(uuid: 'a', date: d, texte: 'deuxième', ordre: 2),
      ], const []);
      expect(fil.map((i) => i.cle), ['note:z', 'note:a']);
      expect(
          notesDuDernierJour([
            NoteFil(uuid: 'a', date: d, texte: 'deuxième', ordre: 2),
            NoteFil(uuid: 'z', date: d, texte: 'premier', ordre: 1),
          ]).map((n) => n.uuid),
          ['z', 'a']);
    });

    test('fil vide', () {
      expect(fusionnerFil(const [], const []), isEmpty);
    });
  });

  group('libelleJour', () {
    final maintenant = DateTime(2026, 12, 6, 17, 30);

    test('aujourd\'hui, hier, il y a x jours, suivis de la date', () {
      expect(libelleJour(DateTime(2026, 12, 6, 8), maintenant),
          'Aujourd\'hui (06/12/2026)');
      expect(libelleJour(DateTime(2026, 12, 5, 23, 59), maintenant),
          'Hier (05/12/2026)');
      expect(libelleJour(DateTime(2026, 12, 4), maintenant),
          'Il y a 2 jours (04/12/2026)');
      expect(libelleJour(DateTime(2026, 11, 6), maintenant),
          'Il y a 30 jours (06/11/2026)');
    });

    test('l\'heure est sans effet : minuit compte pour le jour civil', () {
      final nuit = DateTime(2026, 12, 7, 0, 5);
      expect(libelleJour(DateTime(2026, 12, 6, 23, 55), nuit),
          'Hier (06/12/2026)');
    });

    test('à travers le changement d\'heure d\'octobre', () {
      expect(libelleJour(DateTime(2026, 10, 25, 12), DateTime(2026, 10, 27, 12)),
          'Il y a 2 jours (25/10/2026)');
    });

    test('jours et mois sur deux chiffres ; un jour futur : la date seule', () {
      expect(libelleJour(DateTime(2026, 1, 2), DateTime(2026, 1, 3)),
          'Hier (02/01/2026)');
      expect(libelleJour(DateTime(2026, 12, 9), maintenant), '09/12/2026');
    });

    test('memeJourCivil', () {
      expect(memeJourCivil(DateTime(2026, 3, 1, 0, 0), DateTime(2026, 3, 1, 23, 59)),
          isTrue);
      expect(memeJourCivil(DateTime(2026, 3, 1, 23, 59), DateTime(2026, 3, 2, 0, 0)),
          isFalse);
    });
  });

  group('notesDuDernierJour', () {
    test('aucune note : vide', () {
      expect(notesDuDernierJour(const []), isEmpty);
    });

    test('toutes les notes du dernier jour, dans l\'ordre', () {
      final notes = [
        note('hier', DateTime(2026, 3, 1, 18)),
        note('tard', DateTime(2026, 3, 2, 17)),
        note('tot', DateTime(2026, 3, 2, 8)),
      ];
      expect(notesDuDernierJour(notes).map((n) => n.uuid), ['tot', 'tard']);
    });

    test('un seul jour : toutes', () {
      final notes = [
        note('a', DateTime(2026, 3, 1, 9)),
        note('b', DateTime(2026, 3, 1, 10)),
      ];
      expect(notesDuDernierJour(notes), hasLength(2));
    });

    test('une photo seule compte comme une note', () {
      final photo =
          NoteFil(uuid: 'p', date: DateTime(2026, 3, 5), photoId: 'img');
      expect(notesDuDernierJour([note('a', DateTime(2026, 3, 1)), photo]),
          [photo]);
    });
  });
}
