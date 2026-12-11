# Exporter une sauvegarde

L'export crée un fichier unique, chiffré avec votre pass, qui contient vos données. Son nom suit le modèle `KapSuivi-AAAAMMJJ-HHMM.ksbak`.

1. Ouvrez <span class="onglet"><span class="mi">settings</span> Paramètres</span>, groupe **Sauvegarde et restauration**.
2. Appuyez sur <span class="bouton bouton-menu"><span class="mi">backup</span> Exporter une sauvegarde</span>.
3. Saisissez votre code PIN. KapSuivi le demande à chaque export.
4. Lisez l'avertissement (le fichier contient toutes les données patient, il est chiffré avec votre pass, le pass doit être conservé à part), puis appuyez sur <span class="bouton bouton-texte">Continuer</span>.
5. Si c'est votre première sauvegarde (ou si vous avez généré un nouveau pass), l'écran **Clé de sauvegarde** s'ouvre. Notez ou imprimez le pass, cochez **J'ai noté ou imprimé ce pass**, puis appuyez sur <span class="bouton bouton-plein">Confirmer</span>. Sans cette confirmation, la sauvegarde n'a pas lieu.
6. Choisissez l'emplacement d'enregistrement du fichier. Sous Windows, ce choix se fait avant la création du fichier. Sous Android et iOS, il se fait à la fin.
7. Attendez la fin de l'opération. Une fenêtre et une notification indiquent la progression. Vous pouvez fermer la fenêtre avec <span class="bouton bouton-plein">Masquer</span> : l'export continue.

KapSuivi relit le fichier avant de le conserver. Un fichier qui ne passe pas ce contrôle n'est pas gardé, et KapSuivi vous le signale. À la fin, la fenêtre affiche « Sauvegarde créée et vérifiée » et le nombre de patients, de traitements, de bilans, de modèles et de médias. Si des fichiers manquaient sur l'appareil ou étaient illisibles, la fenêtre les liste en avertissement.

![Groupe Sauvegarde et restauration des Paramètres](../assets/captures/parametres-sauvegarde.png){ .capture-img }

!!! warning "Une sauvegarde sur l'appareil ne vous protège pas de sa perte"
    Copiez le fichier sur un support extérieur à l'appareil (disque externe, clé USB chiffrée, espace sécurisé de votre choix). Le fichier est chiffré, mais il contient toutes vos données : rangez-le avec le même soin que vos dossiers papier.

!!! note "Sauvegarde très volumineuse sur mobile"
    Sous Android et iOS, le fichier est d'abord construit en mémoire avant d'être enregistré. Une très grosse sauvegarde peut dépasser la mémoire disponible de l'appareil et échouer.

Pensez aussi à relever votre pass : voir [Clé de sauvegarde](cle-de-sauvegarde.md).