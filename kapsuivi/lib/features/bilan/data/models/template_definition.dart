import 'dart:convert';

import 'package:uuid/uuid.dart';

import 'score_definition.dart' show SousChampScore;

/// Générateur d'identifiants (injectable pour les tests).
typedef GenerateurId = String Function();

String _uuidV4() => const Uuid().v4();

/// Modèle métier de la **structure d'un modèle de bilan** (R2, R3, design
/// §9.1.1), stockée en JSON dans `templates.structure`. Dart pur (sans
/// Flutter) pour être testable isolément.
///
/// La structure est un **arbre** :
/// ```
/// sections → éléments
///   élément = champ | texte | bloc titré (récursif) | tableau
///   tableau → cases (lignes × colonnes) → un champ par case (ou vide)
/// ```
///
/// Format (version 1) :
/// ```json
/// {
///   "version": 1,
///   "sections": [
///     { "uuid": "…", "titre": "Section 1", "elements": [
///       { "kind": "champ", "uuid": "…", "type": "mesure", "libelle": "EVA",
///         "params": { "unite": "mm" },
///         "attributs": { "desactive": false, "invisiblePdf": false,
///                        "memo": false, "suivi": true } },
///       { "kind": "texte", "uuid": "…", "contenu": "Consigne",
///         "gras": false, "italique": false,
///         "attributs": { "invisiblePdf": false } },
///       { "kind": "bloc", "uuid": "…", "titre": "Épaule", "attributs": {…},
///         "elements": [ … ] },
///       { "kind": "tableau", "uuid": "…", "titre": "Amplitudes",
///         "attributs": {…}, "colonnes": ["D", "G"], "lignes": ["Flexion"],
///         "cases": [[ {champ} , null ]] }
///     ] }
///   ]
/// }
/// ```
///
/// Les `uuid` sont **locaux au document** (identité stable dans l'éditeur :
/// glisser-déposer, duplication). Ils ne sont pas des lignées : un `ligneeUuid`
/// neuf est généré par champ à l'instanciation d'un bilan (design §2.1).
///
/// Toutes les opérations sont **immuables** : elles retournent une nouvelle
/// définition (adapté au brouillon de l'éditeur).
class TemplateDefinition {
  const TemplateDefinition({this.sections = const []});

  /// Version courante du format JSON.
  static const int formatVersion = 1;

  /// Profondeur maximale de blocs (titrés ou tableaux) sous une section (R2.7).
  static const int profondeurMax = 3;

  final List<SectionModele> sections;

  /// Modèle neuf : **une** section par défaut (R2.14).
  factory TemplateDefinition.nouveau({
    GenerateurId genererId = _uuidV4,
    String titreSection = 'Section 1',
  }) {
    return TemplateDefinition(
      sections: [SectionModele(uuid: genererId(), titre: titreSection)],
    );
  }

  // ── Sérialisation ─────────────────────────────────────────────────────────

  factory TemplateDefinition.fromJson(Map<String, dynamic> json) {
    // Migration à la lecture : aucune version antérieure à la v1 à ce jour.
    // Une future v2 sera convertie ici (convention des modèles JSON).
    return TemplateDefinition(
      sections: [
        for (final s in (json['sections'] as List? ?? const []))
          SectionModele.fromJson(_map(s)),
      ],
    );
  }

  /// Décode le JSON stocké en base. Une chaîne vide donne une définition vide.
  factory TemplateDefinition.decode(String source) {
    if (source.trim().isEmpty) return const TemplateDefinition();
    return TemplateDefinition.fromJson(_map(jsonDecode(source)));
  }

  Map<String, dynamic> toJson() => {
        'version': formatVersion,
        'sections': [for (final s in sections) s.toJson()],
      };

  String encode() => jsonEncode(toJson());

  TemplateDefinition copyWith({List<SectionModele>? sections}) =>
      TemplateDefinition(sections: sections ?? this.sections);

  // ── Sections ─────────────────────────────────────────────────────────────

  SectionModele? section(String uuid) {
    for (final s in sections) {
      if (s.uuid == uuid) return s;
    }
    return null;
  }

  int indexSection(String uuid) => sections.indexWhere((s) => s.uuid == uuid);

  /// Ajoute une section **en dernier** (R2.14).
  TemplateDefinition ajouterSection(String titre,
      {GenerateurId genererId = _uuidV4}) {
    return copyWith(sections: [
      ...sections,
      SectionModele(uuid: genererId(), titre: titre.trim()),
    ]);
  }

  TemplateDefinition renommerSection(String uuid, String titre) {
    return copyWith(sections: [
      for (final s in sections)
        s.uuid == uuid ? s.copyWith(titre: titre.trim()) : s,
    ]);
  }

  /// Supprime une section et tout son contenu. Un modèle garde **toujours au
  /// moins une section** : supprimer la dernière lève une [StateError].
  TemplateDefinition supprimerSection(String uuid) {
    if (sections.length <= 1) {
      throw StateError('Un modèle doit conserver au moins une section.');
    }
    return copyWith(sections: [
      for (final s in sections)
        if (s.uuid != uuid) s,
    ]);
  }

  /// Déplace la section [uuid] à l'index [nouvelIndex] **de la liste
  /// résultante** (0 = première ; borné).
  TemplateDefinition deplacerSection(String uuid, int nouvelIndex) {
    final i = indexSection(uuid);
    if (i < 0) return this;
    final liste = [...sections];
    final s = liste.removeAt(i);
    liste.insert(nouvelIndex.clamp(0, liste.length), s);
    return copyWith(sections: liste);
  }

  // ── Recherche dans l'arbre ───────────────────────────────────────────────

  /// Tous les éléments de l'arbre (y compris les champs des cases de
  /// tableau), avec leur emplacement.
  Iterable<NoeudModele> get noeuds sync* {
    for (final s in sections) {
      yield* _parcourir(s.elements, s.uuid, s.uuid, 0);
    }
  }

  static Iterable<NoeudModele> _parcourir(List<ElementModele> elements,
      String sectionUuid, String conteneurUuid, int niveau) sync* {
    for (var i = 0; i < elements.length; i++) {
      final e = elements[i];
      yield NoeudModele(
        element: e,
        sectionUuid: sectionUuid,
        conteneurUuid: conteneurUuid,
        index: i,
        niveauConteneur: niveau,
      );
      switch (e) {
        case BlocModele b:
          yield* _parcourir(b.elements, sectionUuid, b.uuid, niveau + 1);
        case TableauModele t:
          for (var l = 0; l < t.cases.length; l++) {
            for (var c = 0; c < t.cases[l].length; c++) {
              final champ = t.cases[l][c];
              if (champ == null) continue;
              yield NoeudModele(
                element: champ,
                sectionUuid: sectionUuid,
                conteneurUuid: t.uuid,
                index: l * t.colonnes.length + c,
                niveauConteneur: niveau + 1,
                caseTableau: (ligne: l, colonne: c),
              );
            }
          }
        case ChampModele():
        case TexteModele():
          break;
      }
    }
  }

  NoeudModele? noeud(String uuid) {
    for (final n in noeuds) {
      if (n.element.uuid == uuid) return n;
    }
    return null;
  }

  ElementModele? trouver(String uuid) => noeud(uuid)?.element;

  /// Niveau d'un conteneur : 0 pour une section, 1 pour un bloc à la racine
  /// d'une section, etc. Null si [uuid] n'est ni une section ni un bloc
  /// titré / tableau.
  int? niveauConteneur(String uuid) {
    if (section(uuid) != null) return 0;
    final n = noeud(uuid);
    if (n == null || !n.element.estBloc) return null;
    return n.niveauConteneur + 1;
  }

  /// Uuids des scores référencés (champs `score`), pour le refus de
  /// suppression d'un score et l'export.
  Set<String> get scoresReferences => {
        for (final n in noeuds)
          if (n.element case ChampModele(:final scoreUuid?)) scoreUuid,
      };

  /// Uuids des fonds de body chart référencés (champs `bodyChart`), pour le
  /// comptage de références des fonds (design §9.3).
  Set<String> get fondsReferences => {
        for (final n in noeuds)
          if (n.element case ChampModele(:final fondUuid?)) fondUuid,
      };

  // ── Insertion / déplacement / suppression ────────────────────────────────

  /// Vérifie qu'[element] peut être inséré à [destination]. Retourne la
  /// raison du refus, ou null si l'insertion est valide (R2.7, R2.8, R2.17).
  RefusInsertion? verifierInsertion(
      ElementModele element, DestinationModele destination) {
    switch (destination) {
      case DansConteneur(:final conteneurUuid):
        final niveau = niveauConteneur(conteneurUuid);
        if (niveau == null) return RefusInsertion.destinationIntrouvable;
        if (trouver(conteneurUuid) is TableauModele) {
          // Un tableau se remplit par cases, jamais en liste.
          return RefusInsertion.destinationIntrouvable;
        }
        if (_contient(element, conteneurUuid)) {
          return RefusInsertion.dansSonPropreContenu;
        }
        if (niveau + element.hauteurBlocs > profondeurMax) {
          return RefusInsertion.profondeurMax;
        }
        return null;
      case DansCase(:final tableauUuid, :final ligne, :final colonne):
        final t = trouver(tableauUuid);
        if (t is! TableauModele) return RefusInsertion.destinationIntrouvable;
        if (element is! ChampModele) return RefusInsertion.horsChampDansCase;
        if (ligne < 0 ||
            ligne >= t.lignes.length ||
            colonne < 0 ||
            colonne >= t.colonnes.length) {
          return RefusInsertion.destinationIntrouvable;
        }
        final occupant = t.cases[ligne][colonne];
        if (occupant != null && occupant.uuid != element.uuid) {
          return RefusInsertion.caseOccupee;
        }
        return null;
    }
  }

  /// Insère [element] à [destination]. Lève [InsertionInvalideException] si
  /// l'insertion est refusée (voir [verifierInsertion]).
  TemplateDefinition inserer(
      ElementModele element, DestinationModele destination) {
    final refus = verifierInsertion(element, destination);
    if (refus != null) throw InsertionInvalideException(refus);
    return _insererSansVerifier(element, destination);
  }

  /// Insertion par **simple clic** dans la palette : en dernier, au premier
  /// niveau de la section [sectionUuid] (R2.16).
  TemplateDefinition insererEnDernier(
          ElementModele element, String sectionUuid) =>
      inserer(element, DansConteneur(sectionUuid));

  TemplateDefinition _insererSansVerifier(
      ElementModele element, DestinationModele destination) {
    switch (destination) {
      case DansConteneur(:final conteneurUuid, :final index):
        if (section(conteneurUuid) != null) {
          return copyWith(sections: [
            for (final s in sections)
              s.uuid == conteneurUuid
                  ? s.copyWith(elements: _insererListe(s.elements, element, index))
                  : s,
          ]);
        }
        return _transformer((e) => e is BlocModele && e.uuid == conteneurUuid
            ? e.copyWith(elements: _insererListe(e.elements, element, index))
            : e);
      case DansCase(:final tableauUuid, :final ligne, :final colonne):
        return _transformer((e) => e is TableauModele && e.uuid == tableauUuid
            ? e.avecCase(ligne, colonne, element as ChampModele)
            : e);
    }
  }

  static List<ElementModele> _insererListe(
      List<ElementModele> liste, ElementModele element, int? index) {
    final l = [...liste];
    l.insert((index ?? l.length).clamp(0, l.length), element);
    return l;
  }

  /// Supprime l'élément [uuid] (et tout son contenu s'il s'agit d'un bloc).
  /// Un champ de case de tableau laisse la case **vide**.
  TemplateDefinition supprimer(String uuid) =>
      _transformer((e) => e.uuid == uuid ? null : e);

  /// Remplace l'élément de même uuid par [element] (édition via « Modifier »).
  TemplateDefinition remplacer(ElementModele element) =>
      _transformer((e) => e.uuid == element.uuid ? element : e);

  /// Déplace l'élément [uuid] vers [destination] (R2.18). Pour un déplacement
  /// dans le même conteneur, [DansConteneur.index] désigne la position
  /// **avant** retrait (comme l'indicateur d'insertion affiché à l'écran).
  TemplateDefinition deplacer(String uuid, DestinationModele destination) {
    final n = noeud(uuid);
    if (n == null) {
      throw const InsertionInvalideException(
          RefusInsertion.destinationIntrouvable);
    }
    final refus = verifierInsertion(n.element, destination);
    if (refus != null) throw InsertionInvalideException(refus);

    var dest = destination;
    if (dest case DansConteneur(:final conteneurUuid, :final index?)
        when conteneurUuid == n.conteneurUuid &&
            n.caseTableau == null &&
            n.index < index) {
      dest = DansConteneur(conteneurUuid, index: index - 1);
    }
    return supprimer(uuid)._insererSansVerifier(n.element, dest);
  }

  /// Duplique l'élément [uuid] (avec tout son contenu, nouveaux uuids) et
  /// insère la copie **juste en dessous** (R2.10). Un champ de case de tableau
  /// ne se duplique pas (la case suivante n'est pas forcément libre).
  TemplateDefinition dupliquer(String uuid, {GenerateurId genererId = _uuidV4}) {
    final n = noeud(uuid);
    if (n == null || n.caseTableau != null) {
      throw const InsertionInvalideException(RefusInsertion.caseOccupee);
    }
    final copie = n.element.copierAvecNouveauxIds(genererId);
    return _insererSansVerifier(
        copie, DansConteneur(n.conteneurUuid, index: n.index + 1));
  }

  /// Applique [f] à chaque élément de l'arbre (enfants d'abord). [f] retourne
  /// l'élément (éventuellement modifié) ou null pour le retirer.
  TemplateDefinition _transformer(ElementModele? Function(ElementModele) f) {
    return copyWith(sections: [
      for (final s in sections) s.copyWith(elements: _transformerListe(s.elements, f)),
    ]);
  }

  static List<ElementModele> _transformerListe(
      List<ElementModele> liste, ElementModele? Function(ElementModele) f) {
    final out = <ElementModele>[];
    for (final e in liste) {
      final ElementModele avecEnfants = switch (e) {
        BlocModele b => b.copyWith(elements: _transformerListe(b.elements, f)),
        TableauModele t => t.copyWith(cases: [
            for (final ligne in t.cases)
              [
                for (final c in ligne)
                  if (c == null) null else _enChamp(f(c)),
              ],
          ]),
        ChampModele() || TexteModele() => e,
      };
      final r = f(avecEnfants);
      if (r != null) out.add(r);
    }
    return out;
  }

  /// Une case de tableau ne peut contenir qu'un champ.
  static ChampModele? _enChamp(ElementModele? e) => e is ChampModele ? e : null;

  /// Vrai si [element] est (ou contient) le conteneur [conteneurUuid].
  static bool _contient(ElementModele element, String conteneurUuid) {
    if (element.uuid == conteneurUuid) return true;
    return switch (element) {
      BlocModele(:final elements) =>
        elements.any((e) => _contient(e, conteneurUuid)),
      _ => false,
    };
  }

  // ── Vérification ─────────────────────────────────────────────────────────

  /// Problèmes de la structure (avertissement à la sauvegarde : la sauvegarde
  /// reste autorisée même incomplète, R2.10).
  List<String> problemes() {
    final p = <String>[];
    if (sections.isEmpty) p.add('Le modèle ne contient aucune section.');
    for (final s in sections) {
      if (s.titre.trim().isEmpty) p.add('Une section n\'a pas de titre.');
      if (s.elements.isEmpty) p.add('Section « ${s.titre} » : vide.');
    }
    for (final n in noeuds) {
      final e = n.element;
      final ou = 'Section « ${section(n.sectionUuid)?.titre ?? ''} »';
      if (e.estBloc && n.niveauConteneur + 1 > profondeurMax) {
        p.add('$ou : plus de $profondeurMax niveaux de blocs imbriqués.');
      }
      switch (e) {
        case ChampModele c:
          if (c.libelle.trim().isEmpty) {
            p.add('$ou : un champ « ${c.type.libelle} » n\'a pas de libellé.');
          }
          if (c.type == TypeChamp.score && c.scoreUuid == null) {
            p.add('$ou : « ${c.libelle} » ne référence aucun score.');
          }
          if (c.type == TypeChamp.bodyChart && c.fondUuid == null) {
            p.add('$ou : « ${c.libelle} » n\'a pas de fond de body chart.');
          }
          if (c.type.estChoix &&
              !c.options.any((o) => o.libelle.trim().isNotEmpty)) {
            p.add('$ou : « ${c.libelle} » n\'a aucune option.');
          }
          if (c.compact &&
              !c.options.every((o) => SousChampScore.estUnSeulMot(o.libelle))) {
            p.add('$ou : « ${c.libelle} » est compact mais a des options de '
                'plusieurs mots.');
          }
        case TexteModele t:
          if (t.contenu.trim().isEmpty) p.add('$ou : un texte est vide.');
        case BlocModele():
        case TableauModele():
          break;
      }
    }
    return p;
  }
}

// ── Emplacements ────────────────────────────────────────────────────────────

/// Élément de l'arbre avec son emplacement.
class NoeudModele {
  const NoeudModele({
    required this.element,
    required this.sectionUuid,
    required this.conteneurUuid,
    required this.index,
    required this.niveauConteneur,
    this.caseTableau,
  });

  final ElementModele element;
  final String sectionUuid;

  /// Section, bloc titré ou tableau contenant l'élément.
  final String conteneurUuid;

  /// Position dans le conteneur (pour une case : `ligne × nbColonnes + colonne`).
  final int index;

  /// Niveau du conteneur : 0 = section, 1 = bloc à la racine, etc.
  final int niveauConteneur;

  /// Case occupée si l'élément est un champ de tableau.
  final ({int ligne, int colonne})? caseTableau;
}

/// Où insérer / déposer un élément.
sealed class DestinationModele {
  const DestinationModele();
}

/// Dans une section ou un bloc titré, à [index] (null = en dernier).
class DansConteneur extends DestinationModele {
  const DansConteneur(this.conteneurUuid, {this.index});
  final String conteneurUuid;
  final int? index;
}

/// Dans une case (vide) d'un tableau — champ uniquement (R2.8).
class DansCase extends DestinationModele {
  const DansCase(this.tableauUuid, {required this.ligne, required this.colonne});
  final String tableauUuid;
  final int ligne;
  final int colonne;
}

/// Raison d'un refus d'insertion (refus visuel au glisser-déposer, R2.17).
enum RefusInsertion {
  destinationIntrouvable('Emplacement introuvable.'),
  profondeurMax('Pas plus de 3 niveaux de blocs imbriqués.'),
  horsChampDansCase('Une case de tableau ne peut contenir qu\'un champ.'),
  caseOccupee('Cette case contient déjà un champ.'),
  dansSonPropreContenu('Un bloc ne peut pas être déplacé dans son propre contenu.');

  const RefusInsertion(this.message);
  final String message;
}

class InsertionInvalideException implements Exception {
  const InsertionInvalideException(this.raison);
  final RefusInsertion raison;

  @override
  String toString() => raison.message;
}

// ── Section ─────────────────────────────────────────────────────────────────

class SectionModele {
  const SectionModele({
    required this.uuid,
    required this.titre,
    this.elements = const [],
  });

  final String uuid;
  final String titre;
  final List<ElementModele> elements;

  factory SectionModele.fromJson(Map<String, dynamic> json) => SectionModele(
        uuid: json['uuid'] as String,
        titre: json['titre'] as String? ?? '',
        elements: ElementModele.listeFromJson(json['elements']),
      );

  Map<String, dynamic> toJson() => {
        'uuid': uuid,
        'titre': titre,
        'elements': [for (final e in elements) e.toJson()],
      };

  SectionModele copyWith({String? titre, List<ElementModele>? elements}) =>
      SectionModele(
        uuid: uuid,
        titre: titre ?? this.titre,
        elements: elements ?? this.elements,
      );
}

// ── Attributs ───────────────────────────────────────────────────────────────

/// Valeurs **par défaut** des 4 attributs d'un champ / bloc (R2.5, R6.1),
/// héritées à la réalisation.
class AttributsModele {
  const AttributsModele({
    this.desactive = false,
    this.invisiblePdf = false,
    this.memo = false,
    this.suivi = false,
  });

  final bool desactive;
  final bool invisiblePdf;
  final bool memo;
  final bool suivi;

  factory AttributsModele.fromJson(Object? json) {
    if (json is! Map) return const AttributsModele();
    return AttributsModele(
      desactive: json['desactive'] as bool? ?? false,
      invisiblePdf: json['invisiblePdf'] as bool? ?? false,
      memo: json['memo'] as bool? ?? false,
      suivi: json['suivi'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'desactive': desactive,
        'invisiblePdf': invisiblePdf,
        'memo': memo,
        'suivi': suivi,
      };

  bool valeur(Attribut a) => switch (a) {
        Attribut.desactive => desactive,
        Attribut.invisiblePdf => invisiblePdf,
        Attribut.memo => memo,
        Attribut.suivi => suivi,
      };

  AttributsModele avec(Attribut a, bool v) => switch (a) {
        Attribut.desactive => copyWith(desactive: v),
        Attribut.invisiblePdf => copyWith(invisiblePdf: v),
        Attribut.memo => copyWith(memo: v),
        Attribut.suivi => copyWith(suivi: v),
      };

  AttributsModele copyWith({
    bool? desactive,
    bool? invisiblePdf,
    bool? memo,
    bool? suivi,
  }) =>
      AttributsModele(
        desactive: desactive ?? this.desactive,
        invisiblePdf: invisiblePdf ?? this.invisiblePdf,
        memo: memo ?? this.memo,
        suivi: suivi ?? this.suivi,
      );
}

/// L'un des 4 attributs d'un élément (R6.1).
enum Attribut {
  desactive('Désactivé'),
  invisiblePdf('Invisible dans le PDF'),
  memo('Mémo'),
  suivi('Suivi');

  const Attribut(this.libelle);
  final String libelle;
}

// ── Éléments ────────────────────────────────────────────────────────────────

/// Type d'un champ de saisie (R2.4, R3).
enum TypeChamp {
  texteCourt('Texte court'),
  texteLong('Texte long'),
  mesure('Mesure'),
  echelle('Échelle'),
  choixMultiple('Choix multiple'),
  choixUnique('Choix unique'),
  listeDeroulante('Liste déroulante'),
  photo('Photo'),
  video('Vidéo'),
  bodyChart('Body chart'),
  score('Score');

  const TypeChamp(this.libelle);
  final String libelle;

  /// L'attribut **suivi** n'a de sens que pour une valeur chiffrée (R6.6).
  bool get suiviApplicable => this == mesure || this == echelle || this == score;

  /// Insertion conditionnée au choix d'une référence en librairie (R2.19).
  bool get exigeReference => this == score || this == bodyChart;

  /// Champ à options : choix multiple, choix unique ou liste déroulante. Ces
  /// trois types partagent un même formulaire et se convertissent l'un en
  /// l'autre (R2.23).
  bool get estChoix =>
      this == choixMultiple || this == choixUnique || this == listeDeroulante;

  /// Types à choix, dans l'ordre du sélecteur du formulaire.
  static const List<TypeChamp> typesChoix = [
    choixUnique,
    choixMultiple,
    listeDeroulante,
  ];

  /// Affichable en **compact** (bouton segmenté sur la ligne du libellé),
  /// comme les questions à options des scores. Pas la liste déroulante.
  bool get compactable => this == choixUnique || this == choixMultiple;

  /// Admet un **champ de précision** (texte court) : un seul pour le choix
  /// unique (R3.7) ; un par option **cochée** pour le choix multiple (R3.6).
  bool get precisable => this == choixUnique || this == choixMultiple;
}

/// Option d'un champ à choix (libellé).
class OptionChamp {
  const OptionChamp({required this.libelle});

  final String libelle;

  factory OptionChamp.fromJson(Object? json) {
    if (json is String) return OptionChamp(libelle: json);
    if (json is! Map) return const OptionChamp(libelle: '');
    return OptionChamp(libelle: json['libelle'] as String? ?? '');
  }

  Map<String, Object?> toJson() => {'libelle': libelle};
}

/// Élément d'une section ou d'un bloc titré.
sealed class ElementModele {
  const ElementModele();

  String get uuid;

  Map<String, dynamic> toJson();

  /// Copie profonde avec de nouveaux uuids (duplication).
  ElementModele copierAvecNouveauxIds(GenerateurId genererId);

  /// Valeurs par défaut des attributs de l'élément.
  AttributsModele get attributs;

  /// Attributs qui s'appliquent à cet élément :
  ///  - champ : les 4, `suivi` réservé aux valeurs chiffrées (R6.6) ;
  ///  - texte : `invisiblePdf` seul (R2.21) ;
  ///  - bloc titré : désactivé, invisible PDF (ni mémo ni suivi : ils
  ///    concernent une valeur, pas un conteneur) ;
  ///  - tableau : désactivé, invisible PDF, mémo.
  List<Attribut> get attributsApplicables => switch (this) {
        ChampModele c => [
            Attribut.desactive,
            Attribut.invisiblePdf,
            Attribut.memo,
            if (c.type.suiviApplicable) Attribut.suivi,
          ],
        TexteModele() => const [Attribut.invisiblePdf],
        // Le mémo épingle une valeur : sans objet pour un bloc titré.
        BlocModele() => const [Attribut.desactive, Attribut.invisiblePdf],
        TableauModele() => const [
            Attribut.desactive,
            Attribut.invisiblePdf,
            Attribut.memo,
          ],
      };

  /// Attributs applicables **et activés** (rappel visuel dans l'éditeur).
  List<Attribut> get attributsActifs => [
        for (final a in attributsApplicables)
          if (attributs.valeur(a)) a,
      ];

  /// Copie avec l'attribut [a] à [valeur] (sans effet s'il ne s'applique pas).
  ElementModele avecAttribut(Attribut a, bool valeur) {
    if (!attributsApplicables.contains(a)) return this;
    final at = attributs.avec(a, valeur);
    return switch (this) {
      ChampModele c => c.copyWith(attributs: at),
      TexteModele t => t.copyWith(invisiblePdf: at.invisiblePdf),
      BlocModele b => b.copyWith(attributs: at),
      TableauModele t => t.copyWith(attributs: at),
    };
  }

  /// Bloc titré ou tableau (compte dans la profondeur d'imbrication).
  bool get estBloc => this is BlocModele || this is TableauModele;

  /// Nombre de niveaux de blocs occupés par cet élément (0 pour un champ ou un
  /// texte, 1 pour un tableau, 1 + max des enfants pour un bloc titré).
  int get hauteurBlocs => switch (this) {
        BlocModele(:final elements) => 1 +
            elements.fold<int>(
                0, (m, e) => e.hauteurBlocs > m ? e.hauteurBlocs : m),
        TableauModele() => 1,
        ChampModele() || TexteModele() => 0,
      };

  static ElementModele fromJson(Map<String, dynamic> json) {
    return switch (json['kind']) {
      'champ' => ChampModele.fromJson(json),
      'texte' => TexteModele.fromJson(json),
      'bloc' => BlocModele.fromJson(json),
      'tableau' => TableauModele.fromJson(json),
      final k => throw FormatException('Élément de modèle inconnu : $k'),
    };
  }

  static List<ElementModele> listeFromJson(Object? json) => [
        for (final e in (json as List? ?? const []))
          ElementModele.fromJson(_map(e)),
      ];
}

/// Champ de saisie typé. Les paramètres propres au type (unité, options,
/// bornes, seuils, `scoreUuid`, `fondUuid`…) sont portés par [params], une map
/// JSON (structure polymorphe, design §9.1).
class ChampModele extends ElementModele {
  const ChampModele({
    required this.uuid,
    required this.type,
    this.libelle = '',
    this.params = const {},
    this.attributs = const AttributsModele(),
  });

  /// Nouveau champ avec la configuration par défaut de son type (R2.19).
  factory ChampModele.nouveau(TypeChamp type,
      {GenerateurId genererId = _uuidV4, Map<String, Object?>? params}) {
    return ChampModele(
      uuid: genererId(),
      type: type,
      // Un champ à choix change de type à volonté : libellé neutre.
      libelle: type.estChoix ? 'Choix' : type.libelle,
      params: params ?? _paramsParDefaut(type),
    );
  }

  static Map<String, Object?> _paramsParDefaut(TypeChamp type) => type.estChoix
      ? {
          'options': [
            const OptionChamp(libelle: 'Option 1').toJson(),
            const OptionChamp(libelle: 'Option 2').toJson(),
          ],
        }
      : const {};

  @override
  final String uuid;
  final TypeChamp type;
  final String libelle;
  final Map<String, Object?> params;
  @override
  final AttributsModele attributs;

  /// Score référencé (type `score`).
  String? get scoreUuid =>
      type == TypeChamp.score ? params['scoreUuid'] as String? : null;

  /// Fond de body chart proposé par défaut (type `bodyChart`).
  String? get fondUuid =>
      type == TypeChamp.bodyChart ? params['fondUuid'] as String? : null;

  // Paramètres typés (lecture de [params]) :

  /// Unité fixée dans le modèle (mesure, R3.3).
  String? get unite {
    final u = params['unite'];
    return u is String && u.trim().isNotEmpty ? u : null;
  }

  /// Options d'un champ à choix (R3.6–R3.8).
  List<OptionChamp> get options => [
        for (final o in (params['options'] as List? ?? const []))
          OptionChamp.fromJson(o),
      ];

  /// Champ de **précision** activé pour tout le champ : un texte court pour le
  /// choix unique (R3.7), un par option cochée pour le choix multiple (R3.6).
  bool get precision => type.precisable && params['precision'] == true;

  /// Affichage **compact** : bouton segmenté sur la ligne du libellé, options
  /// d'un seul mot (choix unique / multiple).
  bool get compact => type.compactable && params['compact'] == true;

  /// Liste déroulante : texte choisi éditable à la saisie (R3.8).
  bool get texteEditable => params['texteEditable'] == true;

  factory ChampModele.fromJson(Map<String, dynamic> json) => ChampModele(
        uuid: json['uuid'] as String,
        type: TypeChamp.values.byName(json['type'] as String),
        libelle: json['libelle'] as String? ?? '',
        params: json['params'] is Map
            ? Map<String, Object?>.from(json['params'] as Map)
            : const {},
        attributs: AttributsModele.fromJson(json['attributs']),
      );

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'champ',
        'uuid': uuid,
        'type': type.name,
        'libelle': libelle,
        'params': params,
        'attributs': attributs.toJson(),
      };

  /// Copie modifiée, **même uuid**. Changer [type] convertit le champ (ex.
  /// liste déroulante → choix unique, R2.23) : l'appelant fournit les
  /// [params] adaptés au nouveau type.
  ChampModele copyWith({
    TypeChamp? type,
    String? libelle,
    Map<String, Object?>? params,
    AttributsModele? attributs,
  }) =>
      ChampModele(
        uuid: uuid,
        type: type ?? this.type,
        libelle: libelle ?? this.libelle,
        params: params ?? this.params,
        attributs: attributs ?? this.attributs,
      );

  @override
  ChampModele copierAvecNouveauxIds(GenerateurId genererId) => ChampModele(
        uuid: genererId(),
        type: type,
        libelle: libelle,
        params: _copieJson(params),
        attributs: attributs,
      );
}

/// Texte statique (paragraphe : consigne, information) : sans valeur ni
/// lignée (R2.21). Pas de style « titre » (les **blocs titrés** structurent
/// le modèle) et pas d'attribut désactivé : seul **invisible PDF** s'y
/// applique.
class TexteModele extends ElementModele {
  const TexteModele({
    required this.uuid,
    this.contenu = '',
    this.gras = false,
    this.italique = false,
    this.invisiblePdf = false,
  });

  factory TexteModele.nouveau({GenerateurId genererId = _uuidV4}) =>
      TexteModele(uuid: genererId(), contenu: 'Texte');

  @override
  final String uuid;
  final String contenu;
  final bool gras;
  final bool italique;
  final bool invisiblePdf;

  /// Attributs sous la forme commune (seul `invisiblePdf` peut être vrai).
  @override
  AttributsModele get attributs => AttributsModele(invisiblePdf: invisiblePdf);

  /// Les anciennes clés `style` / `attributs.desactive` sont ignorées.
  factory TexteModele.fromJson(Map<String, dynamic> json) {
    final attributs = AttributsModele.fromJson(json['attributs']);
    return TexteModele(
      uuid: json['uuid'] as String,
      contenu: json['contenu'] as String? ?? '',
      gras: json['gras'] as bool? ?? false,
      italique: json['italique'] as bool? ?? false,
      invisiblePdf: attributs.invisiblePdf,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'texte',
        'uuid': uuid,
        'contenu': contenu,
        'gras': gras,
        'italique': italique,
        'attributs': {'invisiblePdf': invisiblePdf},
      };

  TexteModele copyWith({
    String? contenu,
    bool? gras,
    bool? italique,
    bool? invisiblePdf,
  }) =>
      TexteModele(
        uuid: uuid,
        contenu: contenu ?? this.contenu,
        gras: gras ?? this.gras,
        italique: italique ?? this.italique,
        invisiblePdf: invisiblePdf ?? this.invisiblePdf,
      );

  @override
  TexteModele copierAvecNouveauxIds(GenerateurId genererId) => TexteModele(
        uuid: genererId(),
        contenu: contenu,
        gras: gras,
        italique: italique,
        invisiblePdf: invisiblePdf,
      );
}

/// Bloc titré (classique) : titre + éléments, **imbricable** (R2.7).
class BlocModele extends ElementModele {
  const BlocModele({
    required this.uuid,
    this.titre = '',
    this.attributs = const AttributsModele(),
    this.elements = const [],
  });

  factory BlocModele.nouveau({GenerateurId genererId = _uuidV4}) =>
      BlocModele(uuid: genererId(), titre: 'Bloc');

  @override
  final String uuid;
  final String titre;
  @override
  final AttributsModele attributs;
  final List<ElementModele> elements;

  /// Un ancien `memo` / `suivi` posé sur un bloc est ignoré à la lecture.
  factory BlocModele.fromJson(Map<String, dynamic> json) => BlocModele(
        uuid: json['uuid'] as String,
        titre: json['titre'] as String? ?? '',
        attributs: AttributsModele.fromJson(json['attributs'])
            .copyWith(memo: false, suivi: false),
        elements: ElementModele.listeFromJson(json['elements']),
      );

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'bloc',
        'uuid': uuid,
        'titre': titre,
        'attributs': attributs.toJson(),
        'elements': [for (final e in elements) e.toJson()],
      };

  BlocModele copyWith({
    String? titre,
    AttributsModele? attributs,
    List<ElementModele>? elements,
  }) =>
      BlocModele(
        uuid: uuid,
        titre: titre ?? this.titre,
        attributs: attributs ?? this.attributs,
        elements: elements ?? this.elements,
      );

  @override
  BlocModele copierAvecNouveauxIds(GenerateurId genererId) => BlocModele(
        uuid: genererId(),
        titre: titre,
        attributs: attributs,
        elements: [for (final e in elements) e.copierAvecNouveauxIds(genererId)],
      );
}

/// Bloc tableau : grille lignes × colonnes avec en-têtes ; **un champ par
/// case** (ou vide), jamais de bloc (R2.8).
///
/// Invariant : `cases.length == lignes.length` et chaque ligne de `cases` a
/// `colonnes.length` cases (normalisé à la construction via [TableauModele.fromJson]
/// et [redimensionner]).
class TableauModele extends ElementModele {
  const TableauModele({
    required this.uuid,
    this.titre = '',
    this.attributs = const AttributsModele(),
    this.colonnes = const [],
    this.lignes = const [],
    this.cases = const [],
  });

  /// Tableau vide de [nbLignes] × [nbColonnes] (2 × 2 par défaut).
  factory TableauModele.nouveau({
    GenerateurId genererId = _uuidV4,
    int nbLignes = 2,
    int nbColonnes = 2,
  }) {
    return TableauModele(
      uuid: genererId(),
      titre: 'Tableau',
      colonnes: [for (var c = 0; c < nbColonnes; c++) 'Colonne ${c + 1}'],
      lignes: [for (var l = 0; l < nbLignes; l++) 'Ligne ${l + 1}'],
      cases: _grilleVide(nbLignes, nbColonnes),
    );
  }

  @override
  final String uuid;
  final String titre;
  @override
  final AttributsModele attributs;

  /// En-têtes de colonne.
  final List<String> colonnes;

  /// En-têtes de ligne.
  final List<String> lignes;

  /// `cases[ligne][colonne]` : champ de la case, ou null si vide.
  final List<List<ChampModele?>> cases;

  static List<List<ChampModele?>> _grilleVide(int nbLignes, int nbColonnes) => [
        for (var l = 0; l < nbLignes; l++) List<ChampModele?>.filled(nbColonnes, null),
      ];

  factory TableauModele.fromJson(Map<String, dynamic> json) {
    final colonnes = [
      for (final c in (json['colonnes'] as List? ?? const [])) '$c',
    ];
    final lignes = [
      for (final l in (json['lignes'] as List? ?? const [])) '$l',
    ];
    final brutes = json['cases'] as List? ?? const [];
    final cases = <List<ChampModele?>>[
      for (var l = 0; l < lignes.length; l++)
        [
          for (var c = 0; c < colonnes.length; c++)
            _caseFromJson(brutes, l, c),
        ],
    ];
    return TableauModele(
      uuid: json['uuid'] as String,
      titre: json['titre'] as String? ?? '',
      attributs: AttributsModele.fromJson(json['attributs']),
      colonnes: colonnes,
      lignes: lignes,
      cases: cases,
    );
  }

  static ChampModele? _caseFromJson(List brutes, int l, int c) {
    if (l >= brutes.length) return null;
    final ligne = brutes[l];
    if (ligne is! List || c >= ligne.length) return null;
    final v = ligne[c];
    return v is Map ? ChampModele.fromJson(_map(v)) : null;
  }

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'tableau',
        'uuid': uuid,
        'titre': titre,
        'attributs': attributs.toJson(),
        'colonnes': colonnes,
        'lignes': lignes,
        'cases': [
          for (final ligne in cases) [for (final c in ligne) c?.toJson()],
        ],
      };

  TableauModele copyWith({
    String? titre,
    AttributsModele? attributs,
    List<String>? colonnes,
    List<String>? lignes,
    List<List<ChampModele?>>? cases,
  }) =>
      TableauModele(
        uuid: uuid,
        titre: titre ?? this.titre,
        attributs: attributs ?? this.attributs,
        colonnes: colonnes ?? this.colonnes,
        lignes: lignes ?? this.lignes,
        cases: cases ?? this.cases,
      );

  /// Copie avec [champ] dans la case ([ligne], [colonne]).
  TableauModele avecCase(int ligne, int colonne, ChampModele? champ) {
    return copyWith(cases: [
      for (var l = 0; l < cases.length; l++)
        [
          for (var c = 0; c < cases[l].length; c++)
            (l == ligne && c == colonne) ? champ : cases[l][c],
        ],
    ]);
  }

  /// Nombre de cases **non vides** qui disparaîtraient en passant à
  /// [nbLignes] × [nbColonnes] (confirmation demandée si > 0, R2.8).
  int casesPerdues(int nbLignes, int nbColonnes) {
    var n = 0;
    for (var l = 0; l < cases.length; l++) {
      for (var c = 0; c < cases[l].length; c++) {
        if (cases[l][c] != null && (l >= nbLignes || c >= nbColonnes)) n++;
      }
    }
    return n;
  }

  /// Redimensionne la grille : les cases conservées gardent leur champ, les
  /// nouvelles sont vides, les nouveaux en-têtes sont numérotés.
  TableauModele redimensionner(int nbLignes, int nbColonnes) {
    return copyWith(
      lignes: [
        for (var l = 0; l < nbLignes; l++)
          l < lignes.length ? lignes[l] : 'Ligne ${l + 1}',
      ],
      colonnes: [
        for (var c = 0; c < nbColonnes; c++)
          c < colonnes.length ? colonnes[c] : 'Colonne ${c + 1}',
      ],
      cases: [
        for (var l = 0; l < nbLignes; l++)
          [
            for (var c = 0; c < nbColonnes; c++)
              (l < cases.length && c < cases[l].length) ? cases[l][c] : null,
          ],
      ],
    );
  }

  @override
  TableauModele copierAvecNouveauxIds(GenerateurId genererId) => TableauModele(
        uuid: genererId(),
        titre: titre,
        attributs: attributs,
        colonnes: [...colonnes],
        lignes: [...lignes],
        cases: [
          for (final ligne in cases)
            [for (final c in ligne) c?.copierAvecNouveauxIds(genererId)],
        ],
      );
}

// ── Utilitaires ─────────────────────────────────────────────────────────────

Map<String, dynamic> _map(Object? v) => Map<String, dynamic>.from(v as Map);

/// Copie profonde d'une map JSON (évite le partage de listes entre copies).
Map<String, Object?> _copieJson(Map<String, Object?> m) =>
    Map<String, Object?>.from(jsonDecode(jsonEncode(m)) as Map);
