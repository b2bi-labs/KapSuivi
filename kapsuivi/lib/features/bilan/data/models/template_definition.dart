import 'dart:convert';

import 'package:uuid/uuid.dart';

import 'echelle_definition.dart';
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

  /// Profondeur maximale de blocs (titrés, tableaux ou colonnes) sous une
  /// section (R2.7). Portée de 3 à 4 : les modèles existants (≤ 3) restent
  /// valides, aucune migration.
  static const int profondeurMax = 4;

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

  /// Ajoute [nouvelles] **à la fin**, dans l'ordre donné (import de sections,
  /// R2.55). Les sections sont supposées déjà copiées à uuids neufs
  /// ([SectionModele.copierAvecNouveauxIds]) ; leur profondeur est déjà valide
  /// (R2.58), aucune transformation n'est appliquée.
  TemplateDefinition ajouterSections(List<SectionModele> nouvelles) =>
      nouvelles.isEmpty
          ? this
          // Un lien vers un élément absent de la section importée est retiré.
          : copyWith(sections: [...sections, ...nouvelles])
              ._sansLiensInvalides();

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
              final contenu = t.cases[l][c];
              if (contenu == null) continue;
              yield NoeudModele(
                element: contenu,
                sectionUuid: sectionUuid,
                conteneurUuid: t.uuid,
                index: l * t.nbColonnes + c,
                niveauConteneur: niveau + 1,
                caseTableau: (ligne: l, colonne: c),
              );
            }
          }
        case ColonnesModele col:
          for (var ci = 0; ci < col.colonnes.length; ci++) {
            final liste = col.colonnes[ci];
            for (var i = 0; i < liste.length; i++) {
              yield NoeudModele(
                element: liste[i],
                sectionUuid: sectionUuid,
                conteneurUuid: col.uuid,
                index: i,
                niveauConteneur: niveau + 1,
                colonne: ci,
              );
              // Un bloc titré dans une colonne : son contenu est un niveau plus
              // bas que la colonne.
              if (liste[i] case BlocModele b) {
                yield* _parcourir(b.elements, sectionUuid, b.uuid, niveau + 2);
              }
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
        if (!TableauModele.admisEnCase(element)) {
          return element.estBloc
              ? RefusInsertion.horsChampDansCase
              : RefusInsertion.typeNonAdmisEnCase;
        }
        if (ligne < 0 ||
            ligne >= t.nbLignes ||
            colonne < 0 ||
            colonne >= t.nbColonnes) {
          return RefusInsertion.destinationIntrouvable;
        }
        final occupant = t.cases[ligne][colonne];
        if (occupant != null && occupant.uuid != element.uuid) {
          return RefusInsertion.caseOccupee;
        }
        return null;
      case DansColonne(:final colonnesUuid, :final colonne):
        final bloc = trouver(colonnesUuid);
        if (bloc is! ColonnesModele ||
            colonne < 0 ||
            colonne >= bloc.colonnes.length) {
          return RefusInsertion.destinationIntrouvable;
        }
        // Une colonne accepte les champs, les textes et les blocs titrés, mais
        // ni tableau ni autre bloc colonnes (R2.44).
        if (element.estBloc && element is! BlocModele) {
          return RefusInsertion.horsChampDansColonne;
        }
        if (_contient(element, colonnesUuid)) {
          return RefusInsertion.dansSonPropreContenu;
        }
        final niveau = niveauConteneur(colonnesUuid);
        if (niveau != null && niveau + element.hauteurBlocs > profondeurMax) {
          return RefusInsertion.profondeurMax;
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
    return _insererSansVerifier(element, destination)._sansLiensInvalides();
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
            ? e.avecCase(ligne, colonne, element)
            : e);
      case DansColonne(:final colonnesUuid, :final colonne, :final index):
        return _transformer((e) {
          if (e is! ColonnesModele || e.uuid != colonnesUuid) return e;
          final cols = [for (final c in e.colonnes) [...c]];
          cols[colonne].insert(
              (index ?? cols[colonne].length).clamp(0, cols[colonne].length),
              element);
          return e.copyWith(colonnes: cols);
        });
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
  ///
  /// Les textes liés à l'élément supprimé (ou à un de ses descendants) perdent
  /// leur lien.
  TemplateDefinition supprimer(String uuid) =>
      _supprimerBrut(uuid)._sansLiensInvalides();

  TemplateDefinition _supprimerBrut(String uuid) =>
      _transformer((e) => e.uuid == uuid ? null : e);

  /// Remplace l'élément de même uuid par [element] (édition via « Modifier »).
  TemplateDefinition remplacer(ElementModele element) =>
      _transformer((e) => e.uuid == element.uuid ? element : e)
          ._sansLiensInvalides();

  /// Éléments auxquels le texte [texteUuid] peut se lier : champs, blocs titrés
  /// et tableaux **de sa section** (pas de texte ni de bloc colonnes, qui n'a
  /// aucun attribut), dans l'ordre du document.
  List<NoeudModele> ciblesDeLien(String texteUuid) {
    final source = noeud(texteUuid);
    if (source == null) return const [];
    return [
      for (final n in noeuds)
        if (n.sectionUuid == source.sectionUuid &&
            (n.element is ChampModele ||
                n.element is BlocModele ||
                n.element is TableauModele))
          n,
    ];
  }

  /// Retire le lien de tout texte dont la cible n'est plus un champ, bloc
  /// titré ou tableau **de la même section** (cible supprimée, déplacée dans
  /// une autre section, section importée sans la cible…). Le texte reprend
  /// alors son attribut propre.
  TemplateDefinition _sansLiensInvalides() {
    var change = false;
    final out = <SectionModele>[];
    for (final s in sections) {
      final cibles = <String>{
        for (final n in _parcourir(s.elements, s.uuid, s.uuid, 0))
          if (n.element is ChampModele ||
              n.element is BlocModele ||
              n.element is TableauModele)
            n.element.uuid,
      };
      final elements = _transformerListe(s.elements, (e) {
        if (e is TexteModele && e.lieA != null && !cibles.contains(e.lieA)) {
          change = true;
          return e.copyWith(lieA: null);
        }
        return e;
      });
      out.add(s.copyWith(elements: elements));
    }
    return change ? copyWith(sections: out) : this;
  }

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
            n.colonne == null &&
            n.index < index) {
      dest = DansConteneur(conteneurUuid, index: index - 1);
    }
    if (dest case DansColonne(:final colonnesUuid, :final colonne, :final index?)
        when colonnesUuid == n.conteneurUuid &&
            n.colonne == colonne &&
            n.index < index) {
      dest = DansColonne(colonnesUuid, colonne: colonne, index: index - 1);
    }
    // Retrait « brut » : les liens vers l'élément déplacé ne doivent pas être
    // coupés pendant le déplacement. Ils ne le sont qu'à la fin, si l'élément
    // a quitté la section de son texte.
    return _supprimerBrut(uuid)
        ._insererSansVerifier(n.element, dest)
        ._sansLiensInvalides();
  }

  /// Duplique l'élément [uuid] (avec tout son contenu, nouveaux uuids) et
  /// insère la copie **juste en dessous** (R2.10). Cas particuliers :
  ///  - **case de tableau** : la case voisine n'est pas forcément libre, donc
  ///    la copie est insérée **juste après le tableau**, au premier niveau ;
  ///  - **colonne** : la copie est insérée juste après l'original dans la
  ///    **même colonne**.
  TemplateDefinition dupliquer(String uuid, {GenerateurId genererId = _uuidV4}) {
    final n = noeud(uuid);
    if (n == null) {
      throw const InsertionInvalideException(
          RefusInsertion.destinationIntrouvable);
    }
    // Un texte copié avec sa cible suit la copie ; copié seul, il reste lié à
    // la cible d'origine (même section).
    final copie = n.element.copierAvecLiens(genererId);

    // Case de tableau : copie placée après le tableau (R6.6a).
    if (n.caseTableau != null) {
      final place = noeud(n.conteneurUuid); // le tableau, dans son conteneur
      if (place == null) {
        throw const InsertionInvalideException(
            RefusInsertion.destinationIntrouvable);
      }
      return _insererSansVerifier(copie,
              DansConteneur(place.conteneurUuid, index: place.index + 1))
          ._sansLiensInvalides();
    }

    // Colonne : copie en dessous, dans la même colonne.
    if (n.colonne != null) {
      return _insererSansVerifier(
              copie,
              DansColonne(n.conteneurUuid,
                  colonne: n.colonne!, index: n.index + 1))
          ._sansLiensInvalides();
    }

    return _insererSansVerifier(
            copie, DansConteneur(n.conteneurUuid, index: n.index + 1))
        ._sansLiensInvalides();
  }

  /// Échange le contenu de deux cases d'un même tableau (R2.41). Lève
  /// [InsertionInvalideException] si l'une des deux destinations n'admet pas
  /// l'élément de l'autre (vérifié dans les deux sens).
  TemplateDefinition echanger(DansCase a, DansCase b) {
    if (a.tableauUuid != b.tableauUuid) {
      throw const InsertionInvalideException(
          RefusInsertion.destinationIntrouvable);
    }
    final t = trouver(a.tableauUuid);
    if (t is! TableauModele) {
      throw const InsertionInvalideException(
          RefusInsertion.destinationIntrouvable);
    }
    final ea = t.cases[a.ligne][a.colonne];
    final eb = t.cases[b.ligne][b.colonne];
    // Chaque élément doit être admis à l'emplacement de l'autre (R2.36).
    if ((eb != null && !TableauModele.admisEnCase(eb)) ||
        (ea != null && !TableauModele.admisEnCase(ea))) {
      throw const InsertionInvalideException(
          RefusInsertion.typeNonAdmisEnCase);
    }
    return _transformer((e) => e is TableauModele && e.uuid == a.tableauUuid
        ? e.avecCase(a.ligne, a.colonne, eb).avecCase(b.ligne, b.colonne, ea)
        : e);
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
        ColonnesModele col => col.copyWith(colonnes: [
            for (final c in col.colonnes) _transformerListe(c, f),
          ]),
        TableauModele t => t.copyWith(cases: [
            for (final ligne in t.cases)
              [
                for (final c in ligne)
                  if (c == null) null else _enCase(f(c)),
              ],
          ]),
        ChampModele() || TexteModele() => e,
      };
      final r = f(avecEnfants);
      if (r != null) out.add(r);
    }
    return out;
  }

  /// Une case ne garde que les éléments admis (champ admis / texte fixe) ;
  /// une suppression (null) ou un type non admis vide la case.
  static ElementModele? _enCase(ElementModele? e) =>
      e != null && TableauModele.admisEnCase(e) ? e : null;

  /// Vrai si [element] est (ou contient) le conteneur [conteneurUuid].
  static bool _contient(ElementModele element, String conteneurUuid) {
    if (element.uuid == conteneurUuid) return true;
    return switch (element) {
      BlocModele(:final elements) =>
        elements.any((e) => _contient(e, conteneurUuid)),
      ColonnesModele(:final colonnes) =>
        colonnes.any((c) => c.any((e) => _contient(e, conteneurUuid))),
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
    }
    for (final n in noeuds) {
      final e = n.element;
      final ou = 'Section « ${section(n.sectionUuid)?.titre ?? ''} »';
      if (e.estBloc && n.niveauConteneur + 1 > profondeurMax) {
        p.add('$ou : plus de $profondeurMax niveaux de blocs imbriqués.');
      }
      final enCase = n.caseTableau != null;
      switch (e) {
        case ChampModele c:
          // Un champ en case n'a pas de libellé (R2.37) : pas d'exigence.
          if (!enCase && c.libelle.trim().isEmpty) {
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
          if (c.type == TypeChamp.echelle) {
            final err = EchelleOps.valider(
              min: c.echelleMin,
              max: c.echelleMax,
              pas: c.echellePas,
              plages: c.echellePlages,
            );
            if (err != null) {
              p.add('$ou : « ${c.libelle} » (échelle) ${err.message}');
            }
          }
        case TexteModele t:
          if (t.contenu.trim().isEmpty) p.add('$ou : un texte est vide.');
        case BlocModele():
        case TableauModele():
        case ColonnesModele():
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
    this.colonne,
  });

  final ElementModele element;
  final String sectionUuid;

  /// Section, bloc titré, tableau ou bloc colonnes contenant l'élément.
  final String conteneurUuid;

  /// Position dans le conteneur (pour une case : `ligne × nbColonnes + colonne`).
  final int index;

  /// Niveau du conteneur : 0 = section, 1 = bloc à la racine, etc.
  final int niveauConteneur;

  /// Case occupée si l'élément est dans un tableau.
  final ({int ligne, int colonne})? caseTableau;

  /// Index de la colonne si l'élément est dans un bloc colonnes.
  final int? colonne;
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

/// Dans une case (vide) d'un tableau — champ admis ou texte fixe (R2.36).
class DansCase extends DestinationModele {
  const DansCase(this.tableauUuid, {required this.ligne, required this.colonne});
  final String tableauUuid;
  final int ligne;
  final int colonne;
}

/// Dans une colonne d'un bloc colonnes, à [index] (null = en dernier) (R2.47).
class DansColonne extends DestinationModele {
  const DansColonne(this.colonnesUuid, {required this.colonne, this.index});
  final String colonnesUuid;
  final int colonne;
  final int? index;
}

/// Raison d'un refus d'insertion (refus visuel au glisser-déposer, R2.17).
enum RefusInsertion {
  destinationIntrouvable('Emplacement introuvable.'),
  profondeurMax(
      'Pas plus de ${TemplateDefinition.profondeurMax} niveaux de blocs '
      'imbriqués.'),
  horsChampDansCase('Une case de tableau ne peut pas contenir de bloc.'),
  typeNonAdmisEnCase('Ce type de champ n\'est pas admis dans une case de tableau.'),
  caseOccupee('Cette case contient déjà un élément.'),
  horsChampDansColonne(
      'Une colonne n\'accepte ni tableau ni autre bloc colonnes.'),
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

  /// Copie profonde à **uuids neufs** (section, blocs, tableaux, colonnes et
  /// champs) : aucune liaison avec la section d'origine (R2.56). Les
  /// références `scoreUuid` / `fondUuid` sont conservées telles quelles
  /// (R2.57) ; le titre est conservé, même en double (R2.58).
  SectionModele copierAvecNouveauxIds(GenerateurId genererId) => SectionModele(
        uuid: genererId(),
        titre: titre,
        // Les textes liés à un élément de la section suivent sa copie.
        elements: _copierAvecLiens(elements, genererId),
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

  /// Admet l'**aide à la saisie rapide** : des boutons de textes prêts à
  /// insérer dans le champ (texte court et texte long).
  bool get aideSaisieApplicable => this == texteCourt || this == texteLong;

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
  /// unique (R3.7) ; un par option **cochée** pour le choix multiple (R3.6) ;
  /// un seul pour l'échelle et pour la mesure (texte libre complétant la
  /// valeur, ex. « au repos »).
  bool get precisable =>
      this == choixUnique ||
      this == choixMultiple ||
      this == echelle ||
      this == mesure;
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

  /// Copie profonde avec de nouveaux uuids (duplication). Les liens des
  /// textes ([TexteModele.lieA]) ne sont **pas** réécrits : voir
  /// [copierAvecLiens].
  ElementModele copierAvecNouveauxIds(GenerateurId genererId);

  /// Comme [copierAvecNouveauxIds], mais un texte lié à un élément **de la
  /// copie** suit la copie de cet élément. Un lien vers un élément extérieur à
  /// la copie est conservé tel quel.
  ElementModele copierAvecLiens(GenerateurId genererId) =>
      _copierAvecLiens([this], genererId).single;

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
        // Lié à un champ : la visibilité au PDF suit celle de la cible, plus
        // aucun attribut ne se gère sur le texte.
        TexteModele t =>
          t.lieA != null ? const [] : const [Attribut.invisiblePdf],
        // Le mémo épingle une valeur : sans objet pour un bloc titré.
        BlocModele() => const [Attribut.desactive, Attribut.invisiblePdf],
        TableauModele() => const [
            Attribut.desactive,
            Attribut.invisiblePdf,
            Attribut.memo,
          ],
        // Le bloc colonnes est une mise en page pure (R2.43) : il ne porte des
        // attributs que s'il a un titre, comme un bloc titré (désactivé,
        // invisible PDF ; ni mémo ni suivi, qui concernent une valeur).
        ColonnesModele c => c.avecTitre
            ? const [Attribut.desactive, Attribut.invisiblePdf]
            : const [],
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
      ColonnesModele c => c.copyWith(attributs: at),
    };
  }

  /// Bloc titré, tableau ou colonnes (compte dans la profondeur d'imbrication).
  bool get estBloc =>
      this is BlocModele || this is TableauModele || this is ColonnesModele;

  /// Nombre de niveaux de blocs occupés par cet élément (0 pour un champ ou un
  /// texte, 1 pour un tableau ou colonnes, 1 + max des enfants pour un bloc
  /// titré ou colonnes).
  int get hauteurBlocs => switch (this) {
        BlocModele(:final elements) => 1 +
            elements.fold<int>(
                0, (m, e) => e.hauteurBlocs > m ? e.hauteurBlocs : m),
        ColonnesModele(:final colonnes) => 1 +
            colonnes.expand((c) => c).fold<int>(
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
      'colonnes' => ColonnesModele.fromJson(json),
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

  // Texte long (type `texteLong`) :

  /// Nombre de lignes demandé (2 à [lignesTexteMax]), ou null si le champ n'a
  /// jamais été réglé (ancien format : 2 lignes, extensible jusqu'à 4).
  int? get lignesTexte {
    if (type != TypeChamp.texteLong) return null;
    final n = params['lignes'];
    return n is num ? n.toInt().clamp(lignesTexteMin, lignesTexteMax) : null;
  }

  /// Auto-grandissement : le champ part de [lignesTexte] lignes et s'étend sans
  /// défiler au fil de la saisie.
  bool get autoGrandissement =>
      type == TypeChamp.texteLong && params['autoGrandissement'] == true;

  /// Hauteur du texte long en lignes : `min` au départ, `max` avant que le
  /// défilement ne s'active (null = jamais, auto-grandissement).
  ///  - champ jamais réglé : 2 → 4 (comportement d'origine) ;
  ///  - réglé : taille fixe de N lignes, défilement au-delà ;
  ///  - auto-grandissement : N lignes, extensible sans limite.
  ({int min, int? max}) get dimensionTexteLong {
    final n = lignesTexte;
    if (n == null) return (min: 2, max: 4);
    return autoGrandissement ? (min: n, max: null) : (min: n, max: n);
  }

  static const int lignesTexteMin = 2;
  static const int lignesTexteMax = 20;

  // Aide à la saisie rapide (types `texteCourt` et `texteLong`) :

  /// Textes proposés en boutons sous le champ pendant la saisie, dans l'ordre
  /// du modèle. Vide si l'option est désactivée, sans texte, ou si le type ne
  /// la prévoit pas. Clés `aideSaisie` (booléen) et `aideSaisieTextes` (liste
  /// de chaînes) de [params] : formats ajoutés, les anciens modèles les
  /// ignorent.
  List<String> get textesAideSaisie {
    if (!type.aideSaisieApplicable || params['aideSaisie'] != true) {
      return const [];
    }
    return [
      for (final t in (params['aideSaisieTextes'] as List? ?? const []))
        if (t is String && t.trim().isNotEmpty) t.trim(),
    ];
  }

  /// L'aide à la saisie rapide est active (option cochée et au moins un texte).
  bool get aideSaisie => textesAideSaisie.isNotEmpty;

  /// Liste déroulante : texte choisi éditable à la saisie (R3.8).
  bool get texteEditable => params['texteEditable'] == true;

  // Échelle (type `echelle`, R3.12–R3.26) :

  /// Minimum de l'échelle (défaut 0).
  double get echelleMin => (params['min'] as num?)?.toDouble() ?? 0;

  /// Maximum de l'échelle (défaut 10).
  double get echelleMax => (params['max'] as num?)?.toDouble() ?? 10;

  /// Pas de l'échelle (défaut 1).
  double get echellePas => (params['pas'] as num?)?.toDouble() ?? 1;

  /// Plages de couleur de l'échelle (vide = piste neutre).
  List<PlageEchelle> get echellePlages => [
        for (final p in (params['plages'] as List? ?? const []))
          PlageEchelle.fromJson(Map<String, dynamic>.from(p as Map)),
      ];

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
    this.lieA,
  });

  factory TexteModele.nouveau({GenerateurId genererId = _uuidV4}) =>
      TexteModele(uuid: genererId(), contenu: 'Texte');

  @override
  final String uuid;
  final String contenu;
  final bool gras;
  final bool italique;
  final bool invisiblePdf;

  /// `uuid` de l'élément (champ, bloc titré ou tableau **de la même section**)
  /// dont ce texte suit la visibilité au PDF : désactivé, invisible PDF ou non
  /// exporté (vide). Lié, [invisiblePdf] est sans effet (conservé pour le cas où
  /// le lien serait supprimé). Null = non lié.
  final String? lieA;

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
      lieA: json['lieA'] as String?,
    );
  }

  /// `lieA` n'est écrit que s'il est renseigné : un texte non lié garde le JSON
  /// d'avant l'ajout du lien (comparaison « identique » à l'import).
  @override
  Map<String, dynamic> toJson() => {
        'kind': 'texte',
        'uuid': uuid,
        'contenu': contenu,
        'gras': gras,
        'italique': italique,
        'attributs': {'invisiblePdf': invisiblePdf},
        if (lieA != null) 'lieA': lieA,
      };

  /// Copie modifiée, même uuid. [lieA] : omis = inchangé, `null` = supprime le
  /// lien.
  TexteModele copyWith({
    String? contenu,
    bool? gras,
    bool? italique,
    bool? invisiblePdf,
    Object? lieA = _inchange,
  }) =>
      TexteModele(
        uuid: uuid,
        contenu: contenu ?? this.contenu,
        gras: gras ?? this.gras,
        italique: italique ?? this.italique,
        invisiblePdf: invisiblePdf ?? this.invisiblePdf,
        lieA: identical(lieA, _inchange) ? this.lieA : lieA as String?,
      );

  @override
  TexteModele copierAvecNouveauxIds(GenerateurId genererId) => TexteModele(
        uuid: genererId(),
        contenu: contenu,
        gras: gras,
        italique: italique,
        invisiblePdf: invisiblePdf,
        lieA: lieA,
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

/// Bloc tableau : grille lignes × colonnes **sans en-têtes** (R2.34). Chaque
/// case contient **un champ de saisie admis ou un texte fixe** (R2.36), ou est
/// vide ; jamais de bloc. Les dimensions sont **dérivées** de [cases]
/// (`nbLignes = cases.length`, `nbColonnes = cases[0].length`), min 1×1.
///
/// Un **champ en case** n'a ni libellé ni attribut propre (R2.37) : seuls les
/// attributs du tableau s'appliquent à toutes les cases.
class TableauModele extends ElementModele {
  const TableauModele({
    required this.uuid,
    this.titre = '',
    this.attributs = const AttributsModele(),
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
      cases: _grilleVide(nbLignes, nbColonnes),
    );
  }

  /// Dimensions maximales proposées par le formulaire (R2.38). Limite de
  /// colonnes abaissée de 6 à 4 en 6.6f : un tableau déjà enregistré avec plus
  /// de colonnes reste intact (ni lecture ni écriture ne plafonnent).
  static const int maxLignes = 20;
  static const int maxColonnes = 4;

  /// Types de **champ** admis en case (R2.36). Le texte fixe est aussi admis
  /// (géré à part, ce n'est pas un `ChampModele`).
  static const Set<TypeChamp> typesAdmisEnCase = {
    TypeChamp.texteCourt,
    TypeChamp.mesure,
    TypeChamp.choixUnique,
    TypeChamp.choixMultiple,
    TypeChamp.listeDeroulante,
    TypeChamp.echelle,
  };

  /// Vrai si [element] peut occuper une case (champ admis ou texte fixe).
  static bool admisEnCase(ElementModele element) => switch (element) {
        ChampModele(:final type) => typesAdmisEnCase.contains(type),
        TexteModele() => true,
        _ => false,
      };

  @override
  final String uuid;
  final String titre;
  @override
  final AttributsModele attributs;

  /// `cases[ligne][colonne]` : élément de la case (champ ou texte fixe), ou
  /// null si vide.
  final List<List<ElementModele?>> cases;

  int get nbLignes => cases.length;
  int get nbColonnes => cases.isEmpty ? 0 : cases.first.length;

  static List<List<ElementModele?>> _grilleVide(int nbLignes, int nbColonnes) =>
      [
        for (var l = 0; l < nbLignes; l++)
          List<ElementModele?>.filled(nbColonnes, null),
      ];

  factory TableauModele.fromJson(Map<String, dynamic> json) {
    final brutes = json['cases'] as List? ?? const [];
    // Dimensions dérivées de `cases` ; repli sur les clés historiques
    // `lignes` / `colonnes` si `cases` est vide (aucun tableau réel avant 6.6).
    var nbL = brutes.length;
    var nbC = brutes.isEmpty
        ? 0
        : brutes
            .map((r) => r is List ? r.length : 0)
            .fold<int>(0, (m, n) => n > m ? n : m);
    if (nbL == 0) {
      nbL = (json['lignes'] as List?)?.length ?? 0;
      nbC = (json['colonnes'] as List?)?.length ?? 0;
    }
    final cases = <List<ElementModele?>>[
      for (var l = 0; l < nbL; l++)
        [for (var c = 0; c < nbC; c++) _caseFromJson(brutes, l, c)],
    ];
    return TableauModele(
      uuid: json['uuid'] as String,
      titre: json['titre'] as String? ?? '',
      attributs: AttributsModele.fromJson(json['attributs']),
      cases: cases,
    );
  }

  static ElementModele? _caseFromJson(List brutes, int l, int c) {
    if (l >= brutes.length) return null;
    final ligne = brutes[l];
    if (ligne is! List || c >= ligne.length) return null;
    final v = ligne[c];
    return v is Map ? ElementModele.fromJson(_map(v)) : null;
  }

  @override
  Map<String, dynamic> toJson() => {
        'kind': 'tableau',
        'uuid': uuid,
        'titre': titre,
        'attributs': attributs.toJson(),
        'cases': [
          for (final ligne in cases) [for (final c in ligne) c?.toJson()],
        ],
      };

  TableauModele copyWith({
    String? titre,
    AttributsModele? attributs,
    List<List<ElementModele?>>? cases,
  }) =>
      TableauModele(
        uuid: uuid,
        titre: titre ?? this.titre,
        attributs: attributs ?? this.attributs,
        cases: cases ?? this.cases,
      );

  /// Copie avec [element] dans la case ([ligne], [colonne]).
  TableauModele avecCase(int ligne, int colonne, ElementModele? element) {
    return copyWith(cases: [
      for (var l = 0; l < cases.length; l++)
        [
          for (var c = 0; c < cases[l].length; c++)
            (l == ligne && c == colonne) ? element : cases[l][c],
        ],
    ]);
  }

  /// Nombre de cases **non vides** qui disparaîtraient en passant à
  /// [nbLignes] × [nbColonnes] (confirmation demandée si > 0, R2.38).
  int casesPerdues(int nbLignes, int nbColonnes) {
    var n = 0;
    for (var l = 0; l < cases.length; l++) {
      for (var c = 0; c < cases[l].length; c++) {
        if (cases[l][c] != null && (l >= nbLignes || c >= nbColonnes)) n++;
      }
    }
    return n;
  }

  /// Redimensionne la grille : les cases conservées gardent leur contenu, les
  /// nouvelles sont vides (R2.38).
  TableauModele redimensionner(int nbLignes, int nbColonnes) {
    return copyWith(cases: [
      for (var l = 0; l < nbLignes; l++)
        [
          for (var c = 0; c < nbColonnes; c++)
            (l < cases.length && c < cases[l].length) ? cases[l][c] : null,
        ],
    ]);
  }

  @override
  TableauModele copierAvecNouveauxIds(GenerateurId genererId) => TableauModele(
        uuid: genererId(),
        titre: titre,
        attributs: attributs,
        cases: [
          for (final ligne in cases)
            [for (final c in ligne) c?.copierAvecNouveauxIds(genererId)],
        ],
      );
}

/// Bloc **colonnes** : mise en page pure (R2.43). Un [titre] **facultatif**
/// (comme le tableau) ; avec un titre, les attributs désactivé et invisible
/// PDF s'appliquent au bloc et à son contenu, sans titre aucun ; 2 à 4 colonnes de largeurs égales,
/// chacune une liste ordonnée de champs (tous types) et de textes fixes —
/// **jamais** de bloc. Compte pour un niveau.
class ColonnesModele extends ElementModele {
  const ColonnesModele({
    required this.uuid,
    this.titre = '',
    this.colonnes = const [],
    AttributsModele attributs = const AttributsModele(),
  }) : _attributs = attributs;

  /// Bloc neuf : [nb] colonnes vides (2 par défaut).
  factory ColonnesModele.nouveau({GenerateurId genererId = _uuidV4, int nb = 2}) {
    return ColonnesModele(
      uuid: genererId(),
      colonnes: [for (var i = 0; i < nb; i++) const <ElementModele>[]],
    );
  }

  static const int minColonnes = 2;
  static const int maxColonnes = 4;

  @override
  final String uuid;

  /// Titre facultatif (vide = aucun titre affiché).
  final String titre;

  /// `colonnes[i]` : éléments de la colonne i, dans l'ordre.
  final List<List<ElementModele>> colonnes;

  int get nbColonnes => colonnes.length;

  final AttributsModele _attributs;

  /// Le titre est renseigné : seul cas où le bloc porte des attributs.
  bool get avecTitre => titre.trim().isNotEmpty;

  /// Attributs **en vigueur** : ceux enregistrés si le bloc a un titre, aucun
  /// sinon (un bloc sans titre est une mise en page pure, R2.43). Les attributs
  /// enregistrés sont conservés si le titre est retiré, puis retrouvés s'il
  /// revient.
  @override
  AttributsModele get attributs =>
      avecTitre ? _attributs : const AttributsModele();

  factory ColonnesModele.fromJson(Map<String, dynamic> json) => ColonnesModele(
        uuid: json['uuid'] as String,
        titre: json['titre'] as String? ?? '',
        colonnes: [
          for (final col in (json['colonnes'] as List? ?? const []))
            ElementModele.listeFromJson(col),
        ],
        attributs: AttributsModele.fromJson(json['attributs']),
      );

  /// `titre` et `attributs` ne sont écrits que s'ils sont renseignés : un bloc
  /// sans titre ni attribut garde le JSON d'origine (comparaison « identique »
  /// à l'import). Seuls `desactive` et `invisiblePdf` s'appliquent.
  @override
  Map<String, dynamic> toJson() => {
        'kind': 'colonnes',
        'uuid': uuid,
        if (titre.isNotEmpty) 'titre': titre,
        if (_attributs.desactive || _attributs.invisiblePdf)
          'attributs': {
            'desactive': _attributs.desactive,
            'invisiblePdf': _attributs.invisiblePdf,
          },
        'colonnes': [
          for (final col in colonnes) [for (final e in col) e.toJson()],
        ],
      };

  ColonnesModele copyWith({
    String? titre,
    List<List<ElementModele>>? colonnes,
    AttributsModele? attributs,
  }) =>
      ColonnesModele(
        uuid: uuid,
        titre: titre ?? this.titre,
        colonnes: colonnes ?? this.colonnes,
        attributs: attributs ?? _attributs,
      );

  /// Change le nombre de colonnes (R2.46) : l'agrandissement ajoute des
  /// colonnes vides ; la réduction **reporte** le contenu des colonnes retirées,
  /// dans l'ordre, à la fin de la dernière colonne conservée (sans perte).
  ColonnesModele avecNbColonnes(int n) {
    final cible = n.clamp(minColonnes, maxColonnes);
    if (cible == colonnes.length) return this;
    if (cible > colonnes.length) {
      return copyWith(colonnes: [
        ...colonnes,
        for (var i = colonnes.length; i < cible; i++) const <ElementModele>[],
      ]);
    }
    final gardees = [for (var i = 0; i < cible; i++) [...colonnes[i]]];
    for (var i = cible; i < colonnes.length; i++) {
      gardees[cible - 1].addAll(colonnes[i]);
    }
    return copyWith(colonnes: gardees);
  }

  @override
  ColonnesModele copierAvecNouveauxIds(GenerateurId genererId) => ColonnesModele(
        uuid: genererId(),
        titre: titre,
        attributs: _attributs,
        colonnes: [
          for (final col in colonnes)
            [for (final e in col) e.copierAvecNouveauxIds(genererId)],
        ],
      );
}

// ── Utilitaires ─────────────────────────────────────────────────────────────

/// Marqueur « paramètre omis » des `copyWith` qui acceptent null.
const Object _inchange = Object();

/// Copie [sources] à uuids neufs ; un texte lié à un élément **copié** est
/// relié à sa copie. L'ordre de parcours (pré-ordre) est le même avant et
/// après la copie, ce qui donne la correspondance ancien → nouvel uuid.
List<ElementModele> _copierAvecLiens(
    List<ElementModele> sources, GenerateurId genererId) {
  final copies = [for (final e in sources) e.copierAvecNouveauxIds(genererId)];
  final anciens = _uuidsEnOrdre(sources);
  final nouveaux = _uuidsEnOrdre(copies);
  final table = <String, String>{
    for (var i = 0; i < anciens.length && i < nouveaux.length; i++)
      anciens[i]: nouveaux[i],
  };
  return TemplateDefinition._transformerListe(
    copies,
    (e) => e is TexteModele && e.lieA != null && table.containsKey(e.lieA)
        ? e.copyWith(lieA: table[e.lieA])
        : e,
  );
}

List<String> _uuidsEnOrdre(List<ElementModele> elements) => [
      for (final n in TemplateDefinition._parcourir(elements, '', '', 0))
        n.element.uuid,
    ];

Map<String, dynamic> _map(Object? v) => Map<String, dynamic>.from(v as Map);

/// Copie profonde d'une map JSON (évite le partage de listes entre copies).
Map<String, Object?> _copieJson(Map<String, Object?> m) =>
    Map<String, Object?>.from(jsonDecode(jsonEncode(m)) as Map);
