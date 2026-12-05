/// Correcteur orthographique local de KapSuivi : Hunspell compilé et embarqué,
/// aucune donnée ne quitte l'appareil.
library;

export 'src/hunspell_natif.dart' show Dictionnaire, HunspellNatif;
export 'src/jetons.dart' show Jeton, doitEtreVerifie, extraireJetons, longueurElision;
export 'src/moteur_orthographe.dart' show MoteurOrthographe;
export 'src/verificateur_texte.dart'
    show MotErrone, VerificateurTexte, chargerTermesAppoint, lireFormesCombinantes;
