// SuiviRepository : notes (CRUD, photos chiffrées), événements calculés et
// nettoyage des photos à la suppression du traitement ou du patient (spec suivi,
// design §2 et §3).
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/utils/media_service.dart';
import 'package:kapsuivi/features/patients/data/repositories/patient_repository.dart';
import 'package:kapsuivi/features/sauvegarde/data/recensement.dart';
import 'package:kapsuivi/features/traitements/data/repositories/suivi_repository.dart';
import 'package:kapsuivi/features/traitements/data/repositories/traitement_repository.dart';
import 'package:kapsuivi/features/traitements/domain/fil_suivi.dart';

/// Médias chiffrés simulés en mémoire (chemin relatif sans extension).
class _MediaMemoire extends Fake implements MediaService {
  final Map<String, Uint8List> fichiers = {};

  @override
  Future<String> saveEncrypted(Uint8List bytes, String relativePath) async {
    fichiers['$relativePath.enc'] = bytes;
    return '$relativePath.enc';
  }

  @override
  Future<Uint8List?> readRelative(String relativePath) async =>
      fichiers['$relativePath.enc'];

  @override
  Future<void> deleteRelative(String relativePath) async {
    fichiers.remove('$relativePath.enc');
  }

  @override
  Future<void> deleteMedia(String chemin) async {
    fichiers.remove(chemin);
  }
}

void main() {
  late AppDatabase db;
  late _MediaMemoire media;
  late SuiviRepository repo;
  final t0 = DateTime(2026, 3, 1);
  final photo = Uint8List.fromList([1, 2, 3]);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    media = _MediaMemoire();
    repo = SuiviRepository(db, media);
    await db.customStatement(
        "INSERT INTO patients (uuid, nom, prenom, date_naissance, date_creation, date_mise_a_jour) "
        "VALUES ('p1', 'DUPONT', 'Jean', 0, 0, 0)");
    for (final u in ['t1', 't2']) {
      await db.into(db.traitements).insert(TraitementsCompanion.insert(
            uuid: u,
            patientUuid: 'p1',
            titre: 'Traitement $u',
            dateDebut: t0,
            dateCreation: t0,
            dateMiseAJour: t0,
          ));
    }
  });
  tearDown(() => db.close());

  group('notes', () {
    test('envoyer : texte nettoyé, date d\'envoi, une photo chiffrée',
        () async {
      final avant = DateTime.now().subtract(const Duration(seconds: 2));
      final uuid = await repo.envoyerNote('t1', texte: '  Bonne séance \n');
      final n = (await repo.lireNotes('t1')).single;
      expect(n.uuid, uuid);
      expect(n.texte, 'Bonne séance');
      expect(n.photoId, isNull);
      expect(n.date.isAfter(avant), isTrue);

      await repo.envoyerNote('t1', texte: '', photo: photo);
      final photoSeule = (await repo.lireNotes('t1')).last;
      expect(photoSeule.texte, isNull);
      expect(photoSeule.photoId, isNotNull);
      // Chiffrée sous suivi/<id>, relue en mémoire.
      expect(media.fichiers.keys, ['suivi/${photoSeule.photoId}.enc']);
      expect(await repo.lirePhoto(photoSeule.photoId!), photo);
    });

    test('ni texte ni photo : refusé, rien n\'est écrit', () async {
      await expectLater(repo.envoyerNote('t1', texte: '   '),
          throwsA(isA<NoteVideException>()));
      expect(await repo.lireNotes('t1'), isEmpty);
      expect(media.fichiers, isEmpty);
    });

    test('les notes sont propres au traitement et triées par date', () async {
      await db.into(db.suiviNotes).insert(SuiviNotesCompanion.insert(
            uuid: 'recente',
            traitementUuid: 't1',
            dateNote: DateTime(2026, 3, 5),
            texte: const Value('b'),
            dateCreation: t0,
            dateMiseAJour: t0,
          ));
      await db.into(db.suiviNotes).insert(SuiviNotesCompanion.insert(
            uuid: 'ancienne',
            traitementUuid: 't1',
            dateNote: DateTime(2026, 3, 2),
            texte: const Value('a'),
            dateCreation: t0,
            dateMiseAJour: t0,
          ));
      await db.into(db.suiviNotes).insert(SuiviNotesCompanion.insert(
            uuid: 'autre',
            traitementUuid: 't2',
            dateNote: DateTime(2026, 3, 3),
            texte: const Value('c'),
            dateCreation: t0,
            dateMiseAJour: t0,
          ));
      expect((await repo.lireNotes('t1')).map((n) => n.uuid),
          ['ancienne', 'recente']);
    });

    test('modifier le texte : la note garde sa place (dateNote inchangée)',
        () async {
      final uuid = await repo.envoyerNote('t1', texte: 'avant');
      final avant = (await db.select(db.suiviNotes).getSingle());
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      await repo.modifierNote(uuid, texte: 'après');
      final apres = await db.select(db.suiviNotes).getSingle();
      expect(apres.texte, 'après');
      expect(apres.dateNote, avant.dateNote);
      expect(apres.dateMiseAJour.isAfter(avant.dateMiseAJour), isTrue);
    });

    test('remplacer la photo supprime l\'ancien fichier, après l\'écriture',
        () async {
      final uuid = await repo.envoyerNote('t1', texte: 'x', photo: photo);
      final ancien = (await repo.lireNotes('t1')).single.photoId!;
      final autre = Uint8List.fromList([9, 9]);
      await repo.modifierNote(uuid, texte: 'x', nouvellePhoto: autre);
      final nouveau = (await repo.lireNotes('t1')).single.photoId!;
      expect(nouveau, isNot(ancien));
      expect(media.fichiers.keys, ['suivi/$nouveau.enc']);
      expect(await repo.lirePhoto(nouveau), autre);
    });

    test('retirer la photo : fichier supprimé, le texte reste', () async {
      final uuid = await repo.envoyerNote('t1', texte: 'x', photo: photo);
      await repo.modifierNote(uuid, texte: 'x', retirerPhoto: true);
      expect((await repo.lireNotes('t1')).single.photoId, isNull);
      expect(media.fichiers, isEmpty);
    });

    test('une modification ne peut pas vider la note', () async {
      final seuleTexte = await repo.envoyerNote('t1', texte: 'x');
      await expectLater(repo.modifierNote(seuleTexte, texte: ''),
          throwsA(isA<NoteVideException>()));
      final avecPhoto = await repo.envoyerNote('t1', photo: photo);
      await expectLater(
          repo.modifierNote(avecPhoto, texte: '', retirerPhoto: true),
          throwsA(isA<NoteVideException>()));
      // Photo seule sans toucher à la photo : valide.
      await repo.modifierNote(avecPhoto, texte: '');
      expect((await repo.lireNotes('t1')), hasLength(2));
    });

    test('supprimer : ligne et fichier', () async {
      final uuid = await repo.envoyerNote('t1', texte: 'x', photo: photo);
      await repo.supprimerNote(uuid);
      expect(await repo.lireNotes('t1'), isEmpty);
      expect(media.fichiers, isEmpty);
      await repo.supprimerNote('inconnue'); // sans effet
    });

    test('le flux des notes se met à jour', () async {
      final attendu = expectLater(
          repo.watchNotes('t1').map((l) => l.length), emitsInOrder([0, 1]));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await repo.envoyerNote('t1', texte: 'x');
      await attendu;
    });
  });

  group('événements', () {
    var n = 0;
    String id() => 'e${n++}';

    Future<String> bilan(String titre, DateTime creation,
        {String traitement = 't1'}) async {
      final uuid = id();
      await db.into(db.bilans).insert(BilansCompanion.insert(
            uuid: uuid,
            traitementUuid: traitement,
            titre: titre,
            date: creation,
            agencementSnapshot: '{}',
            dateCreation: creation,
            dateMiseAJour: creation,
          ));
      return uuid;
    }

    Future<void> lignee(String uuid,
        {bool suivi = true, String libelle = 'EVA', String type = 'mesure'}) {
      return db.into(db.traitementChampsBilan).insert(
            TraitementChampsBilanCompanion.insert(
              uuid: id(),
              traitementUuid: 't1',
              ligneeUuid: uuid,
              libelle: libelle,
              type: type,
              paramsRendu: const Value('{"unite":"mm"}'),
              suivi: Value(suivi),
              dateCreation: t0,
              dateMiseAJour: t0,
            ),
          );
    }

    Future<String> valeur(String bilanUuid, String lignee, double v,
        DateTime creation) async {
      final uuid = id();
      await db.into(db.bilanValeurs).insert(BilanValeursCompanion.insert(
            uuid: uuid,
            bilanUuid: bilanUuid,
            ligneeUuid: lignee,
            typeValeur: 'num',
            valeurNum: Value(v),
            dateCreation: creation,
            dateMiseAJour: creation,
          ));
      return uuid;
    }

    test('un événement par bilan créé', () async {
      final b = await bilan('Bilan initial', DateTime(2026, 3, 2));
      await bilan('Autre traitement', DateTime(2026, 3, 3), traitement: 't2');
      final e = (await repo.lireEvenements('t1')).single as EvenementBilan;
      expect(e.bilanUuid, b);
      expect(e.titre, 'Bilan initial');
      expect(e.date, DateTime(2026, 3, 2));
      expect(e.cle, 'bilan:$b');
    });

    test('un événement par valeur d\'un champ suivi, avec son résumé',
        () async {
      await lignee('l1');
      await lignee('l2', suivi: false, libelle: 'Notes');
      final b = await bilan('Bilan', DateTime(2026, 3, 2));
      final v = await valeur(b, 'l1', 6, DateTime(2026, 3, 4));
      await valeur(b, 'l2', 1, DateTime(2026, 3, 4)); // champ non suivi

      final evenements = await repo.lireEvenements('t1');
      expect(evenements.whereType<EvenementBilan>(), hasLength(1));
      final m = evenements.whereType<EvenementMesure>().single;
      expect(m.valeurUuid, v);
      expect(m.bilanUuid, b);
      expect(m.ligneeUuid, 'l1');
      expect(m.libelle, 'EVA');
      expect(m.resume, '6 mm');
      expect(m.date, DateTime(2026, 3, 4));
    });

    test('modifier une valeur ne crée pas de nouvel événement', () async {
      await lignee('l1');
      final b = await bilan('Bilan', DateTime(2026, 3, 2));
      await valeur(b, 'l1', 6, DateTime(2026, 3, 4));
      await db.customStatement('UPDATE bilan_valeurs SET valeur_num = 3');
      expect((await repo.lireEvenements('t1')).whereType<EvenementMesure>(),
          hasLength(1));
    });

    test('supprimer un bilan retire ses événements', () async {
      await lignee('l1');
      final b = await bilan('Bilan', DateTime(2026, 3, 2));
      await valeur(b, 'l1', 6, DateTime(2026, 3, 4));
      await db.customStatement("DELETE FROM bilans WHERE uuid = '$b'");
      expect(await repo.lireEvenements('t1'), isEmpty);
    });

    test('notes et événements fusionnés dans le fil, le plus récent en bas',
        () async {
      final b = await bilan('Bilan', DateTime(2026, 3, 2));
      await db.into(db.suiviNotes).insert(SuiviNotesCompanion.insert(
            uuid: 'n',
            traitementUuid: 't1',
            dateNote: DateTime(2026, 3, 3),
            texte: const Value('après le bilan'),
            dateCreation: t0,
            dateMiseAJour: t0,
          ));
      final fil = fusionnerFil(
          await repo.lireNotes('t1'), await repo.lireEvenements('t1'));
      expect(fil.map((i) => i.cle), ['bilan:$b', 'note:n']);
    });
  });

  group('photos et suppressions', () {
    late TraitementRepository traitements;
    late PatientRepository patients;

    setUp(() {
      traitements = TraitementRepository(db, suivi: repo);
      patients = PatientRepository(db, media, suivi: repo);
    });

    test('supprimer un traitement supprime les photos de ses notes seulement',
        () async {
      await repo.envoyerNote('t1', texte: 'a', photo: photo);
      await repo.envoyerNote('t2', texte: 'b', photo: photo);
      final t2 = (await repo.lireNotes('t2')).single.photoId!;
      final id1 = await (db.select(db.traitements)
            ..where((t) => t.uuid.equals('t1')))
          .getSingle();

      await traitements.delete(id1.id);
      expect(await repo.lireNotes('t1'), isEmpty);
      expect(media.fichiers.keys, ['suivi/$t2.enc']);
    });

    test('supprimer un patient supprime toutes les photos de ses traitements',
        () async {
      await repo.envoyerNote('t1', photo: photo);
      await repo.envoyerNote('t2', photo: photo);
      expect(media.fichiers, hasLength(2));
      final p = await db.select(db.patients).getSingle();
      await patients.delete(p.id);
      expect(await db.select(db.suiviNotes).get(), isEmpty);
      expect(media.fichiers, isEmpty);
    });
  });

  group('sauvegarde (recensement)', () {
    test('les photos de notes sont recensées, avec leurs parents seulement',
        () async {
      await repo.envoyerNote('t1', texte: 'x', photo: photo);
      await repo.envoyerNote('t1', texte: 'sans photo');
      final id = (await repo.lireNotes('t1')).firstWhere(
          (n) => n.photoId != null).photoId!;

      final r = await Recensement(db).calculer();
      expect(r.cheminsMedias, ['suivi/$id.enc']);
      expect(r.anomalies, isEmpty);
      expect(r.compteurs.medias, 1);
    });

    test('une note orpheline (sans traitement) n\'est pas recensée et est élaguée',
        () async {
      await db.customStatement('PRAGMA foreign_keys = OFF');
      await db.customStatement(
          "INSERT INTO suivi_notes (uuid, traitement_uuid, date_note, photo_id, "
          "date_creation, date_mise_a_jour) "
          "VALUES ('o', 'disparu', 1, 'fantome', 1, 1)");
      expect((await Recensement(db).calculer()).cheminsMedias, isEmpty);
      await Recensement(db).elaguer();
      expect(await db.select(db.suiviNotes).get(), isEmpty);
    });

    test('un identifiant de photo suspect est signalé, pas recensé', () async {
      await db.customStatement(
          "INSERT INTO suivi_notes (uuid, traitement_uuid, date_note, photo_id, "
          "date_creation, date_mise_a_jour) "
          "VALUES ('s', 't1', 1, '../evasion', 1, 1)");
      final r = await Recensement(db).calculer();
      expect(r.cheminsMedias, isEmpty);
      expect(r.anomalies, hasLength(1));
    });
  });
}
