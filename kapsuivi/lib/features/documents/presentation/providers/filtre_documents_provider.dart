import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/filtre_documents.dart';
import '../../data/repositories/documents_repository.dart';

/// État du filtre de l'écran Documents : le filtre courant, la requête
/// favorite appliquée (s'il y en a une) et le filtre tel qu'il était à
/// l'application de cette requête, pour détecter qu'elle a été modifiée
/// (spec `documents`, R5.5).
class EtatFiltreDocuments {
  const EtatFiltreDocuments({
    this.filtre = const FiltreDocuments(),
    this.requeteUuid,
    this.reference,
  });

  final FiltreDocuments filtre;

  /// `uuid` de la requête favorite appliquée, `null` sinon.
  final String? requeteUuid;

  /// Filtre de la requête au moment où elle a été appliquée ou enregistrée.
  final FiltreDocuments? reference;

  /// Une requête est appliquée et le filtre a été modifié depuis.
  bool get requeteModifiee =>
      requeteUuid != null && reference != null && filtre != reference;
}

/// Filtre courant de l'écran Documents. Gardé **en mémoire** pour toute la
/// session (non `autoDispose`) : changer d'écran, ouvrir un bilan ou verrouiller
/// l'application ne le perd pas. Il n'est **jamais persisté** (R6).
class FiltreDocumentsNotifier extends Notifier<EtatFiltreDocuments> {
  @override
  EtatFiltreDocuments build() => const EtatFiltreDocuments();

  /// Remplace le filtre courant (modification d'un critère). Une requête
  /// appliquée reste mémorisée : elle apparaît alors « modifiée ».
  void definir(FiltreDocuments filtre) {
    state = EtatFiltreDocuments(
      filtre: filtre,
      requeteUuid: state.requeteUuid,
      reference: state.reference,
    );
  }

  /// Modifie le filtre courant à partir de sa valeur actuelle.
  void modifier(FiltreDocuments Function(FiltreDocuments) f) =>
      definir(f(state.filtre));

  /// Applique une requête favorite : son filtre **remplace** le filtre courant.
  void appliquerRequete(String uuid, FiltreDocuments filtre) {
    state = EtatFiltreDocuments(
        filtre: filtre, requeteUuid: uuid, reference: filtre);
  }

  /// Le filtre courant vient d'être enregistré (nouvelle requête, mise à jour
  /// ou remplacement) : il devient la référence de la requête [uuid].
  void marquerEnregistree(String uuid) {
    state = EtatFiltreDocuments(
        filtre: state.filtre, requeteUuid: uuid, reference: state.filtre);
  }

  /// La requête appliquée n'existe plus : le filtre reste, sans requête.
  void oublierRequete(String uuid) {
    if (state.requeteUuid != uuid) return;
    state = EtatFiltreDocuments(filtre: state.filtre);
  }

  /// Efface tous les critères et la requête appliquée ; le tri est conservé.
  void reinitialiser() {
    state = EtatFiltreDocuments(filtre: state.filtre.sansCriteres());
  }
}

final filtreDocumentsProvider =
    NotifierProvider<FiltreDocumentsNotifier, EtatFiltreDocuments>(
        FiltreDocumentsNotifier.new);

/// Documents correspondant au filtre courant, mis à jour en direct.
final documentsProvider = StreamProvider<List<LigneDocument>>((ref) {
  final filtre = ref.watch(filtreDocumentsProvider.select((e) => e.filtre));
  return ref.watch(documentsRepositoryProvider).watch(filtre);
});
