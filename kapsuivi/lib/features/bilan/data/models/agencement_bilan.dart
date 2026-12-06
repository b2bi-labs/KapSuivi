import 'dart:convert';

import 'package:uuid/uuid.dart';

import 'template_definition.dart' show Attribut, GenerateurId;

/// Modèle métier de l'**agencement figé** d'un bilan réalisé (design §10.2),
/// stocké en JSON dans `bilans.agencement_snapshot`. Dart pur, immuable,
/// testable isolément (mêmes conventions que `TemplateDefinition`).
///
/// L'agencement est le même **arbre** que le modèle, mais un champ n'y est plus
/// qu'une **référence** `ligneeUuid` vers `traitement_champs_bilan` (sa
/// définition est immuable et vit une seule fois par lignée, design §3). Les
/// textes fixes sont recopiés. Seuls les attributs **par bilan** `desactive` /
/// `invisiblePdf` sont portés ici (`memo` / `suivi` vivent dans la lignée,
/// design §10.5).
///
/// Les `uuid` d'élément sont **locaux au document** : clés de widgets, repli,
/// sélection. Ils sont régénérés à chaque instanciation.
///
/// Format (version 1) :
/// ```json
/// { "version": 1, "sections": [
///   { "uuid": "…", "titre": "Examen", "elements": [
///     { "kind": "champ", "uuid": "…", "ligneeUuid": "…",
///       "desactive": false, "invisiblePdf": false },
///     { "kind": "texte", "uuid": "…", "contenu": "Consigne", "gras": false,
///       "italique": false, "invisiblePdf": false },
///     { "kind": "bloc", "uuid": "…", "titre": "Épaule", "desactive": false,
///       "invisiblePdf": false, "elements": [ … ] },
///     { "kind": "tableau", "uuid": "…", "titre": "", "desactive": false,
///       "invisiblePdf": false, "cases": [[ {champ|texte}, null ]] },
///     { "kind": "colonnes", "uuid": "…", "titre": "", "colonnes": [[ … ]] }
///   ] } ] }
/// ```
class AgencementBilan {
  const AgencementBilan({this.sections = const []});

  /// Version courante du format JSON.
  static const int formatVersion = 1;

  final List<SectionBilan> sections;

  // ── Sérialisation ─────────────────────────────────────────────────────────

  /// Lecture défensive : un JSON illisible lève [AgencementIllisibleException]
  /// (l'écran affiche « Ce bilan ne peut pas être ouvert », sans plantage ni
  /// réparation silencieuse).
  factory AgencementBilan.decode(String source) {
    try {
      final json = jsonDecode(source);
      if (json is! Map) throw const FormatException('objet attendu');
      return AgencementBilan.fromJson(Map<String, dynamic>.from(json));
    } on AgencementIllisibleException {
      rethrow;
    } catch (e) {
      throw AgencementIllisibleException(e.toString());
    }
  }

  factory AgencementBilan.fromJson(Map<String, dynamic> json) {
    // Migration à la lecture : aucune version antérieure à la v1 à ce jour.
    // Une future v2 sera convertie ici (convention des modèles JSON).
    final version = json['version'];
    if (version is int && version > formatVersion) {
      throw AgencementIllisibleException(
          'Version $version non supportée (max $formatVersion).');
    }
    return AgencementBilan(sections: [
      for (final s in (json['sections'] as List? ?? const []))
        SectionBilan.fromJson(_map(s)),
    ]);
  }

  Map<String, dynamic> toJson() => {
        'version': formatVersion,
        'sections': [for (final s in sections) s.toJson()],
      };

  String encode() => jsonEncode(toJson());

  AgencementBilan copyWith({List<SectionBilan>? sections}) =>
      AgencementBilan(sections: sections ?? this.sections);

  // ── Lecture ───────────────────────────────────────────────────────────────

  SectionBilan? section(String uuid) {
    for (final s in sections) {
      if (s.uuid == uuid) return s;
    }
    return null;
  }

  int indexSection(String uuid) => sections.indexWhere((s) => s.uuid == uuid);

  /// Ensemble des `ligneeUuid` cités par l'agencement (champs hors case et
  /// champs en case).
  Set<String> get lignees => {
        for (final n in parcourir())
          if (n.element case ChampBilan(:final ligneeUuid)) ligneeUuid,
      };

  /// Tous les éléments de l'arbre, avec leurs **états effectifs** : un
  /// élément est désactivé / invisible PDF s'il l'est lui-même **ou** si l'un
  /// de ses ancêtres (bloc, tableau) l'est (R2.9, R6.3, R6.4). L'héritage est
  /// **calculé, jamais copié**.
  Iterable<NoeudBilan> parcourir() sync* {
    for (final s in sections) {
      yield* _parcourir(s.elements, s.uuid, false, false, false);
    }
  }

  static Iterable<NoeudBilan> _parcourir(List<ElementBilan> elements,
      String sectionUuid, bool desactive, bool invisible, bool enCase) sync* {
    for (final e in elements) {
      yield* _noeud(e, sectionUuid, desactive, invisible, enCase);
    }
  }

  static Iterable<NoeudBilan> _noeud(ElementBilan e, String sectionUuid,
      bool desactiveHerite, bool invisibleHerite, bool enCase) sync* {
    // Un champ en case ignore ses propres drapeaux : seuls ceux du tableau
    // comptent (R2.37).
    final desactive = desactiveHerite || (!enCase && e.desactive);
    final invisible = invisibleHerite || (!enCase && e.invisiblePdf);
    yield NoeudBilan(
      element: e,
      sectionUuid: sectionUuid,
      desactiveEffectif: desactive,
      invisiblePdfEffectif: invisible,
      enCase: enCase,
    );
    switch (e) {
      case BlocBilan b:
        yield* _parcourir(b.elements, sectionUuid, desactive, invisible, false);
      case TableauBilan t:
        for (final ligne in t.cases) {
          for (final c in ligne) {
            if (c != null) {
              yield* _noeud(c, sectionUuid, desactive, invisible, true);
            }
          }
        }
      case ColonnesBilan col:
        for (final colonne in col.colonnes) {
          yield* _parcourir(colonne, sectionUuid, desactive, invisible, false);
        }
      case ChampBilan():
      case TexteBilan():
        break;
    }
  }

  /// L'élément [uuid] (de n'importe quel niveau), ou null.
  ElementBilan? element(String uuid) {
    for (final n in parcourir()) {
      if (n.element.uuid == uuid) return n.element;
    }
    return null;
  }

  // ── Modifications (immuables) ─────────────────────────────────────────────

  /// Copie avec l'attribut [a] de l'élément [uuidElement] à [valeur]. Limité à
  /// `desactive` et `invisiblePdf` (les autres vivent dans la lignée) et aux
  /// éléments qui les portent : sans effet sinon. Un champ **en case** ignore
  /// ses deux drapeaux (seuls ceux du tableau comptent, R2.37).
  AgencementBilan avecAttribut(String uuidElement, Attribut a, bool valeur) {
    if (a != Attribut.desactive && a != Attribut.invisiblePdf) return this;
    return _transformer(
        (e) => e.uuid == uuidElement ? e.avecAttribut(a, valeur) : e);
  }

  /// Déplace la section [uuid] à l'index [nouvelIndex] **de la liste
  /// résultante** (0 = première ; borné), comme `TemplateDefinition`.
  AgencementBilan deplacerSection(String uuid, int nouvelIndex) {
    final i = indexSection(uuid);
    if (i < 0) return this;
    final liste = [...sections];
    final s = liste.removeAt(i);
    liste.insert(nouvelIndex.clamp(0, liste.length), s);
    return copyWith(sections: liste);
  }

  /// Ajoute [nouvelles] sections **à la fin**, dans l'ordre donné (enrichissement
  /// en direct, #8).
  AgencementBilan ajouterSections(List<SectionBilan> nouvelles) =>
      nouvelles.isEmpty
          ? this
          : copyWith(sections: [...sections, ...nouvelles]);

  /// Copie de l'agencement avec des `uuid` d'élément **neufs** (copie de
  /// bilan, #8) : les `ligneeUuid` sont conservés (continuité du suivi).
  AgencementBilan copierAvecNouveauxIds(GenerateurId genererId) {
    final copie = AgencementBilan(sections: [
      for (final s in sections) s.copierAvecNouveauxIds(genererId),
    ]);
    // Les liens des textes suivent la copie de leur cible : même ordre de
    // parcours avant et après la copie.
    final anciens = [for (final n in parcourir()) n.element.uuid];
    final nouveaux = [for (final n in copie.parcourir()) n.element.uuid];
    final table = <String, String>{
      for (var i = 0; i < anciens.length && i < nouveaux.length; i++)
        anciens[i]: nouveaux[i],
    };
    return copie.avecLiensRemplaces((id) => table[id] ?? id);
  }

  /// Copie où le lien de chaque texte lié est remplacé par `f(lien)` (null
  /// supprime le lien).
  AgencementBilan avecLiensRemplaces(String? Function(String) f) =>
      _transformer((e) => e is TexteBilan && e.lieA != null
          ? e.copyWith(lieA: f(e.lieA!))
          : e);

  AgencementBilan _transformer(ElementBilan Function(ElementBilan) f) {
    return copyWith(sections: [
      for (final s in sections)
        s.copyWith(elements: _transformerListe(s.elements, f)),
    ]);
  }

  static List<ElementBilan> _transformerListe(
      List<ElementBilan> liste, ElementBilan Function(ElementBilan) f) {
    return [
      for (final e in liste)
        f(switch (e) {
          BlocBilan b =>
            b.copyWith(elements: _transformerListe(b.elements, f)),
          ColonnesBilan c => c.copyWith(colonnes: [
              for (final col in c.colonnes) _transformerListe(col, f),
            ]),
          TableauBilan t => t.copyWith(cases: [
              for (final ligne in t.cases)
                [for (final c in ligne) c == null ? null : f(c)],
            ]),
          ChampBilan() || TexteBilan() => e,
        }),
    ];
  }
}

/// L'agencement stocké est illisible (JSON invalide, version trop récente…).
class AgencementIllisibleException implements Exception {
  const AgencementIllisibleException(this.message);
  final String message;

  @override
  String toString() => 'Agencement de bilan illisible : $message';
}

/// Élément de l'arbre avec ses états **effectifs** (héritage calculé).
class NoeudBilan {
  const NoeudBilan({
    required this.element,
    required this.sectionUuid,
    required this.desactiveEffectif,
    required this.invisiblePdfEffectif,
    required this.enCase,
  });

  final ElementBilan element;
  final String sectionUuid;

  /// Désactivé lui-même ou par un ancêtre (R6.3).
  final bool desactiveEffectif;

  /// Invisible PDF lui-même ou par un ancêtre (R6.4).
  final bool invisiblePdfEffectif;

  /// L'élément occupe une case de tableau.
  final bool enCase;
}

// ── Section ─────────────────────────────────────────────────────────────────

class SectionBilan {
  const SectionBilan({
    required this.uuid,
    required this.titre,
    this.elements = const [],
  });

  final String uuid;
  final String titre;
  final List<ElementBilan> elements;

  factory SectionBilan.fromJson(Map<String, dynamic> json) => SectionBilan(
        uuid: json['uuid'] as String,
        titre: json['titre'] as String? ?? '',
        elements: ElementBilan.listeFromJson(json['elements']),
      );

  Map<String, dynamic> toJson() => {
        'uuid': uuid,
        'titre': titre,
        'elements': [for (final e in elements) e.toJson()],
      };

  SectionBilan copyWith({String? titre, List<ElementBilan>? elements}) =>
      SectionBilan(
        uuid: uuid,
        titre: titre ?? this.titre,
        elements: elements ?? this.elements,
      );

  SectionBilan copierAvecNouveauxIds(GenerateurId genererId) => SectionBilan(
        uuid: genererId(),
        titre: titre,
        elements: [for (final e in elements) e.copierAvecNouveauxIds(genererId)],
      );
}

// ── Éléments ────────────────────────────────────────────────────────────────

/// Élément de l'agencement d'un bilan : même arbre que le modèle, un champ
/// n'étant qu'une référence de lignée.
sealed class ElementBilan {
  const ElementBilan();

  String get uuid;

  /// Désactivé **par lui-même** (l'héritage est calculé par
  /// [AgencementBilan.parcourir]).
  bool get desactive;

  /// Invisible PDF **par lui-même**.
  bool get invisiblePdf;

  Map<String, dynamic> toJson();

  ElementBilan copierAvecNouveauxIds(GenerateurId genererId);

  /// Copie avec l'attribut modifié (`desactive` / `invisiblePdf` seulement ;
  /// sans effet si l'élément ne le porte pas).
  ElementBilan avecAttribut(Attribut a, bool valeur) => switch (this) {
        ChampBilan c => switch (a) {
            Attribut.desactive => c.copyWith(desactive: valeur),
            Attribut.invisiblePdf => c.copyWith(invisiblePdf: valeur),
            _ => c,
          },
        // Lié à un champ : l'attribut ne se gère plus sur le texte.
        TexteBilan t => a == Attribut.invisiblePdf && t.lieA == null
            ? t.copyWith(invisiblePdf: valeur)
            : t,
        BlocBilan b => switch (a) {
            Attribut.desactive => b.copyWith(desactive: valeur),
            Attribut.invisiblePdf => b.copyWith(invisiblePdf: valeur),
            _ => b,
          },
        TableauBilan t => switch (a) {
            Attribut.desactive => t.copyWith(desactive: valeur),
            Attribut.invisiblePdf => t.copyWith(invisiblePdf: valeur),
            _ => t,
          },
        // Sans titre, un bloc colonnes n'a pas d'attribut (R2.43).
        ColonnesBilan c => !c.avecTitre
            ? c
            : switch (a) {
                Attribut.desactive => c.copyWith(desactive: valeur),
                Attribut.invisiblePdf => c.copyWith(invisiblePdf: valeur),
                _ => c,
              },
      };

  static ElementBilan fromJson(Map<String, dynamic> json) {
    return switch (json['kind']) {
      'champ' => ChampBilan.fromJson(json),
      'texte' => TexteBilan.fromJson(json),
      'bloc' => BlocBilan.fromJson(json),
      'tableau' => TableauBilan.fromJson(json),
      'colonnes' => ColonnesBilan.fromJson(json),
      final k => throw FormatException('Élément de bilan inconnu : $k'),
    };
  }

  static List<ElementBilan> listeFromJson(Object? json) => [
        for (final e in (json as List? ?? const []))
          ElementBilan.fromJson(_map(e)),
      ];
}

/// Référence à une lignée (la définition vit dans `traitement_champs_bilan`).
class ChampBilan extends ElementBilan {
  const ChampBilan({
    required this.uuid,
    required this.ligneeUuid,
    this.desactive = false,
    this.invisiblePdf = false,
  });

  @override
  final String uuid;
  final String ligneeUuid;
  @override
  final bool desactive;
  @override
  final bool invisiblePdf;

  factory ChampBilan.fromJson(Map<String, dynamic> json) => ChampBilan(
        uuid: json['uuid'] as String,
        ligneeUuid: json['ligneeUuid'] as String,
        desactive: json['desactive'] as bool? ?? false,
        invisiblePdf: json['invisiblePdf'] as bool? ?? false,
      );

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'champ',
        'uuid': uuid,
        'ligneeUuid': ligneeUuid,
        'desactive': desactive,
        'invisiblePdf': invisiblePdf,
      };

  ChampBilan copyWith({bool? desactive, bool? invisiblePdf}) => ChampBilan(
        uuid: uuid,
        ligneeUuid: ligneeUuid,
        desactive: desactive ?? this.desactive,
        invisiblePdf: invisiblePdf ?? this.invisiblePdf,
      );

  /// Nouvel `uuid` d'élément, **même lignée** (copie de bilan, #8).
  @override
  ChampBilan copierAvecNouveauxIds(GenerateurId genererId) => ChampBilan(
        uuid: genererId(),
        ligneeUuid: ligneeUuid,
        desactive: desactive,
        invisiblePdf: invisiblePdf,
      );
}

/// Texte fixe recopié du modèle : sans valeur ni lignée. Seul `invisiblePdf`
/// s'y applique (R2.21).
class TexteBilan extends ElementBilan {
  const TexteBilan({
    required this.uuid,
    this.contenu = '',
    this.gras = false,
    this.italique = false,
    this.invisiblePdf = false,
    this.lieA,
  });

  @override
  final String uuid;
  final String contenu;
  final bool gras;
  final bool italique;
  @override
  final bool invisiblePdf;

  /// `uuid` (d'élément de **cet agencement**) du champ, bloc ou tableau dont ce
  /// texte suit la visibilité au PDF ; null = non lié. Lié, [invisiblePdf] est
  /// sans effet.
  final String? lieA;

  @override
  bool get desactive => false;

  factory TexteBilan.fromJson(Map<String, dynamic> json) => TexteBilan(
        uuid: json['uuid'] as String,
        contenu: json['contenu'] as String? ?? '',
        gras: json['gras'] as bool? ?? false,
        italique: json['italique'] as bool? ?? false,
        invisiblePdf: json['invisiblePdf'] as bool? ?? false,
        lieA: json['lieA'] as String?,
      );

  /// `lieA` n'est écrit que s'il est renseigné (JSON inchangé pour un texte
  /// non lié).
  @override
  Map<String, dynamic> toJson() => {
        'kind': 'texte',
        'uuid': uuid,
        'contenu': contenu,
        'gras': gras,
        'italique': italique,
        'invisiblePdf': invisiblePdf,
        if (lieA != null) 'lieA': lieA,
      };

  /// [lieA] : omis = inchangé, `null` = supprime le lien.
  TexteBilan copyWith({bool? invisiblePdf, Object? lieA = _inchange}) =>
      TexteBilan(
        uuid: uuid,
        contenu: contenu,
        gras: gras,
        italique: italique,
        invisiblePdf: invisiblePdf ?? this.invisiblePdf,
        lieA: identical(lieA, _inchange) ? this.lieA : lieA as String?,
      );

  /// Nouvel `uuid` ; le lien est conservé tel quel et réécrit par
  /// [AgencementBilan.copierAvecNouveauxIds] (qui connaît la correspondance).
  @override
  TexteBilan copierAvecNouveauxIds(GenerateurId genererId) => TexteBilan(
        uuid: genererId(),
        contenu: contenu,
        gras: gras,
        italique: italique,
        invisiblePdf: invisiblePdf,
        lieA: lieA,
      );
}

/// Bloc titré (imbricable).
class BlocBilan extends ElementBilan {
  const BlocBilan({
    required this.uuid,
    this.titre = '',
    this.desactive = false,
    this.invisiblePdf = false,
    this.elements = const [],
  });

  @override
  final String uuid;
  final String titre;
  @override
  final bool desactive;
  @override
  final bool invisiblePdf;
  final List<ElementBilan> elements;

  factory BlocBilan.fromJson(Map<String, dynamic> json) => BlocBilan(
        uuid: json['uuid'] as String,
        titre: json['titre'] as String? ?? '',
        desactive: json['desactive'] as bool? ?? false,
        invisiblePdf: json['invisiblePdf'] as bool? ?? false,
        elements: ElementBilan.listeFromJson(json['elements']),
      );

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'bloc',
        'uuid': uuid,
        'titre': titre,
        'desactive': desactive,
        'invisiblePdf': invisiblePdf,
        'elements': [for (final e in elements) e.toJson()],
      };

  BlocBilan copyWith({
    bool? desactive,
    bool? invisiblePdf,
    List<ElementBilan>? elements,
  }) =>
      BlocBilan(
        uuid: uuid,
        titre: titre,
        desactive: desactive ?? this.desactive,
        invisiblePdf: invisiblePdf ?? this.invisiblePdf,
        elements: elements ?? this.elements,
      );

  @override
  BlocBilan copierAvecNouveauxIds(GenerateurId genererId) => BlocBilan(
        uuid: genererId(),
        titre: titre,
        desactive: desactive,
        invisiblePdf: invisiblePdf,
        elements: [for (final e in elements) e.copierAvecNouveauxIds(genererId)],
      );
}

/// Tableau : grille sans en-têtes dont chaque case contient un [ChampBilan] ou
/// un [TexteBilan] (ou rien). Un tableau n'a pas de lignée (§10.5).
class TableauBilan extends ElementBilan {
  const TableauBilan({
    required this.uuid,
    this.titre = '',
    this.desactive = false,
    this.invisiblePdf = false,
    this.cases = const [],
  });

  @override
  final String uuid;
  final String titre;
  @override
  final bool desactive;
  @override
  final bool invisiblePdf;

  /// `cases[ligne][colonne]` : [ChampBilan], [TexteBilan] ou null (vide).
  final List<List<ElementBilan?>> cases;

  int get nbLignes => cases.length;
  int get nbColonnes => cases.isEmpty ? 0 : cases.first.length;

  factory TableauBilan.fromJson(Map<String, dynamic> json) {
    final brutes = json['cases'] as List? ?? const [];
    return TableauBilan(
      uuid: json['uuid'] as String,
      titre: json['titre'] as String? ?? '',
      desactive: json['desactive'] as bool? ?? false,
      invisiblePdf: json['invisiblePdf'] as bool? ?? false,
      cases: [
        for (final ligne in brutes)
          [
            for (final c in (ligne as List))
              c is Map ? ElementBilan.fromJson(_map(c)) : null,
          ],
      ],
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'tableau',
        'uuid': uuid,
        'titre': titre,
        'desactive': desactive,
        'invisiblePdf': invisiblePdf,
        'cases': [
          for (final ligne in cases) [for (final c in ligne) c?.toJson()],
        ],
      };

  TableauBilan copyWith({
    bool? desactive,
    bool? invisiblePdf,
    List<List<ElementBilan?>>? cases,
  }) =>
      TableauBilan(
        uuid: uuid,
        titre: titre,
        desactive: desactive ?? this.desactive,
        invisiblePdf: invisiblePdf ?? this.invisiblePdf,
        cases: cases ?? this.cases,
      );

  @override
  TableauBilan copierAvecNouveauxIds(GenerateurId genererId) => TableauBilan(
        uuid: genererId(),
        titre: titre,
        desactive: desactive,
        invisiblePdf: invisiblePdf,
        cases: [
          for (final ligne in cases)
            [for (final c in ligne) c?.copierAvecNouveauxIds(genererId)],
        ],
      );
}

/// Bloc colonnes : mise en page. Chaque colonne est une liste de champs et de
/// textes, jamais de bloc. Les attributs [desactive] et [invisiblePdf] ne
/// s'appliquent que si le bloc a un titre (R2.43) ; sans titre ils restent
/// faux (l'instanciation ne les pose pas).
class ColonnesBilan extends ElementBilan {
  const ColonnesBilan({
    required this.uuid,
    this.titre = '',
    this.colonnes = const [],
    this.desactive = false,
    this.invisiblePdf = false,
  });

  @override
  final String uuid;
  final String titre;
  final List<List<ElementBilan>> colonnes;
  @override
  final bool desactive;
  @override
  final bool invisiblePdf;

  int get nbColonnes => colonnes.length;

  /// Le bloc porte un titre : seul cas où il a des attributs.
  bool get avecTitre => titre.trim().isNotEmpty;

  factory ColonnesBilan.fromJson(Map<String, dynamic> json) => ColonnesBilan(
        uuid: json['uuid'] as String,
        titre: json['titre'] as String? ?? '',
        colonnes: [
          for (final c in (json['colonnes'] as List? ?? const []))
            ElementBilan.listeFromJson(c),
        ],
        desactive: json['desactive'] as bool? ?? false,
        invisiblePdf: json['invisiblePdf'] as bool? ?? false,
      );

  /// Les attributs ne sont écrits que s'ils sont vrais : un bloc sans attribut
  /// garde le JSON d'avant leur introduction.
  @override
  Map<String, dynamic> toJson() => {
        'kind': 'colonnes',
        'uuid': uuid,
        'titre': titre,
        if (desactive) 'desactive': true,
        if (invisiblePdf) 'invisiblePdf': true,
        'colonnes': [
          for (final c in colonnes) [for (final e in c) e.toJson()],
        ],
      };

  ColonnesBilan copyWith({
    List<List<ElementBilan>>? colonnes,
    bool? desactive,
    bool? invisiblePdf,
  }) =>
      ColonnesBilan(
        uuid: uuid,
        titre: titre,
        colonnes: colonnes ?? this.colonnes,
        desactive: desactive ?? this.desactive,
        invisiblePdf: invisiblePdf ?? this.invisiblePdf,
      );

  @override
  ColonnesBilan copierAvecNouveauxIds(GenerateurId genererId) => ColonnesBilan(
        uuid: genererId(),
        titre: titre,
        desactive: desactive,
        invisiblePdf: invisiblePdf,
        colonnes: [
          for (final c in colonnes)
            [for (final e in c) e.copierAvecNouveauxIds(genererId)],
        ],
      );
}

Map<String, dynamic> _map(Object? o) => Map<String, dynamic>.from(o as Map);

/// Marqueur « paramètre omis » des `copyWith` qui acceptent null.
const Object _inchange = Object();

/// Générateur d'`uuid` par défaut (UUID v4).
String uuidV4() => const Uuid().v4();
