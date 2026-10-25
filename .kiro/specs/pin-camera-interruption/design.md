# Bugfix Design Document

## 1. Résumé

Le verrouillage immédiat à chaque passage en arrière-plan interrompait les captures caméra/galerie (le picker fait passer l'app en `paused`). La solution retenue remplace le verrouillage immédiat par une **politique unifiée de verrouillage différé** : toute mise en arrière-plan programme un verrouillage dans 10 minutes, annulé si l'utilisateur revient avant l'échéance. Seule la fermeture réelle de l'app (`detached`) verrouille immédiatement.

## 2. Composants modifiés

### 2.1 AuthService (`lib/core/security/auth_service.dart`)

Ajout d'un verrouillage différé piloté par un `Timer`.

- `static const int delayedLockMinutes = 10;`
- `Timer? _delayedLockTimer;`
- `scheduleDelayedLock()` : (ré)arme le timer de 10 min ; à échéance, appelle `lockSession()`.
- `cancelDelayedLock()` : annule le timer en cours.
- `hasScheduledDelayedLock` : getter indiquant si un verrouillage différé est armé.
- `lockSession()` : annule d'abord tout timer différé puis passe l'état à `unauthenticated`.

Le timeout de session historique (`checkSessionTimeout`, 15 min sur `keyLastActivity`) est conservé tel quel.

### 2.2 AuthNotifier (`lib/features/auth/presentation/providers/auth_provider.dart`)

Logique de cycle de vie dans `didChangeAppLifecycleState` :

| État | Action |
|------|--------|
| `paused` / `inactive` | `scheduleDelayedLock()` — pas de verrouillage immédiat |
| `resumed` | `cancelDelayedLock()` puis `_refreshSessionOnResume()` |
| `detached` | `cancelDelayedLock()` + `lockSession()` + `_isAuthenticated = false` + `notifyListeners()` |

`_refreshSessionOnResume()` :
1. appelle `checkSessionTimeout()` (timeout 15 min) ;
2. **resynchronise toujours** `_isAuthenticated` sur `_authService.isAuthenticated`. C'est essentiel : si le timer de 10 min a verrouillé la session pendant l'arrière-plan, le notifier et le service auraient divergé sans cette synchronisation, et l'utilisateur aurait pu entrer sans PIN.

## 3. Flux caméra / galerie

Aucune instrumentation spécifique n'est nécessaire autour du picker. Comme le verrouillage n'est plus immédiat en `paused`, `MediaService.pickAndSaveAvatar` (qui appelle `ImagePicker.pickImage`) se déroule normalement : l'app passe en `paused`, un verrouillage différé est armé, puis annulé au `resumed` lorsque l'utilisateur revient avec sa photo — bien avant les 10 minutes.

## 4. Matrice de comportement

| Situation | Avant | Après |
|-----------|-------|-------|
| Caméra / galerie (avatar) | PIN immédiat ❌ | Pas de PIN ✓ |
| Arrière-plan < 10 min | PIN immédiat | Pas de PIN |
| Arrière-plan ≥ 10 min | PIN | PIN (verrouillage différé) ✓ |
| Inactivité ≥ 15 min | PIN | PIN (timeout session) ✓ |
| Fermeture de l'app (`detached`) | PIN | PIN immédiat ✓ |

## 5. Approche abandonnée

Une première itération introduisait un `CaptureSessionService` (`CaptureState.idle/active`) avec des marqueurs `startCapture()` / `endCapture()` posés dans `MediaService` autour du picker, et un verrouillage immédiat conservé hors capture. Elle a été retirée : la politique unifiée « verrouillage différé partout » rend le comportement identique en capture et hors capture, donc ce service et son instrumentation étaient du code mort. Le fichier `capture_session_service.dart` a été supprimé et `MediaService` est revenu à son constructeur simple.

## 6. Fichiers touchés

| Fichier | Action |
|---------|--------|
| `lib/core/security/auth_service.dart` | Ajout `scheduleDelayedLock` / `cancelDelayedLock` / `hasScheduledDelayedLock` / `delayedLockMinutes` |
| `lib/features/auth/presentation/providers/auth_provider.dart` | Politique de cycle de vie + resynchronisation d'état au `resumed` |
| `lib/core/security/capture_session_service.dart` | Supprimé (approche abandonnée) |
| `lib/core/utils/media_service.dart` | Revenu au constructeur simple (sans suivi de capture) |

## 7. Limites connues / à vérifier sur appareil

- Comportement exact du cycle de vie Android (ordre `inactive`/`paused`/`resumed`) à confirmer sur device réel.
- Le `Timer` de 10 min est en mémoire : si l'OS tue le process en arrière-plan, le timer est perdu, mais l'app redémarre sur l'écran de verrouillage, donc la sécurité est préservée.
