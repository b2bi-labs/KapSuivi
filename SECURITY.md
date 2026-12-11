# Politique de sécurité

KapSuivi manipule des données de santé. Nous prenons au sérieux tout signalement de faille de sécurité.

## Versions concernées

KapSuivi est en cours de développement (version 0.1.0). Seule la branche `develop` reçoit des correctifs de sécurité pour le moment.

| Version | Prise en charge |
|---|---|
| `develop` | Oui |
| Versions antérieures | Non |

## Signaler une faille

**Ne signalez pas une faille dans une issue publique.**

Utilisez le signalement privé de GitHub : onglet **Security** du dépôt, puis **Report a vulnerability**. <!-- À ACTIVER : la fonction « Private vulnerability reporting » doit être activée dans les paramètres du dépôt (Settings > Code security). -->

Décrivez le plus précisément possible :

- la nature de la faille et son impact sur les données ;
- les étapes pour la reproduire ;
- la version et la plateforme concernées (Android ou Windows) ;
- si possible, une proposition de correctif.

Ne joignez pas de données réelles de patient. Utilisez des données fictives.

## Ce que vous pouvez attendre

- Un accusé de réception dans un délai de 7 jours.
- Une évaluation de la gravité et une réponse sur les suites à donner.
- Un correctif, puis une publication coordonnée avec vous, si la faille est confirmée.
- Mention de votre nom dans la publication, si vous le souhaitez.

<!-- À VÉRIFIER : délais annoncés. Les 7 jours sont une proposition, à confirmer par les mainteneurs. -->

## Périmètre

Sont concernés :

- l'application KapSuivi (Android et Windows) et son code dans ce dépôt ;
- le chiffrement des données au repos, l'authentification par code PIN et la biométrie ;
- le format de sauvegarde `.ksbak` et le format d'échange `.ksmodele` ;
- le site de documentation.

Ne sont pas concernés :

- les failles de l'appareil ou du système d'exploitation ;
- les attaques nécessitant un accès physique à un appareil déverrouillé ;
- les failles des dépendances tierces. Signalez-les directement à leurs auteurs.

Si une dépendance tierce présente une vulnérabilité critique qui peut nous toucher, vous pouvez nous la signaler par ce canal. Nous mettrons alors à jour la version utilisée dès qu'un correctif existe.

## Disclosure

We ask that you do not publicly disclose a vulnerability before a fix is available, and at the latest 90 days after your report.

---

# Security policy (English)

KapSuivi handles health data. We take every security report seriously.

## Supported versions

KapSuivi is under development (version 0.1.0). For now, only the `develop` branch receives security fixes.

| Version | Supported |
|---|---|
| `develop` | Yes |
| Earlier versions | No |

## Reporting a vulnerability

**Do not report a vulnerability in a public issue.**

Use GitHub's private reporting: open the **Security** tab of the repository, then **Report a vulnerability**. <!-- TO ENABLE: private vulnerability reporting must be turned on in the repository settings (Settings > Code security). -->

Describe the issue as precisely as you can:

- the nature of the vulnerability and its impact on data;
- the steps to reproduce it;
- the affected version and platform (Android or Windows);
- a proposed fix, if you have one.

Do not attach real patient data. Use fictitious data.

## What you can expect

- An acknowledgement within 7 days.
- An assessment of severity and an answer on next steps.
- A fix, then a coordinated publication with you, if the vulnerability is confirmed.
- Credit in the publication, if you wish.

<!-- TO VERIFY: announced timelines. The 7-day target is a proposal, to be confirmed by the maintainers. -->

## Scope

In scope:

- the KapSuivi application (Android and Windows) and its code in this repository;
- encryption of data at rest, PIN authentication and biometric authentication;
- the `.ksbak` backup format and the `.ksmodele` exchange format;
- the documentation site.

Out of scope:

- vulnerabilities in the device or operating system;
- attacks that require physical access to an unlocked device.
- vulnerabilities in third-party dependencies. Report them directly to their authors.

If a third-party dependency has a critical vulnerability that may affect us, you can report it through this channel. We will then update the version we use as soon as a fix is available.

## Disclosure

We ask that you do not publicly disclose a vulnerability before a fix is available, and at the latest 90 days after your report.
