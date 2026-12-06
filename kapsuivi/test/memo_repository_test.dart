// MemoRepository : bascule des champs patient (upsert, jamais de suppression) et
// dernière valeur des lignées mémo, bilan et prise hors bilan confondus (spec
// memo-suivi, R2, R6 et design §2.4).
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/resume_valeur.dart';
import 'package:kapsuivi/features/bilan/data/models/valeur_champ.dart';
import 'package:kapsuivi/features/traitements/data/repositories/memo_repository.dart';
import 'package:kapsuivi/features/traitements/data/repositories/traitement_repository.dart';

void main() {
  late AppDatabase db;
  late MemoRepository repo;
  final t0 = DateTime(2026, 3, 1);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = MemoRepository(db);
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

  group('champs patient', () {
    test('bascule : création puis mise à jour de la même ligne', () async {
      expect(await repo.watchChampsPatientMemo('t1').first, isEmpty);
      await repo.basculerChampPatientMemo('t1', 'nom', true);
      await repo.basculerChampPatientMemo('t1', 'loisirs', true);
      expect(await repo.watchChampsPatientMemo('t1').first,
          {'nom', 'loisirs'});

      final avant = await db.select(db.traitementMemoPatient).get();
      expect(avant, hasLength(2));
      final uuidNom = avant.firstWhere((m) => m.champPatient == 'nom').uuid;

      // Désactiver ne supprime jamais la ligne.
      await repo.basculerChampPatientMemo('t1', 'nom', false);
      expect(await repo.watchChampsPatientMemo('t1').first, {'loisirs'});
      final apres = await db.select(db.traitementMemoPatient).get();
      expect(apres, hasLength(2));
      final nom = apres.firstWhere((m) => m.champPatient == 'nom');
      expect(nom.uuid, uuidNom); // même ligne, même identité
      expect(nom.actif, isFalse);
      expect(nom.dateMiseAJour.isBefore(nom.dateCreation), isFalse);

      // Réactiver : toujours la même ligne.
      await repo.basculerChampPatientMemo('t1', 'nom', true);
      expect(await db.select(db.traitementMemoPatient).get(), hasLength(2));
      expect(await repo.watchChampsPatientMemo('t1').first,
          {'nom', 'loisirs'});
    });

    test('propre au traitement', () async {
      await repo.basculerChampPatientMemo('t1', 'nom', true);
      expect(await repo.watchChampsPatientMemo('t2').first, isEmpty);
    });

    test('ne modifie jamais les données du patient (R2.3)', () async {
      final avant = await db.select(db.patients).getSingle();
      await repo.basculerChampPatientMemo('t1', 'nom', true);
      await repo.basculerChampPatientMemo('t1', 'nom', false);
      final apres = await db.select(db.patients).getSingle();
      expect(apres, avant);
    });
  });

  group('bilan mémo', () {
    var n = 0;
    String id() => 'u${n++}';

    Future<void> lignee(String uuid,
        {String traitement = 't1',
        bool memo = true,
        String type = 'mesure',
        String libelle = 'EVA',
        String? params}) {
      return db.into(db.traitementChampsBilan).insert(
            TraitementChampsBilanCompanion.insert(
              uuid: id(),
              traitementUuid: traitement,
              ligneeUuid: uuid,
              libelle: libelle,
              type: type,
              paramsRendu: Value(params),
              memo: Value(memo),
              dateCreation: t0,
              dateMiseAJour: t0,
            ),
          );
    }

    Future<String> bilan(DateTime date, {String traitement = 't1'}) async {
      final uuid = id();
      await db.into(db.bilans).insert(BilansCompanion.insert(
            uuid: uuid,
            traitementUuid: traitement,
            titre: 'Bilan',
            date: date,
            agencementSnapshot: '{}',
            dateCreation: t0,
            dateMiseAJour: t0,
          ));
      return uuid;
    }

    Future<void> valeurBilan(String bilanUuid, String lignee, double v,
        {DateTime? maj}) {
      return db.into(db.bilanValeurs).insert(BilanValeursCompanion.insert(
            uuid: id(),
            bilanUuid: bilanUuid,
            ligneeUuid: lignee,
            typeValeur: 'num',
            valeurNum: Value(v),
            dateCreation: t0,
            dateMiseAJour: maj ?? t0,
          ));
    }

    Future<void> valeurSuivi(DateTime date, String lignee, double v,
        {DateTime? maj, String traitement = 't1'}) async {
      final session = id();
      await db.into(db.sessionsSuivi).insert(SessionsSuiviCompanion.insert(
            uuid: session,
            traitementUuid: traitement,
            dateSuivi: date,
            dateCreation: t0,
            dateMiseAJour: t0,
          ));
      await db.into(db.suiviValeurs).insert(SuiviValeursCompanion.insert(
            uuid: id(),
            sessionSuiviUuid: session,
            ligneeUuid: lignee,
            typeValeur: 'num',
            valeurNum: Value(v),
            date: date,
            dateCreation: t0,
            dateMiseAJour: maj ?? t0,
          ));
    }

    test('sans lignée mémo ni valeur : rien', () async {
      await lignee('l1', memo: false);
      final b = await bilan(DateTime(2026, 3, 5));
      await valeurBilan(b, 'l1', 4);
      expect(await repo.lireBilanMemo('t1'), isEmpty);
      await lignee('l2'); // mémo mais sans valeur
      expect(await repo.lireBilanMemo('t1'), isEmpty);
    });

    test('dernière valeur d\'un bilan, avec date et origine', () async {
      await lignee('l1');
      final b1 = await bilan(DateTime(2026, 3, 1));
      final b2 = await bilan(DateTime(2026, 3, 10));
      await valeurBilan(b1, 'l1', 6);
      await valeurBilan(b2, 'l1', 3);

      final lignes = await repo.lireBilanMemo('t1');
      expect(lignes, hasLength(1));
      final l = lignes.single;
      expect(l.definition.libelle, 'EVA');
      expect((l.valeur as ValeurNombre).valeur, 3);
      expect(l.date, DateTime(2026, 3, 10));
      expect(l.origine, 'bilan');
      expect(l.sourceUuid, b2);
    });

    test('une prise hors bilan plus récente l\'emporte (toutes sources)',
        () async {
      await lignee('l1');
      final b = await bilan(DateTime(2026, 3, 1));
      await valeurBilan(b, 'l1', 6);
      await valeurSuivi(DateTime(2026, 3, 20), 'l1', 2);

      final l = (await repo.lireBilanMemo('t1')).single;
      expect((l.valeur as ValeurNombre).valeur, 2);
      expect(l.origine, 'suivi');
      expect(l.depuisBilan, isFalse);
      expect(l.date, DateTime(2026, 3, 20));
    });

    test('à même date, la dernière saisie (dateMiseAJour) l\'emporte',
        () async {
      await lignee('l1');
      final date = DateTime(2026, 3, 5);
      final b = await bilan(date);
      await valeurBilan(b, 'l1', 6, maj: DateTime(2026, 3, 5, 9));
      await valeurSuivi(date, 'l1', 8, maj: DateTime(2026, 3, 5, 15));
      expect((await repo.lireBilanMemo('t1')).single.origine, 'suivi');

      // Inversement : la valeur de bilan, saisie plus tard, gagne.
      await db.customStatement('DELETE FROM sessions_suivi');
      await valeurSuivi(date, 'l1', 8, maj: DateTime(2026, 3, 5, 7));
      final l = (await repo.lireBilanMemo('t1')).single;
      expect(l.origine, 'bilan');
      expect((l.valeur as ValeurNombre).valeur, 6);
    });

    test('plusieurs lignées, dans l\'ordre de création ; un autre traitement '
        'n\'interfère pas', () async {
      await lignee('l1', libelle: 'EVA');
      await lignee('l2', libelle: 'Flexion');
      await lignee('l3', traitement: 't2', libelle: 'Autre');
      final b = await bilan(DateTime(2026, 3, 1));
      final b2 = await bilan(DateTime(2026, 3, 1), traitement: 't2');
      await valeurBilan(b, 'l2', 90);
      await valeurBilan(b, 'l1', 4);
      await valeurBilan(b2, 'l3', 1);
      // Même lignée citée par un autre traitement : ignorée.
      await valeurBilan(b2, 'l1', 99);

      final lignes = await repo.lireBilanMemo('t1');
      expect(lignes.map((l) => l.definition.libelle), ['EVA', 'Flexion']);
      expect((lignes.first.valeur as ValeurNombre).valeur, 4);
    });

    test('valeur vide ignorée : la précédente reste affichée', () async {
      await lignee('l1');
      final b1 = await bilan(DateTime(2026, 3, 1));
      final b2 = await bilan(DateTime(2026, 3, 9));
      await valeurBilan(b1, 'l1', 6);
      await db.into(db.bilanValeurs).insert(BilanValeursCompanion.insert(
            uuid: id(),
            bilanUuid: b2,
            ligneeUuid: 'l1',
            typeValeur: 'num',
            dateCreation: t0,
            dateMiseAJour: t0,
          ));
      expect(
          ((await repo.lireBilanMemo('t1')).single.valeur as ValeurNombre)
              .valeur,
          6);
    });

    test('résumé lisible : unité et libellé d\'option', () async {
      await lignee('l1', params: '{"unite":"mm"}');
      await lignee('l2',
          type: 'choixUnique',
          libelle: 'Côté',
          params: '{"options":[{"libelle":"Gauche"},{"libelle":"Droite"}]}');
      final b = await bilan(DateTime(2026, 3, 1));
      await valeurBilan(b, 'l1', 12.5);
      await db.into(db.bilanValeurs).insert(BilanValeursCompanion.insert(
            uuid: id(),
            bilanUuid: b,
            ligneeUuid: 'l2',
            typeValeur: 'choix',
            valeurData: const Value('{"option":1,"precision":"surtout"}'),
            dateCreation: t0,
            dateMiseAJour: t0,
          ));
      final lignes = await repo.lireBilanMemo('t1');
      expect(resumeValeur(lignes[0].definition, lignes[0].valeur), '12.5 mm');
      expect(resumeValeur(lignes[1].definition, lignes[1].valeur),
          'Droite — surtout');
    });

    test('le flux réagit à une nouvelle valeur', () async {
      await lignee('l1');
      final b = await bilan(DateTime(2026, 3, 1));
      final flux = repo.watchBilanMemo('t1');
      final attendu = expectLater(
          flux.map((l) => l.length), emitsInOrder([0, 1]));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await valeurBilan(b, 'l1', 5);
      await attendu;
    });
  });

  group('note du traitement', () {
    test('enregistrée par updateNotesLibres, effacée si vide', () async {
      final traitements = TraitementRepository(db);
      await traitements.updateNotesLibres('t1', '  Allergie latex  ');
      var t = await (db.select(db.traitements)
            ..where((x) => x.uuid.equals('t1')))
          .getSingle();
      expect(t.notesLibres, 'Allergie latex');
      expect(t.dateMiseAJour.isAfter(t0), isTrue);

      // Un objet Traitement périmé ne l'efface pas à l'édition du titre.
      await traitements.updateTraitement(t.copyWith(notesLibres: const Value(null)));
      t = await (db.select(db.traitements)..where((x) => x.uuid.equals('t1')))
          .getSingle();
      expect(t.notesLibres, 'Allergie latex');

      await traitements.updateNotesLibres('t1', '   ');
      t = await (db.select(db.traitements)..where((x) => x.uuid.equals('t1')))
          .getSingle();
      expect(t.notesLibres, isNull);
    });
  });
}
