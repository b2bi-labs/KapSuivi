import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/echelle_definition.dart' show couleurLisible;
import '../models/saisie_score.dart';
import '../models/score_definition.dart';
import '../models/valeur_champ.dart';

const _primaire = PdfColor.fromInt(0xFF005F73);
const _gris = PdfColors.grey600;

/// Annexe d'un score pour l'export PDF (option « Exporter le détail des scores
/// en annexe ») : le formulaire du score tel qu'il a été réalisé, dans la mise
/// en page de la réalisation (éléments dans l'ordre, un texte de style titre
/// ouvrant un groupe, options cochées, résultats), puis l'interprétation
/// et le commentaire.
///
/// Données figées : [score] est la définition **figée** de la lignée et
/// [valeur] la valeur stockée du bilan (saisie, résultats, interprétation).
/// L'annexe commence sur une **nouvelle page**.
List<pw.Widget> construireAnnexeScore({
  required int numero,
  required String titre,
  required ScoreDefinition score,
  required ValeurScore valeur,
  bool garder = true,
}) {
  final saisie = saisieDepuisJson(score, valeur.saisie);
  final widgets = <pw.Widget>[
    pw.NewPage(),
    pw.Text('Annexe $numero',
        style: pw.TextStyle(
            fontSize: 16, fontWeight: pw.FontWeight.bold, color: _primaire)),
    if (titre.trim().isNotEmpty)
      pw.Text(titre.trim(),
          style: const pw.TextStyle(fontSize: 11, color: _gris)),
    pw.SizedBox(height: 6),
    pw.Divider(color: PdfColors.grey400, height: 1),
    pw.SizedBox(height: 6),
    ..._elements(score, saisie, valeur, garder),
  ];

  final interpretation = _interpretation(score, valeur);
  if (interpretation != null) {
    widgets
      ..add(pw.SizedBox(height: 10))
      // Le cadre ne se coupe jamais entre deux pages.
      ..add(_entier(interpretation, garder));
  }
  final commentaire = valeur.commentaire.trim();
  if (commentaire.isNotEmpty) {
    widgets
      ..add(pw.SizedBox(height: 8))
      // Titre et texte ensemble (un commentaire très long peut se couper).
      ..add(_entier(
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              pw.Text('Commentaire',
                  style: const pw.TextStyle(fontSize: 9, color: _gris)),
              pw.Text(commentaire,
                  style: pw.TextStyle(
                      fontSize: 10, fontStyle: pw.FontStyle.italic)),
            ],
          ),
          garder && commentaire.length <= 1200));
  }
  return widgets;
}

/// Garde [w] sur une seule page (déplacé en entier sur la page suivante s'il
/// ne tient pas) ; sans effet si [garder] est faux. Un décor (cadre) autour
/// d'une colonne se couperait sinon entre deux pages, cadre vide en bas.
pw.Widget _entier(pw.Widget w, bool garder) =>
    garder ? pw.Inseparable(child: w) : w;

// ── Éléments ────────────────────────────────────────────────────────────────

bool _estTitre(SousChampScore s) =>
    s.type == TypeSousChamp.texte && s.styleTexte == StyleTexte.titre;

/// Un titre ouvre un groupe qui couvre les éléments suivants jusqu'au titre
/// suivant (sans fond ni bordure) ; avant le premier titre et pour un titre sans
/// contenu, les éléments sont à plat (comme `ScoreFormulaire`).
List<pw.Widget> _elements(ScoreDefinition score, Map<String, Object?> saisie,
    ValeurScore valeur, bool garder) {
  final champs = score.sousChamps;
  final widgets = <pw.Widget>[];
  var i = 0;
  while (i < champs.length) {
    if (!_estTitre(champs[i])) {
      widgets.add(_ligne(champs[i], score, saisie, valeur, garder));
      i++;
      continue;
    }
    var fin = i + 1;
    while (fin < champs.length && !_estTitre(champs[fin])) {
      fin++;
    }
    if (fin == i + 1) {
      widgets.add(_ligne(champs[i], score, saisie, valeur, garder)); // titre seul
    } else {
      // Le groupe est une colonne simple, sans fond ni bordure : MultiPage ne
      // coupe entre deux pages que les colonnes, tableaux… ; un bloc encadré
      // plus haut qu'une page lèverait PdfTooBigPageException. Les éléments
      // sont seulement légèrement décalés sous leur titre.
      // Le titre est gardé avec le premier élément (jamais de titre seul en
      // bas de page) ; chaque question reste entière.
      pw.Widget item(int k) => pw.Padding(
            padding: const pw.EdgeInsets.only(left: 8),
            child: _ligne(champs[k], score, saisie, valeur, garder),
          );
      widgets.add(pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          _entier(
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  pw.SizedBox(height: 6),
                  _titreGroupe(champs[i]),
                  pw.SizedBox(height: 3),
                  item(i + 1),
                ],
              ),
              garder),
          for (var k = i + 2; k < fin; k++) item(k),
          pw.SizedBox(height: 4),
        ],
      ));
    }
    i = fin;
  }
  return widgets;
}

pw.Widget _titreGroupe(SousChampScore s) => pw.Text(
      s.libelle.isEmpty ? 'Sans titre' : s.libelle,
      style: pw.TextStyle(
          fontSize: 11, fontWeight: pw.FontWeight.bold, color: _primaire),
    );

pw.Widget _ligne(SousChampScore s, ScoreDefinition score,
    Map<String, Object?> saisie, ValeurScore valeur, bool garder) {
  final contenu = switch (s.type) {
    TypeSousChamp.texte => _texte(s),
    TypeSousChamp.mesure => _mesure(s, saisie[s.id]),
    TypeSousChamp.cases => _cases(s, saisie[s.id]),
    TypeSousChamp.radio => _radio(s, saisie[s.id]),
    TypeSousChamp.resultat => _resultat(s, valeur.resultats[s.id]),
  };
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 4),
    // Une question (libellé + options) ne se coupe pas entre deux pages.
    child: _entier(contenu, garder),
  );
}

pw.Widget _texte(SousChampScore s) {
  if (_estTitre(s)) return _titreGroupe(s);
  return pw.Text(
    s.libelle,
    style: pw.TextStyle(
      fontSize: 10,
      fontWeight: s.gras ? pw.FontWeight.bold : null,
      fontStyle: s.italique ? pw.FontStyle.italic : null,
    ),
  );
}

pw.Widget _libelle(String texte) => pw.Text(texte,
    style: pw.TextStyle(
        fontSize: 10,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.grey800));

pw.Widget _mesure(SousChampScore s, Object? v) {
  final unite = (s.unite ?? '').trim();
  final texte = v is num
      ? '${formatNombre(v.toDouble())}${unite.isEmpty ? '' : ' $unite'}'
      : '—';
  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(child: _libelle(s.libelle)),
      pw.SizedBox(width: 8),
      pw.Text(texte,
          style: pw.TextStyle(
              fontSize: 10,
              fontWeight: v is num ? pw.FontWeight.bold : null,
              color: v is num ? PdfColors.black : _gris)),
    ],
  );
}

pw.Widget _cases(SousChampScore s, Object? v) {
  final coches = v is Set ? v.cast<int>() : const <int>{};
  return _options(s, (i) => coches.contains(i), rond: false);
}

pw.Widget _radio(SousChampScore s, Object? v) =>
    _options(s, (i) => v is int && v == i, rond: true);

/// Options d'une question : une ligne par option (marque + libellé + valeur
/// discrète à droite) ; en mode compact, les options sont côte à côte.
pw.Widget _options(SousChampScore s, bool Function(int) choisie,
    {required bool rond}) {
  if (s.compact) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Expanded(child: _libelle(s.libelle)),
        pw.SizedBox(width: 8),
        pw.Wrap(spacing: 4, runSpacing: 3, children: [
          for (var i = 0; i < s.options.length; i++)
            pw.Container(
              padding:
                  const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: pw.BoxDecoration(
                color: choisie(i) ? _primaire : null,
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(
                    color: choisie(i) ? _primaire : PdfColors.grey500,
                    width: 0.6),
              ),
              child: pw.Text(s.options[i].libelle,
                  style: pw.TextStyle(
                      fontSize: 9,
                      color: choisie(i) ? PdfColors.white : PdfColors.black)),
            ),
        ]),
      ],
    );
  }
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      _libelle(s.libelle),
      pw.SizedBox(height: 2),
      for (var i = 0; i < s.options.length; i++)
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
          child: pw.Row(
            children: [
              _marque(choisie(i), rond: rond),
              pw.Expanded(
                child: pw.Text(s.options[i].libelle,
                    style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight:
                            choisie(i) ? pw.FontWeight.bold : null)),
              ),
              pw.Text(formatNombre(s.options[i].valeur),
                  style: const pw.TextStyle(fontSize: 9, color: _gris)),
            ],
          ),
        ),
    ],
  );
}

/// Case ou rond, plein quand l'option est choisie (dessiné : la police
/// embarquée n'a pas les symboles ☐ ☑).
pw.Widget _marque(bool coche, {required bool rond}) => pw.Container(
      width: 9,
      height: 9,
      margin: const pw.EdgeInsets.only(right: 6),
      decoration: pw.BoxDecoration(
        shape: rond ? pw.BoxShape.circle : pw.BoxShape.rectangle,
        color: coche ? _primaire : null,
        border: pw.Border.all(
            color: coche ? _primaire : PdfColors.grey600, width: 0.8),
      ),
    );

pw.Widget _resultat(SousChampScore s, double? v) {
  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.center,
    children: [
      pw.Expanded(child: _libelle(s.libelle.isEmpty ? s.id : s.libelle)),
      pw.SizedBox(width: 8),
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: pw.BoxDecoration(
          borderRadius: pw.BorderRadius.circular(6),
          border: pw.Border.all(color: PdfColors.grey500, width: 0.6),
        ),
        child: pw.Text(v == null ? '—' : s.formater(v),
            style:
                pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
      ),
    ],
  );
}

// ── Interprétation ──────────────────────────────────────────────────────────

/// Bandeau d'interprétation retenue (texte, couleur, et valeur interprétée en
/// mode simple) ; null si le bilan n'en porte aucune.
pw.Widget? _interpretation(ScoreDefinition score, ValeurScore valeur) {
  final interp = valeur.interpretation;
  if (interp == null || interp.texte.trim().isEmpty) return null;

  final couleur = interp.couleur == null
      ? _primaire
      : PdfColor.fromInt(couleurLisible(interp.couleur!, 0xFFFFFFFF));

  // Mode simple : valeur interprétée, lue dans les résultats stockés.
  String? valeurTexte;
  final rid = score.resultatInterprete;
  final v = rid == null ? null : valeur.resultats[rid];
  if (score.interpretation.mode == ModeInterpretation.simple &&
      rid != null &&
      v != null) {
    valeurTexte = score.resultatParId(rid)?.formater(v);
  }

  return pw.Container(
    width: double.infinity,
    padding: const pw.EdgeInsets.fromLTRB(10, 6, 10, 8),
    decoration: pw.BoxDecoration(
      borderRadius: pw.BorderRadius.circular(8),
      border: pw.Border.all(color: couleur, width: 0.8),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Interprétation',
            style: const pw.TextStyle(fontSize: 9, color: _gris)),
        pw.SizedBox(height: 2),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            if (valeurTexte != null) ...[
              pw.Text(valeurTexte,
                  style: pw.TextStyle(
                      fontSize: 15,
                      fontWeight: pw.FontWeight.bold,
                      color: couleur)),
              pw.SizedBox(width: 12),
            ],
            pw.Expanded(
              child: pw.Text(interp.texte.trim(),
                  style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      color: couleur)),
            ),
          ],
        ),
      ],
    ),
  );
}
