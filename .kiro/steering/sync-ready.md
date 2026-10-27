# Convention « sync-ready » — toute nouvelle table

> **Règle transverse obligatoire.** Toute table créée dans la base (Drift/SQLCipher)
> DOIT être **sync-ready** dès sa création, même si la fonctionnalité de
> synchronisation (Phase 2) n'est pas encore implémentée.
>
> Référence : `.kiro/specs/synchronisation/requirements.md`
> (notamment Requirement 5 — CRDT par champ — et la section
> « Prérequis techniques identifiés »).

## Pourquoi

La synchronisation réseau local (Phase 2) repose sur un **CRDT LWW-Register par
champ** avec **horloge logique hybride (HLC)** et **tombstones**. Pour converger,
elle exige une **identité stable indépendante de l'appareil** sur chaque
enregistrement.

Le point **non rattrapable à moindre coût** est l'identité : ajouter un `uuid`
et une identité stable à une table **déjà remplie** impose une migration + un
**backfill** de toutes les lignes, et la reprise de toutes les références qui
pointaient vers la clé auto-incrémentée. À l'inverse, poser ces colonnes à la
**création** d'une table (table vide) ne coûte rien.

Le reste du moteur CRDT (métadonnées HLC par champ, device_id, tombstones) est
une extension **additive** du schéma, mutualisée pour toutes les tables lors de
la Phase 2 : **on ne l'implémente pas maintenant**, mais on ne doit rien faire
qui l'empêche.

## Ce que « sync-ready » exige — à la création de chaque table

### 1. Identité stable (OBLIGATOIRE, non rattrapable à moindre coût)

- **`uuid TEXT NOT NULL UNIQUE`** généré à l'insertion (UUID v4).
- La clé auto-incrémentée `id INTEGER` reste la **PK technique locale** (jointures,
  perfs), mais ne SHALL **jamais** servir d'**identité métier** ni de **clé de
  référence destinée à converger entre appareils**.
- **Les relations entre entités synchronisables SHALL se faire via `uuid`**, pas
  via l'`id` auto-incrémenté (deux appareils attribuent des `id` différents à la
  même entité → collision). Cf. spec sync, Requirement 5.5.

### 2. Horodatage de dernière modification (OBLIGATOIRE)

- **`dateCreation`** (DateTime) posée à l'insertion.
- **`dateMiseAJour`** (DateTime) mise à jour à **chaque** écriture.
  Elle sert de base à l'estampille LWW en attendant l'HLC complet.

### 3. Suppressions compatibles tombstones (À PRÉVOIR, pas à implémenter)

- Ne pas concevoir de logique qui rendrait impossible l'ajout ultérieur d'un
  **tombstone horodaté** (suppression propageable sans « résurrection »).
- Concrètement : éviter toute contrainte qui empêcherait d'ajouter plus tard des
  colonnes de métadonnées CRDT (ex. `supprime`/`deletedAt`/`hlc`/`deviceId`) ou
  une table de tombstones. Rien de spécial à coder maintenant — juste ne pas se
  peindre dans un coin.

## Ce qu'on NE fait PAS maintenant (Phase 2)

- Colonnes **HLC par champ**, **device_id d'origine**, **table de tombstones**.
- Ces éléments seront ajoutés de façon **additive** à toutes les tables lors de
  l'implémentation de la synchronisation. Ils n'ont **pas** à exister pour qu'une
  table soit « sync-ready » aujourd'hui : seuls les points 1 et 2 sont requis à
  la création, le point 3 est une précaution de conception.

## Checklist à appliquer à CHAQUE nouvelle table

- [ ] `uuid TEXT NOT NULL UNIQUE` (UUID v4 généré à l'insertion)
- [ ] L'`id` auto-incrémenté n'est utilisé que localement, jamais comme identité métier
- [ ] Les relations « synchronisables » référencent l'`uuid`, pas l'`id`
- [ ] `dateCreation` + `dateMiseAJour` (cette dernière mise à jour à chaque save)
- [ ] Aucune contrainte de schéma n'empêche l'ajout futur de métadonnées CRDT / tombstones

## Tables de référence (déjà conformes)

Les tables existantes respectent déjà les points 1 et 2 — à prendre comme
modèle : `patients`, `traitements`, `traitement_tags` (voir `structure.md`).
Chacune porte `uuid` (UNIQUE) + `dateMiseAJour`.
