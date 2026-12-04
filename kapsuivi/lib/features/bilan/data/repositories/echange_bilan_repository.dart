import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/media_service.dart';
import '../models/fichier_echange_bilan.dart';
import '../models/score_definition.dart';
import '../models/template_definition.dart';

/// Lit les octets d'une image de fond selon son origine (injectable, testable).
typedef LecteurImageFond = Future<Uint8List?> Function(FondBodyChart fond);

/// Repository d'**export / import par fichier** de la Base Bilan (`.ksmodele`,
/// #6b — R1.6–R1.10, R1.15–R1.26, design §9.6.8).
///
/// Orchestre les trois librairies (modèles, scores, fonds) :
///  - **export** : collecte des éléments cochés + **dépendances** des modèles
///    (scores et fonds référencés, verrouillés — R1.19), images de fonds en
///    base64 (R1.18) ;
///  - **import** : **diff par `uuid` puis contenu** (statut nouveau / identique
///    / conflit — R1.21), **résolution par élément** (écraser / ignorer /
///    copier — R1.23), réécriture des références des modèles du **même fichier**
///    vers les copies (R1.25), application en **une transaction** (R1.26,
///    favori / preLivre à `false`).
class EchangeBilanRepository {
  EchangeBilanRepository(this._db, this._media, {this.lecteurImage});

  final AppDatabase _db;
  final MediaService _media;

  /// Lecteur d'image injectable (tests) ; par défaut selon l'origine du fond.
  final LecteurImageFond? lecteurImage;
  static const _uuid = Uuid();

  // ── Export ─────────────────────────────────────────────────────────────────

  /// Dépendances (scores + fonds par `uuid`) d'un ensemble de modèles cochés
  /// (R1.19). Les modèles stockent leurs références dans la structure JSON.
  ({Set<String> scores, Set<String> fonds}) dependancesDeModeles(
      Iterable<Template> modeles) {
    final scores = <String>{};
    final fonds = <String>{};
    for (final m in modeles) {
      final def = TemplateDefinition.decode(m.structure);
      scores.addAll(def.scoresReferences);
      fonds.addAll(def.fondsReferences);
    }
    return (scores: scores, fonds: fonds);
  }

  /// Construit le [FichierEchangeBilan] à partir des éléments sélectionnés. Les
  /// scores / fonds requis par un modèle coché SONT inclus même s'ils ne sont
  /// pas explicitement listés (l'appelant les ajoute déjà via
  /// [dependancesDeModeles] ; on dédoublonne par `uuid` par sécurité).
  Future<FichierEchangeBilan> construireExport({
    required List<Template> modeles,
    required List<Score> scores,
    required List<FondBodyChart> fonds,
    String description = '',
  }) async {
    // Dédoublonnage par uuid.
    final modelesU = _parUuid(modeles, (t) => t.uuid);
    final scoresU = _parUuid(scores, (s) => s.uuid);
    final fondsU = _parUuid(fonds, (f) => f.uuid);

    final fondsEchange = <FondEchange>[];
    for (final f in fondsU) {
      final bytes = await _octetsImageFond(f);
      if (bytes == null) continue; // image introuvable : fond ignoré.
      fondsEchange.add(FondEchange(
        uuid: f.uuid,
        nom: f.nom,
        origine: f.origine,
        imageBase64: base64Encode(bytes),
        extension: _ext(f.imagePath),
      ));
    }

    return FichierEchangeBilan(
      description: description.trim(),
      dateExport: DateTime.now(),
      versionApp: AppConstants.appVersion,
      modeles: [
        for (final m in modelesU)
          ModeleEchange(
            uuid: m.uuid,
            nom: m.nom,
            structure: TemplateDefinition.decode(m.structure),
          ),
      ],
      scores: [
        for (final s in scoresU)
          ScoreEchange(
            uuid: s.uuid,
            nom: s.nom,
            definition: ScoreDefinition.decode(s.definition),
          ),
      ],
      bodyCharts: fondsEchange,
    );
  }

  Future<Uint8List?> _octetsImageFond(FondBodyChart f) async {
    final lecteur = lecteurImage;
    if (lecteur != null) return lecteur(f);
    if (f.origine == 'predefini') {
      try {
        final data = await rootBundle.load(f.imagePath);
        return data.buffer.asUint8List();
      } catch (_) {
        return null;
      }
    }
    return _media.readUnencrypted(f.imagePath);
  }

  // ── Import : analyse (diff) ─────────────────────────────────────────────────

  /// Analyse un fichier déjà décodé par rapport à la librairie locale : statut
  /// par élément (R1.21). Ne modifie rien.
  Future<AnalyseImport> analyser(FichierEchangeBilan fichier) async {
    final templates = {
      for (final t in await _db.select(_db.templates).get()) t.uuid: t
    };
    final scores = {
      for (final s in await _db.select(_db.scores).get()) s.uuid: s
    };
    final fonds = {
      for (final f in await _db.select(_db.fondsBodyChart).get()) f.uuid: f
    };

    final modeles = [
      for (final m in fichier.modeles)
        ElementImport<ModeleEchange>(
          element: m,
          uuid: m.uuid,
          nom: m.nom,
          statut: _statut(templates[m.uuid],
              presentLocal: templates.containsKey(m.uuid),
              empreinteLocale: templates[m.uuid] == null
                  ? null
                  : ModeleEchange(
                          uuid: m.uuid,
                          nom: templates[m.uuid]!.nom,
                          structure: TemplateDefinition.decode(
                              templates[m.uuid]!.structure))
                      .empreinte,
              empreinteFichier: m.empreinte),
        ),
    ];
    final scoresImport = [
      for (final s in fichier.scores)
        ElementImport<ScoreEchange>(
          element: s,
          uuid: s.uuid,
          nom: s.nom,
          statut: _statut(scores[s.uuid],
              presentLocal: scores.containsKey(s.uuid),
              empreinteLocale: scores[s.uuid] == null
                  ? null
                  : ScoreEchange(
                          uuid: s.uuid,
                          nom: scores[s.uuid]!.nom,
                          definition: ScoreDefinition.decode(
                              scores[s.uuid]!.definition))
                      .empreinte,
              empreinteFichier: s.empreinte),
        ),
    ];
    final fondsImport = <ElementImport<FondEchange>>[];
    for (final f in fichier.bodyCharts) {
      final local = fonds[f.uuid];
      String? empreinteLocale;
      if (local != null) {
        final bytes = await _octetsImageFond(local);
        empreinteLocale = FondEchange(
          uuid: f.uuid,
          nom: local.nom,
          origine: local.origine,
          imageBase64: bytes == null ? '' : base64Encode(bytes),
        ).empreinte;
      }
      fondsImport.add(ElementImport<FondEchange>(
        element: f,
        uuid: f.uuid,
        nom: f.nom,
        statut: _statut(local,
            presentLocal: local != null,
            empreinteLocale: empreinteLocale,
            empreinteFichier: f.empreinte),
      ));
    }

    return AnalyseImport(
      fichier: fichier,
      modeles: modeles,
      scores: scoresImport,
      fonds: fondsImport,
    );
  }

  StatutImport _statut(
    Object? local, {
    required bool presentLocal,
    required String? empreinteLocale,
    required String empreinteFichier,
  }) {
    if (!presentLocal) return StatutImport.nouveau;
    return empreinteLocale == empreinteFichier
        ? StatutImport.identique
        : StatutImport.conflit;
  }

  // ── Import : application (transaction) ───────────────────────────────────────

  /// Applique l'import selon les [choix] (uuid → résolution) pour les éléments
  /// en **conflit**. Les éléments **identiques** sont réutilisés (ignorés) ; les
  /// **nouveaux** sont insérés. Tout est fait en **une transaction** (R1.26).
  ///
  /// Un élément coché mais résolu en `ignorer` (ou décoché via [selection]) n'est
  /// pas importé. `copier` → nouvel `uuid`, nom « (importé) », références des
  /// modèles du **même fichier** réécrites (R1.25).
  Future<void> appliquerImport(
    AnalyseImport analyse, {
    required Set<String> selection,
    required Map<String, ResolutionConflit> choix,
  }) async {
    // Table de correspondance ancien uuid → nouvel uuid (copier).
    final remap = <String, String>{};

    bool retenu(ElementImport e) {
      if (!selection.contains(e.uuid)) return false;
      if (e.statut == StatutImport.identique) return false;
      if (e.statut == StatutImport.conflit &&
          (choix[e.uuid] ?? ResolutionConflit.ignorer) ==
              ResolutionConflit.ignorer) {
        return false;
      }
      return true;
    }

    ResolutionConflit resolution(ElementImport e) =>
        e.statut == StatutImport.conflit
            ? (choix[e.uuid] ?? ResolutionConflit.ignorer)
            : ResolutionConflit.ecraser; // nouveau : insertion simple

    // 1) Pré-calcul des nouveaux uuids pour les éléments « copier ».
    for (final e in [...analyse.scores, ...analyse.fonds, ...analyse.modeles]) {
      if (retenu(e) && resolution(e) == ResolutionConflit.copier) {
        remap[e.uuid] = _uuid.v4();
      }
    }

    // 2) Images des fonds retenus. Le fichier d'échange n'est pas de confiance :
    //    on vérifie d'abord TOUTES les images (signature PNG / JPEG / GIF /
    //    WebP), avant d'écrire quoi que ce soit sur le disque.
    for (final e in analyse.fonds) {
      if (!retenu(e)) continue;
      if (!e.element.imageReconnue) {
        throw FichierEchangeInvalideException(
            'Le fond « ${e.nom} » n\'est pas une image reconnue '
            '(PNG, JPEG, GIF ou WebP).');
      }
    }

    //    Puis écriture hors transaction (I/O disque) ; les chemins sont ensuite
    //    insérés en base dans la transaction. Le nom du fichier est un
    //    identifiant contrôlé et l'extension une valeur autorisée (voir aussi
    //    la garde de chemin de `MediaService`).
    final cheminsFonds = <String, String>{}; // uuid cible → imagePath
    for (final e in analyse.fonds) {
      if (!retenu(e)) continue;
      final cible = remap[e.uuid] ?? e.uuid;
      final chemin = await _media.saveUnencryptedBytes(
        e.element.imageBytes,
        subDir: AppConstants.bodyChartsDir,
        fileBaseName: cible,
        ext: FondEchange.extensionImageSure(e.element.extension),
      );
      cheminsFonds[cible] = chemin;
    }

    final now = DateTime.now();

    await _db.transaction(() async {
      // Fonds.
      for (final e in analyse.fonds) {
        if (!retenu(e)) continue;
        final cible = remap[e.uuid] ?? e.uuid;
        final nom = remap.containsKey(e.uuid) ? '${e.nom} (importé)' : e.nom;
        final imagePath = cheminsFonds[cible]!;
        await _upsertFond(cible, nom, imagePath, now);
      }

      // Scores.
      for (final e in analyse.scores) {
        if (!retenu(e)) continue;
        final cible = remap[e.uuid] ?? e.uuid;
        final nom = remap.containsKey(e.uuid) ? '${e.nom} (importé)' : e.nom;
        await _upsertScore(cible, nom, e.element.definition.encode(), now);
      }

      // Modèles (références réécrites vers les copies du même fichier).
      for (final e in analyse.modeles) {
        if (!retenu(e)) continue;
        final cible = remap[e.uuid] ?? e.uuid;
        final nom = remap.containsKey(e.uuid) ? '${e.nom} (importé)' : e.nom;
        final structure =
            _reecrireReferences(e.element.structure, remap).encode();
        await _upsertModele(cible, nom, structure, now);
      }
    });
  }

  // Upsert **par `uuid`** (clé métier) : écraser = mise à jour de la ligne
  // existante, nouveau / copier = insertion. `insertOnConflictUpdate` ne couvre
  // que le conflit de PK (`id`) ; on choisit donc explicitement entre update et
  // insert selon la présence de l'`uuid`.

  Future<void> _upsertFond(
      String uuid, String nom, String imagePath, DateTime now) async {
    final existe = await (_db.select(_db.fondsBodyChart)
          ..where((f) => f.uuid.equals(uuid)))
        .getSingleOrNull();
    if (existe != null) {
      await (_db.update(_db.fondsBodyChart)..where((f) => f.uuid.equals(uuid)))
          .write(FondsBodyChartCompanion(
        nom: Value(nom),
        origine: const Value('importe'),
        imagePath: Value(imagePath),
        masque: const Value(false),
        dateMiseAJour: Value(now),
      ));
    } else {
      await _db.into(_db.fondsBodyChart).insert(FondsBodyChartCompanion.insert(
            uuid: uuid,
            nom: nom,
            origine: 'importe',
            imagePath: imagePath,
            dateCreation: now,
            dateMiseAJour: now,
          ));
    }
  }

  Future<void> _upsertScore(
      String uuid, String nom, String definition, DateTime now) async {
    final existe = await (_db.select(_db.scores)
          ..where((s) => s.uuid.equals(uuid)))
        .getSingleOrNull();
    if (existe != null) {
      await (_db.update(_db.scores)..where((s) => s.uuid.equals(uuid)))
          .write(ScoresCompanion(
        nom: Value(nom),
        definition: Value(definition),
        dateMiseAJour: Value(now),
      ));
    } else {
      await _db.into(_db.scores).insert(ScoresCompanion.insert(
            uuid: uuid,
            nom: nom,
            definition: definition,
            dateCreation: now,
            dateMiseAJour: now,
          ));
    }
  }

  Future<void> _upsertModele(
      String uuid, String nom, String structure, DateTime now) async {
    final existe = await (_db.select(_db.templates)
          ..where((t) => t.uuid.equals(uuid)))
        .getSingleOrNull();
    if (existe != null) {
      // Écrasement : favori / preLivre non partagés, remis à false (R1.26).
      await (_db.update(_db.templates)..where((t) => t.uuid.equals(uuid)))
          .write(TemplatesCompanion(
        nom: Value(nom),
        structure: Value(structure),
        favori: const Value(false),
        dateMiseAJour: Value(now),
      ));
    } else {
      await _db.into(_db.templates).insert(TemplatesCompanion.insert(
            uuid: uuid,
            nom: nom,
            structure: structure,
            preLivre: const Value(false),
            favori: const Value(false),
            dateCreation: now,
            dateMiseAJour: now,
          ));
    }
  }

  /// Réécrit les `scoreUuid` / `fondUuid` d'une structure selon [remap] (copies
  /// du même fichier — R1.25). Les références absentes de [remap] sont
  /// conservées telles quelles.
  TemplateDefinition _reecrireReferences(
      TemplateDefinition def, Map<String, String> remap) {
    if (remap.isEmpty) return def;
    final reecrit = _reecrireMap(def.toJson(), remap);
    return TemplateDefinition.fromJson(Map<String, dynamic>.from(reecrit as Map));
  }

  static Object? _reecrireMap(Object? node, Map<String, String> remap) {
    if (node is Map) {
      final out = <String, Object?>{};
      node.forEach((k, v) {
        if ((k == 'scoreUuid' || k == 'fondUuid') &&
            v is String &&
            remap.containsKey(v)) {
          out[k as String] = remap[v];
        } else {
          out[k as String] = _reecrireMap(v, remap);
        }
      });
      return out;
    }
    if (node is List) {
      return [for (final e in node) _reecrireMap(e, remap)];
    }
    return node;
  }

  // ── Utilitaires ────────────────────────────────────────────────────────────

  static List<T> _parUuid<T>(Iterable<T> items, String Function(T) uuid) {
    final vus = <String>{};
    final out = <T>[];
    for (final i in items) {
      if (vus.add(uuid(i))) out.add(i);
    }
    return out;
  }

  static String _ext(String pathOrExt, {String defaut = '.png'}) {
    final e = p.extension(pathOrExt);
    return e.isEmpty ? defaut : e;
  }
}

/// Statut d'un élément d'un fichier d'échange vis-à-vis de la librairie locale
/// (R1.21).
enum StatutImport {
  nouveau('Nouveau'),
  identique('Identique'),
  conflit('En conflit');

  const StatutImport(this.libelle);
  final String libelle;
}

/// Choix de résolution d'un **conflit** (R1.23).
enum ResolutionConflit {
  ecraser('Écraser'),
  ignorer('Ne pas importer'),
  copier('Importer sous un autre nom');

  const ResolutionConflit(this.libelle);
  final String libelle;
}

/// Un élément du fichier annoté de son statut pour l'UI d'import.
class ElementImport<T> {
  ElementImport({
    required this.element,
    required this.uuid,
    required this.nom,
    required this.statut,
  });

  final T element;
  final String uuid;
  final String nom;
  final StatutImport statut;
}

/// Résultat de l'analyse d'un fichier d'échange (diff prêt pour l'UI).
class AnalyseImport {
  AnalyseImport({
    required this.fichier,
    required this.modeles,
    required this.scores,
    required this.fonds,
  });

  final FichierEchangeBilan fichier;
  final List<ElementImport<ModeleEchange>> modeles;
  final List<ElementImport<ScoreEchange>> scores;
  final List<ElementImport<FondEchange>> fonds;

  /// uuids des scores / fonds **requis** par un modèle retenu et qu'il faut
  /// **verrouiller** à l'import (dépendances cochées non décochables —
  /// R1.21/R1.19).
  ///
  /// Les dépendances au statut **identique** sont **exclues** : elles existent
  /// déjà à l'identique en base, ne sont pas réimportées (réutilisées
  /// silencieusement, R1.21) et ne doivent donc être ni cochées ni verrouillées.
  Set<String> dependancesDeModelesSelectionnes(Set<String> modelesRetenus) {
    final requis = <String>{};
    for (final m in modeles) {
      if (!modelesRetenus.contains(m.uuid)) continue;
      requis.addAll(m.element.structure.scoresReferences);
      requis.addAll(m.element.structure.fondsReferences);
    }
    if (requis.isEmpty) return requis;
    // Un élément importable (non identique) requis par un modèle retenu.
    final importables = {
      for (final e in [...scores, ...fonds])
        if (e.statut != StatutImport.identique) e.uuid,
    };
    return {
      for (final uuid in requis)
        if (importables.contains(uuid)) uuid,
    };
  }

  bool get aDesConflits => [...modeles, ...scores, ...fonds]
      .any((e) => e.statut == StatutImport.conflit);
}

final echangeBilanRepositoryProvider = Provider<EchangeBilanRepository>((ref) {
  return EchangeBilanRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(mediaServiceProvider),
  );
});
