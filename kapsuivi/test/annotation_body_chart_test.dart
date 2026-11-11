// Modèle du calque d'annotation d'un body chart (tâche 7.6, design §10.11).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/bilan/data/models/annotation_body_chart.dart';

void main() {
  const trait = TraitAnnotation(
      couleur: 0xFFF44336, taille: 1, points: [0.1, 0.1, 0.5, 0.5]);
  const tampon = TamponAnnotation(
      couleur: 0xFF2196F3,
      taille: 2,
      forme: FormeTampon.flecheBasMiroir,
      x: 0.8,
      y: 0.2);

  test('aller-retour JSON sans perte', () {
    const a = AnnotationBodyChart([trait, tampon]);
    final relu = AnnotationBodyChart.fromJson(
        jsonDecode(jsonEncode(a.toJson())) as Map<String, dynamic>)!;
    expect(jsonEncode(relu.toJson()), jsonEncode(a.toJson()));
    expect(relu.objets, hasLength(2));
    expect((relu.objets[1] as TamponAnnotation).forme,
        FormeTampon.flecheBasMiroir);
  });

  test('lecture tolérante : objets invalides ignorés, document illisible nul',
      () {
    final a = AnnotationBodyChart.fromJson({
      'version': 1,
      'objets': [
        {'type': 'inconnu'},
        {'type': 'trait', 'couleur': 1, 'taille': 9, 'points': [0.1]},
        {'type': 'trait', 'couleur': 1, 'taille': 9, 'points': [0.1, 2, 0.3]},
        {'type': 'tampon', 'couleur': 1, 'forme': 'rond', 'x': 0.5, 'y': 0.5},
        {'type': 'tampon', 'couleur': 1, 'forme': 'bizarre', 'x': 0, 'y': 0},
        'n\'importe quoi',
      ],
    })!;
    expect(a.objets, hasLength(2));
    final t = a.objets.first as TraitAnnotation;
    expect(t.taille, 2); // borné
    expect(t.points, [0.1, 1.0]); // valeur hors bornes ramenée, impaire tronquée
    expect(AnnotationBodyChart.fromJson('x'), isNull);
    expect(AnnotationBodyChart.fromJson({'objets': 3}), isNull);
  });

  test('ajouter / retirer / vider sont immuables', () {
    const a = AnnotationBodyChart([trait]);
    final b = a.ajouter(tampon);
    expect(a.objets, hasLength(1));
    expect(b.objets, hasLength(2));
    expect(b.retirer(0).objets.single, tampon);
    expect(b.retirer(9), same(b));
    expect(b.vider().estVide, isTrue);
  });

  test('échantillonnage : un point trop proche est ignoré, arrondi à 4 décimales',
      () {
    var p = AnnotationBodyChart.ajouterPoint(const [], 0.123456, 0.2);
    expect(p, [0.1235, 0.2]);
    p = AnnotationBodyChart.ajouterPoint(p, 0.1240, 0.2); // à 0,0005
    expect(p, hasLength(2));
    p = AnnotationBodyChart.ajouterPoint(p, 0.13, 0.2);
    expect(p, hasLength(4));
  });

  test('simplification : points alignés supprimés, extrémités gardées', () {
    final droite = <double>[];
    for (var i = 0; i <= 10; i++) {
      droite..add(i / 10)..add(0.5);
    }
    expect(AnnotationBodyChart.simplifier(droite), [0.0, 0.5, 1.0, 0.5]);
    // Un coude marqué est conservé.
    final coude = [0.0, 0.0, 0.5, 0.0, 0.5, 0.5];
    expect(AnnotationBodyChart.simplifier(coude), coude);
  });

  group('gomme', () {
    const a = AnnotationBodyChart([trait, tampon]);

    int? vise(double x, double y, {double tol = 14}) => a.objetLePlusProche(
        x, y, largeur: 400, hauteur: 400, tolerancePx: tol);

    test('trait visé près de son segment', () {
      expect(vise(0.3, 0.3), 0);
      expect(vise(0.3, 0.32), 0); // 8 px du segment
    });

    test('tampon visé jusqu\'à son bord', () {
      expect(vise(0.8, 0.2), 1);
      expect(vise(0.8, 0.26), 1); // dans le rayon (8 % de 400 / 2 = 16 px)
    });

    test('rien dans la tolérance : null ; tolérance réduite par le zoom', () {
      expect(vise(0.9, 0.9), isNull);
      expect(vise(0.3, 0.36), isNull); // 24 px du segment
      // Zoom ×4 : 14 px écran = 3,5 px du fond.
      expect(vise(0.3, 0.32, tol: 14 / 4), isNull);
    });
  });
}
