import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/bilan/data/models/statut_bilan.dart';
import 'package:kapsuivi/features/documents/data/models/filtre_documents.dart';
import 'package:kapsuivi/features/documents/data/models/type_document.dart';

void main() {
  test('filtre vide : aucun critère, tri par date décroissante', () {
    const f = FiltreDocuments();
    expect(f.estVide, isTrue);
    expect(f.nombreCriteresActifs, 0);
    expect(f.decroissant, isTrue);
    expect(f.copyWith(ordreInverse: true).decroissant, isFalse);
    expect(f.copyWith(tri: TriDocuments.titre).decroissant, isFalse);
    expect(
        f.copyWith(tri: TriDocuments.titre, ordreInverse: true).decroissant,
        isTrue);
  });

  test('aller-retour JSON complet', () {
    final f = FiltreDocuments(
      types: {TypeDocument.bilan},
      statuts: {StatutBilan.aEnvoyer, StatutBilan.aFinaliser},
      tagsDocument: {'t1', 't2'},
      modeTagsDocument: ModeTags.tous,
      nom: 'épaule',
      periode: PeriodeDate(debut: DateTime(2026, 1, 2), fin: DateTime(2026, 3, 4)),
      etatTraitement: EtatTraitement.actif,
      tagsTraitement: {'x'},
      sansTagTraitement: false,
      tri: TriDocuments.patient,
      ordreInverse: true,
    );
    final relu = FiltreDocuments.decode(f.encode());
    expect(relu, f);
    expect(relu.hashCode, f.hashCode);
  });

  test('période relative conservée relative', () {
    const f = FiltreDocuments(
        periode: PeriodeDate(relatif: PeriodeRelative.plusDe30Jours));
    expect(FiltreDocuments.decode(f.encode()).periode?.relatif,
        PeriodeRelative.plusDe30Jours);
  });

  test('JSON invalide ou absent : filtre vide, sans exception', () {
    expect(FiltreDocuments.decode(null), const FiltreDocuments());
    expect(FiltreDocuments.decode(''), const FiltreDocuments());
    expect(FiltreDocuments.decode('pas du json'), const FiltreDocuments());
    expect(FiltreDocuments.decode('[1,2]'), const FiltreDocuments());
  });

  test('clés et valeurs inconnues ignorées, énumérations en repli', () {
    final f = FiltreDocuments.decode('''{
      "version": 99, "futur": true,
      "types": ["bilan", "ordonnance"],
      "statuts": ["a_envoyer", "inconnu"],
      "etatTraitement": "bizarre", "tri": "xx", "modeTagsDocument": "?",
      "nom": 12, "tagsDocument": ["a", 3]
    }''');
    expect(f.types, {TypeDocument.bilan});
    expect(f.statuts, {StatutBilan.aEnvoyer});
    expect(f.etatTraitement, EtatTraitement.tous);
    expect(f.tri, TriDocuments.date);
    expect(f.modeTagsDocument, ModeTags.auMoinsUn);
    expect(f.nom, '');
    expect(f.tagsDocument, {'a'});
  });

  test('nombre de critères : un par famille, le tri exclu', () {
    final f = FiltreDocuments(
      statuts: {StatutBilan.aEnvoyer},
      tagsDocument: {'a', 'b'},
      nom: '  ',
      etatTraitement: EtatTraitement.cloture,
      sansTagTraitement: true,
      tri: TriDocuments.titre,
    );
    expect(f.nombreCriteresActifs, 4);
    expect(f.sansCriteres().tri, TriDocuments.titre);
    expect(f.sansCriteres().estVide, isTrue);
  });

  group('PeriodeDate.resoudre', () {
    final maintenant = DateTime(2026, 12, 5, 14, 30);

    test('plus de 7 et de 30 jours : fin incluse, pas de début', () {
      final sept = const PeriodeDate(relatif: PeriodeRelative.plusDe7Jours);
      expect(sept.bornes(maintenant), (debut: null, fin: DateTime(2026, 11, 28)));
      final r7 = sept.resoudre(maintenant);
      expect(r7.debut, isNull);
      expect(r7.finExclue, DateTime(2026, 11, 29));

      final trente = const PeriodeDate(relatif: PeriodeRelative.plusDe30Jours);
      expect(trente.bornes(maintenant).fin, DateTime(2026, 11, 5));
      expect(trente.resoudre(maintenant).finExclue, DateTime(2026, 11, 6));
    });

    test('anciens codes de période : ignorés sans erreur', () {
      final f = FiltreDocuments.decode(
          '{"periode": {"relatif": "30j"}, "nom": "x"}');
      expect(f.periode, isNull);
      expect(f.nom, 'x');
    });
    test('bornes absolues : fin incluse (exclue au jour suivant)', () {
      final r = PeriodeDate(debut: DateTime(2026, 1, 2, 9), fin: DateTime(2026, 1, 31))
          .resoudre(maintenant);
      expect(r.debut, DateTime(2026, 1, 2));
      expect(r.finExclue, DateTime(2026, 2, 1));
    });

    test('le relatif prime sur les bornes', () {
      final r = PeriodeDate(
        debut: DateTime(2020),
        relatif: PeriodeRelative.plusDe7Jours,
      ).resoudre(maintenant);
      expect(r.debut, isNull);
      expect(r.finExclue, DateTime(2026, 11, 29));
    });
  });
}
