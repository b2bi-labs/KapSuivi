import 'package:flutter/material.dart';
import '../../../../../core/orthographe/champ_orthographe.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_form_modal.dart';
import '../../../data/models/definition_champ.dart';
import '../../../data/models/saisie_score.dart';
import '../../../data/models/score_definition.dart';
import '../../../data/models/valeur_champ.dart';
import '../modele/score_apercu.dart' show ScoreResume;
import '../score/score_tester.dart' show ScoreFormulaire;
import 'champ_texte_saisie.dart';
import 'controleur_bilan.dart';

/// Saisie d'un champ **score** à la réalisation (R3.31, R3.54, design §10.10).
///
/// - La définition lue est toujours celle **figée** de la lignée
///   ([DefinitionChamp.scoreFige]), jamais la librairie. Absente : « Score
///   indisponible », rien n'est saisissable.
/// - **Page** : bouton **Réaliser**, résultats **stockés** (« — » tant que non
///   réalisé), interprétation modifiable (crayon, « Rétablir la proposition »),
///   puis commentaire libre.
/// - **Dialogue Réaliser** : chaque réponse est écrite au fil de l'eau ; pas de
///   Valider ni d'Annuler.
class ScoreSaisie extends StatelessWidget {
  const ScoreSaisie({
    super.key,
    required this.controleur,
    required this.definition,
  });

  final ControleurBilan controleur;
  final DefinitionChamp definition;

  String get _uuid => definition.ligneeUuid;

  @override
  Widget build(BuildContext context) {
    final score = definition.scoreFige;
    if (score == null) {
      return const _Indisponible();
    }
    return ValueListenableBuilder<ValeurChamp?>(
      valueListenable: controleur.valeur(_uuid),
      builder: (context, valeur, _) {
        final v = valeur is ValeurScore ? valeur : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => _realiser(context, score),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Réaliser'),
              ),
            ),
            const SizedBox(height: 8),
            ScoreResume(
              definition: score,
              valeursStockees: v?.resultats ?? const {},
              afficherInterpretation: false,
            ),
            const SizedBox(height: 8),
            _BandeauInterpretation(
              definition: score,
              valeur: v,
              onModifier: v == null ? null : () => _modifier(context, v),
              onRetablir: v?.interpretation?.modifiee == true
                  ? () => _retablir(score, v!)
                  : null,
            ),
            const SizedBox(height: 8),
            ZoneTexteLiee(
              key: ValueKey('commentaire-$_uuid'),
              valeur: v?.commentaire ?? '',
              minLignes: 2,
              maxLignes: 4,
              decoration: const InputDecoration(
                  labelText: 'Commentaire', isDense: true),
              onChanged: (t) => _ecrireCommentaire(score, t),
            ),
          ],
        );
      },
    );
  }

  ValeurScore? get _courante {
    final v = controleur.valeurActuelle(_uuid);
    return v is ValeurScore ? v : null;
  }

  // ── Écritures ─────────────────────────────────────────────────────────────

  /// Enregistre une saisie : résultats et interprétation sont recalculés ici,
  /// une seule fois, puis stockés (la page ne recalcule jamais).
  void _ecrireSaisie(ScoreDefinition score, Map<String, Object?> saisie,
      {UrgenceEcriture urgence = UrgenceEcriture.discret}) {
    controleur.ecrire(
      _uuid,
      valeurScoreDepuisSaisie(score, saisie, precedent: _courante),
      urgence: urgence,
    );
  }

  void _ecrireCommentaire(ScoreDefinition score, String texte) {
    final c = _courante;
    controleur.ecrire(
      _uuid,
      ValeurScore(
        saisie: c?.saisie ?? const {},
        resultats: c?.resultats ?? const {},
        interpretation: c?.interpretation,
        commentaire: texte,
      ),
      urgence: UrgenceEcriture.frappe,
    );
  }

  void _retablir(ScoreDefinition score, ValeurScore v) {
    controleur.ecrire(
      _uuid,
      ValeurScore(
        saisie: v.saisie,
        resultats: v.resultats,
        interpretation: propositionInterpretation(score, v),
        commentaire: v.commentaire,
      ),
    );
  }

  Future<void> _modifier(BuildContext context, ValeurScore v) async {
    final texte = await showAppFormModal<String>(
      context: context,
      title: 'Interprétation',
      body: (_) => _FormInterpretation(initial: v.interpretation?.texte ?? ''),
    );
    if (texte == null) return;
    final c = _courante ?? v;
    controleur.ecrire(
      _uuid,
      ValeurScore(
        saisie: c.saisie,
        resultats: c.resultats,
        // La couleur de la proposition est conservée (R3.54).
        interpretation: InterpretationRealisee(
          texte: texte,
          couleur: c.interpretation?.couleur,
          modifiee: true,
        ),
        commentaire: c.commentaire,
      ),
    );
  }

  Future<void> _realiser(BuildContext context, ScoreDefinition score) {
    return showAppFormModal<void>(
      context: context,
      title: definition.libelle.isEmpty ? 'Score' : definition.libelle,
      maxWidth: 720,
      body: (ctx) => ValueListenableBuilder<ValeurChamp?>(
        valueListenable: controleur.valeur(_uuid),
        builder: (context, valeur, _) {
          final v = valeur is ValeurScore ? valeur : null;
          final saisie = saisieDepuisJson(score, v?.saisie ?? const {});
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScoreFormulaire(
                definition: score,
                saisie: saisie,
                onChanged: (id, valeur) {
                  final nouvelle = {...saisie};
                  if (valeur == null) {
                    nouvelle.remove(id);
                  } else {
                    nouvelle[id] = valeur;
                  }
                  _ecrireSaisie(score, nouvelle,
                      urgence: valeur is double
                          ? UrgenceEcriture.frappe
                          : UrgenceEcriture.discret);
                },
                onReinitialiser: () => _ecrireSaisie(score, const {}),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Fermer'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Interprétation retenue (texte et couleur) avec ses actions.
class _BandeauInterpretation extends StatelessWidget {
  const _BandeauInterpretation({
    required this.definition,
    required this.valeur,
    required this.onModifier,
    required this.onRetablir,
  });

  final ScoreDefinition definition;
  final ValeurScore? valeur;
  final VoidCallback? onModifier;
  final VoidCallback? onRetablir;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final interp = valeur?.interpretation;
    final realise = valeur != null && valeur!.saisie.isNotEmpty;
    final i = definition.interpretation;
    final aucuneRegle = i.mode == ModeInterpretation.simple
        ? i.plages.isEmpty
        : i.regles.isEmpty;

    final couleur =
        interp?.couleur != null ? Color(interp!.couleur!) : AppColors.primary;
    final String texte;
    if (interp != null) {
      texte = interp.texte.isEmpty ? '—' : interp.texte;
    } else if (!realise) {
      texte = 'À réaliser';
    } else if (aucuneRegle) {
      texte = 'Aucune interprétation définie';
    } else {
      texte = 'Hors interprétation';
    }

    // Mode simple : valeur interprétée, lue dans les résultats stockés.
    final rid = definition.resultatInterprete;
    final v = rid == null ? null : valeur?.resultats[rid];
    final valeurTexte = i.mode == ModeInterpretation.simple &&
            interp != null &&
            v != null
        ? definition.resultatParId(rid!)!.formater(v)
        : null;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: interp == null ? 0.03 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: couleur.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Interprétation',
                    style: theme.textTheme.labelMedium
                        ?.copyWith(color: Colors.grey.shade600)),
              ),
              if (onModifier != null)
                IconButton(
                  tooltip: 'Modifier l\'interprétation',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  onPressed: onModifier,
                ),
            ],
          ),
          Row(
            children: [
              if (valeurTexte != null) ...[
                Text(valeurTexte,
                    style: theme.textTheme.headlineSmall?.copyWith(
                        color: couleur, fontWeight: FontWeight.w700)),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: Text(
                  texte,
                  style: theme.textTheme.titleMedium?.copyWith(
                      color: interp != null ? couleur : theme.hintColor),
                ),
              ),
            ],
          ),
          if (onRetablir != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onRetablir,
                icon: const Icon(Icons.restore, size: 18),
                label: const Text('Rétablir la proposition'),
              ),
            ),
        ],
      ),
    );
  }
}

/// Formulaire du texte d'interprétation (modal).
class _FormInterpretation extends StatefulWidget {
  const _FormInterpretation({required this.initial});

  final String initial;

  @override
  State<_FormInterpretation> createState() => _FormInterpretationState();
}

class _FormInterpretationState extends State<_FormInterpretation> {
  late final ControleurOrthographe _texte =
      ControleurOrthographe(text: widget.initial);

  @override
  void dispose() {
    _texte.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChampOrthographe(
          child: TextField(
            controller: _texte,
            autofocus: true,
            minLines: 2,
            maxLines: 5,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            contextMenuBuilder: menuContextuelOrthographe,
            decoration: const InputDecoration(labelText: 'Interprétation'),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => Navigator.pop(context, _texte.text.trim()),
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}

class _Indisponible extends StatelessWidget {
  const _Indisponible();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: const Row(
        children: [
          Icon(Icons.error_outline, color: AppColors.error, size: 20),
          SizedBox(width: 8),
          Text('Score indisponible', style: TextStyle(color: AppColors.error)),
        ],
      ),
    );
  }
}
