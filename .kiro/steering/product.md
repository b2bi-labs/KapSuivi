# Produit — KapSuivi

Application Flutter de suivi de patients en kinésithérapie.

- **Nom** : KapSuivi
- **Package** : `fr.kapsuivi.app`
- **Usage** : solo par le kiné, 100 % offline/local, données de santé chiffrées
- **Pas de backend, pas de cloud, pas de télémétrie**

## Fonctionnalités principales

- Gestion de base de patients (fiche complète, édition, suppression, archivage)
- Bilans structurés : templates personnalisables, scores calculés, body charts annotables, images/vidéos
- Partage communautaire de templates de bilans (fichier dédié non chiffré)
- Notes de suivi
- Prescriptions d'exercice (base d'exercices personnalisable)
- Export PDF personnalisé (bilans + prescriptions)
- Import/Export de fichiers `.ksdata` chiffrés (données patient)
- Mode multi-utilisateur et synchronisation réseau local entre appareils (phase 2)

## Hiérarchie des données

```
Patient
└── Traitement (épisode de soin : titre, dateDebut auto, dateFin = clôture)
    ├── Tags (relation N-N, configurables dans Paramètres : nom + couleur)
    ├── Mémo            (Phase 6)
    ├── Bilans          (Phase 5) — snapshot figé issu d'un template
    ├── Suivi           (Phase 3 notes / Phase 6 indicateurs)
    └── Exercices       (Phase 4)
```

Un traitement est **actif** tant que `dateFin == null`, **clôturé** sinon.

**Base Bilan** (librairies globales, indépendantes des patients — Phase 5) :

```
Base Bilan
├── Templates de bilans (Sections → Blocs classique/tableau → Champs typés)
├── Scores (sous-champs valués + formule + plages d'interprétation ; référencés par les templates)
└── Fonds de body chart (images prédéfinies ou ajoutées)
```

Un **bilan réalisé** est un snapshot figé : modifier un template/score/fond n'affecte pas les bilans déjà réalisés.

- La fiche **patient** a 2 onglets : **Traitements** et **Infos**.
- La fiche **traitement** a 4 onglets, dans l'ordre : **Mémo**, **Bilans**, **Suivi**, **Exercices**.

## État des fonctionnalités

### Implémenté

**Auth** : setup PIN au premier lancement ; écran de verrouillage (PIN + biométrie optionnelle) ; guards de navigation (GoRouter redirect) ; lockout après 5 tentatives ; verrouillage différé en arrière-plan + timeout d'inactivité (voir `security.md`).

**Patients** : liste réactive (stream Drift) affichée « NOM Prénom » et triée alphabétiquement ; recherche nom/prénom temps réel ; création limitée au bloc administratif (obligatoires nom/prénom/DDN) ; détection de doublon à la création (même nom+prénom+DDN, ou même NIR) avec avertissement + confirmation ; nom auto-majuscules, prénom auto Title Case, NIR auto-formaté X XX XX XX XXX XXX XX avec validation (clé 97 + Corse 2A/2B), genre M/F/ND pré-rempli par le NIR si null ; fiche en 3 blocs (Administratif, Données de santé, Mode de vie) affichés en flex-wrap, édition par bloc via crayon ; suppression confirmée ; archivage (appui long) ; copie presse-papier (NIR, email) ; avatar patient (caméra sur mobile / sélection fichier sur desktop, chiffré).

**Traitements** : création (titre + tags) ; édition (titre + tags) ; clôture/réouverture ; suppression confirmée ; affichage des tags dans l'AppBar de la fiche.

**Praticien** : écran Paramètres → « Informations praticien » (données uniques, usage solo) : NOM Prénom + Profession (obligatoires), adresse (multiligne), téléphone, messagerie sécurisée, courriel, N°ADELI, N°RPPS, et **signature** (dessin tactile/souris ou import d'image, stockée chiffrée). Destiné à l'en-tête des PDF (phases 4-5).

**Navigation & UI** : navigation responsive (NavigationRail tablette / BottomNav smartphone au niveau shell) ; onglets internes via `SectionTabBar` ; thème Material 3 clair + sombre + suivi OS ; i18n FR/EN (ARB prêts, non branchés à l'UI).

### À implémenter

**Phase 2 — Multi-utilisateur & synchronisation**
- **Mode multi-utilisateur (priorité, plateforme Windows)**
- Partage et synchronisation des données entre appareils sur un même réseau local
- Découverte réseau local ; sync différentielle DB + médias ; transfert chiffré

**Phase 3 — Notes de suivi**
- Notes de suivi du traitement (texte libre + date)

**Phase 4 — Exercices & prescriptions**
- Librairie d'exercices personnalisable
- Prescription d'exercices au patient (association exercices → prescription)
- Export PDF et partage de la prescription

**Phase 5 — Bilans** _(spécifiée : `.kiro/specs/bilan/requirements.md`)_
- **Base Bilan** (3 librairies sous un item de navigation) : templates de bilans, scores (méta-champs avec moteur de formules + plages d'interprétation), fonds de body chart.
- Éditeur de template : sections → blocs (classique/tableau) → champs typés (texte court/long, mesure, photo, vidéo, cases à cocher, radio, liste déroulante, échelle, body chart, score).
- 4 attributs par champ/bloc (désactivé, invisible PDF, mémo, suivi), défaut au template, modifiables à la réalisation.
- Réalisation dans un traitement : snapshot figé (structure + valeurs), titre éditable, date modifiable, statut manuel (À compléter / À finaliser / À envoyer / À jour), tags de bilan (librairie distincte), enrichissement live par import de sections, « Copier le bilan ».
- Historique des champs « suivi » (chiffrés) : reprise + affichage/export tableau ou graphique dans le bilan (visualisation transverse agrégée → Phase 6).
- Export PDF local (en-tête praticien + texte libre + patient + bilan, rendu par type), ouverture via `open_filex`, **sans** `share_plus`.
- Export/import de templates : **fichier dédié non chiffré** (partage communautaire), incluant scores + fonds ; distinct du `.ksdata`.

**Phase 6 — Mémo & indicateurs**
- Mémo du traitement
- Suivi des indicateurs du traitement

## Prochaine étape recommandée

→ **Phase 2** : mode multi-utilisateur (priorité, sur Windows), puis synchronisation entre appareils sur réseau local.
