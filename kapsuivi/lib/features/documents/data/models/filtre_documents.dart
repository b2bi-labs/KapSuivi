import 'dart:convert';

import 'package:flutter/foundation.dart' show setEquals;

import '../../../bilan/data/models/statut_bilan.dart';
import 'type_document.dart';

/// Combinaison de plusieurs tags : au moins un (OU) ou tous (ET).
enum ModeTags {
  auMoinsUn('un', 'Au moins un'),
  tous('tous', 'Tous');

  const ModeTags(this.code, this.libelle);
  final String code;
  final String libelle;

  static ModeTags depuisCode(Object? code) =>
      values.firstWhere((m) => m.code == code, orElse: () => auMoinsUn);
}

/// État du traitement parent d'un document.
enum EtatTraitement {
  tous('tous', 'Tous'),
  actif('actif', 'Actif'),
  cloture('cloture', 'Clôturé');

  const EtatTraitement(this.code, this.libelle);
  final String code;
  final String libelle;

  static EtatTraitement depuisCode(Object? code) =>
      values.firstWhere((e) => e.code == code, orElse: () => tous);
}

/// Critère de tri de la liste. Le sens naturel est : date décroissante (le plus
/// récent d'abord), titre et patient de A à Z ; [FiltreDocuments.ordreInverse]
/// l'inverse.
enum TriDocuments {
  date('date', 'Date', true),
  titre('titre', 'Titre', false),
  patient('patient', 'Patient', false);

  const TriDocuments(this.code, this.libelle, this.decroissantParDefaut);
  final String code;
  final String libelle;

  /// Sens naturel du critère.
  final bool decroissantParDefaut;

  static TriDocuments depuisCode(Object? code) =>
      values.firstWhere((t) => t.code == code, orElse: () => date);
}

/// Raccourci de période **relatif** : résolu à l'exécution, donc une requête
/// favorite « Plus de 30 jours » reste vraie le jour où on la rappelle. Il
/// cherche les documents **anciens** (pour retrouver ce qui traîne) : la date
/// du bilan est au plus celle d'aujourd'hui moins N jours, ce jour inclus.
///
/// Les codes sont écrits dans les requêtes favorites : ne jamais les changer.
/// Un code inconnu (ancien format) est ignoré.
enum PeriodeRelative {
  plusDe7Jours('plus7j', 'Plus de 7 jours', 7),
  plusDe30Jours('plus30j', 'Plus de 30 jours', 30);

  const PeriodeRelative(this.code, this.libelle, this.jours);
  final String code;
  final String libelle;
  final int jours;

  static PeriodeRelative? depuisCode(Object? code) {
    for (final p in values) {
      if (p.code == code) return p;
    }
    return null;
  }
}

/// Période portant sur la date du bilan : bornes absolues (début et fin
/// facultatifs, incluses) **ou** raccourci relatif, qui prime.
class PeriodeDate {
  const PeriodeDate({this.debut, this.fin, this.relatif});

  final DateTime? debut;
  final DateTime? fin;
  final PeriodeRelative? relatif;

  bool get estVide => debut == null && fin == null && relatif == null;

  /// Bornes affichables à la date [maintenant], en jours inclus : un raccourci
  /// est traduit en dates, pour les montrer dans les champs.
  ({DateTime? debut, DateTime? fin}) bornes(DateTime maintenant) {
    DateTime jour(DateTime d) => DateTime(d.year, d.month, d.day);
    if (relatif != null) {
      final a = jour(maintenant);
      return (debut: null, fin: DateTime(a.year, a.month, a.day - relatif!.jours));
    }
    return (
      debut: debut == null ? null : jour(debut!),
      fin: fin == null ? null : jour(fin!),
    );
  }

  /// Bornes effectives à la date [maintenant] : début inclus (minuit) et
  /// fin **exclue** (minuit du jour suivant la fin choisie), ou `null`.
  ({DateTime? debut, DateTime? finExclue}) resoudre(DateTime maintenant) {
    final b = bornes(maintenant);
    return (
      debut: b.debut,
      finExclue:
          b.fin == null ? null : DateTime(b.fin!.year, b.fin!.month, b.fin!.day + 1),
    );
  }
  Map<String, Object?> toJson() => {
        if (debut != null) 'debut': _jour(debut!),
        if (fin != null) 'fin': _jour(fin!),
        if (relatif != null) 'relatif': relatif!.code,
      };

  static PeriodeDate? fromJson(Object? json) {
    if (json is! Map) return null;
    final p = PeriodeDate(
      debut: _lireJour(json['debut']),
      fin: _lireJour(json['fin']),
      relatif: PeriodeRelative.depuisCode(json['relatif']),
    );
    return p.estVide ? null : p;
  }

  static String _jour(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}'
      '-${d.day.toString().padLeft(2, '0')}';

  static DateTime? _lireJour(Object? v) {
    if (v is! String) return null;
    final d = DateTime.tryParse(v);
    return d == null ? null : DateTime(d.year, d.month, d.day);
  }

  @override
  bool operator ==(Object other) =>
      other is PeriodeDate &&
      other.debut == debut &&
      other.fin == fin &&
      other.relatif == relatif;

  @override
  int get hashCode => Object.hash(debut, fin, relatif);
}

/// Critères de filtrage et de tri de la liste des documents. Immuable.
///
/// Dart pur, avec `encode` / `decode` (JSON, clé `version`) : c'est le format
/// stocké dans les requêtes favorites (`requetes_documents.filtre`). Les
/// critères combinent par **ET** ; un critère vide est **inactif**. Les tags
/// sont référencés par `uuid`.
///
/// Lecture tolérante : JSON illisible → filtre vide, clés et valeurs inconnues
/// ignorées.
class FiltreDocuments {
  const FiltreDocuments({
    this.types = const {},
    this.statuts = const {},
    this.tagsDocument = const {},
    this.modeTagsDocument = ModeTags.auMoinsUn,
    this.sansTagDocument = false,
    this.nom = '',
    this.periode,
    this.etatTraitement = EtatTraitement.tous,
    this.tagsTraitement = const {},
    this.modeTagsTraitement = ModeTags.auMoinsUn,
    this.sansTagTraitement = false,
    this.tri = TriDocuments.date,
    this.ordreInverse = false,
  });

  /// Version courante du format JSON.
  static const int version = 1;

  final Set<TypeDocument> types;
  final Set<StatutBilan> statuts;
  final Set<String> tagsDocument;
  final ModeTags modeTagsDocument;
  final bool sansTagDocument;

  /// Texte cherché dans le **titre du bilan**.
  final String nom;
  final PeriodeDate? periode;
  final EtatTraitement etatTraitement;
  final Set<String> tagsTraitement;
  final ModeTags modeTagsTraitement;
  final bool sansTagTraitement;
  final TriDocuments tri;

  /// Inverse le sens naturel du tri.
  final bool ordreInverse;

  /// Sens effectif : vrai = décroissant.
  bool get decroissant => tri.decroissantParDefaut != ordreInverse;

  bool get critereTagsDocument => sansTagDocument || tagsDocument.isNotEmpty;
  bool get critereTagsTraitement =>
      sansTagTraitement || tagsTraitement.isNotEmpty;

  /// Nombre de critères actifs (le tri n'en est pas un).
  int get nombreCriteresActifs =>
      (types.isNotEmpty ? 1 : 0) +
      (statuts.isNotEmpty ? 1 : 0) +
      (critereTagsDocument ? 1 : 0) +
      (nom.trim().isNotEmpty ? 1 : 0) +
      (periode != null && !periode!.estVide ? 1 : 0) +
      (etatTraitement != EtatTraitement.tous ? 1 : 0) +
      (critereTagsTraitement ? 1 : 0);

  /// Aucun critère actif (le tri est ignoré).
  bool get estVide => nombreCriteresActifs == 0;

  FiltreDocuments copyWith({
    Set<TypeDocument>? types,
    Set<StatutBilan>? statuts,
    Set<String>? tagsDocument,
    ModeTags? modeTagsDocument,
    bool? sansTagDocument,
    String? nom,
    PeriodeDate? periode,
    bool effacerPeriode = false,
    EtatTraitement? etatTraitement,
    Set<String>? tagsTraitement,
    ModeTags? modeTagsTraitement,
    bool? sansTagTraitement,
    TriDocuments? tri,
    bool? ordreInverse,
  }) {
    return FiltreDocuments(
      types: types ?? this.types,
      statuts: statuts ?? this.statuts,
      tagsDocument: tagsDocument ?? this.tagsDocument,
      modeTagsDocument: modeTagsDocument ?? this.modeTagsDocument,
      sansTagDocument: sansTagDocument ?? this.sansTagDocument,
      nom: nom ?? this.nom,
      periode: effacerPeriode ? null : (periode ?? this.periode),
      etatTraitement: etatTraitement ?? this.etatTraitement,
      tagsTraitement: tagsTraitement ?? this.tagsTraitement,
      modeTagsTraitement: modeTagsTraitement ?? this.modeTagsTraitement,
      sansTagTraitement: sansTagTraitement ?? this.sansTagTraitement,
      tri: tri ?? this.tri,
      ordreInverse: ordreInverse ?? this.ordreInverse,
    );
  }

  /// Même filtre sans aucun critère, en gardant le tri choisi.
  FiltreDocuments sansCriteres() =>
      FiltreDocuments(tri: tri, ordreInverse: ordreInverse);

  // ── JSON ────────────────────────────────────────────────────────────────

  Map<String, Object?> toJson() => {
        'version': version,
        'types': [for (final t in types) t.code]..sort(),
        'statuts': [for (final s in statuts) s.code]..sort(),
        'tagsDocument': tagsDocument.toList()..sort(),
        'modeTagsDocument': modeTagsDocument.code,
        'sansTagDocument': sansTagDocument,
        'nom': nom,
        if (periode != null && !periode!.estVide) 'periode': periode!.toJson(),
        'etatTraitement': etatTraitement.code,
        'tagsTraitement': tagsTraitement.toList()..sort(),
        'modeTagsTraitement': modeTagsTraitement.code,
        'sansTagTraitement': sansTagTraitement,
        'tri': tri.code,
        'ordreInverse': ordreInverse,
      };

  String encode() => jsonEncode(toJson());

  /// Lit un filtre ; ne lève jamais (JSON illisible → filtre vide).
  static FiltreDocuments decode(String? source) {
    if (source == null || source.isEmpty) return const FiltreDocuments();
    try {
      final json = jsonDecode(source);
      if (json is! Map) return const FiltreDocuments();
      return FiltreDocuments.fromJson(json);
    } catch (_) {
      return const FiltreDocuments();
    }
  }

  static FiltreDocuments fromJson(Map<dynamic, dynamic> json) {
    Set<String> chaines(Object? v) =>
        v is List ? {for (final e in v) if (e is String) e} : <String>{};
    bool booleen(Object? v) => v == true;

    return FiltreDocuments(
      types: {
        if (json['types'] is List)
          for (final c in json['types'] as List)
            ?TypeDocument.depuisCode(c),
      },
      statuts: {
        if (json['statuts'] is List)
          for (final c in json['statuts'] as List)
            for (final s in StatutBilan.values)
              if (s.code == c) s,
      },
      tagsDocument: chaines(json['tagsDocument']),
      modeTagsDocument: ModeTags.depuisCode(json['modeTagsDocument']),
      sansTagDocument: booleen(json['sansTagDocument']),
      nom: json['nom'] is String ? json['nom'] as String : '',
      periode: PeriodeDate.fromJson(json['periode']),
      etatTraitement: EtatTraitement.depuisCode(json['etatTraitement']),
      tagsTraitement: chaines(json['tagsTraitement']),
      modeTagsTraitement: ModeTags.depuisCode(json['modeTagsTraitement']),
      sansTagTraitement: booleen(json['sansTagTraitement']),
      tri: TriDocuments.depuisCode(json['tri']),
      ordreInverse: booleen(json['ordreInverse']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FiltreDocuments &&
      setEquals(other.types, types) &&
      setEquals(other.statuts, statuts) &&
      setEquals(other.tagsDocument, tagsDocument) &&
      other.modeTagsDocument == modeTagsDocument &&
      other.sansTagDocument == sansTagDocument &&
      other.nom == nom &&
      other.periode == periode &&
      other.etatTraitement == etatTraitement &&
      setEquals(other.tagsTraitement, tagsTraitement) &&
      other.modeTagsTraitement == modeTagsTraitement &&
      other.sansTagTraitement == sansTagTraitement &&
      other.tri == tri &&
      other.ordreInverse == ordreInverse;

  @override
  int get hashCode => Object.hash(
        Object.hashAllUnordered(types),
        Object.hashAllUnordered(statuts),
        Object.hashAllUnordered(tagsDocument),
        modeTagsDocument,
        sansTagDocument,
        nom,
        periode,
        etatTraitement,
        Object.hashAllUnordered(tagsTraitement),
        modeTagsTraitement,
        sansTagTraitement,
        tri,
        ordreInverse,
      );
}
