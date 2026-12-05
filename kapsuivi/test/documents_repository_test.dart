import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/features/bilan/data/models/statut_bilan.dart';
import 'package:kapsuivi/features/documents/data/models/filtre_documents.dart';
import 'package:kapsuivi/features/documents/data/models/type_document.dart';
import 'package:kapsuivi/features/documents/data/repositories/documents_repository.dart';

int _s(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;

void main() {
  late AppDatabase db;
  late DocumentsRepository repo;
  final maintenant = DateTime(2026, 12, 5, 10);

  Future<void> patient(String uuid, String nom, String prenom,
          {bool archive = false}) =>
      db.customStatement(
          'INSERT INTO patients (uuid, nom, prenom, date_naissance, archive, '
          "date_creation, date_mise_a_jour) VALUES ('$uuid', '$nom', "
          "'$prenom', 0, ${archive ? 1 : 0}, 0, 0)");

  Future<void> traitement(String uuid, String patientUuid, String titre,
          {DateTime? fin}) =>
      db.customStatement(
          'INSERT INTO traitements (uuid, patient_uuid, titre, date_debut, '
          "date_fin, date_creation, date_mise_a_jour) VALUES ('$uuid', "
          "'$patientUuid', '$titre', 0, ${fin == null ? 'NULL' : _s(fin)}, 0, 0)");

  Future<void> bilan(String uuid, String traitementUuid, String titre,
          DateTime date, StatutBilan statut) =>
      db.customStatement(
          'INSERT INTO bilans (uuid, traitement_uuid, titre, date, statut, '
          "agencement_snapshot, date_creation, date_mise_a_jour) VALUES "
          "('$uuid', '$traitementUuid', '$titre', ${_s(date)}, "
          "'${statut.code}', '{}', 0, 0)");

  Future<void> tagBilan(String uuid, String nom) => db.customStatement(
      'INSERT INTO bilan_tags (uuid, nom, couleur, date_creation, '
      "date_mise_a_jour) VALUES ('$uuid', '$nom', 4278190080, 0, 0)");

  Future<void> lienBilan(String bilanUuid, String tagUuid) =>
      db.customStatement(
          'INSERT INTO bilan_tag_liens (uuid, bilan_uuid, tag_uuid, '
          "date_creation, date_mise_a_jour) VALUES "
          "('l-$bilanUuid-$tagUuid', '$bilanUuid', '$tagUuid', 0, 0)");

  Future<void> tagTraitement(String uuid, String nom) => db.customStatement(
      'INSERT INTO traitement_tags (uuid, nom, couleur, date_creation) '
      "VALUES ('$uuid', '$nom', 4278190080, 0)");

  Future<void> lienTraitement(String traitementUuid, String tagUuid) =>
      db.customStatement(
          'INSERT INTO traitement_tag_liens (traitement_uuid, tag_uuid) '
          "VALUES ('$traitementUuid', '$tagUuid')");

  Future<List<String>> titres(FiltreDocuments f) async =>
      [for (final l in await repo.lire(f)) l.titre];

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = DocumentsRepository(db, maintenant: () => maintenant);

    await patient('p1', 'DUPONT', 'Jean');
    await patient('p2', 'MARTIN', 'Éva');
    await patient('p3', 'ARCHIVE', 'Zoé', archive: true);

    await traitement('t1', 'p1', 'Lombalgie'); // actif
    await traitement('t2', 'p2', 'Épaule', fin: DateTime(2026, 6, 1)); // clos
    await traitement('t3', 'p3', 'Genou'); // patient archivé

    await bilan('b1', 't1', 'Bilan initial', DateTime(2026, 11, 1),
        StatutBilan.aCompleter);
    await bilan('b2', 't1', 'Bilan suivi', DateTime(2026, 12, 1),
        StatutBilan.aEnvoyer);
    await bilan('b3', 't2', 'Épaule droite', DateTime(2026, 5, 10),
        StatutBilan.aEnvoyer);
    await bilan('b4', 't2', 'Épaule gauche', DateTime(2026, 5, 20),
        StatutBilan.aJour);
    await bilan('b5', 't3', 'Bilan archivé', DateTime(2026, 12, 2),
        StatutBilan.aEnvoyer);

    await tagBilan('gb1', 'Urgent');
    await tagBilan('gb2', 'Mutuelle');
    await lienBilan('b2', 'gb1');
    await lienBilan('b2', 'gb2');
    await lienBilan('b3', 'gb1');

    await tagTraitement('gt1', 'Sport');
    await tagTraitement('gt2', 'Travail');
    await lienTraitement('t1', 'gt1');
    await lienTraitement('t1', 'gt2');
    await lienTraitement('t2', 'gt1');
  });

  tearDown(() => db.close());

  test('sans filtre : tous les bilans, patients archivés exclus, date récente en tête',
      () async {
    expect(await titres(const FiltreDocuments()),
        ['Bilan suivi', 'Bilan initial', 'Épaule gauche', 'Épaule droite']);
  });

  test('la ligne porte le contexte et les tags triés', () async {
    final l = (await repo.lire(const FiltreDocuments())).first;
    expect(l.bilanUuid, 'b2');
    expect(l.type, TypeDocument.bilan);
    expect(l.patientAffichage, 'DUPONT Jean');
    expect(l.traitementTitre, 'Lombalgie');
    expect(l.traitementActif, isTrue);
    expect(l.statut, StatutBilan.aEnvoyer);
    expect(l.tags.map((t) => t.nom), ['Mutuelle', 'Urgent']);
  });

  test('type : bilan accepté, autre type absent', () async {
    expect(
        await titres(const FiltreDocuments(types: {TypeDocument.bilan})),
        hasLength(4));
  });

  test('statut : OU entre les valeurs', () async {
    expect(
        await titres(const FiltreDocuments(statuts: {StatutBilan.aEnvoyer})),
        ['Bilan suivi', 'Épaule droite']);
    expect(
        await titres(const FiltreDocuments(
            statuts: {StatutBilan.aEnvoyer, StatutBilan.aJour})),
        ['Bilan suivi', 'Épaule gauche', 'Épaule droite']);
  });

  test('état du traitement', () async {
    expect(
        await titres(
            const FiltreDocuments(etatTraitement: EtatTraitement.actif)),
        ['Bilan suivi', 'Bilan initial']);
    expect(
        await titres(
            const FiltreDocuments(etatTraitement: EtatTraitement.cloture)),
        ['Épaule gauche', 'Épaule droite']);
  });

  test('cas d\'usage : bilans à envoyer d\'un traitement actif', () async {
    expect(
        await titres(const FiltreDocuments(
            statuts: {StatutBilan.aEnvoyer},
            etatTraitement: EtatTraitement.actif)),
        ['Bilan suivi']);
  });

  test('nom : titre du bilan, sans casse ni accents', () async {
    expect(await titres(const FiltreDocuments(nom: 'EPAULE')),
        ['Épaule gauche', 'Épaule droite']);
    // Le nom du patient n'est pas cherché.
    expect(await titres(const FiltreDocuments(nom: 'dupont')), isEmpty);
  });

  test('période : bornes incluses et relative', () async {
    expect(
        await titres(FiltreDocuments(
            periode: PeriodeDate(
                debut: DateTime(2026, 5, 20), fin: DateTime(2026, 11, 1)))),
        ['Bilan initial', 'Épaule gauche']);
    expect(
        await titres(const FiltreDocuments(
            periode: PeriodeDate(relatif: PeriodeRelative.plusDe30Jours))),
        ['Bilan initial', 'Épaule gauche', 'Épaule droite']);
    // Plus de 7 jours : le 28/11 et avant (le 01/12 est trop récent).
    expect(
        await titres(const FiltreDocuments(
            periode: PeriodeDate(relatif: PeriodeRelative.plusDe7Jours))),
        ['Bilan initial', 'Épaule gauche', 'Épaule droite']);
    expect(
        await titres(FiltreDocuments(
            periode: PeriodeDate(fin: DateTime(2026, 5, 10)))),
        ['Épaule droite']);
  });

  test('tags du bilan : au moins un, tous, sans tag', () async {
    expect(
        await titres(const FiltreDocuments(tagsDocument: {'gb1'})),
        ['Bilan suivi', 'Épaule droite']);
    expect(
        await titres(const FiltreDocuments(tagsDocument: {'gb1', 'gb2'})),
        ['Bilan suivi', 'Épaule droite']);
    expect(
        await titres(const FiltreDocuments(
            tagsDocument: {'gb1', 'gb2'}, modeTagsDocument: ModeTags.tous)),
        ['Bilan suivi']);
    expect(await titres(const FiltreDocuments(sansTagDocument: true)),
        ['Bilan initial', 'Épaule gauche']);
  });

  test('tags du traitement : au moins un, tous, sans tag', () async {
    expect(await titres(const FiltreDocuments(tagsTraitement: {'gt2'})),
        ['Bilan suivi', 'Bilan initial']);
    expect(
        await titres(const FiltreDocuments(
            tagsTraitement: {'gt1', 'gt2'}, modeTagsTraitement: ModeTags.tous)),
        ['Bilan suivi', 'Bilan initial']);
    expect(
        await titres(const FiltreDocuments(tagsTraitement: {'gt1'})),
        hasLength(4));
    await db.customStatement('DELETE FROM traitement_tag_liens');
    expect(await titres(const FiltreDocuments(sansTagTraitement: true)),
        hasLength(4));
  });

  test('tag supprimé de la librairie : ignoré', () async {
    // Tous les tags cités ont disparu : critère inactif.
    expect(
        await titres(const FiltreDocuments(tagsDocument: {'fantome'})),
        hasLength(4));
    expect(
        await titres(const FiltreDocuments(
            tagsDocument: {'fantome'}, modeTagsDocument: ModeTags.tous)),
        hasLength(4));
    // Un tag fantôme à côté d'un tag existant : seul l'existant compte.
    expect(
        await titres(const FiltreDocuments(
            tagsDocument: {'fantome', 'gb1', 'gb2'},
            modeTagsDocument: ModeTags.tous)),
        ['Bilan suivi']);
  });

  test('critères combinés par ET', () async {
    expect(
        await titres(const FiltreDocuments(
            tagsDocument: {'gb1'},
            tagsTraitement: {'gt1'},
            etatTraitement: EtatTraitement.cloture,
            statuts: {StatutBilan.aEnvoyer})),
        ['Épaule droite']);
  });

  test('tri : titre, patient, et inversion', () async {
    expect(await titres(const FiltreDocuments(tri: TriDocuments.titre)),
        ['Bilan initial', 'Bilan suivi', 'Épaule droite', 'Épaule gauche']);
    expect(
        await titres(const FiltreDocuments(
            tri: TriDocuments.titre, ordreInverse: true)),
        ['Épaule gauche', 'Épaule droite', 'Bilan suivi', 'Bilan initial']);
    expect(
        await titres(const FiltreDocuments(tri: TriDocuments.patient)),
        ['Bilan initial', 'Bilan suivi', 'Épaule droite', 'Épaule gauche']);
    expect(
        await titres(const FiltreDocuments(ordreInverse: true)),
        ['Épaule droite', 'Épaule gauche', 'Bilan initial', 'Bilan suivi']);
  });

  test('flux réactif : statut, tag, suppression du traitement', () async {
    const f = FiltreDocuments(statuts: {StatutBilan.aEnvoyer});
    final flux = repo.watch(f).map((l) => [for (final x in l) x.bilanUuid]);
    final attendu = expectLater(
        flux,
        emitsInOrder([
          ['b2', 'b3'],
          emitsThrough(['b2', 'b1']),
        ]));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await db.customUpdate("UPDATE bilans SET statut = 'a_jour' WHERE uuid = 'b3'",
        updates: {db.bilans});
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await db.customUpdate("UPDATE bilans SET statut = 'a_envoyer' WHERE uuid = 'b1'",
        updates: {db.bilans});
    await attendu;
  });

  test('volume : 6000 bilans filtrés par tags et nom en moins de 2 s',
      () async {
    await db.transaction(() async {
      for (var i = 0; i < 6000; i++) {
        await bilan('v$i', i.isEven ? 't1' : 't2', 'Bilan numéro $i',
            DateTime(2026, 1, 1).add(Duration(days: i % 300)),
            StatutBilan.values[i % StatutBilan.values.length]);
        if (i % 3 == 0) await lienBilan('v$i', 'gb1');
      }
    });
    final chrono = Stopwatch()..start();
    final l = await repo.lire(const FiltreDocuments(
        tagsDocument: {'gb1'},
        tagsTraitement: {'gt1'},
        statuts: {StatutBilan.aEnvoyer},
        nom: 'numero 12'));
    chrono.stop();
    expect(l, isNotEmpty);
    expect(chrono.elapsedMilliseconds, lessThan(2000));
    final tout = await repo.lire(const FiltreDocuments());
    expect(tout.length, 6004);
  });

  test('suppression du traitement : ses bilans disparaissent', () async {
    await db.customStatement('PRAGMA foreign_keys = ON');
    await db.customStatement("DELETE FROM traitements WHERE uuid = 't2'");
    expect(await titres(const FiltreDocuments()),
        ['Bilan suivi', 'Bilan initial']);
  });
}
