import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapsuivi/features/bilan/data/models/statut_bilan.dart';
import 'package:kapsuivi/features/documents/data/models/filtre_documents.dart';
import 'package:kapsuivi/features/documents/presentation/providers/filtre_documents_provider.dart';

void main() {
  late ProviderContainer c;
  FiltreDocuments filtre() => c.read(filtreDocumentsProvider).filtre;
  FiltreDocumentsNotifier notifier() =>
      c.read(filtreDocumentsProvider.notifier);

  setUp(() {
    c = ProviderContainer();
    // Garde le provider vivant, comme l'écran.
    c.listen(filtreDocumentsProvider, (_, __) {});
  });
  tearDown(() => c.dispose());

  test('état initial : aucun critère, aucune requête', () {
    final e = c.read(filtreDocumentsProvider);
    expect(e.filtre.estVide, isTrue);
    expect(e.requeteUuid, isNull);
    expect(e.requeteModifiee, isFalse);
  });

  test('appliquer une requête remplace le filtre, puis la modifier la marque',
      () {
    notifier().modifier((f) => f.copyWith(nom: 'ancien'));
    const demande = FiltreDocuments(
        statuts: {StatutBilan.aEnvoyer}, etatTraitement: EtatTraitement.actif);
    notifier().appliquerRequete('r1', demande);

    expect(filtre(), demande);
    expect(c.read(filtreDocumentsProvider).requeteUuid, 'r1');
    expect(c.read(filtreDocumentsProvider).requeteModifiee, isFalse);

    notifier().modifier((f) => f.copyWith(nom: 'épaule'));
    expect(c.read(filtreDocumentsProvider).requeteModifiee, isTrue);
    expect(c.read(filtreDocumentsProvider).requeteUuid, 'r1');

    // Revenir au filtre d'origine retire la mention « modifiée ».
    notifier().definir(demande);
    expect(c.read(filtreDocumentsProvider).requeteModifiee, isFalse);
  });

  test('mettre à jour la requête : le filtre courant devient la référence', () {
    notifier().appliquerRequete('r1', const FiltreDocuments());
    notifier().modifier((f) => f.copyWith(nom: 'x'));
    expect(c.read(filtreDocumentsProvider).requeteModifiee, isTrue);
    notifier().marquerEnregistree('r1');
    expect(c.read(filtreDocumentsProvider).requeteModifiee, isFalse);
    expect(filtre().nom, 'x');
  });

  test('requête supprimée : le filtre reste, sans requête', () {
    notifier().appliquerRequete(
        'r1', const FiltreDocuments(statuts: {StatutBilan.aJour}));
    notifier().oublierRequete('autre');
    expect(c.read(filtreDocumentsProvider).requeteUuid, 'r1');
    notifier().oublierRequete('r1');
    expect(c.read(filtreDocumentsProvider).requeteUuid, isNull);
    expect(filtre().statuts, {StatutBilan.aJour});
  });

  test('réinitialiser : critères et requête effacés, tri conservé', () {
    notifier().appliquerRequete(
        'r1',
        const FiltreDocuments(
            statuts: {StatutBilan.aJour},
            tri: TriDocuments.titre,
            ordreInverse: true));
    notifier().reinitialiser();
    final e = c.read(filtreDocumentsProvider);
    expect(e.filtre.estVide, isTrue);
    expect(e.requeteUuid, isNull);
    expect(e.filtre.tri, TriDocuments.titre);
    expect(e.filtre.ordreInverse, isTrue);
  });
}
