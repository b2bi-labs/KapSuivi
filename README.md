<p align="center">
  <img src="kapsuivi/assets/icons/icon-kapsuivi.png" alt="Logo KapSuivi" width="140">
</p>

# KapSuivi

**Le suivi de vos patients, sur tablette ou ordinateur, sans passer par un service en ligne.**

KapSuivi est l'application de bilan et de suivi conçue pour les kinésithérapeutes et les professionnels de la rééducation. Elle fonctionne sur Android et sur Windows. Vos dossiers restent sur vos appareils.

<p align="center">
  <img src="docs/assets/img/apercu-kapsuivi.gif" alt="Aperçu de KapSuivi : patients, traitement, bilan, documents et modèles" width="720">
</p>

**Documentation** : [guide d'utilisation de KapSuivi](https://kapsuivi.readthedocs.io/fr/latest/)

> KapSuivi est en cours de développement (version 0.1.0).

KapSuivi est **gratuit et open source**. Il est développé dans un esprit communautaire : le code est ouvert, chacun peut l'utiliser, l'améliorer et le partager, et les praticiens sont invités à faire remonter leurs besoins et à partager leurs modèles de bilan.

## Pourquoi KapSuivi

- **Vos bilans, à votre façon.** Créez vos propres modèles de bilans, avec sections, tableaux, échelles, schémas du corps et scores calculés. Partagez-les avec vos confrères en un fichier.
- **Une vue claire de chaque traitement.** Chaque traitement regroupe son mémo, son fil de suivi et ses bilans. L'écran Documents rassemble les bilans de tous vos patients. Retrouvez en un coup d'œil ceux qui restent à compléter, à finaliser ou à envoyer, grâce au statut, et filtrez-les par tags personnalisés selon vos propres catégories.
- **Vos données restent chez vous.** Aucun compte en ligne, aucun envoi automatique. L'accès est protégé par un code PIN et, si vous le souhaitez, par la biométrie.
- **Utilisable hors ligne.** Le correcteur orthographique et l'ensemble des fonctions fonctionnent sans connexion internet.
- **Sauvegardes sûres.** Exportez vos données dans un fichier chiffré et restaurez-les quand vous en avez besoin.

## Fonctionnalités

### Disponibles aujourd'hui

- **Gestion des patients** : fiche complète, recherche instantanée, alerte en cas de doublon, avatar.
- **Traitements** : un épisode de soin par traitement, avec tags, clôture et réouverture.
- **Bibliothèque de bilans** : éditeur visuel de modèles, bibliothèque de scores avec formules et interprétations, fonds de schéma du corps.
- **Bilans réalisés** : créés à partir d'un bilan existant ou d'un nouveau modèle, enregistrés automatiquement, avec statut et date. Chaque bilan s'exporte en PDF pour le partager avec les autres professionnels de santé.
- **Mémo du traitement** : rappel des informations utiles sur le patient, note libre, dernières valeurs relevées.
- **Suivi** : fil de notes et de photos, mêlé aux événements du traitement.
- **Documents** : liste des bilans de tous les patients, filtrée par statut et par tags personnalisés, avec des filtres combinables et des recherches favorites.
- **Sauvegarde et restauration** : export et import de vos données.
- **Partage de modèles** : échange de bilans, scores et fonds de schéma entre praticiens.
- **Correction orthographique** pour vos comptes rendus et champs de texte.
- **Interface en français**, en thème clair, sombre ou suivant le système.

### À venir

- **Bilans** : historique et graphiques d'évolution, copie d'un bilan, tags, annotation des schémas du corps, capture vidéo.
- **Suivi** : courbes des indicateurs et relevés hors bilan.
- **Synchronisation** : partage des données entre vos appareils sur le réseau local.
- **Prescriptions d'exercices** : bibliothèque d'exercices, prescription au patient, export PDF.
- **Anglais** : traductions préparées, intégration à venir.

## Licence

KapSuivi est un logiciel libre distribué sous la [GNU Affero General Public License v3.0](LICENSE).

Copyright (C) 2026 Alice et Baptiste M.

Le programme est fourni sans aucune garantie. Le texte complet figure dans le fichier [LICENSE](LICENSE). Les licences des composants tiers sont listées dans `kapsuivi/pubspec.lock` et dans les dossiers `licences/` des composants concernés.

## Pour les développeurs

Le code de l'application se trouve dans `kapsuivi/`. Les spécifications et notes de conception sont dans `.kiro/`, et le point d'entrée du projet est `PROJET.md`.
