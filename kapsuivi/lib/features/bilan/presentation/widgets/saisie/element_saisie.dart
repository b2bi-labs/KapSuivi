import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/agencement_bilan.dart';
import '../../../data/models/definition_champ.dart';
import '../../../data/models/template_definition.dart';
import '../disposition/disposition_bloc.dart';
import '../disposition/disposition_colonnes.dart';
import '../disposition/disposition_tableau.dart';
import '../modele/champ_apercu.dart' show TexteApercu;
import 'champ_saisie.dart';
import 'controleur_bilan.dart';
import 'entete_element.dart';

/// Modèle de tableau reconstruit depuis l'agencement : mêmes largeurs de
/// colonnes que dans l'éditeur (R2.42c, design §10.7). Une case est un champ
/// (sans libellé) ou un texte fixe ; une case dont la lignée est introuvable
/// reste vide.
TableauModele tableauEnModele(
  TableauBilan t,
  DefinitionChamp? Function(String ligneeUuid) definition,
) {
  return TableauModele(
    uuid: t.uuid,
    titre: t.titre,
    cases: [
      for (final ligne in t.cases)
        <ElementModele?>[
          for (final c in ligne)
            switch (c) {
              ChampBilan() => definition(c.ligneeUuid)?.champ,
              TexteBilan() => texteEnModele(c),
              _ => null,
            },
        ],
    ],
  );
}

/// Texte fixe d'un bilan, sous la forme attendue par [TexteApercu].
TexteModele texteEnModele(TexteBilan t) => TexteModele(
      uuid: t.uuid,
      contenu: t.contenu,
      gras: t.gras,
      italique: t.italique,
      invisiblePdf: t.invisiblePdf,
    );

/// Bloc colonnes sous la forme attendue par [DispositionColonnes] (qui ne lit
/// que le nombre de colonnes et le titre).
ColonnesModele colonnesEnModele(ColonnesBilan c) => ColonnesModele(
      uuid: c.uuid,
      titre: c.titre,
      colonnes: [for (final _ in c.colonnes) const <ElementModele>[]],
    );

/// Un élément de l'agencement à la **réalisation** (design §10.7–§10.9) :
/// aiguillage vers la saisie du champ, le texte fixe, le bloc, le tableau ou
/// les colonnes, avec les attributs ([BarreAttributs]) et la sélection.
///
/// - **Sélection** : un `PointerDown` sélectionne l'élément (le plus profond
///   l'emporte, voir [ControleurBilan.selectionner]) ; un champ qui reçoit le
///   clavier se sélectionne aussi.
/// - **Désactivé** : le contenu n'est pas construit (replié et grisé), les
///   valeurs sont conservées.
/// - **En case** ([enCase]) : rendu compact, sans libellé ni attribut ; la
///   sélection et le survol sont ceux du tableau ([selectionUuid]).
class ElementSaisie extends StatefulWidget {
  const ElementSaisie({
    super.key,
    required this.controleur,
    required this.element,
    this.enCase = false,
    this.selectionUuid,
  });

  final ControleurBilan controleur;
  final ElementBilan element;
  final bool enCase;

  /// Élément à sélectionner quand le clavier entre dans un champ en case (le
  /// tableau).
  final String? selectionUuid;

  @override
  State<ElementSaisie> createState() => _ElementSaisieState();
}

class _ElementSaisieState extends State<ElementSaisie> {
  final ValueNotifier<bool> _survol = ValueNotifier(false);

  // Modèle de tableau mémorisé : il est mesuré par `DispositionTableau`, qui
  // se fie à son identité pour ne pas re-mesurer à chaque reconstruction.
  TableauBilan? _tableauSource;
  TableauModele? _tableauModele;

  ControleurBilan get _c => widget.controleur;

  @override
  void dispose() {
    _survol.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.element;
    if (widget.enCase) return _case(e);
    if (e is ColonnesBilan) return _colonnes(e);

    final contenu = switch (e) {
      ChampBilan() => _champ(e),
      TexteBilan() => _texte(e),
      BlocBilan() => _bloc(e),
      TableauBilan() => _tableau(e),
      ColonnesBilan() => const SizedBox.shrink(),
    };
    return MouseRegion(
      onEnter: (_) => _survol.value = true,
      onExit: (_) => _survol.value = false,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (ev) => _c.selectionner(e.uuid, pointeur: ev.pointer),
        child: Padding(
          padding: EdgeInsets.symmetric(
              vertical: 2, horizontal: e is BlocBilan ? 0 : 4),
          child: contenu,
        ),
      ),
    );
  }

  BarreAttributs _barre(ElementBilan e) =>
      BarreAttributs(controleur: _c, element: e, survol: _survol);

  // ── Champ ─────────────────────────────────────────────────────────────────

  Widget _champ(ChampBilan e) {
    final d = _c.definition(e.ligneeUuid);
    final entete = EnteteElement(
      controleur: _c,
      element: e,
      survol: _survol,
      libelle: d == null || d.libelle.isEmpty
          ? (d == null ? 'Champ introuvable' : d.type.libelle)
          : d.libelle,
    );
    // Lignée absente ou champ désactivé : libellé seul, contenu non construit.
    if (d == null || e.desactive) return entete;

    final portesLibelle = ChampSaisie.portesLibelle(d);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (f) {
        if (f) _c.selectionner(e.uuid);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!portesLibelle) entete,
          ChampSaisie(
            controleur: _c,
            definition: d,
            suffixeLibelle: portesLibelle ? _barre(e) : null,
          ),
        ],
      ),
    );
  }

  // ── Texte fixe ────────────────────────────────────────────────────────────

  Widget _texte(TexteBilan e) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TexteApercu(texte: texteEnModele(e)),
          ),
        ),
        const SizedBox(width: 6),
        _barre(e),
      ],
    );
  }

  // ── Bloc titré ────────────────────────────────────────────────────────────

  Widget _bloc(BlocBilan b) {
    return Opacity(
      opacity: b.desactive ? 0.45 : 1,
      // Le repli est porté par le contrôleur (état partagé) : le bouton « Tout
      // replier » de la section agit sur tous les blocs.
      child: ValueListenableBuilder<Set<String>>(
        valueListenable: _c.repliees,
        builder: (context, repliees, _) => DispositionBloc(
          titre: b.titre,
          suffixe: _barre(b),
          // Un bloc désactivé reste replié : son contenu n'est pas construit.
          replie: b.desactive || repliees.contains(b.uuid),
          onBasculerRepli: () {
            if (!b.desactive) _c.basculerRepli(b.uuid);
          },
          nbElements: b.elements.length,
          enfants: [
            for (final el in b.elements)
              ElementSaisie(
                  key: ValueKey(el.uuid), controleur: _c, element: el),
          ],
          vide: Padding(
            padding: const EdgeInsets.all(8),
            child: Text('Bloc vide',
                style: TextStyle(color: Colors.grey.shade500)),
          ),
        ),
      ),
    );
  }

  // ── Tableau ───────────────────────────────────────────────────────────────

  Widget _tableau(TableauBilan t) {
    if (t.desactive) {
      return Opacity(
        opacity: 0.45,
        child: Row(
          children: [
            if (t.titre.isNotEmpty)
              Flexible(
                child: Text(t.titre,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary, fontWeight: FontWeight.w600)),
              ),
            if (t.titre.isNotEmpty) const SizedBox(width: 8),
            _barre(t),
          ],
        ),
      );
    }
    if (!identical(_tableauSource, t)) {
      _tableauSource = t;
      _tableauModele = tableauEnModele(t, _c.definition);
    }
    return DispositionTableau(
      tableau: _tableauModele!,
      suffixe: _barre(t),
      cellule: (context, ligne, colonne) {
        final cellule = t.cases[ligne][colonne];
        if (cellule == null) return const SizedBox(height: 44);
        // 10 px de chaque côté : le remplissage supposé par la mesure des
        // colonnes (MesureColonnes), identique à celui de l'éditeur.
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: ElementSaisie(
            key: ValueKey(cellule.uuid),
            controleur: _c,
            element: cellule,
            enCase: true,
            selectionUuid: t.uuid,
          ),
        );
      },
    );
  }

  // ── Colonnes ──────────────────────────────────────────────────────────────

  Widget _colonnes(ColonnesBilan col) {
    // Désactivé (titre obligatoire) : titre et bouton de réactivation seuls, le
    // contenu n'est pas construit (valeurs conservées), comme un tableau.
    final contenu = col.desactive && col.avecTitre
        ? Opacity(
            opacity: 0.45,
            child: Row(
              children: [
                Flexible(
                  child: Text(col.titre,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 8),
                _barre(col),
              ],
            ),
          )
        : DispositionColonnes(
            colonnes: colonnesEnModele(col),
            suffixe: col.avecTitre ? _barre(col) : null,
            colonne: (context, i) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final el in col.colonnes[i])
                  ElementSaisie(
                      key: ValueKey(el.uuid), controleur: _c, element: el),
              ],
            ),
          );
    final padded = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: contenu,
    );
    // Sans titre : mise en page pure, ni survol ni sélection propres.
    if (!col.avecTitre) return padded;
    return MouseRegion(
      onEnter: (_) => _survol.value = true,
      onExit: (_) => _survol.value = false,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (ev) => _c.selectionner(col.uuid, pointeur: ev.pointer),
        child: padded,
      ),
    );
  }

  // ── Case de tableau ───────────────────────────────────────────────────────

  Widget _case(ElementBilan e) {
    final contenu = switch (e) {
      ChampBilan() => _champEnCase(e),
      TexteBilan() => TexteApercu(texte: texteEnModele(e)),
      _ => const SizedBox.shrink(),
    };
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (f) {
        if (f) _c.selectionner(widget.selectionUuid);
      },
      child: contenu,
    );
  }

  Widget _champEnCase(ChampBilan e) {
    final d = _c.definition(e.ligneeUuid);
    if (d == null) {
      return Text('Champ introuvable',
          style: TextStyle(color: Colors.grey.shade500, fontSize: 12));
    }
    return ChampSaisie(controleur: _c, definition: d, enCase: true);
  }
}
