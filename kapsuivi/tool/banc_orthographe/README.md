# Banc d'essai orthographe (Hunspell + Dicollecte)

Mesure ce que donne le correcteur de l'application (Hunspell + dictionnaire
français Dicollecte + liste d'appoint) sur du vocabulaire de kinésithérapie, et
aide à enrichir la liste d'appoint.

## Lancer

```powershell
powershell -ExecutionPolicy Bypass -File tool/banc_orthographe/preparer.ps1   # une fois
cd tool/banc_orthographe
$env:PYTHONUTF8='1'
.venv\Scripts\python.exe bench.py                       # Dicollecte seul
.venv\Scripts\python.exe bench.py --appoint             # + termes_kine.txt (comme l'application)
.venv\Scripts\python.exe bench.py --appoint --termes corpus\termes_validation.tsv --sortie resultats\validation
.venv\Scripts\python.exe verifier_appoint.py [--formes] [--nettoyer]
```

`preparer.ps1` télécharge `fr-classique` (Dicollecte 7.0) dans `dico/` et
installe `cyhunspell` (Hunspell natif) et `psutil` dans `.venv/`. Les dossiers
`dico/`, `.venv/` et `resultats/` sont ignorés par git.

## Les trois fichiers à faire vivre

| Fichier | Rôle | Règle |
|---|---|---|
| `assets/orthographe/termes_kine.txt` | **Liste d'appoint** chargée par l'application | Ajouter ici les termes refusés à tort |
| `corpus/termes.tsv` | Termes d'**entraînement** : ceux qui ont servi à bâtir la liste | Score optimiste, il ne prouve rien seul |
| `corpus/termes_validation.tsv` | Termes de **validation**, écrits sans regarder la liste | Mesure la généralisation. Ne jamais les copier dans la liste pour « améliorer le score » |

`corpus/fautes.tsv` (fautes de frappe et correction attendue) et
`corpus/phrases.txt` (phrases cliniques correctes) complètent la mesure.

## Enrichir la liste d'appoint

1. Repérer les mots refusés à tort : lancer `bench.py --appoint` avec la
   validation, lire `resultats/<dossier>/rejets_termes.tsv`, ou collecter des
   mots réels des modèles de bilan.
2. Ajouter une ligne à `termes_kine.txt` : `terme` ou `terme<TAB>exemple`
   (l'exemple est un mot connu dont le terme copie les pluriels et féminins ;
   voir l'en-tête du fichier). Pour une famille de composés (« ilio-… »), ajouter
   le préfixe à une ligne `@combinantes`.
3. `verifier_appoint.py --formes` : signale les termes déjà connus
   (`--nettoyer` les retire), les exemples inconnus et les formes obtenues.
4. Ajouter de **nouveaux** termes à `termes_validation.tsv` et relancer la
   mesure : le taux de rejet doit baisser sur ces termes aussi.

## État mesuré (Windows, Hunspell 1.7)

| Jeu | Dicollecte seul | + liste d'appoint |
|---|---:|---:|
| Entraînement, hors sigles et noms propres (422 mots) | 14,5 % rejetés | 0 % (attendu : la liste est bâtie dessus) |
| **Validation (99 mots)** | **54,5 % rejetés** | **39,4 % rejetés** |
| Phrases cliniques (463 mots) | 5,0 % | 0,2 % |
| Fautes de frappe détectées (86) | 100 % | 100 % |
| Bonne correction en 1er / dans les 3 premières | 81 % / 94 % | 83 % / 95 % |

Le taux sur la **validation** est le chiffre qui compte : il reste élevé. Les
mots refusés sont surtout des familles productives (`-algie`, `-ite`,
`-ectomie`, `-thérapie`, `-graphie`) et des adjectifs techniques. Une
augmentation de la liste par extraction de lexiques ouverts (Wikidata,
Wiktionnaire) est la suite logique.

## Limites

- Les fautes de `fautes.tsv` sont des erreurs simples (une ou deux lettres).
  Les accords (« douleurs aigus ») et les homophones ne sont pas détectés par
  Hunspell.
- Les durées sont celles de ce PC. Une tablette Android sera plus lente.
- Le banc reproduit la logique de l'application (liste d'appoint, préfixes
  combinants) mais pas le découpage en mots ni les suggestions d'accents :
  la vérification de bout en bout se fait par l'application.
