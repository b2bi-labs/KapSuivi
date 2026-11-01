import 'dart:convert';

import '../../../../core/common/formula/formula.dart';

/// Modèle métier de la **définition d'un score** (R4), stockée en JSON dans
/// `scores.definition`. Dart pur (sans Flutter) pour être testable isolément.
///
/// Un score est un **formulaire** : une liste ordonnée d'éléments
/// ([SousChampScore]) — questions valuées (`q…`), textes statiques et
/// **résultats de score** (`r…`, chacun avec sa formule) — plus **une**
/// [Interpretation] (mode simple par plages, ou avancé par règles).
///
/// Format (version 2) :
/// ```json
/// {
///   "version": 2,
///   "elements": [
///     { "id": "q1", "libelle": "Douleur", "type": "mesure", "unite": "mm" },
///     { "libelle": "Consigne…", "type": "texte" },
///     { "id": "r1", "libelle": "Total", "type": "resultat",
///       "formule": "q1 / 10", "decimales": 1 }
///   ],
///   "interpretation": {
///     "mode": "simple", "resultat": "r1",
///     "plages": [ { "min": 0, "max": 5, "texte": "Léger", "couleur": null } ],
///     "regles": [ { "condition": "r1 >= 5", "texte": "Sévère", "couleur": null } ]
///   }
/// }
/// ```
/// Le format version 1 (une formule unique au niveau du score) est converti à
/// la lecture : la formule devient un résultat `r1`.
///
/// Règles de calcul :
///  - une question **non renseignée vaut 0** (elle peut être sans objet) ;
///  - **cases** : somme des valeurs des cases cochées ; **radio** : valeur de
///    l'option choisie ;
///  - un résultat peut utiliser des questions et d'**autres résultats**, quel
///    que soit leur ordre ; les références circulaires sont une erreur.
class ScoreDefinition {
  const ScoreDefinition({
    this.sousChamps = const [],
    this.interpretation = const Interpretation(),
  });

  /// Version courante du format JSON.
  static const int formatVersion = 2;

  /// Éléments du formulaire, dans l'ordre d'affichage.
  final List<SousChampScore> sousChamps;
  final Interpretation interpretation;

  static const empty = ScoreDefinition();

  // ── Sérialisation ─────────────────────────────────────────────────────────

  factory ScoreDefinition.fromJson(Map<String, dynamic> json) {
    final elements = [
      for (final e in (json['elements'] ?? json['sousChamps'] ?? const []) as List)
        SousChampScore.fromJson(Map<String, dynamic>.from(e as Map)),
    ];

    // Migration du format v1 : formule + plages au niveau du score.
    if (json.containsKey('formule') && !json.containsKey('interpretation')) {
      final formule = (json['formule'] as String? ?? '').trim();
      String? resultatId;
      if (formule.isNotEmpty) {
        resultatId = _idLibre('r', {for (final e in elements) e.id});
        elements.add(SousChampScore(
          id: resultatId,
          libelle: 'Résultat',
          type: TypeSousChamp.resultat,
          formule: formule,
          decimales: (json['decimales'] as num?)?.toInt() ?? 0,
        ));
      }
      return ScoreDefinition(
        sousChamps: elements,
        interpretation: Interpretation(
          resultatId: resultatId,
          plages: [
            for (final p in (json['plages'] as List? ?? const []))
              PlageInterpretation.fromJson(Map<String, dynamic>.from(p as Map)),
          ],
        ),
      );
    }

    final interp = json['interpretation'];
    return ScoreDefinition(
      sousChamps: elements,
      interpretation: interp is Map
          ? Interpretation.fromJson(Map<String, dynamic>.from(interp))
          : const Interpretation(),
    );
  }

  /// Décode le JSON stocké en base. Une chaîne vide donne une définition vide.
  factory ScoreDefinition.decode(String source) {
    if (source.trim().isEmpty) return empty;
    return ScoreDefinition.fromJson(
        Map<String, dynamic>.from(jsonDecode(source) as Map));
  }

  Map<String, dynamic> toJson() => {
        'version': formatVersion,
        'elements': [for (final s in sousChamps) s.toJson()],
        'interpretation': interpretation.toJson(),
      };

  String encode() => jsonEncode(toJson());

  ScoreDefinition copyWith({
    List<SousChampScore>? sousChamps,
    Interpretation? interpretation,
  }) {
    return ScoreDefinition(
      sousChamps: sousChamps ?? this.sousChamps,
      interpretation: interpretation ?? this.interpretation,
    );
  }

  // ── Éléments et identifiants ──────────────────────────────────────────────

  /// Questions valuées (mesure, cases, radio), dans l'ordre du formulaire.
  List<SousChampScore> get questions =>
      [for (final s in sousChamps) if (s.type.estQuestion) s];

  /// Résultats de score, dans l'ordre du formulaire.
  List<SousChampScore> get resultats =>
      [for (final s in sousChamps) if (s.type.estResultat) s];

  /// Identifiants utilisables dans une formule (questions + résultats).
  Set<String> get identifiants =>
      {for (final s in sousChamps) if (s.type.aIdentifiant) s.id};

  SousChampScore? resultatParId(String id) {
    for (final r in resultats) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Prochain identifiant libre pour une question (`qN`).
  String prochainIdentifiantQuestion() =>
      _idLibre('q', identifiants, depart: questions.length + 1);

  /// Prochain identifiant libre pour un résultat (`rN`).
  String prochainIdentifiantResultat() =>
      _idLibre('r', identifiants, depart: resultats.length + 1);

  static String _idLibre(String prefixe, Set<String> pris, {int depart = 1}) {
    var n = depart;
    while (pris.contains('$prefixe$n')) {
      n++;
    }
    return '$prefixe$n';
  }

  // ── Vérification ─────────────────────────────────────────────────────────

  /// Vérifie la formule du résultat [id] : syntaxe, références connues et
  /// absence de référence circulaire. Ne plante jamais (R4.9).
  FormulaCheck verifierResultat(String id,
      {FormulaEngine engine = const FormulaEngine()}) {
    final r = resultatParId(id);
    if (r == null) {
      return FormulaCheck.invalid(
          FormulaError(FormulaErrorKind.unknownReference, 'Résultat inconnu $id'));
    }
    final formule = (r.formule ?? '').trim();
    if (formule.isEmpty) {
      return const FormulaCheck.invalid(
          FormulaError(FormulaErrorKind.syntax, 'Formule vide'));
    }
    final check = engine.check(formule, knownReferences: identifiants);
    if (check.isValid && aUneReferenceCirculaire(id, engine: engine)) {
      return const FormulaCheck.invalid(FormulaError(
          FormulaErrorKind.evaluation, 'Référence circulaire entre résultats'));
    }
    return check;
  }

  /// Vérifie une condition de règle (mode avancé) : syntaxe + références.
  FormulaCheck verifierCondition(String condition,
      {FormulaEngine engine = const FormulaEngine()}) {
    if (condition.trim().isEmpty) {
      return const FormulaCheck.invalid(
          FormulaError(FormulaErrorKind.syntax, 'Condition vide'));
    }
    return engine.check(condition, knownReferences: identifiants);
  }

  /// Vrai si le résultat [id] dépend (directement ou non) de lui-même.
  bool aUneReferenceCirculaire(String id,
      {FormulaEngine engine = const FormulaEngine()}) {
    final vus = <String>{};
    final pile = [..._dependancesResultat(id, engine)];
    while (pile.isNotEmpty) {
      final courant = pile.removeLast();
      if (courant == id) return true;
      if (vus.add(courant)) pile.addAll(_dependancesResultat(courant, engine));
    }
    return false;
  }

  /// Résultats référencés par la formule du résultat [id].
  Set<String> _dependancesResultat(String id, FormulaEngine engine) {
    final r = resultatParId(id);
    final formule = (r?.formule ?? '').trim();
    if (formule.isEmpty) return const {};
    final check = engine.check(formule);
    if (!check.isValid) return const {};
    final ids = {for (final x in resultats) x.id};
    return check.references.where(ids.contains).toSet();
  }

  /// Problèmes empêchant un calcul complet (avertissement à la sauvegarde).
  List<String> problemes() {
    final p = <String>[];
    if (resultats.isEmpty) p.add('Aucun résultat de score.');
    for (final r in resultats) {
      final c = verifierResultat(r.id);
      if (!c.isValid) p.add('${r.id} : ${c.error!.message}');
    }
    final i = interpretation;
    if (i.mode == ModeInterpretation.simple) {
      if (i.plages.isNotEmpty && resultatInterprete == null) {
        p.add('Interprétation : aucun résultat à interpréter.');
      }
      p.addAll(i.verifierPlages());
    } else {
      for (var k = 0; k < i.regles.length; k++) {
        final c = verifierCondition(i.regles[k].condition);
        if (!c.isValid) p.add('Règle ${k + 1} : ${c.error!.message}');
      }
    }
    return p;
  }

  // ── Calcul ───────────────────────────────────────────────────────────────

  /// Valeurs numériques des questions, à partir d'une [saisie] :
  ///  - mesure : `double` (absent → 0) ;
  ///  - cases : `Set<int>` des index cochés (absent → 0) ;
  ///  - radio : `int` index choisi (absent → 0).
  Map<String, double> valeursQuestions(Map<String, Object?> saisie) {
    return {for (final s in questions) s.id: s.valeur(saisie[s.id])};
  }

  /// Calcule tous les résultats (dépendances entre résultats résolues).
  Map<String, FormulaResult> evaluerResultats(
    Map<String, Object?> saisie, {
    FormulaEngine engine = const FormulaEngine(),
  }) {
    final env = valeursQuestions(saisie);
    final out = <String, FormulaResult>{};

    FormulaResult calculer(SousChampScore r) {
      final dejaCalcule = out[r.id];
      if (dejaCalcule != null) return dejaCalcule;

      FormulaResult res;
      final check = verifierResultat(r.id, engine: engine);
      if (!check.isValid) {
        res = FormulaResult.failure(check.error!);
      } else {
        final valeurs = Map<String, double>.of(env);
        FormulaError? erreurDep;
        for (final ref in check.references) {
          final dep = resultatParId(ref);
          if (dep == null) continue;
          final d = calculer(dep);
          if (d.isSuccess) {
            valeurs[ref] = d.value!;
          } else {
            erreurDep ??= FormulaError(
                FormulaErrorKind.evaluation, 'Dépend de $ref, en erreur');
          }
        }
        res = erreurDep != null
            ? FormulaResult.failure(erreurDep)
            : engine.evaluate(r.formule!, valeurs);
      }
      out[r.id] = res;
      return res;
    }

    for (final r in resultats) {
      calculer(r);
    }
    return out;
  }

  /// Résultat interprété en mode simple : celui choisi, ou le premier résultat
  /// du score si aucun choix (ou choix devenu invalide).
  String? get resultatInterprete {
    final choisi = interpretation.resultatId;
    if (choisi != null && resultatParId(choisi) != null) return choisi;
    return resultats.isEmpty ? null : resultats.first.id;
  }

  /// Évalue le score complet pour une [saisie] : résultats + interprétation.
  EvaluationScore evaluer(
    Map<String, Object?> saisie, {
    FormulaEngine engine = const FormulaEngine(),
  }) {
    final res = evaluerResultats(saisie, engine: engine);
    final i = interpretation;

    if (i.mode == ModeInterpretation.simple) {
      final rid = resultatInterprete;
      if (rid == null || i.plages.isEmpty) return EvaluationScore(resultats: res);
      final r = res[rid]!;
      if (!r.isSuccess) {
        return EvaluationScore(
            resultats: res, erreurs: ['$rid : ${r.error!.message}']);
      }
      final plage = i.plagePour(r.value!);
      return EvaluationScore(
        resultats: res,
        valeurInterpretee: r.value,
        texte: plage?.texte,
        couleur: plage?.couleur,
      );
    }

    // Mode avancé : première règle vraie (≠ 0), dans l'ordre.
    final env = valeursQuestions(saisie);
    for (final e in res.entries) {
      if (e.value.isSuccess) env[e.key] = e.value.value!;
    }
    final erreurs = <String>[];
    for (var k = 0; k < i.regles.length; k++) {
      final regle = i.regles[k];
      final check = verifierCondition(regle.condition, engine: engine);
      if (!check.isValid) {
        erreurs.add('Règle ${k + 1} : ${check.error!.message}');
        continue;
      }
      final enErreur =
          check.references.where((ref) => !env.containsKey(ref)).toList();
      if (enErreur.isNotEmpty) {
        erreurs.add('Règle ${k + 1} : dépend de ${enErreur.first}, en erreur');
        continue;
      }
      final r = engine.evaluate(regle.condition, env);
      if (!r.isSuccess) {
        erreurs.add('Règle ${k + 1} : ${r.error!.message}');
        continue;
      }
      if (r.value != 0) {
        return EvaluationScore(
          resultats: res,
          texte: regle.texte,
          couleur: regle.couleur,
          erreurs: erreurs,
        );
      }
    }
    return EvaluationScore(resultats: res, erreurs: erreurs);
  }
}

/// Résultat de l'évaluation d'un score : valeurs des résultats et
/// interprétation retenue (null si aucune).
class EvaluationScore {
  const EvaluationScore({
    required this.resultats,
    this.texte,
    this.couleur,
    this.valeurInterpretee,
    this.erreurs = const [],
  });

  /// Valeur (ou erreur) de chaque résultat, par identifiant.
  final Map<String, FormulaResult> resultats;

  /// Texte et couleur de l'interprétation retenue.
  final String? texte;
  final int? couleur;

  /// Mode simple : valeur du résultat interprété.
  final double? valeurInterpretee;

  /// Erreurs rencontrées pendant l'interprétation.
  final List<String> erreurs;

  bool get estInterprete => texte != null;
}

// ── Éléments ────────────────────────────────────────────────────────────────

/// Type d'un élément du formulaire de score.
enum TypeSousChamp {
  mesure('Mesure'),
  // Nom technique `cases` conservé pour la compatibilité du JSON.
  cases('Choix multiple'),
  radio('Choix unique'),
  texte('Texte'),
  resultat('Résultat de score');

  const TypeSousChamp(this.libelle);
  final String libelle;

  /// Question valuée, saisie par le kiné (participe aux formules).
  bool get estQuestion =>
      this == mesure || this == cases || this == radio;

  /// Résultat calculé par une formule.
  bool get estResultat => this == resultat;

  /// Porte un identifiant utilisable dans les formules.
  bool get aIdentifiant => estQuestion || estResultat;

  /// Question à options (choix multiple ou unique), affichable en compact.
  bool get aOptions => this == cases || this == radio;
}

/// Style d'un bloc de texte statique.
enum StyleTexte {
  texte('Texte'),

  /// Plus gros, précédé d'un séparateur.
  titre('Titre');

  const StyleTexte(this.libelle);
  final String libelle;
}

/// Élément du formulaire d'un score : question valuée, texte statique ou
/// résultat de score.
///
/// [id] est l'identifiant **local au score** utilisé dans les formules
/// (découplé des `ligneeUuid` des champs de bilan) ; vide pour un texte, dont
/// le contenu est porté par [libelle].
class SousChampScore {
  const SousChampScore({
    required this.id,
    required this.libelle,
    required this.type,
    this.unite,
    this.min,
    this.max,
    this.options = const [],
    this.formule,
    this.decimales = 0,
    this.compact = false,
    this.styleTexte = StyleTexte.texte,
    this.gras = false,
    this.italique = false,
  });

  /// Choix multiple / unique : rendu en **bouton segmenté** sur la ligne du
  /// libellé (libellés d'option limités à un mot).
  final bool compact;

  /// Texte statique : mise en forme du bloc entier.
  final StyleTexte styleTexte;
  final bool gras;
  final bool italique;

  /// Vrai si tous les libellés d'option tiennent en un mot (requis en compact).
  static bool estUnSeulMot(String libelle) =>
      libelle.trim().isNotEmpty && !RegExp(r'\s').hasMatch(libelle.trim());

  final String id;
  final String libelle;
  final TypeSousChamp type;

  /// Mesure et résultat (optionnelle).
  final String? unite;

  /// Mesure uniquement (optionnels).
  final double? min;
  final double? max;

  /// Cases / radio uniquement.
  final List<OptionValuee> options;

  /// Résultat uniquement : expression et décimales d'affichage.
  final String? formule;
  final int decimales;

  factory SousChampScore.fromJson(Map<String, dynamic> json) {
    return SousChampScore(
      id: json['id'] as String? ?? '',
      libelle: json['libelle'] as String? ?? '',
      type: TypeSousChamp.values.byName(json['type'] as String),
      unite: json['unite'] as String?,
      min: (json['min'] as num?)?.toDouble(),
      max: (json['max'] as num?)?.toDouble(),
      options: [
        for (final o in (json['options'] as List? ?? const []))
          OptionValuee.fromJson(Map<String, dynamic>.from(o as Map)),
      ],
      formule: json['formule'] as String?,
      decimales: (json['decimales'] as num?)?.toInt() ?? 0,
      compact: json['compact'] as bool? ?? false,
      styleTexte: json['style'] == 'titre' ? StyleTexte.titre : StyleTexte.texte,
      gras: json['gras'] as bool? ?? false,
      italique: json['italique'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    final aUnite = unite != null && unite!.isNotEmpty;
    return {
      if (type.aIdentifiant) 'id': id,
      'libelle': libelle,
      'type': type.name,
      if (type == TypeSousChamp.mesure) ...{
        if (aUnite) 'unite': unite,
        if (min != null) 'min': min,
        if (max != null) 'max': max,
      } else if (type.aOptions) ...{
        'options': [for (final o in options) o.toJson()],
        if (compact) 'compact': true,
      } else if (type == TypeSousChamp.texte) ...{
        if (styleTexte == StyleTexte.titre) 'style': 'titre',
        if (gras) 'gras': true,
        if (italique) 'italique': true,
      } else if (type.estResultat) ...{
        'formule': formule ?? '',
        'decimales': decimales,
        if (aUnite) 'unite': unite,
      },
    };
  }

  /// Copie de cet élément (duplication) avec [nouvelId] s'il est identifié.
  SousChampScore dupliquer(String nouvelId) => SousChampScore(
        id: type.aIdentifiant ? nouvelId : '',
        libelle: libelle,
        type: type,
        unite: unite,
        min: min,
        max: max,
        options: [...options],
        formule: formule,
        decimales: decimales,
        compact: compact,
        styleTexte: styleTexte,
        gras: gras,
        italique: italique,
      );

  /// Valeur numérique d'une question pour une saisie brute (non renseigné → 0).
  double valeur(Object? saisie) {
    switch (type) {
      case TypeSousChamp.mesure:
        return saisie is num ? saisie.toDouble() : 0;
      case TypeSousChamp.cases:
        if (saisie is! Set<int>) return 0;
        var somme = 0.0;
        for (final i in saisie) {
          if (i >= 0 && i < options.length) somme += options[i].valeur;
        }
        return somme;
      case TypeSousChamp.radio:
        if (saisie is! int || saisie < 0 || saisie >= options.length) return 0;
        return options[saisie].valeur;
      case TypeSousChamp.texte:
      case TypeSousChamp.resultat:
        return 0;
    }
  }

  /// Formate une valeur calculée de ce résultat (décimales + unité).
  String formater(double v) {
    final t = v.toStringAsFixed(decimales);
    return (unite != null && unite!.isNotEmpty) ? '$t $unite' : t;
  }

  // ── Validation de l'identifiant ─────────────────────────────────────────

  static final _formatId = RegExp(r'^[A-Za-z_][A-Za-z0-9_]*$');
  static const motsReserves = {'IF', 'MIN', 'MAX', 'MOD', 'AND', 'OR', 'NOT'};

  /// Valide un identifiant (format, mot réservé, unicité dans [existants]).
  /// Retourne un message d'erreur, ou null si valide.
  static String? validerIdentifiant(String id, Set<String> existants) {
    if (id.isEmpty) return 'Identifiant obligatoire';
    if (!_formatId.hasMatch(id)) {
      return 'Lettres, chiffres ou _, sans commencer par un chiffre';
    }
    if (motsReserves.contains(id.toUpperCase())) return 'Mot réservé';
    if (existants.contains(id)) return 'Identifiant déjà utilisé';
    return null;
  }
}

/// Option valuée d'un groupe de cases ou de radios.
class OptionValuee {
  const OptionValuee({required this.libelle, required this.valeur});

  final String libelle;
  final double valeur;

  factory OptionValuee.fromJson(Map<String, dynamic> json) => OptionValuee(
        libelle: json['libelle'] as String? ?? '',
        valeur: (json['valeur'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toJson() => {'libelle': libelle, 'valeur': valeur};
}

// ── Interprétation ──────────────────────────────────────────────────────────

/// Mode d'interprétation d'un score.
enum ModeInterpretation {
  /// Plages de valeurs sur **un** résultat choisi.
  simple,

  /// Règles ordonnées (conditions) : la première vraie l'emporte.
  avance,
}

/// Interprétation d'un score (une seule par score). Les plages (mode simple)
/// et les règles (mode avancé) sont **toutes deux conservées** : changer de
/// mode ne perd rien.
class Interpretation {
  const Interpretation({
    this.mode = ModeInterpretation.simple,
    this.resultatId,
    List<PlageInterpretation> plages = const [],
    this.regles = const [],
  })  // Paramètre nommé public, champ privé : exposé trié via [plages].
      // ignore: prefer_initializing_formals
      : _plages = plages;

  final ModeInterpretation mode;

  /// Mode simple : identifiant du résultat interprété.
  final String? resultatId;

  final List<PlageInterpretation> _plages;

  /// Mode simple : plages, toujours exposées **triées par `min`**.
  List<PlageInterpretation> get plages =>
      [..._plages]..sort((a, b) => a.min.compareTo(b.min));

  /// Mode avancé : règles, dans l'ordre d'évaluation.
  final List<RegleInterpretation> regles;

  factory Interpretation.fromJson(Map<String, dynamic> json) => Interpretation(
        mode: json['mode'] == 'avance'
            ? ModeInterpretation.avance
            : ModeInterpretation.simple,
        resultatId: json['resultat'] as String?,
        plages: [
          for (final p in (json['plages'] as List? ?? const []))
            PlageInterpretation.fromJson(Map<String, dynamic>.from(p as Map)),
        ],
        regles: [
          for (final r in (json['regles'] as List? ?? const []))
            RegleInterpretation.fromJson(Map<String, dynamic>.from(r as Map)),
        ],
      );

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'resultat': resultatId,
        'plages': [for (final p in plages) p.toJson()],
        'regles': [for (final r in regles) r.toJson()],
      };

  static const _absent = Object();

  Interpretation copyWith({
    ModeInterpretation? mode,
    Object? resultatId = _absent,
    List<PlageInterpretation>? plages,
    List<RegleInterpretation>? regles,
  }) {
    return Interpretation(
      mode: mode ?? this.mode,
      resultatId:
          identical(resultatId, _absent) ? this.resultatId : resultatId as String?,
      plages: plages ?? _plages,
      regles: regles ?? this.regles,
    );
  }

  /// Plage contenant [valeur] : `min ≤ v < max`, ou `v == max` pour la
  /// dernière plage. Null si hors plages.
  PlageInterpretation? plagePour(double valeur) {
    final plages = this.plages;
    for (var i = 0; i < plages.length; i++) {
      final p = plages[i];
      final derniere = i == plages.length - 1;
      if (valeur >= p.min && (valeur < p.max || (derniere && valeur == p.max))) {
        return p;
      }
    }
    return null;
  }

  /// Erreurs de cohérence des plages (vide si valides).
  List<String> verifierPlages() => validerPlages(plages);

  /// Bornes inversées, trous et chevauchements entre plages consécutives.
  static List<String> validerPlages(List<PlageInterpretation> plages) {
    final erreurs = <String>[];
    final triees = [...plages]..sort((a, b) => a.min.compareTo(b.min));
    for (final p in triees) {
      if (!(p.min < p.max)) {
        erreurs.add('Plage « ${p.texte} » : le minimum doit être inférieur au '
            'maximum.');
      }
    }
    for (var i = 1; i < triees.length; i++) {
      final prev = triees[i - 1];
      final cur = triees[i];
      if (prev.max < cur.min) {
        erreurs.add('Trou entre ${formatNombre(prev.max)} et '
            '${formatNombre(cur.min)}.');
      } else if (prev.max > cur.min) {
        erreurs.add('Chevauchement entre « ${prev.texte} » et '
            '« ${cur.texte} ».');
      }
    }
    return erreurs;
  }
}

/// Plage d'interprétation `[min ; max[` (max inclus pour la dernière plage).
class PlageInterpretation {
  const PlageInterpretation({
    required this.min,
    required this.max,
    required this.texte,
    this.couleur,
  });

  final double min;
  final double max;
  final String texte;

  /// Couleur ARGB optionnelle.
  final int? couleur;

  factory PlageInterpretation.fromJson(Map<String, dynamic> json) =>
      PlageInterpretation(
        min: (json['min'] as num).toDouble(),
        max: (json['max'] as num).toDouble(),
        texte: json['texte'] as String? ?? '',
        couleur: (json['couleur'] as num?)?.toInt(),
      );

  Map<String, dynamic> toJson() => {
        'min': min,
        'max': max,
        'texte': texte,
        'couleur': couleur,
      };
}

/// Règle d'interprétation (mode avancé) : retenue si [condition] est vraie
/// (valeur ≠ 0) et qu'aucune règle précédente ne l'est.
class RegleInterpretation {
  const RegleInterpretation({
    required this.condition,
    required this.texte,
    this.couleur,
  });

  final String condition;
  final String texte;

  /// Couleur ARGB optionnelle.
  final int? couleur;

  factory RegleInterpretation.fromJson(Map<String, dynamic> json) =>
      RegleInterpretation(
        condition: json['condition'] as String? ?? '',
        texte: json['texte'] as String? ?? '',
        couleur: (json['couleur'] as num?)?.toInt(),
      );

  Map<String, dynamic> toJson() => {
        'condition': condition,
        'texte': texte,
        'couleur': couleur,
      };
}

// ── Utilitaires ─────────────────────────────────────────────────────────────

/// Parse un nombre saisi par l'utilisateur, en acceptant la virgule décimale.
double? parseNombre(String texte) {
  final t = texte.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  return double.tryParse(t);
}

/// Affiche un nombre sans décimales inutiles (`5` plutôt que `5.0`).
String formatNombre(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
