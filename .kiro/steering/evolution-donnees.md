# Évolution des données : règles de conception

Deux règles décidées le 4 décembre 2026, après le passage à la clé enveloppée par le PIN. Elles s'appliquent à toute spec, tâche et conception à venir.

> **Dernière exception (4 décembre 2026).** Le passage à `flutter_secure_storage` 11 (et `file_picker` 13) se fait **une dernière fois avec perte du coffre**, par le même rituel (export .ksbak, installation, « Réinitialiser les données », nouveau PIN, import). Décision explicite de l'utilisateur, pour être sur une version officiellement supportée. Cette exception **ne crée pas de précédent** : les règles ci-dessous s'appliquent à tout le reste.

## 1. Le rituel « sauvegarde, réinitialisation, réimport » ne se refera plus

Le passage de décembre 2026 (export `.ksbak`, installation propre, nouveau PIN, restauration) était **exceptionnel** : les données ne comptaient encore que sur un seul appareil de test et le coût d'un échec était faible. Avec des données réelles sur des appareils réels, ce n'est **probablement plus jamais possible**.

- **Ne pas concevoir** une évolution (clés, format de média, stockage, plugin, schéma, nouveau PIN) en comptant sur « l'utilisateur exporte, réinstalle et restaure ».
- Toute évolution doit se faire **sur place, sans perte**, au lancement ou à la première utilisation de la nouvelle version : ancien format lu, nouveau format écrit, reprise possible après interruption, rien de supprimé avant d'avoir vérifié le nouveau.
- Le `.ksbak` reste un **filet de sécurité** (à recommander avant une mise à jour risquée), pas un moyen de migration prévu.
- Le bouton « Réinitialiser les données » de l'écran « Données illisibles » reste un dernier recours en cas de panne, jamais une étape d'une procédure de mise à jour.
- Conséquence sur les dépendances : une montée de version qui change le stockage (par exemple `flutter_secure_storage` de la version 9 à la version 11) ne se fait que si la **lecture de l'ancien stockage est démontrée sans perte**, sinon on reste sur la version actuelle.

## 2. Les migrations de schéma redeviennent obligatoires, rétrocompatibles

Les migrations des schémas 1 à 5 ont été supprimées (la base de production est en schéma 6 ; `onUpgrade` lève `SchemaTropAncienException` sous la version 6). **À partir de maintenant**, comme avant :

- Tout changement de schéma incrémente `AppDatabase.versionSchema` et ajoute une étape `if (from < N)` dans `onUpgrade` qui **migre les données existantes** (valeurs de remplissage, reconstruction de table avec `TableMigration`, etc.).
- Chaque migration est **testée** depuis le schéma précédent avec des données (schéma de départ créé à la main, comme le faisait `sync_ready_migration_test` avant son retrait), y compris l'intégrité des clés étrangères par `uuid`.
- Une sauvegarde `.ksbak` d'un schéma **plus ancien que l'application** (à partir de la version 6) doit rester restaurable : la restauration ouvre la base et laisse Drift la migrer. Une sauvegarde d'un schéma **plus récent** est refusée.
- Même exigence pour les **autres formats persistants** (`.enc`, `.ksbak`, enveloppe de clé, JSON des modèles et des scores) : lecture de l'ancienne version, écriture de la courante, version écrite dans le fichier.
- Ne jamais supprimer le code d'une migration tant qu'une installation ou une sauvegarde de cette version peut exister. Les supprimer reste une décision explicite de l'utilisateur, consignée dans la spec.
