import 'package:flutter/material.dart';
import '../../../data/models/annotation_body_chart.dart';
import '../../../data/models/template_definition.dart';
import '../../../data/models/valeur_champ.dart';
import '../annotation/annotation_dialog.dart';
import '../modele/body_chart_apercu.dart';
import 'controleur_bilan.dart';

/// Saisie d'un champ **body chart** (R3.39, R3.47, design §10.11) : le fond et
/// son calque dans la page, et le bouton **Annoter** qui ouvre le dialogue.
///
/// Le fond effectif est `valeur.fondUuid ?? champ.fondUuid` ; la valeur ne
/// garde `fondUuid` que s'il diffère du fond du champ. Écriture à la validation
/// du dialogue seulement.
class BodyChartSaisie extends StatelessWidget {
  const BodyChartSaisie({
    super.key,
    required this.controleur,
    required this.champ,
  });

  final ControleurBilan controleur;
  final ChampModele champ;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ValeurChamp?>(
      valueListenable: controleur.valeur(champ.uuid),
      builder: (context, valeur, _) {
        final v = valeur is ValeurBodyChart ? valeur : null;
        final fond = v?.fondUuid ?? champ.fondUuid;
        final annotation = AnnotationBodyChart.fromJson(v?.annotation) ??
            const AnnotationBodyChart();
        return BodyChartApercu(
          champ: champ,
          fondUuid: fond,
          annotation: annotation,
          annoterActif: fond != null,
          onAnnoter: () => _annoter(context, fond, annotation),
        );
      },
    );
  }

  Future<void> _annoter(BuildContext context, String? fond,
      AnnotationBodyChart annotation) async {
    final r = await annoterBodyChart(context,
        fondUuid: fond, annotation: annotation);
    if (r == null) return;
    controleur.ecrire(
      champ.uuid,
      ValeurBodyChart(
        // Surcharge du fond seulement s'il diffère de celui du champ.
        fondUuid: r.fondUuid == champ.fondUuid ? null : r.fondUuid,
        annotation: r.annotation.estVide ? null : r.annotation.toJson(),
      ),
    );
  }
}
