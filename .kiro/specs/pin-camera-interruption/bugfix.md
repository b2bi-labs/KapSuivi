# Bugfix Requirements Document

## Introduction

Le code PIN était demandé systématiquement dès que l'application passait en arrière-plan. Or `ImagePicker.pickImage(source: ImageSource.camera)` (ou `gallery`) fait temporairement passer l'app en arrière-plan (état `paused`). Le verrouillage immédiat fermait alors la session, et au retour de la caméra l'utilisateur était redirigé vers l'écran de verrouillage PIN, interrompant le flux de capture (ex. changement d'avatar patient).

## Bug Analysis

### Current Behavior (Defect)

1.1 WHEN l'application passe en état `AppLifecycleState.paused` (perte de focus temporaire) THEN le système verrouillait immédiatement la session avec le PIN
1.2 WHEN l'application passe en état `AppLifecycleState.inactive` THEN le système verrouillait immédiatement la session avec le PIN
1.3 WHEN l'utilisateur lançait la caméra via `ImagePicker.pickImage(source: ImageSource.camera)` THEN l'app passait en `paused` et la session était verrouillée, interrompant la capture
1.4 WHEN l'utilisateur ouvrait la galerie via `ImagePicker.pickImage(source: ImageSource.gallery)` THEN l'app passait en `paused` et la session était verrouillée, interrompant la sélection

### Expected Behavior (Correct)

Politique de verrouillage unifiée : aucune mise en arrière-plan ne verrouille immédiatement. Un verrouillage **différé de 10 minutes** est programmé à chaque passage en arrière-plan et annulé au retour au premier plan. Seule la fermeture réelle de l'app verrouille immédiatement.

2.1 WHEN l'application passe en `paused` ou `inactive` THEN le système SHALL programmer un verrouillage différé de 10 minutes (`scheduleDelayedLock`) sans verrouiller immédiatement
2.2 WHEN l'utilisateur lance la caméra ou la galerie THEN le système SHALL permettre la complétion du flux sans demande de PIN (le retour se fait avant les 10 minutes)
2.3 WHEN l'application revient au premier plan (`resumed`) avant l'échéance THEN le système SHALL annuler le verrouillage différé (`cancelDelayedLock`) et resynchroniser l'état d'authentification local sur l'état réel du service
2.4 WHEN l'application reste en arrière-plan au-delà de 10 minutes THEN le système SHALL verrouiller la session (le timer appelle `lockSession`)
2.5 WHEN l'application est détachée (`AppLifecycleState.detached`, fermeture réelle) THEN le système SHALL verrouiller immédiatement la session

### Unchanged Behavior (Regression Prevention)

3.1 WHEN la session dépasse le timeout d'inactivité (`sessionTimeoutMinutes`, 15 min) THEN le système SHALL CONTINUE TO verrouiller via `checkSessionTimeout`
3.2 WHEN l'utilisateur tente d'accéder à l'application après verrouillage THEN le système SHALL CONTINUE TO demander le PIN ou la biométrie selon configuration
3.3 WHEN le compteur d'essais PIN atteint la limite THEN le système SHALL CONTINUE TO bloquer les tentatives supplémentaires (lockout persistant)
3.4 WHEN l'application démarre THEN le système SHALL CONTINUE TO ouvrir sur l'écran de verrouillage (`initialLocation: /lock`)

## Notes d'implémentation

- Le délai de 10 minutes est porté par un `Timer` en mémoire dans `AuthService` (`delayedLockMinutes = 10`). Si le système d'exploitation tue le process en arrière-plan, le timer disparaît avec lui ; au relancement l'app repart de l'écran de verrouillage, la sécurité reste donc préservée.
- Le verrouillage différé (10 min) et le timeout de session (15 min, basé sur `keyLastActivity`) sont deux mécanismes distincts et complémentaires.
- Une approche initiale basée sur un service de suivi de capture (`CaptureSessionService` + `startCapture`/`endCapture` autour du picker) a été envisagée puis abandonnée : la politique unifiée de verrouillage différé rend le comportement identique que l'on soit en capture ou non, ce qui a permis de supprimer ce code devenu inutile.
