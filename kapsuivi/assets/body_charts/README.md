# Fonds de body chart prédéfinis

Emplacement des **fonds prédéfinis** livrés avec l'application (R5.1, design §9.3).

Ce sont des **schémas génériques** (silhouettes corps face/dos, articulations…),
**sans aucune donnée patient**, donc **non chiffrés**.

## Statut

Infrastructure prête, **aucune image livrée pour l'instant** (option retenue en
tâche #4). Pour ajouter des fonds prédéfinis :

1. Déposer les images (PNG/SVG rasterisé) dans ce dossier.
2. Déclarer `assets/body_charts/` dans `pubspec.yaml` (section `flutter: assets:`).
3. Les enregistrer au démarrage comme lignes `fonds_body_chart` avec
   `origine = 'predefini'` et `imagePath` pointant vers l'asset (seeding).

Tant qu'aucune image n'est présente, ne PAS déclarer ce dossier dans `pubspec`
(Flutter échoue sur un dossier d'assets vide).
