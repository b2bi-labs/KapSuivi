// Recensement : périmètre, références de médias, compteurs, élagage (spec
// sauvegarde-restauration, Requirement 6 et design §4).
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/sauvegarde/data/recensement.dart';

final _t = DateTime(2025, 1, 1);

String _medias(List<String> ids) =>
    '{"medias":[${[for (final i in ids) '{"id":"$i","ext":"jpg"}'].join(',')}]}';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> patient(String uuid, {String? avatar, bool archive = false}) =>
      db.into(db.patients).insert(PatientsCompanion.insert(
            uuid: uuid,
            nom: 'NOM',
            prenom: 'Prenom',
            dateNaissance: _t,
            avatarPath: Value(avatar),
            archive: Value(archive),
            dateCreation: _t,
            dateMiseAJour: _t,
          ));

  Future<void> traitement(String uuid, String patientUuid) =>
      db.into(db.traitements).insert(TraitementsCompanion.insert(
            uuid: uuid,
            patientUuid: patientUuid,
            titre: 'T',
            dateDebut: _t,
            dateCreation: _t,
            dateMiseAJour: _t,
          ));

  Future<void> bilan(String uuid, String traitementUuid) =>
      db.into(db.bilans).insert(BilansCompanion.insert(
            uuid: uuid,
            traitementUuid: traitementUuid,
            titre: 'B',
            date: _t,
            agencementSnapshot: '{}',
            dateCreation: _t,
            dateMiseAJour: _t,
          ));

  Future<void> valeur(String uuid, String bilanUuid, String type, String? data) =>
      db.into(db.bilanValeurs).insert(BilanValeursCompanion.insert(
            uuid: uuid,
            bilanUuid: bilanUuid,
            ligneeUuid: 'l-$uuid',
            typeValeur: type,
            valeurData: Value(data),
            dateCreation: _t,
            dateMiseAJour: _t,
          ));

  Future<void> fond(String uuid, {String origine = 'importe', bool masque = false, String? chemin}) =>
      db.into(db.fondsBodyChart).insert(FondsBodyChartCompanion.insert(
            uuid: uuid,
            nom: uuid,
            origine: origine,
            imagePath: chemin ?? 'body_charts/$uuid.png',
            masque: Value(masque),
            dateCreation: _t,
            dateMiseAJour: _t,
          ));

  Future<void> modeleAvecFond(String uuid, String fondUuid) =>
      db.into(db.templates).insert(TemplatesCompanion.insert(
            uuid: uuid,
            nom: 'Modèle',
            structure: '{"version":1,"sections":[{"uuid":"s","titre":"S",'
                '"elements":[{"kind":"champ","uuid":"c","type":"bodyChart",'
                '"params":{"fondUuid":"$fondUuid"}}]}]}',
            dateCreation: _t,
            dateMiseAJour: _t,
          ));

  test('base vide : tout à zéro', () async {
    final r = await Recensement(db).calculer();
    expect(r.compteurs.toJson().values.every((v) => v == 0), isTrue);
    expect(r.cheminsMedias, isEmpty);
    expect(r.fonds, isEmpty);
  });

  test('médias : avatars (archivés compris), signature, photos dédupliquées',
      () async {
    await patient('p1', avatar: 'avatars/p1.enc');
    await patient('p2', avatar: 'avatars/p2.enc', archive: true);
    await patient('p3'); // sans avatar
    await db.into(db.praticiens).insert(PraticiensCompanion.insert(
          uuid: 'pr',
          nomPrenom: 'DUPONT Jean',
          profession: 'Kiné',
          signaturePath: const Value('signatures/praticien.enc'),
          dateCreation: _t,
          dateMiseAJour: _t,
        ));
    await traitement('t1', 'p1');
    await bilan('b1', 't1');
    await bilan('b2', 't1'); // copie du bilan : mêmes médias
    await valeur('v1', 'b1', 'medias', _medias(['m1', 'm2']));
    await valeur('v2', 'b2', 'medias', _medias(['m2', 'm3']));
    await valeur('v3', 'b1', 'texte', '{"texte":"x"}');

    final r = await Recensement(db).calculer();
    expect(r.cheminsMedias, [
      'avatars/p1.enc',
      'avatars/p2.enc',
      'bilans/m1.enc',
      'bilans/m2.enc',
      'bilans/m3.enc',
      'signatures/praticien.enc',
    ]);
    expect(r.compteurs.medias, 6);
    expect(r.compteurs.patients, 3); // archivé compris
    expect(r.compteurs.traitements, 1);
    expect(r.compteurs.bilans, 2);
    expect(r.anomalies, isEmpty);
  });

  test('suivi hors bilan : ses photos sont recensées', () async {
    await patient('p1');
    await traitement('t1', 'p1');
    await db.into(db.sessionsSuivi).insert(SessionsSuiviCompanion.insert(
          uuid: 's1',
          traitementUuid: 't1',
          dateSuivi: _t,
          dateCreation: _t,
          dateMiseAJour: _t,
        ));
    await db.into(db.suiviValeurs).insert(SuiviValeursCompanion.insert(
          uuid: 'sv1',
          sessionSuiviUuid: 's1',
          ligneeUuid: 'l',
          typeValeur: 'medias',
          valeurData: Value(_medias(['ms1'])),
          date: _t,
          dateCreation: _t,
          dateMiseAJour: _t,
        ));
    final r = await Recensement(db).calculer();
    expect(r.cheminsMedias, ['bilans/ms1.enc']);
  });

  test('fonds : non masqués et masqués référencés retenus, les autres exclus',
      () async {
    await fond('f-actif');
    await fond('f-masque-ref', masque: true);
    await fond('f-masque-libre', masque: true);
    await fond('f-predefini',
        origine: 'predefini', chemin: 'assets/body_charts/dos.png');
    await modeleAvecFond('m1', 'f-masque-ref');

    final r = await Recensement(db).calculer();
    expect(r.fonds.map((f) => f.uuid).toSet(),
        {'f-actif', 'f-masque-ref', 'f-predefini'});
    expect(r.fondsHorsPerimetre, ['f-masque-libre']);
    expect(r.compteurs.fonds, 3);
    expect(r.compteurs.modeles, 1);
    // Le fond prédéfini est un asset : aucun fichier à exporter.
    expect(r.cheminsFonds.toSet(),
        {'body_charts/f-actif.png', 'body_charts/f-masque-ref.png'});
  });

  test('un fond masqué référencé par une valeur de body chart est retenu',
      () async {
    await patient('p1');
    await traitement('t1', 'p1');
    await bilan('b1', 't1');
    await fond('f-ref', masque: true);
    await valeur('v1', 'b1', 'bodyChart', '{"fondUuid":"f-ref"}');
    final r = await Recensement(db).calculer();
    expect(r.fonds.single.uuid, 'f-ref');
  });

  test('lignes orphelines exclues des compteurs et des médias', () async {
    await db.customStatement('PRAGMA foreign_keys = OFF');
    await patient('p1', avatar: 'avatars/p1.enc');
    await traitement('t1', 'p1');
    await bilan('b1', 't1');
    await valeur('v1', 'b1', 'medias', _medias(['ok']));

    await traitement('t-orphelin', 'patient-inconnu');
    await bilan('b-orphelin', 't-orphelin');
    await bilan('b-sans-traitement', 'traitement-inconnu');
    await valeur('v-orphelin', 'b-sans-traitement', 'medias', _medias(['orphelin']));
    await valeur('v-sans-bilan', 'bilan-inconnu', 'medias', _medias(['sans-bilan']));

    final r = await Recensement(db).calculer();
    expect(r.cheminsMedias, ['avatars/p1.enc', 'bilans/ok.enc']);
    expect(r.compteurs.traitements, 1);
    expect(r.compteurs.bilans, 1);
  });

  test('élagage : les compteurs recalculés sont ceux d\'avant', () async {
    await db.customStatement('PRAGMA foreign_keys = OFF');
    await patient('p1');
    await traitement('t1', 'p1');
    await bilan('b1', 't1');
    await valeur('v1', 'b1', 'medias', _medias(['ok']));
    await traitement('t-orphelin', 'patient-inconnu');
    await bilan('b-orphelin', 't-orphelin');
    await valeur('v-orphelin', 'b-orphelin', 'medias', _medias(['x']));
    await fond('f-libre', masque: true);
    // Fond masqué retenu seulement par une valeur orpheline : sera élagué.
    await fond('f-via-orphelin', masque: true);
    await valeur('v-fond', 'b-orphelin', 'bodyChart', '{"fondUuid":"f-via-orphelin"}');

    final avant = await Recensement(db).calculer();
    await Recensement(db).elaguer();
    final apres = await Recensement(db).calculer();

    expect(apres.compteurs, avant.compteurs);
    expect(apres.cheminsMedias, avant.cheminsMedias);
    expect((await db.select(db.fondsBodyChart).get()), isEmpty);
    expect((await db.select(db.traitements).get()).map((t) => t.uuid), ['t1']);
    expect((await db.select(db.bilans).get()).map((b) => b.uuid), ['b1']);
    expect((await db.select(db.bilanValeurs).get()).map((v) => v.uuid), ['v1']);
  });

  test('références inutilisables : ignorées et signalées', () async {
    await patient('p1', avatar: '../../etc/passwd');
    await patient('p2', avatar: '/chemin/absolu/sans/dossier/connu.enc');
    await traitement('t1', 'p1');
    await bilan('b1', 't1');
    await valeur('v1', 'b1', 'medias', _medias(['bon', '../evil', 'a/b']));

    final r = await Recensement(db).calculer();
    expect(r.cheminsMedias, ['bilans/bon.enc']);
    expect(r.anomalies, hasLength(4));
  });

  test('chemin absolu (ancien format) : ignoré et signalé', () async {
    await patient('p1', avatar: '/data/x/files/media/avatars/p1.enc');
    final r = await Recensement(db).calculer();
    expect(r.cheminsMedias, isEmpty);
    expect(r.anomalies, hasLength(1));
  });

  test('compteurs : aller-retour JSON', () async {
    await patient('p1');
    final c = (await Recensement(db).calculer()).compteurs;
    expect(CompteursSauvegarde.fromJson(c.toJson()), c);
  });
}
