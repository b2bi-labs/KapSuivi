# Scores

Un score calcule un résultat à partir des réponses du patient. Il peut s'agir d'un rapport entre deux mesures, d'une somme de points ou d'un niveau déduit d'une valeur. Vous créez vos scores une fois dans la Base Bilan, puis vous les placez dans vos modèles de bilan.

Cette page décrit chaque élément et chaque réglage de l'éditeur de score. Elle montre aussi comment un score se présente ensuite dans un bilan et dans le PDF.

## La bibliothèque de scores

Les scores se trouvent dans l'onglet <span class="onglet"><span class="mi">calculate</span> Scores</span> de la Base Bilan. Les scores sont classés par ordre alphabétique. Chaque carte indique le nom du score, le nombre de questions et le nombre de résultats (par exemple « 2 questions · 1 résultat »). Un score sans résultat affiche « aucun résultat ».

- **Créer** : appuyez sur <span class="bouton bouton-fab"><span class="mi">add</span> Nouveau score</span>. Saisissez le nom, puis appuyez sur <span class="bouton bouton-plein"><span class="mi">check</span> Créer</span>. L'éditeur du nouveau score s'ouvre aussitôt.
- **Rechercher** : la barre « Rechercher un score... » filtre la liste en direct. La recherche ignore les majuscules et les accents. La barre n'apparaît que lorsque la bibliothèque contient au moins un score.
- **Ouvrir** : touchez ou cliquez sur la carte d'un score.

Le renommage, la duplication et la suppression se font depuis l'éditeur, par le menu <span class="bouton bouton-icone"><span class="mi">more_vert</span></span> (voir [Le menu de l'éditeur](#le-menu-de-lediteur)).

## L'éditeur de score

L'éditeur est une page unique, en plein écran. Elle comporte deux parties : **Formulaire** (les questions, les textes et les résultats) et **Interprétation** (la façon de lire le résultat). Un bouton <span class="bouton bouton-plein"><span class="mi">play_arrow</span> Tester le score</span> se trouve en bas de la page.

![Éditeur de score](../../assets/captures/editeur-score.png){ .capture-img }

### Brouillon et sauvegarde

Toutes vos modifications restent dans un **brouillon** tant que vous n'appuyez pas sur <span class="bouton bouton-action"><span class="mi">save</span> Sauvegarder</span>, dans la barre du haut.

- Le bouton est grisé tant que rien n'a changé.
- Le sous-titre de la barre indique « Score · modifications non sauvegardées » dès qu'une modification est en attente.
- Si le score est incomplet, KapSuivi vous prévient avant d'enregistrer : la fenêtre « Score incomplet » liste les problèmes (aucun résultat, formule invalide, plages incohérentes, règle invalide). Vous choisissez <span class="bouton bouton-plein">Sauvegarder quand même</span> ou <span class="bouton bouton-texte">Continuer l'édition</span>. Un score incomplet s'enregistre, mais il ne se calcule pas entièrement.
- Si vous quittez la page avec des modifications non sauvegardées, la fenêtre « Quitter sans sauvegarder ? » vous demande de choisir entre <span class="bouton bouton-texte">Rester</span> et <span class="bouton bouton-plein">Quitter</span>. Quitter abandonne les modifications.

### Le menu de l'éditeur

Le menu <span class="bouton bouton-icone"><span class="mi">more_vert</span></span> de la barre du haut propose trois actions.

- <span class="bouton bouton-menu"><span class="mi">edit</span> Renommer</span> : change le nom. Le nouveau nom fait partie du brouillon et s'enregistre avec <span class="bouton bouton-action"><span class="mi">save</span> Sauvegarder</span>.
- <span class="bouton bouton-menu"><span class="mi">copy</span> Dupliquer</span> : crée une copie nommée « *nom* (copie) » et l'ouvre. Cette action est grisée (« Sauvegardez d'abord ») tant que le brouillon contient des modifications, car la copie part de la version enregistrée.
- <span class="bouton bouton-menu"><span class="mi">delete_outline</span> Supprimer</span> : supprime définitivement le score, après confirmation. Les bilans déjà réalisés ne sont pas affectés.

!!! warning "Suppression refusée"
    Un score utilisé par un ou plusieurs modèles de bilan ne peut pas être supprimé. La fenêtre « Suppression impossible » liste alors les modèles concernés. Retirez le score de ces modèles, puis recommencez.

### Ajouter, déplacer, modifier et dupliquer des éléments

Le formulaire d'un score est une liste d'éléments ordonnés. Il existe trois sortes d'éléments : les questions, les textes et les résultats de score.

- **Ajouter** : sous la liste, utilisez <span class="bouton bouton-contour"><span class="mi">add</span> Question</span>, <span class="bouton bouton-contour"><span class="mi">notes</span> Texte</span> ou <span class="bouton bouton-contour"><span class="mi">functions</span> Résultat de score</span>. Le nouvel élément se place en dernier. Une fenêtre s'ouvre pour le configurer, puis <span class="bouton bouton-plein"><span class="mi">check</span> Enregistrer</span> l'ajoute au brouillon.
- **Réorganiser** : saisissez la poignée <span class="bouton bouton-icone"><span class="mi">drag_indicator</span></span> à gauche de l'en-tête d'un bloc et faites-le glisser vers sa nouvelle place.
- **Modifier** : <span class="bouton bouton-icone"><span class="mi">edit</span></span> dans l'en-tête du bloc ouvre la même fenêtre que pour la création.
- **Dupliquer** : <span class="bouton bouton-icone"><span class="mi">copy</span></span> insère une copie juste en dessous. Une question ou un résultat copié reçoit le prochain identifiant libre (voir [Les identifiants](#les-identifiants)).
- **Supprimer** : ouvrez l'élément avec <span class="bouton bouton-icone"><span class="mi">edit</span></span>, puis appuyez sur <span class="bouton bouton-contour"><span class="mi">delete_outline</span> Supprimer</span> et confirmez.

Chaque bloc affiche en en-tête l'identifiant de l'élément (ou « Texte »), puis le rendu réel de l'élément, tel qu'il apparaîtra à la saisie. Ce rendu est un aperçu : il ne réagit pas au toucher.

!!! note "Suppression et formules"
    Supprimer une question ou un résultat ne modifie pas les formules qui l'utilisent. Ces formules deviennent invalides et signalent une référence inconnue. De même, si vous changez l'identifiant d'un élément, corrigez vous-même les formules qui le citent.

### Les identifiants

Chaque question et chaque résultat porte un **identifiant**, qui sert à le citer dans les formules. Les textes n'en ont pas.

- KapSuivi propose automatiquement le prochain identifiant libre : `q1`, `q2`… pour les questions, `r1`, `r2`… pour les résultats.
- Vous pouvez le modifier dans le champ **Identifiant** (l'icône d'aide rappelle qu'il sert dans les formules, par exemple `q1 + r2`).
- Un identifiant contient des lettres, des chiffres ou le caractère `_`, et ne commence pas par un chiffre. Il doit être unique dans le score.
- Les mots `IF`, `MIN`, `MAX`, `MOD`, `AND`, `OR` et `NOT` sont réservés, quelle que soit la casse.
- Dans une formule, les identifiants distinguent les majuscules des minuscules : `q1` et `Q1` sont deux références différentes.

L'identifiant n'apparaît pas dans le bilan. Il reste propre au score.

Les libellés, les textes et les interprétations de score bénéficient de la correction orthographique locale, si elle est activée dans les réglages.

## Les éléments du formulaire

### Question à mesure


![Question à mesure : aspect dans l'éditeur](../../assets/champs/score-question-mesure.png){ .champ-img }

![Question à mesure : fenêtre de réglages](../../assets/champs/modal-score-question-mesure.png){ .champ-img }
Une mesure est un nombre que vous saisissez, par exemple une amplitude en degrés ou une ouverture de bouche en millimètres. Dans la fenêtre, choisissez le segment <span class="bouton bouton-segment actif"><span class="mi">straighten</span> Mesure</span> (sélectionné par défaut pour une nouvelle question).

| Réglage | Effet | Remarques |
|---|---|---|
| **Identifiant** | Nom de la question dans les formules. | Proposé automatiquement (`q1`, `q2`…). |
| **Libellé** | Intitulé affiché au-dessus du champ. | Obligatoire. |
| **Unité (optionnelle)** | Texte affiché à droite du champ, par exemple `mm`, `°`, `kg`. | Facultatif. |
| **Minimum (optionnel)** | Borne basse indiquée sous le champ. | Facultatif. |
| **Maximum (optionnel)** | Borne haute indiquée sous le champ. | Facultatif. Doit être supérieur au minimum. |

Le champ accepte les nombres négatifs et les décimales, avec une virgule ou un point. Quand vous renseignez un minimum ou un maximum, le champ affiche l'indication « Entre *min* et *max* » (ou « … » pour une borne absente). Cette indication est informative : KapSuivi ne refuse pas une valeur hors bornes.

Une mesure non renseignée vaut 0 dans les formules.

### Question à choix multiple


![Question à choix multiple : aspect dans l'éditeur](../../assets/champs/score-question-choix-multiple.png){ .champ-img }

![Question à choix multiple : fenêtre de réglages](../../assets/champs/modal-score-question-choix-multiple.png){ .champ-img }
Un choix multiple propose des cases à cocher. Chaque option porte une valeur. La valeur de la question est la **somme des valeurs des options cochées**. Choisissez le segment <span class="bouton bouton-segment"><span class="mi">check_box</span> Choix multiple</span>.

| Réglage | Effet | Remarques |
|---|---|---|
| **Identifiant**, **Libellé** | Comme pour une mesure. | Libellé obligatoire. |
| **Compact** (interrupteur) | Affiche le libellé et les options sur une seule ligne, sous forme de boutons segmentés. | Un seul mot par option. |
| **Option 1**, **Option 2**… | Libellé de chaque option. | Obligatoire. |
| **Valeur** | Valeur comptée quand l'option est cochée. | Obligatoire. Nombre, négatif ou décimal accepté. |
| <span class="bouton bouton-texte"><span class="mi">add</span> Ajouter une option</span> | Ajoute une ligne d'option. | |
| <span class="bouton bouton-icone"><span class="mi">remove_circle_outline</span></span> | Retire l'option (infobulle « Retirer »). | Désactivé quand il ne reste qu'une option. |

Une question comporte donc au moins une option. En mode compact, une option de plus d'un mot est refusée avec le message « Un seul mot en mode compact ». Non compact, chaque option occupe une ligne, avec sa valeur en gris à droite. En compact, la valeur s'affiche dans l'infobulle de l'option.

Aucune case cochée donne 0.

### Question à choix unique


![Question à choix unique : aspect dans l'éditeur](../../assets/champs/score-question-choix-unique.png){ .champ-img }

![Question à choix unique compact : aspect dans l'éditeur](../../assets/champs/score-question-choix-unique-compact.png){ .champ-img }

![Question à choix unique : fenêtre de réglages](../../assets/champs/modal-score-question-choix-unique.png){ .champ-img }
Un choix unique propose des boutons radio. La valeur de la question est **la valeur de l'option choisie**. Choisissez le segment <span class="bouton bouton-segment"><span class="mi">radio_button_checked</span> Choix unique</span>.

Les réglages sont les mêmes que pour le choix multiple : **Identifiant**, **Libellé**, **Compact**, et la liste des options avec leur **Valeur**. Un clic sur l'option déjà choisie la désélectionne. Dans ce cas la question n'est pas renseignée et vaut 0.

!!! note "Modifier le type d'une question"
    Dans la fenêtre d'une question, les trois segments Mesure, Choix multiple et Choix unique changent le type de la question. Les réglages qui ne concernent pas le type retenu ne sont pas enregistrés.

### Texte


![Texte de style titre : aspect dans l'éditeur](../../assets/champs/score-texte-titre.png){ .champ-img }

![Texte de style titre : fenêtre de réglages](../../assets/champs/modal-score-texte-titre.png){ .champ-img }

![Texte simple : aspect dans l'éditeur](../../assets/champs/score-texte.png){ .champ-img }

![Texte simple : fenêtre de réglages](../../assets/champs/modal-score-texte.png){ .champ-img }
Un texte ne se calcule pas. Il sert à donner une consigne, à titrer une partie ou à regrouper des éléments.

| Réglage | Effet |
|---|---|
| <span class="bouton bouton-segment actif"><span class="mi">notes</span> Texte</span> / <span class="bouton bouton-segment"><span class="mi">title</span> Titre</span> | Style du bloc. « Texte » (par défaut) affiche un paragraphe. « Titre » affiche un titre en couleur principale. |
| <span class="bouton bouton-segment"><span class="mi">format_bold</span> Gras</span> | Met le texte en gras. |
| <span class="bouton bouton-segment"><span class="mi">format_italic</span> Italique</span> | Met le texte en italique. |
| **Texte** | Contenu, de 3 à 10 lignes de saisie. Obligatoire. |

Les segments Gras et Italique se combinent. Le champ de saisie montre un aperçu de la mise en forme.

Un texte de style **Titre** a un rôle supplémentaire à la réalisation : il ouvre un **groupe repliable**. Les éléments qui le suivent, jusqu'au titre suivant, se placent dans un cadre clair que vous repliez avec le chevron. Replié, le groupe indique « N éléments » et conserve vos saisies. Les éléments placés avant le premier titre, et un titre sans élément à sa suite, restent à plat. L'éditeur lui-même n'affiche pas de repli.

### Résultat de score


![Résultat de score : aspect dans l'éditeur](../../assets/champs/score-resultat.png){ .champ-img }

![Résultat de score : fenêtre de réglages](../../assets/champs/modal-score-resultat.png){ .champ-img }
Un résultat est une valeur calculée par une formule. Un score peut en contenir plusieurs. Utilisez <span class="bouton bouton-contour"><span class="mi">functions</span> Résultat de score</span>.

| Réglage | Effet | Remarques |
|---|---|---|
| **Identifiant** | Nom du résultat dans les formules et dans l'interprétation. | Proposé automatiquement (`r1`, `r2`…). |
| **Libellé** | Intitulé affiché devant la valeur. | Obligatoire. |
| **Formule** | Calcul du résultat. | Voir [Les formules](#les-formules). |
| **Unité (optionnelle)** | Texte ajouté après la valeur, par exemple `points` ou `%`. | Facultatif. |
| **Décimales** | Nombre de décimales affichées : 0, 1, 2 ou 3. | 0 par défaut. |

Dans l'éditeur, le bloc d'un résultat affiche la formule (« = q2/q1*100 »), ou « Formule à définir » si elle est vide. La valeur arrondie n'est qu'un affichage : le calcul interne garde toutes ses décimales.

Un résultat peut utiliser des questions et d'autres résultats, quel que soit leur ordre dans le formulaire.

## Les formules

### Saisir une formule

Le champ **Formule** (ou **Condition** pour une règle d'interprétation) vérifie ce que vous tapez en direct.

- Une ligne verte « Formule valide » apparaît quand la formule est correcte.
- Une ligne rouge décrit le problème et indique, quand c'est possible, la position du caractère fautif (« position 7 »).
- Sous le champ, des pastilles portent les identifiants disponibles. Touchez ou cliquez sur une pastille pour insérer l'identifiant à l'emplacement du curseur. Un résultat n'y voit pas son propre identifiant.
- Un encadré rappelle la syntaxe.

La vérification porte sur la syntaxe, sur l'existence des identifiants cités et sur les références circulaires. Elle ne peut pas prévoir une division par zéro, qui dépend des valeurs saisies.

Une formule invalide n'empêche pas d'enregistrer l'élément. KapSuivi vous le signale à la sauvegarde du score, comme décrit plus haut.

### Syntaxe

| Élément | Écriture | Remarques |
|---|---|---|
| Nombres | `12`, `0.5` | Le séparateur décimal est le **point**. La virgule sépare les arguments d'une fonction. |
| Questions et résultats | `q1`, `r1` | Par leur identifiant. |
| Opérations | `+`  `-`  `*`  `/`  `MOD` | `MOD` donne le reste de la division. La division ou le `MOD` par zéro est une erreur. Le signe `-` s'utilise aussi devant une valeur (`-q1`). |
| Comparaisons | `=`  `!=`  `<`  `<=`  `>`  `>=` | `<>` est accepté comme synonyme de `!=`. Une comparaison vaut 1 si elle est vraie, 0 sinon. |
| Logique | `AND`  `OR`  `NOT` | Vrai = 1 (toute valeur différente de 0), faux = 0. |
| Condition | `IF(condition, si vrai, si faux)` | Exactement 3 arguments. Seule la branche retenue est calculée. |
| Minimum, maximum | `MIN(a, b, …)`  `MAX(a, b, …)` | Au moins 2 arguments. |
| Parenthèses | `( )` | Pour regrouper. |

Les mots-clés (`MOD`, `IF`, `AND`…) s'écrivent en majuscules ou en minuscules. Une formule compte 1 000 caractères au maximum.

Il n'existe pas de booléen « vrai » ou « faux » : on utilise 1 et 0.

L'ordre de calcul, du plus faible au plus fort : `OR`, `AND`, les comparaisons, `+ -`, `* / MOD`, puis le signe `-` et `NOT`. `NOT` s'applique donc à la valeur qui le suit immédiatement : écrivez `NOT (q1 = 0)` et non `NOT q1 = 0`. En cas de doute, ajoutez des parenthèses.

!!! note "Valeurs non renseignées"
    Une question non renseignée vaut **0** : elle peut être sans objet pour un patient. Pensez-y quand une formule divise par une question. Tant que la question n'est pas remplie, la division par 0 donne l'erreur « Division par zéro ».

### Références entre résultats

Un résultat peut citer un autre résultat, avant ou après lui. KapSuivi calcule d'abord les résultats dont les autres dépendent. Si un résultat dépend d'un résultat en erreur, il est lui aussi en erreur (« Dépend de r1, en erreur »).

Deux résultats qui se citent l'un l'autre, directement ou à travers d'autres résultats, forment une **référence circulaire**. La formule est alors refusée avec le message « Référence circulaire entre résultats ».

### Messages d'erreur

| Message | Cause |
|---|---|
| Formule vide | Aucune formule saisie (signalé à la sauvegarde). |
| Caractère inattendu '…' | Un caractère interdit, par exemple `!` seul, `%` ou `;`. |
| Nombre décimal incomplet | Un nombre terminé par un point, comme `5.`. |
| Lexème inattendu '…' | Un élément mal placé, ou deux valeurs qui se suivent sans opérateur. |
| Expression incomplète | La formule se termine trop tôt, par exemple `q1 +`. |
| ')' attendue / ')' attendue pour fermer les arguments | Parenthèse manquante. |
| '(' attendue après le nom de fonction | `IF`, `MIN` ou `MAX` sans parenthèse. |
| IF attend exactement 3 arguments… | Le nombre d'arguments de `IF` n'est pas 3. |
| MIN (ou MAX) attend au moins 2 arguments… | Un seul argument. |
| Sous-champ inconnu '…' | Un identifiant qui n'existe pas dans le score. |
| Référence circulaire entre résultats | Voir ci-dessus. |
| Formule trop longue (1000 caractères au maximum) | |
| Division par zéro / Modulo par zéro | Apparaît au calcul, selon les valeurs saisies. |
| Résultat non fini (NaN ou infini) | Le calcul ne donne pas un nombre utilisable. |

Une erreur de calcul n'arrête rien : le résultat concerné affiche « Calcul impossible : » suivi du message, et les autres résultats se calculent normalement.

### Exemples

Le modèle de démonstration « Score TRMR antérieur » contient deux mesures et un rapport :

| Identifiant | Type | Libellé | Réglages |
|---|---|---|---|
| `q1` | Mesure | Ouverture de bouche confortable | unité `mm` |
| `q2` | Mesure | Ouverture de bouche pointe de la langue au palais | unité `mm` |
| `r1` | Résultat de score | Ratio antérieur | formule `q2/q1*100`, 0 décimale |

Avec `q1` = 40 mm et `q2` = 30 mm, le résultat `r1` vaut 75. Tant que `q1` est vide, `r1` affiche « Calcul impossible : Division par zéro ». Pour éviter ce message, écrivez :

```
IF(q1 = 0, 0, q2/q1*100)
```

Autres exemples :

| Formule | Effet |
|---|---|
| `q1 + q2 + q3` | Somme de trois questions. |
| `r1 + r2` | Somme de deux résultats. |
| `MAX(q1, q2)` | La plus grande de deux valeurs. |
| `IF(q1 > 10 AND q2 > 10, 1, 0)` | Vaut 1 si les deux mesures dépassent 10, sinon 0. |
| `q1 MOD 2` | Reste de la division de `q1` par 2. |

## L'interprétation

L'interprétation donne un sens au résultat : un niveau, une couleur, une phrase. Un score n'a **qu'une interprétation**, dans la section **Interprétation**. Elle fonctionne selon deux modes, choisis avec les segments <span class="bouton bouton-segment actif"><span class="mi">linear_scale</span> Simple</span> et <span class="bouton bouton-segment"><span class="mi">rule</span> Avancé</span>.

Changer de mode ne supprime rien : les plages du mode simple et les règles du mode avancé sont toutes conservées.

La couleur d'une plage ou d'une règle se choisit parmi 12 couleurs (rouge, rose, violet, violet foncé, indigo, bleu, bleu clair, sarcelle, vert, orange, marron, gris bleu), ou « Aucune couleur » avec la pastille barrée. Elle est facultative.

### Mode simple : des plages sur un résultat

Le mode simple associe des plages de valeurs à un résultat.

1. Dans la liste **Résultat interprété**, choisissez le résultat à lire. S'il n'y en a pas, le premier résultat du score est utilisé. Sans aucun résultat, la section vous invite à en ajouter un.
2. Ajoutez des plages avec <span class="bouton bouton-contour"><span class="mi">add</span> Ajouter une plage</span>. Touchez une plage existante pour la modifier.

Une plage comporte :

| Réglage | Effet | Remarques |
|---|---|---|
| **Minimum** | Début de la plage. | **Inclus**. Proposé à la création : le maximum de la dernière plage, ou 0 pour la première. |
| **Maximum** | Fin de la plage. | **Exclu**, sauf pour la dernière plage où il est **inclus**. Doit être supérieur au minimum. |
| **Texte d'interprétation** | Phrase affichée quand le résultat tombe dans la plage. | Obligatoire, 1 à 3 lignes. |
| **Couleur (optionnelle)** | Couleur du texte et du cadre de l'interprétation. | Facultative. |

Une plage s'écrit donc `[ min ; max [`, et la dernière `[ min ; max ]`. Avec les plages `[0 ; 25[`, `[25 ; 51[` et `[51 ; 100]`, la valeur 25 est dans la deuxième, la valeur 100 dans la dernière.

Les plages s'affichent triées par minimum. Si vos plages ne se suivent pas, un encadré d'avertissement signale :

- « Trou entre *a* et *b* » : une valeur n'appartient à aucune plage ;
- « Chevauchement entre « *texte* » et « *texte* » » ;
- une borne maximum qui n'est pas supérieure au minimum.

Ces avertissements n'empêchent pas la sauvegarde. Une valeur hors de toute plage donne « Hors interprétation ».

Le score « Score TRMR antérieur » utilise quatre plages sur `r1` : de 0 à 25 (restriction sévère), de 25 à 51 (restriction modérée), de 51 à 81 (mobilité fonctionnelle normale) et de 81 à 100 (aucune restriction), chacune avec sa couleur. Un `r1` de 75 tombe dans la troisième plage.

Sans aucune plage, seule la valeur du résultat s'affiche : « Aucune plage : seule la valeur du résultat sera affichée ».

### Mode avancé : des règles ordonnées

Le mode avancé convient quand l'interprétation dépend de plusieurs résultats ou de réponses précises. Il repose sur une liste de **règles testées dans l'ordre**. La **première condition vraie** donne l'interprétation, et les règles suivantes ne sont plus regardées.

Ajoutez une règle avec <span class="bouton bouton-contour"><span class="mi">add</span> Ajouter une règle</span>. Chaque règle apparaît dans un bloc « Règle 1 », « Règle 2 »… Faites-la glisser par la poignée <span class="bouton bouton-icone"><span class="mi">drag_indicator</span></span> pour changer l'ordre, et modifiez-la avec <span class="bouton bouton-icone"><span class="mi">edit</span></span>.

Une règle comporte :

| Réglage | Effet | Remarques |
|---|---|---|
| **Condition** | Formule qui doit être vraie (différente de 0). | Même syntaxe que les formules. Elle peut citer toutes les questions et tous les résultats. Exemple : `r1 >= 10 AND q3 = 0`. |
| **Texte d'interprétation** | Phrase affichée quand la règle est retenue. | Obligatoire. |
| **Couleur (optionnelle)** | Couleur de l'interprétation. | Facultative. |

Comme les règles sont testées dans l'ordre, placez les conditions les plus précises en premier. Sans règle, aucune interprétation n'est proposée. Si aucune condition n'est vraie, le score affiche « Hors interprétation ». Une règle dont la condition est invalide ou dépend d'un résultat en erreur est ignorée, et l'erreur s'affiche en rouge sous l'interprétation.

En mode avancé, seul le texte de la règle s'affiche : il n'y a pas de valeur interprétée mise en avant.

## Tester un score

Le bouton <span class="bouton bouton-plein"><span class="mi">play_arrow</span> Tester le score</span>, en bas de l'éditeur, ouvre une fenêtre « Tester « *nom du score* » ». Il est grisé tant que le score n'a aucun résultat.

- La fenêtre présente le formulaire tel qu'il apparaîtra à la saisie : les questions, les textes, les groupes repliables sous les titres et les résultats.
- Renseignez les questions. Les résultats se recalculent en direct.
- L'**Interprétation** s'affiche à la fin, avec la valeur du résultat interprété (mode simple) et le texte, dans la couleur choisie. Elle indique « Aucune interprétation définie » ou « Hors interprétation » quand c'est le cas, et liste les erreurs éventuelles en rouge.
- <span class="bouton bouton-texte"><span class="mi">restart_alt</span> Réinitialiser</span> efface toutes les réponses.

Le test utilise votre **brouillon** actuel, même non sauvegardé. Rien n'est enregistré : fermer la fenêtre abandonne les réponses.

## Utiliser un score dans un bilan

### Dans un modèle de bilan

Dans l'éditeur de modèle, le champ **Score** se règle avec <span class="bouton bouton-contour"><span class="mi">swap_horiz</span> Changer de score</span>, qui ouvre la fenêtre « Choisir un score » (recherche, puis <span class="bouton bouton-plein">Choisir ce score</span>). Le libellé du champ reprend le nom du score, tant que vous ne l'avez pas personnalisé.

Dans le modèle, le champ affiche le bouton <span class="bouton bouton-contour"><span class="mi">play_arrow</span> Réaliser</span>, qui ouvre un essai sans rien enregistrer, puis la liste des résultats (« — ») et « Interprétation : à réaliser ». « Score introuvable » signale un score supprimé ou absent.

### Pendant la réalisation d'un bilan

Dans un bilan, le champ Score présente :

1. le bouton <span class="bouton bouton-contour"><span class="mi">play_arrow</span> Réaliser</span> ;
2. la liste des résultats, avec « — » tant que le score n'est pas réalisé ;
3. le cadre **Interprétation**, qui indique « À réaliser » tant qu'aucune réponse n'est saisie ;
4. le champ **Commentaire**, une zone de texte libre de 2 à 4 lignes.

Le bouton <span class="bouton bouton-contour">Réaliser</span> ouvre une fenêtre qui contient le formulaire du score. Chaque réponse s'enregistre au fil de l'eau : il n'y a ni Valider ni Annuler. <span class="bouton bouton-texte"><span class="mi">restart_alt</span> Réinitialiser</span> efface les réponses. Appuyez sur <span class="bouton bouton-plein">Fermer</span> pour revenir au bilan.

Le bilan **enregistre les résultats calculés**. Il ne les recalcule pas à chaque affichage.

L'interprétation proposée suit vos réponses. Vous pouvez la corriger :

- <span class="bouton bouton-icone"><span class="mi">edit</span></span> (infobulle « Modifier l'interprétation ») ouvre une fenêtre « Interprétation » où vous réécrivez le texte, puis <span class="bouton bouton-plein">Enregistrer</span>. La couleur de la proposition est conservée.
- Une fois modifiée, l'interprétation ne suit plus les réponses. Le bouton <span class="bouton bouton-texte"><span class="mi">restore</span> Rétablir la proposition</span> la remplace par le calcul à partir des réponses enregistrées.

Cette modification n'est possible que lorsque le champ contient déjà une valeur, c'est-à-dire après une réponse ou un commentaire.

### Dans le PDF

Dans le PDF du bilan, le score apparaît dans un cadre gris : chaque résultat (« *libellé* : *valeur* »), l'interprétation dans sa couleur (ajustée au besoin pour rester lisible sur fond blanc), puis le commentaire en italique. Un score sans réponse ni commentaire est traité comme un champ non rempli.

La case **Exporter le détail des scores en annexe**, dans le formulaire d'export PDF, ajoute pour chaque score réalisé une **annexe** à la fin du document. Le corps du PDF garde son rendu et ajoute la mention « Score complet en annexe *N* ». L'annexe commence sur une nouvelle page. Elle reproduit le formulaire tel que vous l'avez rempli (textes, titres, options cochées avec leur valeur, résultats), puis l'interprétation et le commentaire. Les annexes sont numérotées dans l'ordre du document.

## Un bilan garde sa propre copie du score

Quand vous créez un bilan, KapSuivi copie la définition du score **telle qu'elle est à ce moment-là** dans la fiche du champ. Le bilan lit toujours cette copie, jamais la bibliothèque.

- Modifier, renommer ou supprimer un score dans la Base Bilan ne change pas les bilans déjà créés : leurs questions, leurs formules et leurs plages restent celles d'origine.
- Un nouveau bilan, créé après la modification, utilise la nouvelle version.
- Si le score est introuvable au moment de la création du bilan, le champ affiche « Score indisponible » et rien ne peut y être saisi.

C'est ce qui permet de supprimer un score de la bibliothèque, une fois retiré des modèles, sans abîmer l'historique de vos patients.
