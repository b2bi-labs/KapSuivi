# Workflow Git multi-environnement

## Branche de travail : `develop` uniquement

- **Tout le travail se fait sur `develop`** : commits et `push` directement sur
  `develop`, sans créer de branche de fonctionnalité.
- **Rien sur `main` à ce stade** : ne jamais commiter, pousser, merger ni ouvrir
  de pull request vers `main`, et ne pas le proposer. Cette règle tient jusqu'à
  ce que l'utilisateur décide explicitement du contraire.

Le dépôt est travaillé depuis **deux environnements** :

- **Kiro Web (remote)** — sessions dans le navigateur.
- **Kiro IDE (local)** — sessions sur la machine locale.

Le risque principal est d'ouvrir une session sur un environnement alors que
l'autre a déjà poussé de nouveaux commits, ce qui crée des conflits difficiles
à résoudre.

## Vérification de la branche distante

Un hook (`.kiro/hooks/check-remote-commits.json`) vérifie automatiquement
l'état de la branche distante **en local (Kiro IDE)** :

- au démarrage d'une nouvelle session (`SessionStart`) ;
- à la reprise d'une conversation existante (`UserPromptSubmit`), au maximum
  une fois par heure.

**⚠️ Les hooks ne s'exécutent pas sur Kiro Web.** Le hook ne couvre donc que
les sessions locales.

## Règle pour les sessions Kiro Web (à ma charge)

Comme le hook ne tourne pas sur Web, **au début de chaque session de travail
sur Kiro Web — et avant de commencer à modifier du code — je dois vérifier
manuellement que la branche distante n'a pas de nouveaux commits** par rapport
au local :

```bash
branch=$(git branch --show-current)
git fetch --quiet origin "$branch"
behind=$(git rev-list --count "HEAD..origin/$branch")
ahead=$(git rev-list --count "origin/$branch..HEAD")
```

- Si `behind > 0` : prévenir l'utilisateur qu'il y a des commits distants à
  récupérer (`git pull`) avant de travailler.
- Si `behind > 0` **et** `ahead > 0` : la branche a divergé → recommander
  `git pull --rebase` et résoudre avant toute modification.
- Si tout est à jour : on peut travailler.

Ne jamais lancer de `pull`/`rebase` automatiquement sans l'accord de
l'utilisateur ; se contenter d'avertir et de proposer.
