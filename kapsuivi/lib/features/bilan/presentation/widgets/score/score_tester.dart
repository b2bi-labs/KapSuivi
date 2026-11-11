import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../data/models/score_definition.dart';
import 'question_field.dart';

/// Contenu du modal « Tester le score » : le formulaire est rendu tel qu'à la
/// saisie (questions, textes, résultats calculés en direct), avec
/// l'interprétation à la fin. Rien n'est enregistré. Une question non
/// renseignée vaut 0.
///
/// Enveloppe à état local autour de [ScoreFormulaire], que la réalisation d'un
/// bilan utilise aussi (avec une saisie enregistrée au fil de l'eau).
class ScoreTester extends StatefulWidget {
  const ScoreTester({super.key, required this.definition});

  final ScoreDefinition definition;

  @override
  State<ScoreTester> createState() => _ScoreTesterState();
}

class _ScoreTesterState extends State<ScoreTester> {
  final Map<String, Object?> _saisie = {};

  @override
  Widget build(BuildContext context) {
    final def = widget.definition;
    final evaluation = def.evaluer(_saisie);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScoreFormulaire(
          definition: def,
          saisie: _saisie,
          onChanged: (id, v) => setState(() {
            if (v == null) {
              _saisie.remove(id);
            } else {
              _saisie[id] = v;
            }
          }),
          onReinitialiser: () => setState(_saisie.clear),
        ),
        // Interprétation en fin de formulaire, comme à la réalisation.
        const SizedBox(height: 8),
        _Interpretation(definition: def, evaluation: evaluation),
      ],
    );
  }
}

/// Formulaire d'un score : bouton **Réinitialiser**, éléments (questions,
/// textes, groupes repliables sous les titres) et résultats calculés en direct
/// depuis [saisie]. Sans état de saisie propre : les réponses viennent de
/// [saisie] et remontent par [onChanged] (design §10.10).
///
/// [saisie] suit le format de [ScoreDefinition.valeursQuestions] : `double`
/// (mesure), `Set<int>` (cases), `int` (radio). Une réponse effacée remonte
/// `null` (jamais un ensemble vide). L'interprétation n'en fait pas partie :
/// chaque appelant l'affiche à sa façon.
class ScoreFormulaire extends StatefulWidget {
  const ScoreFormulaire({
    super.key,
    required this.definition,
    required this.saisie,
    required this.onChanged,
    required this.onReinitialiser,
  });

  final ScoreDefinition definition;
  final Map<String, Object?> saisie;
  final void Function(String id, Object? valeur) onChanged;
  final VoidCallback onReinitialiser;

  @override
  State<ScoreFormulaire> createState() => _ScoreFormulaireState();
}

class _ScoreFormulaireState extends State<ScoreFormulaire> {
  /// Groupes repliés, désignés par l'index de leur titre (état d'affichage
  /// local, non enregistré).
  final Set<int> _replies = {};

  /// Incrémenté pour reconstruire les champs (vide les saisies de mesure).
  int _generation = 0;

  void _reinitialiser() {
    setState(() => _generation++);
    widget.onReinitialiser();
  }

  void _surChangement(String id, Object? v) =>
      widget.onChanged(id, v == null || (v is Set && v.isEmpty) ? null : v);

  @override
  Widget build(BuildContext context) {
    final def = widget.definition;
    final evaluation = def.evaluer(widget.saisie);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _reinitialiser,
            icon: const Icon(Icons.restart_alt),
            label: const Text('Réinitialiser'),
          ),
        ),
        ..._elements(def, evaluation),
      ],
    );
  }

  static bool _estTitre(SousChampScore s) =>
      s.type == TypeSousChamp.texte && s.styleTexte == StyleTexte.titre;

  Widget _ligne(ScoreDefinition def, int i, EvaluationScore evaluation) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: _element(def.sousChamps[i], i, evaluation),
      );

  /// Éléments du formulaire. Un texte de style **titre** ouvre un groupe
  /// repliable qui couvre les éléments suivants jusqu'au titre suivant, dans
  /// un cadre à fond clair comme le bloc titré du bilan. Les éléments avant le
  /// premier titre, et un titre sans contenu, s'affichent à plat.
  List<Widget> _elements(ScoreDefinition def, EvaluationScore evaluation) {
    final champs = def.sousChamps;
    final widgets = <Widget>[];
    var i = 0;
    while (i < champs.length) {
      if (!_estTitre(champs[i])) {
        widgets.add(_ligne(def, i, evaluation));
        i++;
        continue;
      }
      var fin = i + 1;
      while (fin < champs.length && !_estTitre(champs[fin])) {
        fin++;
      }
      if (fin == i + 1) {
        widgets.add(_ligne(def, i, evaluation)); // titre sans contenu
      } else {
        final titre = i;
        widgets.add(GroupeRepliableScore(
          titre: champs[titre],
          replie: _replies.contains(titre),
          nombre: fin - i - 1,
          onBasculer: () => setState(() =>
              _replies.contains(titre) ? _replies.remove(titre) : _replies.add(titre)),
          enfants: [
            for (var k = i + 1; k < fin; k++) _ligne(def, k, evaluation),
          ],
        ));
      }
      i = fin;
    }
    return widgets;
  }

  Widget _element(SousChampScore s, int i, EvaluationScore evaluation) {
    if (s.type.estResultat) {
      return QuestionField(
        key: ValueKey('$_generation-$i'),
        element: s,
        resultat: evaluation.resultats[s.id],
        // Un résultat n'est pas saisi : rendu non interactif mais à jour.
        onChanged: (_) {},
      );
    }
    return QuestionField(
      key: ValueKey('$_generation-$i'),
      element: s,
      valeur: widget.saisie[s.id],
      onChanged:
          s.type.estQuestion ? (v) => _surChangement(s.id, v) : null,
    );
  }
}
/// Groupe **repliable** d'un formulaire de score : en-tête (chevron + titre, au
/// style de l'en-tête d'un bloc titré du bilan) et [enfants] dans un cadre à
/// fond clair, comme `_ContenuBloc` de l'éditeur de modèle.
///
/// Replié, le contenu reste **monté mais masqué** : les saisies et les champs
/// de mesure conservent leur état.
class GroupeRepliableScore extends StatelessWidget {
  const GroupeRepliableScore({
    super.key,
    required this.titre,
    required this.replie,
    required this.nombre,
    required this.onBasculer,
    required this.enfants,
  });

  final SousChampScore titre;
  final bool replie;

  /// Nombre d'éléments du groupe (affiché une fois replié).
  final int nombre;
  final VoidCallback onBasculer;
  final List<Widget> enfants;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 8, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: replie ? 'Déplier' : 'Replier',
                visualDensity: VisualDensity.compact,
                icon: Icon(replie ? Icons.chevron_right : Icons.expand_more,
                    color: AppColors.primary),
                onPressed: onBasculer,
              ),
              Expanded(
                child: Text(titre.libelle.isEmpty ? 'Sans titre' : titre.libelle,
                    style: styleTitreScore(context, titre)),
              ),
              if (replie)
                Text('$nombre élément${nombre > 1 ? 's' : ''}',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
            ],
          ),
          Visibility(
            visible: !replie,
            maintainState: true,
            child: Padding(
              padding: const EdgeInsets.only(left: 18, top: 2),
              // Fond porté par un Material : les contrôles d'option peignent
              // leur ink dessus (même principe que le bloc titré du bilan).
              child: Material(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.cardDark
                    : AppColors.cardLight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: enfants,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bandeau d'interprétation : texte + couleur retenus (et valeur interprétée en
/// mode simple), ou absence d'interprétation, et erreurs éventuelles.
class _Interpretation extends StatelessWidget {
  const _Interpretation({required this.definition, required this.evaluation});

  final ScoreDefinition definition;
  final EvaluationScore evaluation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final interp = definition.interpretation;
    final aucuneRegle = interp.mode == ModeInterpretation.simple
        ? interp.plages.isEmpty
        : interp.regles.isEmpty;

    final couleur = evaluation.couleur != null
        ? Color(evaluation.couleur!)
        : AppColors.primary;

    final String texte;
    if (evaluation.estInterprete) {
      texte = evaluation.texte!;
    } else if (aucuneRegle) {
      texte = 'Aucune interprétation définie';
    } else {
      texte = 'Hors interprétation';
    }

    final rid = definition.resultatInterprete;
    final valeur = evaluation.valeurInterpretee != null && rid != null
        ? definition.resultatParId(rid)!.formater(evaluation.valeurInterpretee!)
        : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: couleur.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Interprétation',
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: Colors.grey.shade600)),
          const SizedBox(height: 4),
          Row(
            children: [
              if (valeur != null) ...[
                Text(valeur,
                    style: theme.textTheme.headlineSmall?.copyWith(
                        color: couleur, fontWeight: FontWeight.w700)),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: Text(
                  texte,
                  style: theme.textTheme.titleMedium?.copyWith(
                      color: evaluation.estInterprete
                          ? couleur
                          : theme.hintColor),
                ),
              ),
            ],
          ),
          for (final e in evaluation.erreurs)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(e,
                  style: const TextStyle(color: AppColors.error, fontSize: 13)),
            ),
        ],
      ),
    );
  }
}
