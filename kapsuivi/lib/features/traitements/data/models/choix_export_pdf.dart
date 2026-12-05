/// Dernier choix d'export PDF d'un traitement, repris à l'export suivant pour
/// éviter de ressaisir la note. Dart pur ; stocké dans les colonnes
/// `export_pdf_*` de `traitements` (`schemaVersion` 7).
class ChoixExportPdf {
  const ChoixExportPdf({
    this.texte = '',
    this.annexesScores = false,
    this.ignorerChampsVides = true,
  });

  final String texte;
  final bool annexesScores;
  final bool ignorerChampsVides;

  @override
  bool operator ==(Object other) =>
      other is ChoixExportPdf &&
      texte == other.texte &&
      annexesScores == other.annexesScores &&
      ignorerChampsVides == other.ignorerChampsVides;

  @override
  int get hashCode => Object.hash(texte, annexesScores, ignorerChampsVides);
}
