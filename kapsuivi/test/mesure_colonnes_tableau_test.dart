// Mesure (min, pref) des colonnes d'un tableau (tâche 6.6f, R2.42b, R2.42d,
// design §9.6.2). Les polices de test (Ahem) rendent les largeurs de texte
// prévisibles, mais les assertions restent relatives aux constantes de
// MesureColonnes pour ne pas figer des valeurs « à valider à l'usage ».
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/bilan/data/models/template_definition.dart';
import 'package:kapsuivi/features/bilan/presentation/widgets/modele/mesure_colonnes_tableau.dart';

void main() {
  final theme = ThemeData().textTheme;
  var n = 0;
  String id() => 'e${++n}';

  ChampModele champ(TypeChamp type, [Map<String, Object?>? params]) =>
      ChampModele.nouveau(type, genererId: id, params: params);

  TexteModele texte(String contenu, {bool gras = false}) =>
      TexteModele(uuid: id(), contenu: contenu, gras: gras);

  /// Tableau à une ligne dont chaque colonne contient [contenus] (null = vide).
  TableauModele tableau(List<ElementModele?> contenus) {
    var t = TableauModele.nouveau(
        genererId: id, nbLignes: 1, nbColonnes: contenus.length);
    for (var c = 0; c < contenus.length; c++) {
      t = t.avecCase(0, c, contenus[c]);
    }
    return t;
  }

  List<({double min, double pref})> mesurer(TableauModele t,
          {TextScaler scaler = TextScaler.noScaling}) =>
      MesureColonnes.mesurer(t, textTheme: theme, textScaler: scaler);

  const rc = MesureColonnes.remplissageCase;

  test('case vide : plancher seul', () {
    final m = mesurer(tableau([null]));
    expect(m.single, (min: MesureColonnes.plancher, pref: MesureColonnes.plancher));
  });

  test('valeurs par type de champ, remplissage de case inclus', () {
    final m = mesurer(tableau([
      champ(TypeChamp.mesure),
      champ(TypeChamp.texteCourt),
      champ(TypeChamp.echelle),
    ]));
    expect(m[0].min, MesureColonnes.mesure.min + rc);
    expect(m[0].pref, MesureColonnes.mesure.pref + rc);
    expect(m[1].min, MesureColonnes.texteCourt.min + rc);
    expect(m[1].pref, MesureColonnes.texteCourt.pref + rc);
    expect(m[2].min, MesureColonnes.echelle.min + rc);
    expect(m[2].pref, MesureColonnes.echelle.pref + rc);
  });

  test('invariants : plancher ≤ min ≤ pref ≤ max(plafond, min)', () {
    final t = tableau([
      texte('Court'),
      texte('x ' * 400),
      champ(TypeChamp.choixUnique, {
        'compact': true,
        'options': [
          {'libelle': 'Gauche'},
          {'libelle': 'Droite'},
          {'libelle': 'Les-deux-cotes'},
        ],
      }),
      champ(TypeChamp.listeDeroulante, {
        'options': [
          {'libelle': 'o' * 200},
        ],
      }),
    ]);
    for (final c in mesurer(t)) {
      expect(c.min, greaterThanOrEqualTo(MesureColonnes.plancher));
      expect(c.pref, greaterThanOrEqualTo(c.min));
      expect(c.pref, lessThanOrEqualTo(
          c.min > MesureColonnes.plafond ? c.min : MesureColonnes.plafond));
    }
  });

  test('texte long : préférée plafonnée, minimale = plus long mot', () {
    final long = mesurer(tableau([texte('mot ' * 200)])).single;
    expect(long.pref, MesureColonnes.plafond);
    // Un seul mot court : minimale proche du plancher, pas du texte entier.
    expect(long.min, lessThan(MesureColonnes.plafond));
  });

  test('texte fixe en gras plus large que le même texte normal', () {
    // Mesure sur le style réel (gras) : jamais plus étroit.
    final normal = mesurer(tableau([texte('Flexion active')])).single;
    final gras = mesurer(tableau([texte('Flexion active', gras: true)])).single;
    expect(gras.pref, greaterThanOrEqualTo(normal.pref));
  });

  test('choix compact : le bouton segmenté ne se replie pas (min = pref)', () {
    final compact = mesurer(tableau([
      champ(TypeChamp.choixUnique, {
        'compact': true,
        'options': [
          {'libelle': 'Gauche'},
          {'libelle': 'Droite'},
        ],
      }),
    ])).single;
    expect(compact.min, compact.pref);
    expect(compact.min, greaterThan(MesureColonnes.plancher));
  });

  test('choix à options : minimale = plus long mot, préférée = option entière',
      () {
    final m = mesurer(tableau([
      champ(TypeChamp.choixMultiple, {
        'options': [
          {'libelle': 'Douleur à la marche prolongée'},
          {'libelle': 'Gêne'},
        ],
      }),
    ])).single;
    expect(m.pref, greaterThan(m.min));
  });

  test('précision d\'un choix : compte comme un texte court', () {
    final sans = mesurer(tableau([
      champ(TypeChamp.choixUnique, {
        'options': [
          {'libelle': 'A'},
          {'libelle': 'B'},
        ],
      }),
    ])).single;
    final avec = mesurer(tableau([
      champ(TypeChamp.choixUnique, {
        'precision': true,
        'options': [
          {'libelle': 'A'},
          {'libelle': 'B'},
        ],
      }),
    ])).single;
    expect(avec.min, MesureColonnes.texteCourt.min + rc);
    expect(avec.pref, MesureColonnes.texteCourt.pref + rc);
    expect(avec.min, greaterThan(sans.min));
  });

  test('une colonne prend le maximum de ses cases, vides ignorées', () {
    var t = TableauModele.nouveau(genererId: id, nbLignes: 3, nbColonnes: 1);
    t = t
        .avecCase(0, 0, champ(TypeChamp.mesure))
        .avecCase(2, 0, champ(TypeChamp.echelle));
    final m = mesurer(t).single;
    expect(m.min, MesureColonnes.echelle.min + rc);
    expect(m.pref, MesureColonnes.echelle.pref + rc);
  });

  test('l\'échelle de texte du système élargit la mesure (R2.42d)', () {
    final t = tableau([texte('Flexion active')]);
    final normal = mesurer(t).single;
    final grand = mesurer(t, scaler: const TextScaler.linear(2)).single;
    expect(grand.min, greaterThan(normal.min));
    expect(grand.pref, greaterThanOrEqualTo(normal.pref));
  });

  test('la mesure est déterministe : mêmes entrées, mêmes largeurs', () {
    final t = tableau([champ(TypeChamp.texteCourt), texte('Consigne')]);
    expect(mesurer(t), mesurer(t));
  });
}
