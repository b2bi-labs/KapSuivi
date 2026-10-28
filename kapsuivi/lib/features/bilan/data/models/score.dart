import 'package:drift/drift.dart';

/// Librairie de **scores** — méta-champs de calcul partagés (R4).
///
/// Un score est une **entité partagée** référencée par plusieurs templates
/// (via `scoreUuid` dans le JSON du template). Sa [definition] (JSON) décrit :
///  - les **sous-champs valués** (mesures, cases/radios porteurs d'une valeur),
///    chacun avec un **identifiant local au score** (découplé des `ligneeUuid`
///    des champs de bilan) servant de référence dans la formule ;
///  - la **formule** (expression : `+ - * / MOD IF MIN MAX`, `IF` ternaire,
///    littéraux numériques, booléen = 0/1) ;
///  - les **plages d'interprétation** contiguës (texte + couleur optionnelle).
///
/// Côté template (vivant) : modifier un score se **propage** aux templates qui
/// le référencent (R4.7). Côté bilan réalisé : la définition est **figée au
/// niveau lignée** (`traitementChampsBilan.definitionScoreFigee`, design §9.4).
///
/// Table **sync-ready**. Le data class généré s'appellera `Score`.
/// Réf. : `.kiro/specs/bilan/design.md` §9.2, `requirements.md` R4.
class Scores extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text().unique()();

  TextColumn get nom => text()();

  /// Définition complète du score (sous-champs valués + formule + plages
  /// d'interprétation), sérialisée en JSON.
  TextColumn get definition => text()();

  DateTimeColumn get dateCreation => dateTime()();
  DateTimeColumn get dateMiseAJour => dateTime()();
}
