# ⚠️ À FAIRE EN LOCAL (Kiro IDE) — note temporaire

> **Note temporaire.** Du code a été écrit sur **Kiro Web**, où Flutter n'est pas
> disponible : il n'a **pas été compilé ni testé**. À la **prochaine session
> locale**, avant tout autre travail, l'agent DOIT rappeler à l'utilisateur
> d'exécuter les étapes ci-dessous (ou les exécuter avec son accord), corriger
> les erreurs éventuelles, puis **supprimer ce fichier** (et le commiter sur
> `develop`) une fois tout au vert.

## Étapes (dans `kapsuivi/`)

1. `git pull` sur `develop`.
2. Régénérer le code Drift (nouvelle colonne `templates.favori`, `schemaVersion` 3) :
   ```
   flutter pub run build_runner build --delete-conflicting-outputs
   ```
3. `flutter analyze` → doit être propre.
4. `flutter test` → tous les tests doivent passer, dont les nouveaux :
   `test/template_definition_test.dart`, `test/template_repository_test.dart`,
   `test/fond_body_chart_repository_test.dart`.
5. Commiter `app_database.g.dart` régénéré + corrections éventuelles.
6. **Supprimer ce fichier** `.kiro/steering/a-faire-en-local.md` et commiter.

## Code concerné (tâche #6, étape 6.1)

- `lib/features/bilan/data/models/template.dart` (colonne `favori`)
- `lib/core/database/app_database.dart` (`schemaVersion` 3 + migration)
- `lib/features/bilan/data/models/template_definition.dart` (nouveau, Dart pur)
- `lib/features/bilan/data/repositories/template_repository.dart` (nouveau)
- `lib/features/bilan/data/repositories/fond_body_chart_repository.dart`
  (comptage de références + suppression physique)
