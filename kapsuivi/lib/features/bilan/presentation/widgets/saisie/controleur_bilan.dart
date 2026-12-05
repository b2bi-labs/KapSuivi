import 'dart:async';

import 'package:flutter/foundation.dart';
import '../../../data/models/agencement_bilan.dart';
import '../../../data/models/definition_champ.dart';
import '../../../data/models/statut_bilan.dart';
import '../../../data/models/template_definition.dart' show Attribut;
import '../../../data/models/valeur_champ.dart';
import '../../../data/repositories/bilan_repository.dart';

/// Délai avant écriture selon la nature de la modification (design §10.6).
enum UrgenceEcriture {
  /// Saisie de texte, mesure, précision, commentaire, titre : **600 ms**.
  frappe,

  /// Choix, curseur, bascule, tampon : **150 ms**.
  discret,
}

/// État de l'enregistrement automatique (indicateur de l'AppBar).
enum EtatEnregistrement {
  /// Tout est écrit.
  aJour,

  /// Des modifications attendent leur délai ou une écriture en cours.
  enCours,

  /// La dernière écriture a échoué ; les modifications restent en attente.
  echec,
}

/// Contrôleur de l'écran d'un bilan réalisé (design §10.6) : porte tout l'état
/// en mémoire et **enregistre au fil de l'eau** (R7.12), sans bouton
/// Sauvegarder.
///
/// - **Lecture par champ** : [valeur] renvoie un [ValueListenable] propre à la
///   lignée ; chaque champ s'abonne à sa seule valeur, donc une frappe ne
///   reconstruit pas la page. [notifyListeners] est réservé aux changements
///   structurels (attributs, ordre des sections, titre, date, statut, section
///   active, état d'enregistrement).
/// - **Écriture** : [ecrire] met à jour le notificateur tout de suite, puis
///   inscrit la lignée dans la file d'attente. Délais : [delaiFrappe] (600 ms)
///   et [delaiDiscret] (150 ms), injectables pour les tests.
/// - **File** : une seule écriture en cours (chaîne de `Future`) ; dernière
///   valeur gagnante par lignée. Un lot = **une transaction**
///   ([BilanRepository.appliquer]).
/// - **[flush]** écrit tout de suite ce qui attend ; appelé au changement de
///   section, aux états `paused` / `inactive` / `hidden`, au retour arrière et
///   au [dispose] (sans attente : le dépôt ne dépend pas du widget).
/// - **Échec** : les modifications restent en attente, [etat] passe à
///   [EtatEnregistrement.echec] ; nouvelle tentative à la modification
///   suivante ou par [reessayer].
class ControleurBilan extends ChangeNotifier {
  ControleurBilan({
    required BilanRepository repository,
    required ChargementBilan charge,
    this.delaiFrappe = const Duration(milliseconds: 600),
    this.delaiDiscret = const Duration(milliseconds: 150),
    DateTime Function()? horloge,
  })  : _repo = repository,
        bilanUuid = charge.bilan.uuid,
        traitementUuid = charge.bilan.traitementUuid,
        _titre = charge.bilan.titre,
        _date = charge.bilan.date,
        _statut = StatutBilan.fromCode(charge.bilan.statut),
        _agencement = charge.agencement,
        _definitions = {...charge.definitions},
        _horloge = horloge ?? DateTime.now {
    for (final e in charge.valeurs.entries) {
      _valeurs[e.key] = ValueNotifier<ValeurChamp?>(e.value);
    }
    final premiere = charge.agencement.sections;
    _sectionActive = premiere.isEmpty ? null : premiere.first.uuid;
  }

  final BilanRepository _repo;
  final DateTime Function() _horloge;
  final Duration delaiFrappe;
  final Duration delaiDiscret;

  final String bilanUuid;

  /// Traitement propriétaire du bilan.
  final String traitementUuid;

  String _titre;
  DateTime _date;
  StatutBilan _statut;
  AgencementBilan _agencement;
  final Map<String, DefinitionChamp> _definitions;
  final Map<String, ValueNotifier<ValeurChamp?>> _valeurs = {};
  String? _sectionActive;

  // ── Lecture ───────────────────────────────────────────────────────────────

  String get titre => _titre;
  DateTime get date => _date;
  StatutBilan get statut => _statut;
  AgencementBilan get agencement => _agencement;

  /// Section affichée (ramenée sur une section existante).
  String? get sectionActive {
    final s = _sectionActive;
    if (s != null && _agencement.section(s) != null) return s;
    return _agencement.sections.isEmpty ? null : _agencement.sections.first.uuid;
  }

  /// Définition de la lignée, ou null (« Champ introuvable »).
  DefinitionChamp? definition(String ligneeUuid) => _definitions[ligneeUuid];

  /// Valeur observable d'une lignée (créée à la demande ; `null` = non
  /// renseigné).
  ValueListenable<ValeurChamp?> valeur(String ligneeUuid) => _notif(ligneeUuid);

  ValueNotifier<ValeurChamp?> _notif(String ligneeUuid) =>
      _valeurs.putIfAbsent(ligneeUuid, () => ValueNotifier<ValeurChamp?>(null));

  /// Valeur courante d'une lignée (lecture ponctuelle).
  ValeurChamp? valeurActuelle(String ligneeUuid) => _valeurs[ligneeUuid]?.value;

  // ── État d'enregistrement ─────────────────────────────────────────────────

  EtatEnregistrement _etat = EtatEnregistrement.aJour;
  EtatEnregistrement get etat => _etat;

  /// Dernière erreur d'écriture (pour un message unique par série d'échecs).
  Object? get derniereErreur => _derniereErreur;
  Object? _derniereErreur;

  // ── File d'écriture ───────────────────────────────────────────────────────

  final Map<String, ValeurChamp?> _valeursEnAttente = {};
  final Map<String, bool> _memoEnAttente = {};
  final Map<String, bool> _suiviEnAttente = {};
  AgencementBilan? _agencementEnAttente;
  String? _titreEnAttente;
  DateTime? _dateEnAttente;
  StatutBilan? _statutEnAttente;

  Timer? _minuteur;
  Future<void> _chaine = Future<void>.value();
  int _ecrituresEnCours = 0;
  bool _libere = false;

  bool get _aDesModificationsEnAttente =>
      _valeursEnAttente.isNotEmpty ||
      _memoEnAttente.isNotEmpty ||
      _suiviEnAttente.isNotEmpty ||
      _agencementEnAttente != null ||
      _titreEnAttente != null ||
      _dateEnAttente != null ||
      _statutEnAttente != null;

  void _planifier(UrgenceEcriture urgence) {
    _minuteur?.cancel();
    final delai =
        urgence == UrgenceEcriture.frappe ? delaiFrappe : delaiDiscret;
    _minuteur = Timer(delai, () => unawaited(flush()));
    // Une nouvelle modification après un échec relance la file (§10.6).
    _definirEtat(EtatEnregistrement.enCours);
  }

  void _definirEtat(EtatEnregistrement e) {
    if (_etat == e || _libere) return;
    _etat = e;
    notifyListeners();
  }

  /// Écrit la valeur d'une lignée : le notificateur change tout de suite,
  /// l'écriture suit après le délai de [urgence]. `null` = effacer.
  void ecrire(String ligneeUuid, ValeurChamp? valeur,
      {UrgenceEcriture urgence = UrgenceEcriture.discret}) {
    final v = valeur == null || valeur.estVide ? null : valeur;
    _notif(ligneeUuid).value = v;
    _valeursEnAttente[ligneeUuid] = v;
    _planifier(urgence);
  }

  /// Écrit tout de suite ce qui attend. Résout quand l'écriture est terminée
  /// (ou a échoué : voir [etat]).
  Future<void> flush() {
    _minuteur?.cancel();
    _minuteur = null;
    if (!_aDesModificationsEnAttente) return _chaine;

    final lot = LotBilan(
      valeurs: {..._valeursEnAttente},
      agencement: _agencementEnAttente,
      memo: {..._memoEnAttente},
      suivi: {..._suiviEnAttente},
      titre: _titreEnAttente,
      date: _dateEnAttente,
      statut: _statutEnAttente,
    );
    _valeursEnAttente.clear();
    _memoEnAttente.clear();
    _suiviEnAttente.clear();
    _agencementEnAttente = null;
    _titreEnAttente = null;
    _dateEnAttente = null;
    _statutEnAttente = null;

    _ecrituresEnCours++;
    _definirEtat(EtatEnregistrement.enCours);
    _chaine = _chaine.then((_) async {
      try {
        await _repo.appliquer(bilanUuid, lot);
        _derniereErreur = null;
        _ecrituresEnCours--;
        if (_ecrituresEnCours == 0 && !_aDesModificationsEnAttente) {
          _definirEtat(EtatEnregistrement.aJour);
        }
      } catch (e) {
        _ecrituresEnCours--;
        _derniereErreur = e;
        _remettreEnAttente(lot);
        _definirEtat(EtatEnregistrement.echec);
      }
    });
    return _chaine;
  }

  /// Après un échec : les éléments du lot repassent en attente, sans écraser
  /// une modification plus récente de la même donnée.
  void _remettreEnAttente(LotBilan lot) {
    for (final e in lot.valeurs.entries) {
      _valeursEnAttente.putIfAbsent(e.key, () => e.value);
    }
    for (final e in lot.memo.entries) {
      _memoEnAttente.putIfAbsent(e.key, () => e.value);
    }
    for (final e in lot.suivi.entries) {
      _suiviEnAttente.putIfAbsent(e.key, () => e.value);
    }
    // L'agencement le plus récent (celui en mémoire) l'emporte toujours.
    if (lot.agencement != null) _agencementEnAttente ??= _agencement;
    _titreEnAttente ??= lot.titre;
    _dateEnAttente ??= lot.date;
    _statutEnAttente ??= lot.statut;
  }

  /// Abandonne ce qui attend d'être écrit (le bilan va être supprimé) et
  /// attend la fin d'une écriture éventuellement déjà partie.
  Future<void> abandonnerEcritures() async {
    _minuteur?.cancel();
    _minuteur = null;
    _valeursEnAttente.clear();
    _memoEnAttente.clear();
    _suiviEnAttente.clear();
    _agencementEnAttente = null;
    _titreEnAttente = null;
    _dateEnAttente = null;
    _statutEnAttente = null;
    await _chaine;
  }

  /// Nouvelle tentative après un échec (bouton « Réessayer »).
  Future<void> reessayer() => flush();

  // ── Méta : titre, date, statut ────────────────────────────────────────────

  /// Titre du bilan (R7.2) ; un titre vide est refusé.
  /// Supprime les fichiers de médias retirés d'une valeur, **seulement s'ils
  /// ne sont plus cités ailleurs** (copies de bilan, design §10.9). Écrit
  /// d'abord ce qui attend : si l'écriture échoue, la base cite encore le
  /// média et le fichier est conservé.
  Future<void> retirerMedias(Iterable<String> ids) async {
    await flush();
    await _repo.supprimerMediasOrphelins(ids);
  }

  void definirTitre(String titre,
      {UrgenceEcriture urgence = UrgenceEcriture.frappe}) {
    final t = titre.trim();
    if (t.isEmpty || t == _titre) return;
    _titre = t;
    _titreEnAttente = t;
    notifyListeners();
    _planifier(urgence);
  }

  /// Date du bilan (R7.3) : antidatage possible, jamais au-delà du jour
  /// courant (R7.21). Les valeurs de suivi suivent par jointure (R7.13).
  void definirDate(DateTime date) {
    final maintenant = _horloge();
    final aujourdhui = DateTime(maintenant.year, maintenant.month, maintenant.day);
    var jour = DateTime(date.year, date.month, date.day);
    if (jour.isAfter(aujourdhui)) jour = aujourdhui;
    if (jour == _date) return;
    _date = jour;
    _dateEnAttente = jour;
    notifyListeners();
    _planifier(UrgenceEcriture.discret);
  }

  /// Statut manuel (R7.5), sans transition automatique.
  void definirStatut(StatutBilan statut) {
    if (statut == _statut) return;
    _statut = statut;
    _statutEnAttente = statut;
    notifyListeners();
    _planifier(UrgenceEcriture.discret);
  }

  // ── Sections ──────────────────────────────────────────────────────────────

  /// Change de section : écrit d'abord ce qui attend (design §10.6).
  void allerA(String sectionUuid) {
    if (_agencement.section(sectionUuid) == null) return;
    unawaited(flush());
    _sectionActive = sectionUuid;
    _selection.value = null;
    notifyListeners();
  }

  // ── Sélection (focus) d'un élément (design §10.8) ─────────────────────────

  final ValueNotifier<String?> _selection = ValueNotifier<String?>(null);
  int? _dernierPointeur;

  /// `uuid` de l'élément sélectionné (un seul à la fois), ou null. Observable à
  /// part : changer de sélection ne reconstruit pas la page.
  ValueListenable<String?> get selection => _selection;

  /// Sélectionne l'élément [uuid] (null = aucun). Avec [pointeur] (identifiant
  /// d'un événement `PointerDown`), un seul appel par événement compte : les
  /// écouteurs reçoivent l'événement du plus profond au plus haut, donc
  /// l'élément le plus profond l'emporte sur ses ancêtres.
  void selectionner(String? uuid, {int? pointeur}) {
    if (pointeur != null) {
      if (_dernierPointeur == pointeur) return;
      _dernierPointeur = pointeur;
    }
    if (_selection.value != uuid) _selection.value = uuid;
  }

  // ── Repli des blocs (état d'affichage, non enregistré) ────────────────────

  final ValueNotifier<Set<String>> _repliees =
      ValueNotifier<Set<String>>(const <String>{});

  /// `uuid` des blocs titrés repliés. Un nouvel ensemble à chaque changement.
  ValueListenable<Set<String>> get repliees => _repliees;

  /// Replie ou déplie le bloc [uuid].
  void basculerRepli(String uuid) {
    final s = {..._repliees.value};
    if (!s.remove(uuid)) s.add(uuid);
    _repliees.value = s;
  }

  /// Blocs titrés **actifs** de [elements], imbriqués compris. Un bloc
  /// désactivé reste replié d'office et sa descendance n'est pas montrée.
  static List<String> blocsRepliables(List<ElementBilan> elements) => [
        for (final e in elements)
          if (e is BlocBilan && !e.desactive) ...[
            e.uuid,
            ...blocsRepliables(e.elements),
          ],
      ];

  /// Replie tous les blocs de [section], ou, s'ils le sont déjà tous, les
  /// déplie tous.
  void toutReplierOuDeplier(SectionBilan section) {
    final blocs = blocsRepliables(section.elements);
    if (blocs.isEmpty) return;
    final tousReplies = blocs.every(_repliees.value.contains);
    _repliees.value = tousReplies
        ? ({..._repliees.value}..removeAll(blocs))
        : {..._repliees.value, ...blocs};
  }

  /// Réordonne les sections (R7.10, R8.3) ; l'ordre est écrit dans l'agencement.
  void deplacerSection(String sectionUuid, int nouvelIndex) {
    final a = _agencement.deplacerSection(sectionUuid, nouvelIndex);
    if (a.encode() == _agencement.encode()) return;
    _changerAgencement(a);
  }

  // ── Attributs (design §10.5) ──────────────────────────────────────────────

  /// Bascule un attribut de l'élément [e] :
  ///  - `desactive` / `invisiblePdf` : écrits dans l'agencement (ce bilan) ;
  ///  - `memo` / `suivi` : écrits dans la **lignée** (tous les bilans du
  ///    traitement qui en descendent). Le mémo d'un **tableau** s'écrit sur la
  ///    lignée de chacune de ses cases-champs.
  void basculerAttribut(ElementBilan e, Attribut a, bool valeur) {
    switch (a) {
      case Attribut.desactive:
      case Attribut.invisiblePdf:
        _changerAgencement(_agencement.avecAttribut(e.uuid, a, valeur));
      case Attribut.memo:
        for (final l in _ligneesDe(e)) {
          _definirMemo(l, valeur);
        }
        notifyListeners();
        _planifier(UrgenceEcriture.discret);
      case Attribut.suivi:
        if (e is ChampBilan) {
          _definirSuivi(e.ligneeUuid, valeur);
          notifyListeners();
          _planifier(UrgenceEcriture.discret);
        }
    }
  }

  /// Valeur courante d'un attribut pour l'élément [e] (boutons bascule).
  bool attribut(ElementBilan e, Attribut a) => switch (a) {
        Attribut.desactive => e.desactive,
        Attribut.invisiblePdf => e.invisiblePdf,
        Attribut.memo => _memoDe(e),
        Attribut.suivi =>
          e is ChampBilan && (_definitions[e.ligneeUuid]?.suivi ?? false),
      };

  /// Mémo d'un champ : celui de sa lignée. Mémo d'un tableau : actif si toutes
  /// ses cases-champs sont mémo (faux s'il n'en a aucune).
  bool _memoDe(ElementBilan e) {
    final lignees = _ligneesDe(e);
    if (lignees.isEmpty) return false;
    return lignees.every((l) => _definitions[l]?.memo ?? false);
  }

  /// Lignées portées par l'élément : la sienne pour un champ, celles de ses
  /// cases-champs pour un tableau.
  List<String> _ligneesDe(ElementBilan e) => switch (e) {
        ChampBilan c => [c.ligneeUuid],
        TableauBilan t => [
            for (final ligne in t.cases)
              for (final c in ligne)
                if (c is ChampBilan) c.ligneeUuid,
          ],
        _ => const [],
      };

  void _definirMemo(String lignee, bool valeur) {
    final d = _definitions[lignee];
    if (d == null) return;
    _definitions[lignee] = d.copyWith(memo: valeur);
    _memoEnAttente[lignee] = valeur;
  }

  void _definirSuivi(String lignee, bool valeur) {
    final d = _definitions[lignee];
    if (d == null) return;
    _definitions[lignee] = d.copyWith(suivi: valeur);
    _suiviEnAttente[lignee] = valeur;
  }

  void _changerAgencement(AgencementBilan a) {
    _agencement = a;
    _agencementEnAttente = a;
    notifyListeners();
    _planifier(UrgenceEcriture.discret);
  }

  // ── Cycle de vie ──────────────────────────────────────────────────────────

  @override
  void dispose() {
    // Écriture sans attente : le dépôt ne dépend pas du widget.
    _minuteur?.cancel();
    if (_aDesModificationsEnAttente) unawaited(flush());
    _libere = true;
    for (final n in _valeurs.values) {
      n.dispose();
    }
    _selection.dispose();
    _repliees.dispose();
    super.dispose();
  }
}
