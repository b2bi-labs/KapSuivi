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

Comme le hook ne tourne pas sur Web, la vérification est **à ma charge
manuellement**. Je dois la faire — et avant de commencer à modifier du code — :

- **au début de chaque session** de travail sur Kiro Web ;
- **à la reprise d'une conversation existante** (nouveau message après une
  pause), au cas où l'environnement local aurait poussé entre-temps ;
- **régulièrement pendant une session longue** et, dans tous les cas, **juste
  avant de pousser** (`git fetch` puis comparaison, pour ne pas écraser ni
  diverger).

En pratique, une vérification **au maximum une fois par heure** suffit (même
cadence que le hook local), sauf juste avant un `push` où elle est
systématique.

```bash
branch=$(git branch --show-current)
git fetch --quiet origin "$branch"
behind=$(git rev-list --count "HEAD..origin/$branch")
ahead=$(git rev-list --count "origin/$branch..HEAD")
```

- Si `behind > 0` **et** `ahead > 0` : la branche a **divergé** → recommander
  `git pull --rebase` et résoudre avant toute modification.
- Si `behind > 0` seul : des commits distants sont à **récupérer** (`git pull`)
  avant de travailler.
- Si `ahead > 0` seul : des commits locaux ne sont **pas encore poussés** →
  proposer `git push` pour que l'environnement local les récupère.
- Si tout est à jour : on peut travailler.

Ne jamais lancer de `pull`/`rebase`/`push` automatiquement sans l'accord de
l'utilisateur ; se contenter d'avertir et de proposer (sauf un `push` que
l'utilisateur vient explicitement de demander).
