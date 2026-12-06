import 'dart:convert';

import 'agencement_bilan.dart';
import 'definition_champ.dart';
import 'score_definition.dart';
import 'template_definition.dart';

/// Résout la définition **courante** d'un score de la librairie par son `uuid`
/// (null si introuvable).
typedef ResolveurScore = ScoreDefinition? Function(String scoreUuid);

/// Résultat d'une instanciation : sections d'agencement et lignées à créer.
class ResultatInstanciation {
  const ResultatInstanciation({
    required this.sections,
    required this.definitions,
  });

  final List<SectionBilan> sections;
  final List<DefinitionChamp> definitions;
}

/// **Instancie** des sections de modèle en sections d'agencement et en
/// définitions de lignée (design §10.3). Fonction **pure** : réutilisée par la
/// création d'un bilan (tout le modèle) et par l'enrichissement en direct (#8,
/// quelques sections).
///
/// Règles :
///  1. un champ = une **lignée neuve**, y compris en case de tableau et en
///     colonne ;
///  2. champ **hors case** : `suivi` et `memo` reprennent les attributs par
///     défaut du champ (`suivi` seulement si le type s'y prête) ;
///  3. champ **en case** : libellé `''`, `suivi = false`, `memo` = `memo` du
///     tableau (R2.37, §10.5), drapeaux d'agencement à `false` ;
///  4. **score** : `scoreFige` = définition courante résolue par [scoreDe] ;
///     introuvable, la lignée est créée sans définition figée ;
///  5. **body chart** : `params.fondUuid` reste le fond par défaut (le fond
///     effectif d'un bilan vit dans la valeur) ;
///  6. texte fixe, bloc, tableau, colonnes : pas de lignée.
///
/// Tous les `uuid` d'élément sont **neufs** (aucun doublon quand un même modèle
/// ou une même section est instancié plusieurs fois).
ResultatInstanciation instancier(
  List<SectionModele> sections, {
  GenerateurId genererId = uuidV4,
  ResolveurScore? scoreDe,
}) {
  final i = _Instancieur(genererId, scoreDe);
  final out = [
    for (final s in sections)
      SectionBilan(
        uuid: genererId(),
        titre: s.titre,
        elements: [for (final e in s.elements) i.element(e)],
      ),
  ];
  // Un texte lié à un champ, bloc ou tableau suit l'uuid d'agencement de sa
  // cible ; sans cible parmi les sections instanciées, le lien est retiré.
  final liee = AgencementBilan(sections: out)
      .avecLiensRemplaces((modeleUuid) => i.uuidsAgencement[modeleUuid]);
  return ResultatInstanciation(
      sections: liee.sections, definitions: i.definitions);
}

class _Instancieur {
  _Instancieur(this.genererId, this.scoreDe);

  final GenerateurId genererId;
  final ResolveurScore? scoreDe;
  final List<DefinitionChamp> definitions = [];

  /// `uuid` d'élément du modèle → `uuid` de l'élément d'agencement créé.
  final Map<String, String> uuidsAgencement = {};

  ElementBilan _note(ElementModele source, ElementBilan cree) {
    uuidsAgencement[source.uuid] = cree.uuid;
    return cree;
  }

  /// Crée la lignée d'un champ et la mémorise.
  DefinitionChamp _definition(ChampModele c,
      {required bool enCase, required bool memoTableau}) {
    final d = DefinitionChamp(
      ligneeUuid: genererId(),
      type: c.type,
      libelle: enCase ? '' : c.libelle,
      params: _copieParams(c.params),
      suivi: !enCase && c.type.suiviApplicable && c.attributs.suivi,
      memo: enCase ? memoTableau : c.attributs.memo,
      scoreFige: c.type == TypeChamp.score && c.scoreUuid != null
          ? scoreDe?.call(c.scoreUuid!)
          : null,
    );
    definitions.add(d);
    return d;
  }

  ElementBilan element(ElementModele e) => _note(e, _element(e));

  ElementBilan _element(ElementModele e) => switch (e) {
        ChampModele c => ChampBilan(
            uuid: genererId(),
            ligneeUuid:
                _definition(c, enCase: false, memoTableau: false).ligneeUuid,
            desactive: c.attributs.desactive,
            invisiblePdf: c.attributs.invisiblePdf,
          ),
        TexteModele t => _texte(t),
        BlocModele b => BlocBilan(
            uuid: genererId(),
            titre: b.titre,
            desactive: b.attributs.desactive,
            invisiblePdf: b.attributs.invisiblePdf,
            elements: [for (final x in b.elements) element(x)],
          ),
        TableauModele t => TableauBilan(
            uuid: genererId(),
            titre: t.titre,
            desactive: t.attributs.desactive,
            invisiblePdf: t.attributs.invisiblePdf,
            cases: [
              for (final ligne in t.cases)
                [
                  for (final c in ligne)
                    c == null ? null : _enCase(c, t.attributs.memo),
                ],
            ],
          ),
        ColonnesModele c => ColonnesBilan(
            uuid: genererId(),
            titre: c.titre,
            // `attributs` est vide sans titre (R2.43).
            desactive: c.attributs.desactive,
            invisiblePdf: c.attributs.invisiblePdf,
            colonnes: [
              for (final col in c.colonnes) [for (final x in col) element(x)],
            ],
          ),
      };

  /// `lieA` porte provisoirement l'uuid du **modèle** : [instancier] le
  /// remplace par l'uuid d'agencement de la cible une fois tout créé.
  TexteBilan _texte(TexteModele t) => TexteBilan(
        uuid: genererId(),
        contenu: t.contenu,
        gras: t.gras,
        italique: t.italique,
        invisiblePdf: t.invisiblePdf,
        lieA: t.lieA,
      );

  /// Élément d'une case : champ sans libellé ni drapeaux propres, ou texte.
  ElementBilan? _enCase(ElementModele e, bool memoTableau) {
    final cree = _enCaseBrut(e, memoTableau);
    return cree == null ? null : _note(e, cree);
  }

  ElementBilan? _enCaseBrut(ElementModele e, bool memoTableau) => switch (e) {
        ChampModele c => ChampBilan(
            uuid: genererId(),
            ligneeUuid:
                _definition(c, enCase: true, memoTableau: memoTableau)
                    .ligneeUuid,
          ),
        TexteModele t => _texte(t),
        // Une case n'accepte ni bloc ni colonnes (R2.36) : ignoré si un modèle
        // invalide en contient un.
        _ => null,
      };
}

/// Copie profonde des params (aucune liaison avec le modèle source).
Map<String, Object?> _copieParams(Map<String, Object?> params) =>
    Map<String, Object?>.from(jsonDecode(jsonEncode(params)) as Map);
