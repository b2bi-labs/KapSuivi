import 'package:flutter/services.dart';

/// Insertion de texte pour l'**aide à la saisie rapide** d'un champ texte :
/// où le texte va, et quand une espace est ajoutée automatiquement.

/// Ponctuations qui ne prennent **pas** d'espace avant elles. Les `: ; ! ?`
/// n'y figurent pas : en français, une espace les précède.
const String _sansEspaceAvant = '.,)]}…\'’';

/// Caractères après lesquels on n'ajoute pas d'espace (parenthèse ouvrante,
/// apostrophe).
const String _sansEspaceApres = '([{\'’';

bool _estBlanc(String c) => c.trim().isEmpty;

/// Faut-il une espace entre [avant] (texte qui précède le point d'insertion) et
/// [ajout] (texte inséré) ? Non s'il n'y a rien avant ou rien à ajouter, si l'un
/// des deux côtés est déjà un blanc (espace, saut de ligne), si [avant] finit
/// par une ouvrante ou une apostrophe, ou si [ajout] commence par une
/// ponctuation sans espace avant (`.` `,` `)` …).
bool espaceNecessaire(String avant, String ajout) {
  if (avant.isEmpty || ajout.isEmpty) return false;
  final dernier = avant[avant.length - 1];
  final premier = ajout[0];
  if (_estBlanc(dernier) || _estBlanc(premier)) return false;
  if (_sansEspaceApres.contains(dernier)) return false;
  if (_sansEspaceAvant.contains(premier)) return false;
  return true;
}

/// Résultat d'une insertion : nouveau texte et position du curseur (à la fin
/// du texte inséré).
typedef ResultatInsertion = ({String texte, int curseur});

/// Insère [ajout] dans [valeur] à l'endroit du curseur (la sélection est
/// remplacée ; sans curseur, en fin de texte), avec une espace avant si
/// [espaceNecessaire].
ResultatInsertion insererTexte(TextEditingValue valeur, String ajout) {
  final texte = valeur.text;
  final sel = valeur.selection;
  var debut = sel.isValid ? sel.start : texte.length;
  var fin = sel.isValid ? sel.end : texte.length;
  debut = debut.clamp(0, texte.length);
  fin = fin.clamp(debut, texte.length);
  final avant = texte.substring(0, debut);
  final suite = texte.substring(fin);
  final espace = espaceNecessaire(avant, ajout) ? ' ' : '';
  // Inséré en plein texte : une espace évite de coller le mot suivant. Le
  // curseur reste à la fin du texte inséré, avant cette espace.
  final espaceSuite = espaceNecessaire(ajout, suite) ? ' ' : '';
  return (
    texte: avant + espace + ajout + espaceSuite + suite,
    curseur: debut + espace.length + ajout.length,
  );
}

/// Après une insertion par bouton, ajoute l'espace manquante si la saisie
/// reprend **au clavier** juste à la suite (sauf ponctuation sans espace
/// avant). Armé par [armer] avec la position du curseur ; la première
/// modification suivante le désarme, qu'elle soit ou non suivie d'une espace.
class EspaceApresInsertion extends TextInputFormatter {
  int? _position;

  /// Arme le formateur : la prochaine frappe à [position] reçoit son espace.
  void armer(int position) => _position = position;

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue ancien, TextEditingValue nouveau) {
    final p = _position;
    if (p == null) return nouveau;
    // Écho sans changement (le système renvoie la valeur reçue) : on attend.
    if (ancien == nouveau) return nouveau;
    _position = null;

    final avant = ancien.text;
    final apres = nouveau.text;
    final sel = ancien.selection;
    if (!sel.isCollapsed || sel.baseOffset != p) return nouveau;
    final longueur = apres.length - avant.length;
    if (longueur <= 0 || p > avant.length) return nouveau;
    // Insertion pure à la position armée : le reste du texte est inchangé.
    if (apres.substring(0, p) != avant.substring(0, p) ||
        apres.substring(p + longueur) != avant.substring(p)) {
      return nouveau;
    }
    final ajout = apres.substring(p, p + longueur);
    if (!espaceNecessaire(avant.substring(0, p), ajout)) return nouveau;

    int decaler(int o) => o >= p ? o + 1 : o;
    final s = nouveau.selection;
    final c = nouveau.composing;
    return TextEditingValue(
      text: '${apres.substring(0, p)} ${apres.substring(p)}',
      selection: s.isValid
          ? TextSelection(
              baseOffset: decaler(s.baseOffset),
              extentOffset: decaler(s.extentOffset),
              affinity: s.affinity)
          : s,
      composing: c.isValid
          ? TextRange(start: decaler(c.start), end: decaler(c.end))
          : c,
    );
  }
}
