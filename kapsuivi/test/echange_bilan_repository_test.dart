import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';
import 'package:kapsuivi/core/utils/media_service.dart';
import 'package:kapsuivi/features/bilan/data/models/fichier_echange_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/repositories/echange_bilan_repository.dart';

/// Export (collecte + dépendances) et import (diff + résolution + réécriture
/// des références) de la Base Bilan (#6b, R1.15–R1.26, design §9.6.8).
void main() {
  late AppDatabase db;
  late EchangeBilanRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = EchangeBilanRepository(
      db,
      MediaService(EncryptionService()),
      // Évite tout accès disque / asset dans les tests.
      lecteurImage: (f) async => Uint8List.fromList([7, 7, 7]),
    );
  });

  tearDown(() => db.close());

  // ── Fixtures ────────────────────────────────────────────────────────────

  /// Modèle référençant un score et un fond, inséré en base.
  Future<void> insererModele(String uuid, String nom,
      {String? scoreUuid, String? fondUuid}) {
    final section = {
      'uuid': 's-$uuid',
      'titre': 'S',
      'elements': [
        if (scoreUuid != null)
          {
            'kind': 'champ',
            'uuid': 'c-sc-$uuid',
            'type': 'score',
            'libelle': 'Score',
            'params': {'scoreUuid': scoreUuid},
          },
        if (fondUuid != null)
          {
            'kind': 'champ',
            'uuid': 'c-fd-$uuid',
            'type': 'bodyChart',
            'libelle': 'Fond',
            'params': {'fondUuid': fondUuid},
          },
      ],
    };
    final structure = jsonEncode({
      'version': 1,
      'sections': [section],
    });
    final now = DateTime.now();
    return db.into(db.templates).insert(TemplatesCompanion.insert(
          uuid: uuid,
          nom: nom,
          structure: structure,
          dateCreation: now,
          dateMiseAJour: now,
        ));
  }

  Future<void> insererScore(String uuid, String nom,
      {ScoreDefinition? def}) {
    final now = DateTime.now();
    return db.into(db.scores).insert(ScoresCompanion.insert(
          uuid: uuid,
          nom: nom,
          definition: (def ?? ScoreDefinition.empty).encode(),
          dateCreation: now,
          dateMiseAJour: now,
        ));
  }

  Future<void> insererFond(String uuid, String nom) {
    final now = DateTime.now();
    return db.into(db.fondsBodyChart).insert(FondsBodyChartCompanion.insert(
          uuid: uuid,
          nom: nom,
          origine: 'predefini',
          imagePath: 'assets/$uuid.png',
          dateCreation: now,
          dateMiseAJour: now,
        ));
  }

  Future<List<Template>> modeles() => db.select(db.templates).get();
  Future<List<Score>> scores() => db.select(db.scores).get();

  // ── Export ────────────────────────────────────────────────────────────────

  test('dépendances d\'un modèle coché : scores + fonds (R1.19)', () async {
    await insererScore('sc1', 'Constant');
    await insererFond('fd1', 'Face');
    await insererModele('m1', 'Épaule', scoreUuid: 'sc1', fondUuid: 'fd1');

    final dep = repo.dependancesDeModeles(await modeles());
    expect(dep.scores, {'sc1'});
    expect(dep.fonds, {'fd1'});
  });

  test('construireExport : fonds en base64, méta renseignées', () async {
    await insererScore('sc1', 'Constant');
    await insererFond('fd1', 'Face');
    await insererModele('m1', 'Épaule', scoreUuid: 'sc1', fondUuid: 'fd1');

    final f = await repo.construireExport(
      modeles: await modeles(),
      scores: await scores(),
      fonds: await db.select(db.fondsBodyChart).get(),
      description: 'Partage',
    );

    expect(f.modeles.single.uuid, 'm1');
    expect(f.scores.single.nom, 'Constant');
    expect(f.bodyCharts.single.imageBytes, [7, 7, 7]);
    expect(f.description, 'Partage');
    expect(f.versionApp, isNotEmpty);
  });

  // ── Import : diff ───────────────────────────────────────────────────────────

  test('diff : nouveau / identique / conflit (R1.21)', () async {
    // Local : sc1 (Constant) et sc2 (Womac).
    await insererScore('sc1', 'Constant');
    await insererScore('sc2', 'Womac');

    final fichier = FichierEchangeBilan(
      scores: [
        // même uuid + même contenu → identique
        ScoreEchange(
            uuid: 'sc1', nom: 'Constant', definition: ScoreDefinition.empty),
        // même uuid, contenu différent (nom) → conflit
        ScoreEchange(
            uuid: 'sc2', nom: 'WOMAC', definition: ScoreDefinition.empty),
        // uuid absent → nouveau
        ScoreEchange(
            uuid: 'sc3', nom: 'EVA', definition: ScoreDefinition.empty),
      ],
    );

    final a = await repo.analyser(fichier);
    final parUuid = {for (final e in a.scores) e.uuid: e.statut};
    expect(parUuid['sc1'], StatutImport.identique);
    expect(parUuid['sc2'], StatutImport.conflit);
    expect(parUuid['sc3'], StatutImport.nouveau);
    expect(a.aDesConflits, isTrue);
  });

  // ── Import : application ────────────────────────────────────────────────────

  test('import d\'un nouveau score + modèle (transaction)', () async {
    final fichier = FichierEchangeBilan(
      modeles: [
        ModeleEchange(
            uuid: 'm1',
            nom: 'Épaule',
            structure: TemplateDefinition.nouveau(genererId: () => 's1')),
      ],
      scores: [
        ScoreEchange(
            uuid: 'sc1', nom: 'Constant', definition: ScoreDefinition.empty),
      ],
    );

    final a = await repo.analyser(fichier);
    await repo.appliquerImport(a,
        selection: {'m1', 'sc1'}, choix: const {});

    expect((await scores()).map((s) => s.uuid), contains('sc1'));
    final m = (await modeles()).firstWhere((t) => t.uuid == 'm1');
    expect(m.nom, 'Épaule');
    expect(m.favori, isFalse);
    expect(m.preLivre, isFalse);
  });

  test('conflit « écraser » : la définition locale est remplacée', () async {
    await insererScore('sc1', 'Ancien');
    final fichier = FichierEchangeBilan(scores: [
      ScoreEchange(
          uuid: 'sc1', nom: 'Nouveau', definition: ScoreDefinition.empty),
    ]);

    final a = await repo.analyser(fichier);
    await repo.appliquerImport(a,
        selection: {'sc1'},
        choix: const {'sc1': ResolutionConflit.ecraser});

    expect((await scores()).single.nom, 'Nouveau');
  });

  test('conflit « ignorer » : la version locale est conservée', () async {
    await insererScore('sc1', 'Ancien');
    final fichier = FichierEchangeBilan(scores: [
      ScoreEchange(
          uuid: 'sc1', nom: 'Nouveau', definition: ScoreDefinition.empty),
    ]);

    final a = await repo.analyser(fichier);
    await repo.appliquerImport(a,
        selection: {'sc1'},
        choix: const {'sc1': ResolutionConflit.ignorer});

    expect((await scores()).single.nom, 'Ancien');
  });

  test(
      'conflit « copier » : nouvel uuid + nom suffixé + références du modèle '
      'du même fichier réécrites (R1.25)', () async {
    // Un score local en conflit, et un modèle (nouveau) qui le référence.
    await insererScore('sc1', 'Ancien');

    final structure = jsonEncode({
      'version': 1,
      'sections': [
        {
          'uuid': 's1',
          'titre': 'S',
          'elements': [
            {
              'kind': 'champ',
              'uuid': 'c1',
              'type': 'score',
              'libelle': 'Score',
              'params': {'scoreUuid': 'sc1'},
            }
          ],
        }
      ],
    });

    final fichier = FichierEchangeBilan(
      modeles: [
        ModeleEchange(
            uuid: 'm1',
            nom: 'Épaule',
            structure: TemplateDefinition.decode(structure)),
      ],
      scores: [
        ScoreEchange(
            uuid: 'sc1', nom: 'Nouveau', definition: ScoreDefinition.empty),
      ],
    );

    final a = await repo.analyser(fichier);
    await repo.appliquerImport(
      a,
      selection: {'m1', 'sc1'},
      choix: const {'sc1': ResolutionConflit.copier},
    );

    // Le score local d'origine est intact (non écrasé).
    final sc1Local = (await scores()).firstWhere((s) => s.uuid == 'sc1');
    expect(sc1Local.nom, 'Ancien');

    // Une copie à nouvel uuid, nom « (importé) », existe.
    final copie = (await scores()).firstWhere((s) => s.uuid != 'sc1');
    expect(copie.nom, 'Nouveau (importé)');

    // Le modèle importé pointe vers la copie, pas vers sc1.
    final m = (await modeles()).firstWhere((t) => t.uuid == 'm1');
    final def = TemplateDefinition.decode(m.structure);
    expect(def.scoresReferences, {copie.uuid});
    expect(def.scoresReferences, isNot(contains('sc1')));
  });

  test(
      'dépendances verrouillées : les scores/fonds identiques sont exclus '
      '(non cochés), les non-identiques inclus', () async {
    // Local : sc1 identique au fichier ; sc2 en conflit (nom différent).
    await insererScore('sc1', 'Constant');
    await insererScore('sc2', 'Ancien');

    // Un modèle (nouveau) référence les deux scores.
    final structure = jsonEncode({
      'version': 1,
      'sections': [
        {
          'uuid': 's1',
          'titre': 'S',
          'elements': [
            {
              'kind': 'champ',
              'uuid': 'c1',
              'type': 'score',
              'libelle': 'A',
              'params': {'scoreUuid': 'sc1'},
            },
            {
              'kind': 'champ',
              'uuid': 'c2',
              'type': 'score',
              'libelle': 'B',
              'params': {'scoreUuid': 'sc2'},
            },
          ],
        }
      ],
    });

    final fichier = FichierEchangeBilan(
      modeles: [
        ModeleEchange(
            uuid: 'm1',
            nom: 'Épaule',
            structure: TemplateDefinition.decode(structure)),
      ],
      scores: [
        ScoreEchange(
            uuid: 'sc1', nom: 'Constant', definition: ScoreDefinition.empty),
        ScoreEchange(
            uuid: 'sc2', nom: 'Nouveau', definition: ScoreDefinition.empty),
      ],
    );

    final a = await repo.analyser(fichier);
    final verrouilles = a.dependancesDeModelesSelectionnes({'m1'});

    // sc1 identique → exclu ; sc2 en conflit → verrouillé.
    expect(verrouilles, {'sc2'});
    expect(verrouilles, isNot(contains('sc1')));
  });

  test('élément identique : non réimporté (réutilisé), pas de doublon',
      () async {
    await insererScore('sc1', 'Constant');
    final fichier = FichierEchangeBilan(scores: [
      ScoreEchange(
          uuid: 'sc1', nom: 'Constant', definition: ScoreDefinition.empty),
    ]);

    final a = await repo.analyser(fichier);
    await repo.appliquerImport(a, selection: {'sc1'}, choix: const {});

    expect((await scores()).length, 1);
  });
}
