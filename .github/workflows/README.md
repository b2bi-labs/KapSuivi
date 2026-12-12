# Workflows de build

| Fichier | Produit | Déclenchement | Artefact |
|---|---|---|---|
| `android.yml` | APK + AAB signés | manuel, tag `v*` | `kapsuivi-android` |
| `windows.yml` | MSIX signé (installation directe) + `kapsuivi.cer` | manuel, tag `v*` | `kapsuivi-windows` |
| `windows-store.yml` | MSIX non signé pour le Microsoft Store | manuel | `kapsuivi-windows-store` |

Les artefacts se téléchargent depuis la page du run (onglet **Actions**), pendant 30 jours.

> **Lancement manuel.** Le bouton **Run workflow** n'apparaît que pour les
> workflows présents sur la branche par défaut du dépôt (`main`). Le
> déclenchement par tag (`git tag v0.1.0 && git push origin v0.1.0`) fonctionne
> depuis le commit du tag, sans rien fusionner sur `main`. `windows-store.yml`
> n'a pas de tag : il demande d'être présent sur `main`.

## Où saisir les secrets et variables

Dépôt GitHub > **Settings** > **Secrets and variables** > **Actions**.
Secrets : onglet *Secrets*. Variables : onglet *Variables*.

En ligne de commande (CLI `gh` connecté avec les droits d'administration du
dépôt), depuis le dossier du dépôt :

```bash
gh secret set NOM_DU_SECRET < fichier       # valeur lue depuis un fichier
gh secret set NOM_DU_SECRET --body 'valeur' # valeur courte
gh variable set NOM --body 'valeur'
gh secret list ; gh variable list           # vérifier (les valeurs restent cachées)
```

Les secrets ne se relisent jamais : pour en changer un, on le recrée.
**Ne commitez jamais** un keystore, un `.pfx`, un mot de passe ou un fichier
base64 de clé. Supprimez les fichiers base64 temporaires après usage.

## 1. Android (`android.yml`)

Quatre secrets :

| Secret | Contenu |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | le keystore `.jks` encodé en base64 |
| `ANDROID_KEYSTORE_PASSWORD` | mot de passe du keystore |
| `ANDROID_KEY_ALIAS` | alias de la clé (`kapsuivi`) |
| `ANDROID_KEY_PASSWORD` | mot de passe de la clé |

**Réutilisez le keystore de distribution existant**
(`%USERPROFILE%\.kapsuivi\kapsuivi-release.jks`, voir `.kiro/steering/security.md`) :
une application installée ne se met à jour que si la signature est la même.

PowerShell (Windows) :

```powershell
$jks = "$env:USERPROFILE\.kapsuivi\kapsuivi-release.jks"
[Convert]::ToBase64String([IO.File]::ReadAllBytes($jks)) | Set-Content -NoNewline keystore.b64
Get-Content -Raw keystore.b64 | gh secret set ANDROID_KEYSTORE_BASE64
gh secret set ANDROID_KEYSTORE_PASSWORD   # la valeur est demandée à la saisie
gh secret set ANDROID_KEY_ALIAS --body 'kapsuivi'
gh secret set ANDROID_KEY_PASSWORD        # idem
Remove-Item keystore.b64
```

Linux / macOS : remplacer l'encodage par `base64 -w0 kapsuivi-release.jks > keystore.b64`.

Sans ces secrets, le workflow génère une clé jetable : l'artefact s'appelle
alors `kapsuivi-android-TEST-cle-jetable`, il est installable mais **à ne jamais
publier** (la signature change à chaque run).

## 2. Windows signé (`windows.yml`)

Deux secrets :

| Secret | Contenu |
|---|---|
| `WINDOWS_CERT_PFX_BASE64` | certificat de signature `.pfx` encodé en base64 |
| `WINDOWS_CERT_PASSWORD` | mot de passe du `.pfx` |

Création d'un certificat auto-signé durable (PowerShell, **une seule fois**).
L'éditeur (`CN=KapSuivi`) doit rester le même d'une version à l'autre : sinon
Windows refuse la mise à jour et impose une désinstallation, qui **efface les
données** de l'application.

```powershell
$c = New-SelfSignedCertificate -Type Custom -Subject 'CN=KapSuivi' `
  -KeyUsage DigitalSignature -FriendlyName 'KapSuivi' `
  -CertStoreLocation 'Cert:\CurrentUser\My' `
  -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3','2.5.29.19={text}') `
  -NotAfter (Get-Date).AddYears(10)
Export-PfxCertificate -Cert $c -FilePath kapsuivi.pfx `
  -Password (Read-Host -AsSecureString 'Mot de passe du .pfx')
[Convert]::ToBase64String([IO.File]::ReadAllBytes('kapsuivi.pfx')) | Set-Content -NoNewline kapsuivi.b64

Get-Content -Raw kapsuivi.b64 | gh secret set WINDOWS_CERT_PFX_BASE64
gh secret set WINDOWS_CERT_PASSWORD       # le même mot de passe
Remove-Item kapsuivi.b64
```

Conservez `kapsuivi.pfx` et son mot de passe **hors du dépôt et hors de la
machine** (gestionnaire de mots de passe, coffre) : le perdre oblige à changer
d'éditeur.

Installation d'un MSIX sur un poste (une fois, en administrateur), avec le
`kapsuivi.cer` livré dans l'artefact :

```powershell
Import-Certificate -FilePath kapsuivi.cer -CertStoreLocation Cert:\LocalMachine\TrustedPeople
```

puis double-clic sur le `.msix`. Sans les secrets, un certificat jetable est
généré (artefact `kapsuivi-windows-TEST-certificat-jetable`, test seulement).

## 3. Microsoft Store (`windows-store.yml`)

Trois **variables** (pas des secrets : ces valeurs sont publiques sur la
fiche Store), recopiées de Partner Center > Produit > **Identité du produit** :

| Variable | Champ Partner Center |
|---|---|
| `STORE_IDENTITY_NAME` | `Package/Identity/Name` |
| `STORE_PUBLISHER` | `Package/Properties/Publisher` (commence par `CN=`) |
| `STORE_PUBLISHER_DISPLAY_NAME` | `Package/Properties/PublisherDisplayName` |

```bash
gh variable set STORE_IDENTITY_NAME --body '<Package/Identity/Name>'
gh variable set STORE_PUBLISHER --body 'CN=<GUID>'
gh variable set STORE_PUBLISHER_DISPLAY_NAME --body '<PublisherDisplayName>'
```

Le paquet n'est pas signé : le Store le signe à la publication. Il a une
identité différente du MSIX de la section 2 : les deux s'installent côte à côte
et ne partagent pas leurs données (passage de l'un à l'autre par un `.ksbak`).
La version du paquet est `majeur.mineur.correctif.0` ; chaque soumission doit
augmenter le numéro de version du `pubspec.yaml`.

## Droits

Seules les personnes ayant un accès en **écriture** au dépôt peuvent lancer les
workflows ou pousser un tag, et seuls les administrateurs gèrent les secrets.
Une personne en écriture pourrait toutefois modifier un workflow pour lire les
secrets : n'accordez ce droit qu'à des personnes de confiance. Les artefacts
et les journaux d'un dépôt public sont lisibles par tout compte GitHub.
