# Plan d'implémentation — Module Documents

Légende : `[ ]` à faire. Les tâches se font dans l'ordre. Chacune est livrable seule.
Règles transverses : toute table est sync-ready ; tout changement de schéma incrémente
`versionSchema` avec migration testée (`.kiro/steering/evolution-donnees.md`) ; modaux via
`showAppFormModal` ; messages via `showAppSnackBar`.

- [x] **D1. Modèle de filtre (Dart pur)**
  - `TypeDocument`, `ModeTags`, `EtatTraitement`, `TriDocuments`, `PeriodeDate`, `FiltreDocuments` (`copyWith`, `==`, `estVide`, `nombreCriteresActifs`, `encode` / `decode` version 1).
  - Tests unitaires : aller-retour JSON, JSON invalide → filtre vide, clé inconnue ignorée, énumération inconnue → défaut, période relative résolue à une date donnée. _(R3, R5.9, R7.5)_

- [x] **D2. Table `requetes_documents` et migration schéma 8**
  - Table Drift sync-ready (`uuid`, `nom`, `filtre`, `dateCreation`, `dateMiseAJour`), enregistrée dans `AppDatabase`, `versionSchema` = 8, étape `from < 8` (création de la table + index après `EXPLAIN QUERY PLAN`).
  - Régénérer : `flutter pub run build_runner build --delete-conflicting-outputs`.
  - Test de migration depuis un schéma 7 avec données (bilans, tags, liens) : données intactes, table vide, `PRAGMA foreign_key_check` propre. Vérifier la restauration d'un `.ksbak` de schéma 7. _(R7.2, R7.4, R7.7)_

- [x] **D3. `RequeteDocumentRepository`**
  - `watchAll`, `creer`, `remplacer`, `renommer`, `supprimer` ; providers Riverpod ; `dateMiseAJour` à chaque écriture.
  - Tests : CRUD, tri alphabétique sans accents, doublon de nom toléré en base.

- [x] **D4. `DocumentsRepository` (requête filtrée)**
  - `LigneDocument` (bilan, patient, traitement, tags) ; requête SQL dynamique (statut, date, état du traitement, tags de bilan et de traitement en « au moins un » / « tous » / « sans tag ») ; filtre **Nom** en Dart (`TextUtils.correspond`) ; tri ; stream `.watch()`.
  - Chargement groupé des tags de bilan ; ignorer les tags supprimés.
  - Tests sur base en mémoire : chaque critère seul, combinaisons ET, bornes de date incluses, bilans d'un patient archivé inclus, cascade (traitement supprimé). Mesure sur ≥ 5 000 bilans. _(R2, R3, R8.3)_

- [x] **D5. État du filtre (`filtreDocumentsProvider`)**
  - Filtre courant, requête appliquée, détection « modifiée », réinitialisation, `documentsProvider` dérivé. Non `autoDispose`.
  - Tests du notifier : appliquer, modifier, réinitialiser, mise à jour d'une requête. _(R5.5, R6)_

- [x] **D6. Entrée de navigation et écran squelette**
  - Item « Documents » dans `app_shell.dart` (index, icônes, `_selectedIndex`, rail maison avec Base Bilan et Paramètres en bas), route `/documents` dans le `ShellRoute` via `AppRoutes.documents`, écran avec `CorpsSansAppBar` / AppBar smartphone, état vide. _(R1)_

- [x] **D7. Liste des documents**
  - `LigneDocument` (carte), liste paresseuse, compteur, tri, ouverture du bilan, état vide et `AucunResultat` avec « Réinitialiser les filtres », conservation du défilement au retour. _(R2)_

- [x] **D8. Filtrage : champ Nom, panneau de critères, puces**
  - `AppSearchField` anti-rebondi, bouton « Filtres » avec pastille, panneau latéral (≥ 1100 px) ou modal, sections Document / Traitement, puces retirables. _(R3, R4)_

- [x] **D9. Requêtes favorites**
  - Menu étoile, application en deux clics, enregistrement (modal de nom, remplacement en cas de doublon), renommage, suppression confirmée, « Mettre à jour », indication « modifiée », tags supprimés signalés. Pas de raccourci intégré. _(R5)_

- [x] **D10. Finition et vérification**
  - Libellés sémantiques, essais sur tablette (portrait et paysage), smartphone et Windows ; `flutter analyze` ; `flutter test`.
  - Vérifier : verrouillage puis déverrouillage conserve le filtre ; changement de statut dans un bilan ouvert se reflète à la liste au retour. _(R6, R8)_

- [x] **D11. Documentation et dette**
  - `sync-ready.md` : ajouter la table `requetes_documents` (sync-ready) et la **dette D14** (suppression physique d'une requête).
  - `structure.md` : arborescence `features/documents/`, `schemaVersion` 8, modèle « Requêtes de documents ».
  - `product.md` : fonctionnalité « Documents » (Implémenté) et position dans la navigation.
  - `design.md` (steering) : item de navigation et conventions propres à l'écran si besoin.


## Écarts constatés à l'implémentation

- **Gestion des requêtes** : le menu Favoris contient « Gérer les requêtes… », qui ouvre un modal (renommer, supprimer). Un « ⋮ » par ligne dans un MenuAnchor aurait imbriqué deux zones cliquables.
- **Index** : EXPLAIN non nécessaire ; quatre index simples ajoutés à la migration (idx_bilans_traitement, idx_traitements_patient, idx_bilan_tag_liens_tag, idx_traitement_tag_liens_tag). Mesure : 6 000 bilans filtrés par tags, statut et titre en moins de 2 s (test documents_repository_test).
- **Test existant adapté** : schema_v7_export_pdf_test crée désormais trois tables minimales que la migration 8 indexe.
- **Restant** : essai sur tablette, smartphone et Windows (D10).
