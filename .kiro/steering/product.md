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
- Partage communautaire de la Base Bilan par fichier `.ksmodele` (non chiffré : modèles + scores + fonds)
- Mode multi-utilisateur et synchronisation réseau local entre appareils (Phase 3)

## Hiérarchie des données

```
Patient
└── Traitement (épisode de soin : titre, dateDebut auto, dateFin = clôture)
    ├── Tags (relation N-N, configurables dans Paramètres : nom + couleur)
    ├── Mémo            (Phase 2c)
    ├── Bilans          (Phase 2a) — snapshot figé issu d'un template
    ├── Suivi           (Phase 2c : notes + indicateurs transverses)
    └── Exercices       (Phase 4)
```

Un traitement est **actif** tant que `dateFin == null`, **clôturé** sinon.

**Base Bilan** (librairies globales, indépendantes des patients — Phase 2a) :

```
Base Bilan
├── Templates de bilans (Sections → Blocs titrés imbricables / tableaux → Champs typés)
├── Scores (sous-champs valués + formule + plages d'interprétation ; référencés par les templates)
└── Fonds de body chart (images prédéfinies ou ajoutées)
```

Un **bilan réalisé** est un snapshot figé : modifier un template/score/fond n'affecte pas les bilans déjà réalisés.

- La fiche **patient** a 2 onglets : **Traitements** et **Infos**.
- La fiche **traitement** a 4 onglets, dans l'ordre : **Mémo**, **Bilans**, **Suivi**, **Exercices**.

## État des fonctionnalités

### Implémenté

**Auth** : setup PIN au premier lancement ; écran de verrouillage (PIN + biométrie optionnelle) ; guards de navigation (GoRouter redirect) ; lockout après 5 tentatives ; verrouillage différé en arrière-plan + timeout d'inactivité (voir `security.md`).

**Patients** : liste réactive (stream Drift) affichée « NOM Prénom » et triée alphabétiquement ; recherche nom/prénom temps réel ; création limitée au bloc administratif (obligatoires nom/prénom/DDN) ; détection de doublon à la création (même nom+prénom+DDN, ou même NIR) avec avertissement + confirmation ; nom auto-majuscules, prénom auto Title Case, NIR auto-formaté X XX XX XX XXX XXX XX avec validation (clé 97 + Corse 2A/2B), genre M/F/ND pré-rempli par le NIR si null ; fiche en 3 blocs (Administratif, Données de santé, Mode de vie) affichés en flex-wrap, édition par bloc via crayon ; copie presse-papier (NIR, email) ; avatar patient (caméra sur mobile / sélection fichier sur desktop, chiffré).

> ⚠️ **Suppression / archivage patient temporairement retirés de la liste.** Le menu « appui long » sur une carte patient (Modifier / Archiver / Supprimer) a été supprimé (menu cassé, sans intérêt immédiat). Le code de `PatientRepository` (`archive`, `delete`) existe toujours, mais ces actions ne sont **plus accessibles depuis l'UI** et restent à reconstruire proprement (probablement depuis la fiche patient). À rediscuter.

**Traitements** : création (titre + tags) ; édition (titre + tags) ; clôture/réouverture ; suppression confirmée ; affichage des tags dans l'AppBar de la fiche.

**Praticien** : écran Paramètres → « Informations praticien » (données uniques, usage solo) : NOM Prénom + Profession (obligatoires), adresse (multiligne), téléphone, messagerie sécurisée, courriel, N°ADELI, N°RPPS, et **signature** (dessin tactile/souris ou import d'image, stockée chiffrée). Bouton **Sauvegarder** `accent` dans l'AppBar (grisé tant que rien n'a changé) et confirmation de sortie en cas de modifications non sauvegardées. Destiné à l'en-tête des PDF (Phases 2a bilan + 4 prescription).

**Base Bilan (Phase 2a, en cours)** : item de navigation « Base Bilan » (entre Patients et Paramètres), 3 onglets **Modèles** / **Scores** / **Body Charts**, chacun avec **recherche par titre**.
- **Modèles** (tâche #6, faite — éditeur complet) : librairie (favoris en tête via l'étoile de la carte, création, duplication, suppression) ; éditeur plein écran en brouillon avec navigateur de sections (onglets ou rail, bascule temporaire), sections ajoutables, **importables depuis un autre modèle** (#6a-import : assistant modal modèle source → sections cochées avec aperçu en lecture seule ; copies à uuids neufs ajoutées en fin, dans l'ordre d'origine), renommables et réordonnables via un mode « Réorganiser » (poignées, éditeur grisé), boutons précédente / suivante, rappel de sauvegarde (« Dernier enregistrement il y a X », bouton qui pulse après 10 min) ; palette d'insertion (clic), cartes avec rendu réel, blocs titrés repliables sur fond quasi blanc (sans mémo), textes fixes, rappel des attributs activés en icônes grises, champs simples (texte court/long, mesure, choix convertibles, photo, vidéo) et attributs par défaut ; glisser-déposer (palette et poignée : avant / après un élément, dans un bloc, en fin de section, vers une autre section, refus visuel au-delà de 4 niveaux). **Blocs et champs complexes (6.6) faits** : bloc **tableau** (grille sans en-têtes, cases = champ texte court / mesure / choix / échelle ou texte fixe, sans libellé ni attributs propres, échange de cases), bloc **colonnes** (mise en page 2–4 colonnes, attributs désactivé / invisible PDF seulement si le bloc a un titre, champs, textes fixes et blocs titrés ; ni tableau ni colonnes), **échelle** (min / max / pas, plages de couleur contiguës, valeur numérique + croix d'effacement), **score** (sélecteur avec aperçu, résultats et interprétation dans la page, bouton « Réaliser » — saisie réelle en #7) et **body chart** (sélecteur de miniatures, fond affiché dans la page, bouton « Annoter » — annotation en #7).
- **Partage de la Base Bilan** (fichier `.ksmodele`, #6b) : **export** (assistant multi-éléments modèles / scores / fonds ; dépendances d'un modèle coché **cochées et verrouillées** ; description libre ; écriture `file_picker`) et **import** (récapitulatif par type avec statut nouveau / identique / conflit ; **identiques réutilisés sans cochage** ; dépendances d'un modèle retenu verrouillées sauf si identiques ; résolution par conflit **écraser / ignorer / copier** ; copier réécrit les références du même fichier ; transaction tout-ou-rien ; favori / preLivre remis à `false`). Entrées : menu de l'écran Base Bilan et menu de l'éditeur (modèle courant pré-coché). Fichier **non chiffré**, images de fonds en base64, distinct de `.ksdata` / `.ksbak`. Dans les deux assistants, chaque groupe (Modèles / Scores / Body Charts) est **réductible** et porte un bouton **Tout sélectionner / désélectionner** (sans forcer un identique ni relâcher une dépendance verrouillée).
- **Body chart (réalisation #7, spécifiée)** : annotation dans un dialogue quasi plein écran — crayon, 6 tampons fixes (croix, plus, rond, triangle, flèche bas, flèche bas miroir), gomme par objet, annuler / rétablir, Tout effacer ; 6 couleurs (barre latérale droite), 3 tailles communes crayon + tampon (barre supérieure), zoom par geste ; calque vectoriel (coordonnées 0–1) chiffré ; changement de fond depuis le dialogue.
- **Body Charts** : import d'un fond perso (fichier image, **non chiffré** — schéma générique), grille de miniatures ; clic → détail grand format (image entière, renommage, suppression = masquage). Fonds prédéfinis : infrastructure seule, aucune image livrée.
- **Scores** : librairie (création, duplication, suppression refusée si un modèle l'utilise) et **éditeur WYSIWYG** plein écran : formulaire de blocs réordonnables (questions mesure / choix multiple / choix unique, option **compact** ; **textes** mis en forme ; **résultats de score** multiples `r…` avec formule), **interprétation** simple (plages sur un résultat) ou avancée (règles), **testeur** en modal, **brouillon + bouton Sauvegarder** avec confirmation de sortie.
- **Réalisation d'un bilan (#7, étapes 7.0 à 7.2 faites)** : onglet **Bilans** du traitement (liste titre / date / statut, bouton « Nouveau bilan ») ; formulaire « Nouveau bilan » à deux onglets : **Depuis un bilan existant** (copie : bilan de suivi « {modèle} - Suivi », mêmes champs et valeurs) et **Depuis un nouveau modèle** (« {modèle} - Initial », avertissement si le modèle est incomplet ou si un score est introuvable) ; écran du bilan plein écran avec **enregistrement automatique** (indicateur « Enregistré / Enregistrement… / Échec », écriture du reste au retour), **statut** manuel et **date** (plafonnée au jour) dans l'AppBar, renommage par un bouton dédié, **suppression** du bilan dans le menu « ⋮ », sections une à une (mêmes navigateur et boutons précédente / suivante que l'éditeur de modèle, sections réordonnables). **La saisie des champs n'est pas encore branchée** (aperçu sommaire provisoire, 7.3 à 7.6) ; tags de bilan et suppression en 7.7.

**Mémo et Suivi du traitement** (specs `.kiro/specs/memo-suivi/` et `.kiro/specs/suivi/`, M1 à M10 et S1 à S10 faits) : l'onglet **Mémo** est un tableau de bord en quatre cartes (**Bilan mémo** sur deux colonnes, **Note**, **Suivi**, **Rappel patient**), les cartes sans contenu étant masquées sauf la Note. *Rappel patient* : valeurs des champs de la fiche patient marqués mémo **pour ce traitement** (épingles dans la fiche ouverte en modal depuis l'icône « Fiche patient » de l'AppBar du traitement ; table `traitement_memo_patient`, jamais supprimée, valeur du patient jamais touchée) et indicateur d'anniversaire à ±7 jours. *Note* : texte libre unique (`traitements.notes_libres`), modal avec bouton Valider. *Bilan mémo* : dernière valeur de chaque lignée mémo, bilan et prise hors bilan confondus, avec date et origine. *Suivi* : notes et photos du dernier jour. L'onglet **Suivi** est un **fil façon SMS** : notes du kiné (texte et/ou une photo chiffrée, modifiables et supprimables) à droite, événements calculés (bilan créé, valeur d'un champ suivi saisie) à gauche, barre de saisie avec menu « + » (Photo ; Prise de mesure visible mais sans action), panneau des courbes **structure seule** (côte à côte en paysage, tiroir en portrait). Restent : courbes et historique des champs suivis (`bilan` R9), prises de valeur hors bilan.

**Documents** (spec `.kiro/specs/documents/`, D1 à D11 faits) : item de navigation « Documents » sous Patients (Base Bilan et Paramètres alignés en bas du rail). Liste tous les **bilans** de tous les patients (patients archivés exclus), triés par date (critère de tri + bouton d'inversion), avec : filtres combinés par ET (statut, tags du bilan « au moins un / tous / sans tag », titre, période de dates avec raccourcis relatifs, état et tags du **traitement parent**), puces retirables du filtre actif, compteur, ouverture du bilan au clic. **Requêtes favorites** : bouton étoile, une requête s'applique en deux clics, enregistrement avec nom (remplacement si doublon), mise à jour, renommage, suppression ; mention « modifiée ». Filtre gardé en mémoire de session seulement. Pas de changement de statut depuis la liste (on ouvre le bilan). Pas de favori livré par défaut. Prévu pour accueillir les prescriptions (Phase 4). **Non vérifié sur appareil** : ergonomie sur tablette (portrait et paysage), panneau latéral permanent (≥ 960 px de contenu).

**Sauvegarde et restauration** (fichier `.ksbak`, spec `.kiro/specs/sauvegarde-restauration/`, T1 à T14 faits) : groupe Paramètres « Sauvegarde et restauration » avec **Exporter**, **Importer** et **Clé de sauvegarde** (fiche de pass en PDF avec QR, QR à l'écran, scan par `mobile_scanner` sur Android / iOS). Export en flux chiffré (relecture de contrôle avant renommage), import avec récapitulatif, **confirmation bloquante** (surcouche) et **revalidation du PIN**, restauration atomique avec retour arrière, notification de progression. Le `.ksbak` ne dépend d'aucune clé de l'appareil. Non vérifié sur appareil : scan QR, toast Windows, service de premier plan Android, export mobile en mémoire. Restent : fixtures (T15), amendement de la spec `synchronisation` (T16).

**Correction orthographique** (Android + Windows) : champs de **texte libre** (champs texte et précisions d'un bilan, interprétations de score, texte fixe des modèles, note du PDF, blocs de texte du patient) soulignent les mots inconnus et proposent des corrections. 100 % local (Hunspell + dictionnaire Dicollecte + liste d'appoint de termes de kinésithérapie, voir `security.md`). Interrupteur dans Paramètres, Saisie. **Non vérifié sur appareil** : rendu et barre de suggestions sur la tablette, vitesse des suggestions. La liste d'appoint est une première base à enrichir (`tool/banc_orthographe/README.md`) : 39 % des termes de validation sont encore refusés à tort.

**Navigation & UI** : navigation responsive (NavigationRail tablette / BottomNav smartphone au niveau shell) ; onglets internes via `SectionTabBar` ; thème Material 3 clair + sombre + suivi OS ; i18n FR/EN (ARB prêts, non branchés à l'UI) ; widgets partagés `AppCard` (carte cliquable), `AppSearchField` (recherche), `showAppSnackBar` (messages succès / erreur / info).

### À implémenter

> **Ordre de réalisation.** La fonction **Bilan** est désormais prioritaire
> (urgence métier) et se fait avant la synchronisation et les prescriptions.
> Rappel : toute nouvelle table créée dans ces phases DOIT être **sync-ready**
> (voir `.kiro/steering/sync-ready.md`), même si la synchronisation (Phase 3)
> n'arrive qu'après.

**Phase 2 — Bilan** _(spécifiée : `.kiro/specs/bilan/requirements.md`)_

La Phase 2 est découpée en trois sous-étapes livrables dans l'ordre :

**Phase 2a — Bilan + export PDF** _(avancement : `.kiro/specs/bilan/tasks.md` — tâches #1 à #6, #6a-import (import de sections dans l'éditeur) et #6b faites ; restent #7 réalisation, #8 enrichissement / copie, #9 export PDF)_
- **Base Bilan** (3 librairies sous un item de navigation) : modèles de bilans, scores (méta-champs avec moteur de formules, plusieurs résultats, interprétation simple/avancée), fonds de body chart. _Les trois librairies sont faites ; partage par fichier `.ksmodele` fait (#6b)._
- Éditeur de template WYSIWYG : sections réordonnables (onglets ou rail latéral, à trancher à l'usage ; boutons section précédente/suivante) → blocs titrés (imbricables) / tableaux → champs typés, insérés depuis une palette latérale escamotable (clic ou glisser-déposer) (texte court/long, mesure, photo, vidéo, cases à cocher, radio, liste déroulante, échelle, body chart, score).
- 4 attributs par champ/bloc (désactivé, invisible PDF, mémo, suivi), défaut au template, modifiables à la réalisation.
- Réalisation dans un traitement : snapshot figé (structure + valeurs), titre éditable, date modifiable, statut manuel (À compléter / À finaliser / À envoyer / À jour), tags de bilan (librairie distincte), enrichissement live par import de sections, « Copier le bilan ».
- Export PDF local (en-tête praticien + texte libre + patient + bilan, rendu par type), enregistré à l'emplacement choisi via le sélecteur de fichier, **sans** `share_plus`.
- ~~Export/import par fichier `.ksmodele`~~ **fait (#6b, voir « Implémenté »)**.

**Phase 2b — Suivi & indicateurs (dans le bilan)**
- Historique des champs « suivi » (chiffrés) : historisation requêtable (date + origine), reprise lors d'un « Copier le bilan ».
- Affichage/export tableau ou graphique de l'historique **au sein du bilan** (inclus au PDF). Un **score** (plusieurs résultats) n'a **qu'un tableau d'historique** (tous ses résultats + interprétation), sans courbe.

**Phase 2c — Notes de suivi, Mémo & indicateurs transverses** _(notes de suivi et Mémo : faits, voir « Implémenté »)_
- ~~Notes de suivi du traitement (texte libre + date).~~ **fait** (fil de l'onglet Suivi).
- ~~Onglet **Mémo** du traitement (épinglage des champs marqués « mémo »).~~ **fait**.
- Suivi des indicateurs au niveau du traitement : **visualisation agrégée transverse** et prises de valeur **hors bilan**.

**Phase 3 — Synchronisation complète** _(spécifiée : `.kiro/specs/synchronisation/requirements.md`)_
- Mode multi-utilisateur (priorité, plateforme Windows).
- Partage et synchronisation entre appareils sur un même réseau local de **toutes les données** : données patient, librairie Base Bilan (modèles, scores, fonds de body chart) et paramètres (praticien, tags). Seuls les réglages propres à l'appareil (PIN, biométrie, thème, appairage) restent locaux.
- Découverte réseau local (mDNS) ; appairage sécurisé + mTLS ; sync différentielle DB + médias (CRDT par champ, HLC, tombstones) ; transfert chiffré.

**Phase 4 — Prescription d'exercice**
- Librairie d'exercices personnalisable.
- Prescription d'exercices au patient (association exercices → prescription).
- Export PDF et partage de la prescription.

**Sécurité des clés** _(livré ; rituel de passage fait sur la tablette : `.kiro/specs/securite-cles/tasks.md`)_
- PIN de 8 chiffres, clé maître enveloppée par le PIN, PIN obligatoire à chaque démarrage à froid, base ouverte seulement après déverrouillage (écrit et testé ; une installation existante apparaît comme « Données illisibles » tant que le rituel n'est pas fait : exporter AVANT d'installer).
- Le passage à cette version s'est fait par un rituel unique (sauvegarde `.ksbak`, installation propre, restauration) qui **ne se refera pas** : les évolutions futures se font sur place, avec migrations rétrocompatibles (`.kiro/steering/evolution-donnees.md`).

## Prochaine étape recommandée

→ **Phase 2a** : #7 (réalisation) et le MVP de #9 (export PDF) sont faits ; restent 7.4b (vidéo, reportée), #8 (enrichissement d'un bilan par import de sections) et la finition du PDF (colonnes de tableau, suivi). Les gestes du dialogue d'annotation et le rendu du PDF restent à valider sur tablette (voir `.kiro/specs/bilan/tasks.md`).
