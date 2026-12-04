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

## Vérification de la branche distante : manuelle, sur les deux environnements

Il n'existe **plus de hook automatique** : l'ancien hook
`.kiro/hooks/check-remote-commits.json` a été supprimé par l'utilisateur
(décembre 2026). La vérification est donc **à ma charge, manuellement, sur Kiro
Web comme sur Kiro IDE local**. Je dois la faire — et avant de commencer à
modifier du code — :

- **au début de chaque session** de travail ;
- **à la reprise d'une conversation existante** (nouveau message après une
  pause), au cas où l'autre environnement aurait poussé entre-temps ;
- **régulièrement pendant une session longue** et, dans tous les cas, **juste
  avant de pousser** (`git fetch` puis comparaison, pour ne pas écraser ni
  diverger).

En pratique, une vérification **au maximum une fois par heure** suffit, sauf
juste avant un `push` où elle est systématique.

```bash
branch=$(git branch --show-current)
git fetch --quiet origin "$branch"
behind=$(git rev-list --count "HEAD..origin/$branch")
ahead=$(git rev-list --count "origin/$branch..HEAD")
```

Sous PowerShell (machine locale Windows) :

```powershell
$b = git branch --show-current
git fetch --quiet origin $b
$behind = git rev-list --count "HEAD..origin/$b"
$ahead = git rev-list --count "origin/$b..HEAD"
```

- Si `behind > 0` **et** `ahead > 0` : la branche a **divergé** → recommander
  `git pull --rebase` et résoudre avant toute modification.
- Si `behind > 0` seul : des commits distants sont à **récupérer** (`git pull`)
  avant de travailler.
- Si `ahead > 0` seul : des commits locaux ne sont **pas encore poussés** →
  proposer `git push` pour que l'autre environnement les récupère.
- Si tout est à jour : on peut travailler.

Ne jamais lancer de `pull`/`rebase`/`push` automatiquement sans l'accord de
l'utilisateur ; se contenter d'avertir et de proposer (sauf un `push` que
l'utilisateur vient explicitement de demander).
