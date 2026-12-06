import 'dart:collection';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/media_service.dart';
import '../../bilan/data/models/valeur_champ.dart';

/// Nature d'une colonne vis-à-vis des références de médias.
enum TypeReference {
  /// Chemin d'un média chiffré, relatif à `media/` (`avatars/x.enc`).
  cheminChiffre,

  /// Chemin d'un fichier non chiffré, relatif à Application Support
  /// (`body_charts/x.png`).
  cheminClair,

  /// JSON contenant des identifiants de médias (`{"medias":[{"id":…}]}`).
  idMediaJson,

  /// JSON pouvant contenir un `fondUuid` (référence de fond de body chart).
  fondUuidJson,

  /// Identifiant d'une photo de note de suivi (`suivi_notes.photo_id`) : le
  /// média chiffré est `suivi/<id>.enc`.
  idMediaSuivi,

  /// Examinée : ne référence aucun média ni fond.
  aucune,
}

/// Compteurs de la sauvegarde (Requirement 6.3, design §4.3). Calculés à
/// l'export et recalculés à la restauration par les **mêmes** requêtes.
class CompteursSauvegarde {
  const CompteursSauvegarde({
    required this.patients,
    required this.traitements,
    required this.bilans,
    required this.modeles,
    required this.scores,
    required this.fonds,
    required this.medias,
  });

  final int patients;
  final int traitements;
  final int bilans;
  final int modeles;
  final int scores;
  final int fonds;
  final int medias;

  Map<String, int> toJson() => {
        'patients': patients,
        'traitements': traitements,
        'bilans': bilans,
        'modeles': modeles,
        'scores': scores,
        'fonds': fonds,
        'medias': medias,
      };

  factory CompteursSauvegarde.fromJson(Map<String, Object?> json) {
    int n(String k) => (json[k] as num?)?.toInt() ?? 0;
    return CompteursSauvegarde(
      patients: n('patients'),
      traitements: n('traitements'),
      bilans: n('bilans'),
      modeles: n('modeles'),
      scores: n('scores'),
      fonds: n('fonds'),
      medias: n('medias'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CompteursSauvegarde &&
      patients == other.patients &&
      traitements == other.traitements &&
      bilans == other.bilans &&
      modeles == other.modeles &&
      scores == other.scores &&
      fonds == other.fonds &&
      medias == other.medias;

  @override
  int get hashCode =>
      Object.hash(patients, traitements, bilans, modeles, scores, fonds, medias);

  @override
  String toString() => 'CompteursSauvegarde(${toJson()})';
}

/// Fond de body chart retenu dans le périmètre.
class FondRecense {
  const FondRecense({
    required this.uuid,
    required this.origine,
    required this.masque,
    this.cheminFichier,
  });

  final String uuid;

  /// `importe` ou `predefini`.
  final String origine;
  final bool masque;

  /// Chemin relatif à Application Support du fichier non chiffré, pour un fond
  /// importé ; `null` pour un fond prédéfini (asset packagé, aucun fichier).
  final String? cheminFichier;
}

class ResultatRecensement {
  const ResultatRecensement({
    required this.compteurs,
    required this.cheminsMedias,
    required this.fonds,
    required this.fondsHorsPerimetre,
    required this.anomalies,
  });

  final CompteursSauvegarde compteurs;

  /// Médias chiffrés à exporter : chemins relatifs à `media/`, avec `.enc`,
  /// distincts, triés. Existence des fichiers **non** vérifiée ici.
  final List<String> cheminsMedias;

  /// Fonds dans le périmètre : non masqués, plus les masqués encore référencés.
  final List<FondRecense> fonds;

  /// `uuid` des fonds masqués et plus référencés : exclus de la sauvegarde.
  final List<String> fondsHorsPerimetre;

  /// Références inexploitables (chemin absolu non résoluble, id suspect…),
  /// ignorées de la liste ci-dessus et à signaler à l'utilisateur.
  final List<String> anomalies;

  /// Chemins des fichiers de fonds non chiffrés à exporter.
  List<String> get cheminsFonds => [
        for (final f in fonds)
          if (f.cheminFichier != null) f.cheminFichier!,
      ];
}

/// **Seule** implémentation du périmètre de la sauvegarde : références de
/// médias, fonds retenus et compteurs. Utilisée à l'export (sur l'instantané) et
/// à la restauration (sur la base restaurée), pour que les compteurs soient
/// comparables. Spec `sauvegarde-restauration`, Requirement 6 et design §4.
///
/// **Périmètre**
/// - Inclus : patients (archivés compris), traitements, bilans, modèles, scores,
///   fonds non masqués, fonds masqués encore référencés, médias référencés.
/// - Exclus : fonds masqués non référencés, médias orphelins (fichiers sans
///   référence), lignes orphelines (sans parent).
///
/// Les références sont recensées dans les colonnes de [colonnesClassees]. Un test
/// vérifie que toute colonne de la base qui peut référencer un média y figure.
class Recensement {
  Recensement(this._db);

  final AppDatabase _db;

  /// Classement des colonnes pouvant porter une référence de média ou de fond.
  /// **À mettre à jour à chaque nouvelle colonne de ce type** : le test
  /// `recensement_exhaustivite_test.dart` échoue sinon.
  static const Map<String, TypeReference> colonnesClassees = {
    'patients.avatar_path': TypeReference.cheminChiffre,
    'praticiens.signature_path': TypeReference.cheminChiffre,
    'fonds_body_chart.image_path': TypeReference.cheminClair,
    'bilan_valeurs.valeur_data': TypeReference.idMediaJson,
    'suivi_valeurs.valeur_data': TypeReference.idMediaJson,
    'templates.structure': TypeReference.fondUuidJson,
    'traitement_champs_bilan.params_rendu': TypeReference.fondUuidJson,
    'traitement_champs_bilan.definition_score_figee': TypeReference.aucune,
    'bilans.agencement_snapshot': TypeReference.aucune,
    'scores.definition': TypeReference.aucune,
    'suivi_notes.photo_id': TypeReference.idMediaSuivi,
  };

  /// Jointures garantissant qu'une valeur a bien tous ses parents (exclusion
  /// des lignes orphelines).
  static const _parentsBilanValeur =
      'JOIN bilans b ON b.uuid = v.bilan_uuid '
      'JOIN traitements tr ON tr.uuid = b.traitement_uuid '
      'JOIN patients pa ON pa.uuid = tr.patient_uuid';
  static const _parentsSuiviValeur =
      'JOIN sessions_suivi s ON s.uuid = v.session_suivi_uuid '
      'JOIN traitements tr ON tr.uuid = s.traitement_uuid '
      'JOIN patients pa ON pa.uuid = tr.patient_uuid';

  Future<ResultatRecensement> calculer() async {
    final anomalies = <String>[];
    final medias = SplayTreeSet<String>();

    void ajouterChiffre(String? brut, String origine) {
      if (brut == null || brut.isEmpty) return;
      final chemin = _normaliser(brut);
      if (chemin == null) {
        anomalies.add('$origine : chemin de média inutilisable « $brut »');
      } else {
        medias.add(chemin);
      }
    }

    // Avatars (patients archivés compris) et signature du praticien.
    for (final l in await _db
        .customSelect('SELECT avatar_path AS c FROM patients '
            'WHERE avatar_path IS NOT NULL')
        .get()) {
      ajouterChiffre(l.read<String>('c'), 'patients.avatar_path');
    }
    for (final l in await _db
        .customSelect('SELECT signature_path AS c FROM praticiens '
            'WHERE signature_path IS NOT NULL')
        .get()) {
      ajouterChiffre(l.read<String>('c'), 'praticiens.signature_path');
    }

    // Photos des notes du fil de suivi (avec leurs parents : traitement et
    // patient). Le fichier est `suivi/<photo_id>.enc`.
    for (final l in await _db
        .customSelect(
          'SELECT n.photo_id AS p FROM suivi_notes n '
          'JOIN traitements tr ON tr.uuid = n.traitement_uuid '
          'JOIN patients pa ON pa.uuid = tr.patient_uuid '
          'WHERE n.photo_id IS NOT NULL',
        )
        .get()) {
      final id = l.read<String>('p');
      if (!_idMediaSur(id)) {
        anomalies
            .add('suivi_notes : identifiant de photo suspect « $id »');
        continue;
      }
      medias.add('suivi/$id.enc');
    }

    // Photos des valeurs de bilan et de suivi (avec tous leurs parents).
    for (final (table, parents) in [
      ('bilan_valeurs', _parentsBilanValeur),
      ('suivi_valeurs', _parentsSuiviValeur),
    ]) {
      final lignes = await _db
          .customSelect(
            'SELECT v.type_valeur AS t, v.valeur_num AS n, v.valeur_data AS d '
            'FROM $table v $parents WHERE v.type_valeur = \'medias\'',
          )
          .get();
      for (final l in lignes) {
        final valeur = ValeurChamp.depuis(
          typeValeur: l.read<String>('t'),
          valeurNum: l.read<double?>('n'),
          valeurData: l.read<String?>('d'),
        );
        if (valeur is! ValeurMedias) continue;
        for (final m in valeur.medias) {
          if (!_idMediaSur(m.id)) {
            anomalies.add('$table : identifiant de média suspect « ${m.id} »');
            continue;
          }
          medias.add('bilans/${m.id}.enc');
        }
      }
    }

    // Fonds : tous, puis périmètre.
    final fonds = <FondRecense>[];
    final horsPerimetre = <String>[];
    for (final f in await _db.select(_db.fondsBodyChart).get()) {
      final reference = await _fondEstReference(f.uuid);
      if (f.masque && !reference) {
        horsPerimetre.add(f.uuid);
        continue;
      }
      String? fichier;
      if (f.origine == 'importe') {
        fichier = _normaliser(f.imagePath);
        if (fichier == null) {
          anomalies.add(
              'fonds_body_chart : chemin de fond inutilisable « ${f.imagePath} »');
        }
      }
      fonds.add(FondRecense(
        uuid: f.uuid,
        origine: f.origine,
        masque: f.masque,
        cheminFichier: fichier,
      ));
    }

    final compteurs = CompteursSauvegarde(
      patients: await _compter('SELECT COUNT(*) FROM patients'),
      traitements: await _compter('SELECT COUNT(*) FROM traitements t '
          'WHERE EXISTS (SELECT 1 FROM patients p WHERE p.uuid = t.patient_uuid)'),
      bilans: await _compter('SELECT COUNT(*) FROM bilans b '
          'JOIN traitements tr ON tr.uuid = b.traitement_uuid '
          'JOIN patients pa ON pa.uuid = tr.patient_uuid'),
      modeles: await _compter('SELECT COUNT(*) FROM templates'),
      scores: await _compter('SELECT COUNT(*) FROM scores'),
      fonds: fonds.length,
      medias: medias.length,
    );

    return ResultatRecensement(
      compteurs: compteurs,
      cheminsMedias: medias.toList(),
      fonds: fonds,
      fondsHorsPerimetre: horsPerimetre,
      anomalies: anomalies,
    );
  }

  /// Retire d'une **copie** de la base (l'instantané d'export, jamais la
  /// production) tout ce qui est hors périmètre : fonds masqués non référencés
  /// et lignes orphelines. Après élagage, [calculer] donne les mêmes compteurs.
  Future<void> elaguer() async {
    await _db.transaction(() async {
      // Des enfants vers les parents : une ligne est orpheline si son parent
      // direct est absent (les parents orphelins sont retirés avant leurs
      // enfants par l'ordre ci-dessous).
      const suppressions = [
        'DELETE FROM traitements WHERE NOT EXISTS '
            '(SELECT 1 FROM patients p WHERE p.uuid = traitements.patient_uuid)',
        'DELETE FROM bilans WHERE NOT EXISTS '
            '(SELECT 1 FROM traitements t WHERE t.uuid = bilans.traitement_uuid)',
        'DELETE FROM sessions_suivi WHERE NOT EXISTS '
            '(SELECT 1 FROM traitements t WHERE t.uuid = sessions_suivi.traitement_uuid)',
        'DELETE FROM traitement_champs_bilan WHERE NOT EXISTS '
            '(SELECT 1 FROM traitements t WHERE t.uuid = traitement_champs_bilan.traitement_uuid)',
        'DELETE FROM suivi_notes WHERE NOT EXISTS '
            '(SELECT 1 FROM traitements t WHERE t.uuid = suivi_notes.traitement_uuid)',
        'DELETE FROM traitement_memo_patient WHERE NOT EXISTS '
            '(SELECT 1 FROM traitements t WHERE t.uuid = traitement_memo_patient.traitement_uuid)',
        'DELETE FROM bilan_valeurs WHERE NOT EXISTS '
            '(SELECT 1 FROM bilans b WHERE b.uuid = bilan_valeurs.bilan_uuid)',
        'DELETE FROM suivi_valeurs WHERE NOT EXISTS '
            '(SELECT 1 FROM sessions_suivi s WHERE s.uuid = suivi_valeurs.session_suivi_uuid)',
        'DELETE FROM traitement_tag_liens WHERE NOT EXISTS '
            '(SELECT 1 FROM traitements t WHERE t.uuid = traitement_tag_liens.traitement_uuid) '
            'OR NOT EXISTS '
            '(SELECT 1 FROM traitement_tags g WHERE g.uuid = traitement_tag_liens.tag_uuid)',
        'DELETE FROM bilan_tag_liens WHERE NOT EXISTS '
            '(SELECT 1 FROM bilans b WHERE b.uuid = bilan_tag_liens.bilan_uuid) '
            'OR NOT EXISTS '
            '(SELECT 1 FROM bilan_tags g WHERE g.uuid = bilan_tag_liens.tag_uuid)',
      ];
      for (final sql in suppressions) {
        await _db.customStatement(sql);
      }
      // Après les orphelins : une référence de fond portée par une ligne
      // orpheline ne doit plus retenir un fond masqué.
      for (final f in await _db.select(_db.fondsBodyChart).get()) {
        if (!f.masque) continue;
        if (!await _fondEstReference(f.uuid)) {
          await (_db.delete(_db.fondsBodyChart)
                ..where((t) => t.uuid.equals(f.uuid)))
              .go();
        }
      }
    });
  }

  // ── Internes ─────────────────────────────────────────────────────────────

  /// Un fond est référencé s'il est cité par un modèle ou par une ligne de bilan
  /// ou de suivi **ayant tous ses parents** : une valeur orpheline ne retient
  /// pas un fond masqué (sinon l'élagage changerait le résultat). Même recherche
  /// que FondBodyChartRepository.nombreReferences (uuid dans le JSON), limitée
  /// aux lignes valides.
  Future<bool> _fondEstReference(String uuid) async {
    final ligne = await _db.customSelect(
      'SELECT '
      '(SELECT COUNT(*) FROM templates WHERE structure LIKE ?1) + '
      '(SELECT COUNT(*) FROM bilan_valeurs v $_parentsBilanValeur '
      ' WHERE v.valeur_data LIKE ?1) + '
      '(SELECT COUNT(*) FROM suivi_valeurs v $_parentsSuiviValeur '
      ' WHERE v.valeur_data LIKE ?1) + '
      '(SELECT COUNT(*) FROM traitement_champs_bilan c '
      ' JOIN traitements tr ON tr.uuid = c.traitement_uuid '
      ' JOIN patients pa ON pa.uuid = tr.patient_uuid '
      ' WHERE c.params_rendu LIKE ?1) AS n',
      variables: [Variable<String>('%$uuid%')],
    ).getSingle();
    return ligne.read<int>('n') > 0;
  }

  Future<int> _compter(String sql) async {
    final l = await _db.customSelect(sql).getSingle();
    return l.data.values.first as int;
  }

  /// Identifiant de média sans caractère de chemin (uuid attendu).
  static bool _idMediaSur(String id) =>
      id.isNotEmpty && RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(id);

  /// Chemin relatif normalisé, ou `null` s'il est inutilisable (absolu,
  /// remontée `..`, séparateur Windows résiduel…).
  String? _normaliser(String brut) {
    final chemin = MediaService.versCheminStocke(brut.trim());
    if (MediaService.estCheminAbsolu(chemin)) return null;
    final segments = chemin.split('/');
    if (chemin.isEmpty ||
        segments.any((s) => s.isEmpty || s == '.' || s == '..') ||
        chemin.contains(':')) {
      return null;
    }
    return chemin;
  }
}
