// Modèle et score « catalogue » : un exemplaire de chaque élément et de chaque
// forme d'un champ, pour les captures de la page Modèles et de la page Scores.
import 'dart:io';

import 'package:kapsuivi/core/database/app_database.dart';
import 'package:kapsuivi/core/security/encryption_service.dart';
import 'package:kapsuivi/core/utils/media_service.dart';
import 'package:kapsuivi/features/bilan/data/models/fichier_echange_bilan.dart';
import 'package:kapsuivi/features/bilan/data/models/score_definition.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/data/repositories/echange_bilan_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/score_repository.dart';
import 'package:kapsuivi/features/bilan/data/repositories/template_repository.dart';

import 'donnees_fictives.dart' show fichierBaseBilan;

/// Sections du modèle catalogue (titres uniques dans l'écran).
const sectionForme = 'Éléments de mise en forme';
const sectionSaisie = 'Champs de saisie';
const sectionMedias = 'Médias et scores';

class Catalogue {
  Catalogue(this.modeleUuid, this.scoreUuid);
  final String modeleUuid;
  final String scoreUuid;
}

ChampModele _champ(String id, TypeChamp type, String libelle,
        {Map<String, Object?> params = const {},
        AttributsModele attributs = const AttributsModele()}) =>
    ChampModele(
      uuid: 'cat-$id',
      type: type,
      libelle: libelle,
      params: params,
      attributs: attributs,
    );

Map<String, Object?> _options(List<String> libelles,
        {bool compact = false, bool precision = false}) =>
    {
      'options': [
        for (final l in libelles) {'libelle': l},
      ],
      if (compact) 'compact': true,
      if (precision) 'precision': true,
    };

Future<Catalogue> creerCatalogue(AppDatabase db) async {
  final media = MediaService(EncryptionService());

  // Base Bilan de démonstration : scores et fonds de body chart.
  final echange = EchangeBilanRepository(db, media);
  final fichier =
      FichierEchangeBilan.decode(File(fichierBaseBilan).readAsStringSync());
  final analyse = await echange.analyser(fichier);
  await echange.appliquerImport(
    analyse,
    selection: {
      for (final e in [...analyse.scores, ...analyse.fonds, ...analyse.modeles])
        e.uuid,
    },
    choix: const {},
  );
  final scoreTrmr = (await db.select(db.scores).get())
      .firstWhere((s) => s.nom == 'Score TRMR antérieur')
      .uuid;
  final fond = (await db.select(db.fondsBodyChart).get())
      .firstWhere((f) => f.nom == 'Tête et cou')
      .uuid;

  // ── Modèle catalogue ────────────────────────────────────────────────────
  final modeles = TemplateRepository(db);
  final modele = await modeles.creer('Catalogue des champs');
  await modeles.enregistrer(
    modele,
    nom: 'Catalogue des champs',
    definition: TemplateDefinition(sections: [
      SectionModele(uuid: 'cat-s1', titre: sectionForme, elements: [
        const TexteModele(
            uuid: 'cat-texte',
            contenu: 'Le patient est assis, les pieds au sol.'),
        BlocModele(uuid: 'cat-bloc', titre: 'Examen du rachis', elements: [
          _champ('bloc-remarque', TypeChamp.texteCourt, 'Remarque'),
        ]),
        ColonnesModele(uuid: 'cat-colonnes', titre: 'Mobilité', colonnes: [
          [
            _champ('col-flexion', TypeChamp.mesure, 'Flexion',
                params: {'unite': '°'}),
          ],
          [
            _champ('col-extension', TypeChamp.mesure, 'Extension',
                params: {'unite': '°'}),
          ],
        ]),
        TableauModele(uuid: 'cat-tableau', titre: 'Amplitudes', cases: [
          [
            const TexteModele(uuid: 'cat-tab-t1', contenu: 'Droite'),
            const TexteModele(uuid: 'cat-tab-t2', contenu: 'Gauche'),
          ],
          [
            _champ('tab-droite', TypeChamp.mesure, 'Droite',
                params: {'unite': '°'}),
            _champ('tab-gauche', TypeChamp.mesure, 'Gauche',
                params: {'unite': '°'}),
          ],
        ]),
      ]),
      SectionModele(uuid: 'cat-s2', titre: sectionSaisie, elements: [
        _champ('court', TypeChamp.texteCourt, 'Profession'),
        _champ('long', TypeChamp.texteLong, 'Motif de consultation'),
        _champ('mesure', TypeChamp.mesure, 'Périmètre de marche',
            params: {'unite': 'm'}),
        _champ('mesure-precision', TypeChamp.mesure, 'Force musculaire',
            params: {'unite': 'kg', 'precision': true}),
        _champ('echelle', TypeChamp.echelle, 'Douleur (EVA)', params: {
          'min': 0,
          'max': 10,
          'pas': 1,
          'plages': [
            {'debut': 0, 'couleur': 0xFF43A047, 'libelle': 'Faible'},
            {'debut': 4, 'couleur': 0xFFFB8C00, 'libelle': 'Modérée'},
            {'debut': 7, 'couleur': 0xFFE53935, 'libelle': 'Forte'},
          ],
        }),
        _champ('unique', TypeChamp.choixUnique, 'Latéralité',
            params: _options(['Droitier', 'Gaucher', 'Ambidextre'])),
        _champ('unique-precision', TypeChamp.choixUnique, 'Douleur nocturne',
            params: _options(['Oui', 'Non'], precision: true)),
        _champ('unique-compact', TypeChamp.choixUnique, 'Fumeur',
            params: _options(['Oui', 'Non', 'Ancien'], compact: true)),
        _champ('multiple', TypeChamp.choixMultiple, 'Antécédents',
            params: _options(
                ['Entorse', 'Fracture', 'Chirurgie du rachis'])),
        _champ('multiple-compact', TypeChamp.choixMultiple, 'Symptômes',
            params: _options(['Nausées', 'Céphalées', 'Acouphènes'],
                compact: true)),
        _champ('liste', TypeChamp.listeDeroulante, "Niveau d'activité",
            params: _options(
                ['Sédentaire', 'Actif', 'Sportif régulier', 'Sportif de haut niveau'])),
      ]),
      SectionModele(uuid: 'cat-s3', titre: sectionMedias, elements: [
        _champ('photo', TypeChamp.photo, 'Photo de la posture'),
        _champ('video', TypeChamp.video, 'Vidéo de la marche'),
        _champ('body', TypeChamp.bodyChart, 'Zone douloureuse',
            params: {'fondUuid': fond}),
        _champ('score', TypeChamp.score, 'Score TRMR antérieur',
            params: {'scoreUuid': scoreTrmr}),
      ]),
    ]),
  );

  // ── Score catalogue ─────────────────────────────────────────────────────
  final scores = ScoreRepository(db);
  final score = await scores.creer('Score de démonstration');
  await scores.enregistrer(
    score,
    nom: 'Score de démonstration',
    definition: const ScoreDefinition(
      sousChamps: [
        SousChampScore(
          id: 't1',
          libelle: 'Interrogatoire',
          type: TypeSousChamp.texte,
          styleTexte: StyleTexte.titre,
        ),
        SousChampScore(
          id: 'q1',
          libelle: 'Ouverture de bouche',
          type: TypeSousChamp.mesure,
          unite: 'mm',
          min: 0,
          max: 60,
        ),
        SousChampScore(
          id: 'q2',
          libelle: 'Signes associés',
          type: TypeSousChamp.cases,
          options: [
            OptionValuee(libelle: 'Douleur à la mastication', valeur: 1),
            OptionValuee(libelle: 'Craquements', valeur: 1),
            OptionValuee(libelle: 'Blocages', valeur: 2),
          ],
        ),
        SousChampScore(
          id: 'q3',
          libelle: 'Gêne dans la vie quotidienne',
          type: TypeSousChamp.radio,
          options: [
            OptionValuee(libelle: 'Aucune', valeur: 0),
            OptionValuee(libelle: 'Légère', valeur: 1),
            OptionValuee(libelle: 'Importante', valeur: 2),
          ],
        ),
        SousChampScore(
          id: 'q4',
          libelle: 'Fatigue le soir',
          type: TypeSousChamp.radio,
          compact: true,
          options: [
            OptionValuee(libelle: 'Non', valeur: 0),
            OptionValuee(libelle: 'Oui', valeur: 1),
          ],
        ),
        SousChampScore(
          id: 't2',
          libelle: 'Ce score additionne les signes et la gêne déclarée.',
          type: TypeSousChamp.texte,
          italique: true,
        ),
        SousChampScore(
          id: 'r1',
          libelle: 'Total',
          type: TypeSousChamp.resultat,
          formule: 'q2 + q3 + q4',
          unite: 'points',
        ),
      ],
      interpretation: Interpretation(
        resultatId: 'r1',
        plages: [
          PlageInterpretation(min: 0, max: 3, texte: 'Gêne faible'),
          PlageInterpretation(min: 3, max: 6, texte: 'Gêne modérée'),
        ],
      ),
    ),
  );

  return Catalogue(modele, score);
}