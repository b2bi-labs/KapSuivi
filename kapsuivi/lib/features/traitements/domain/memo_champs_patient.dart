import 'package:intl/intl.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/ins_validator.dart';

/// Champ de la fiche patient pouvant être **marqué mémo** pour un traitement
/// (spec `memo-suivi`, R2.1a et design §2.2).
///
/// [cle] est une constante **stable**, enregistrée dans
/// `traitement_memo_patient.champ_patient` : elle ne dépend pas du nom de
/// colonne SQL, pour qu'un renommage de colonne ne casse pas les lignes
/// existantes. `id`, `uuid`, dates, `archive` et `avatarPath` ne sont pas
/// éligibles.
enum ChampPatientMemo {
  nom('nom', 'Nom'),
  prenom('prenom', 'Prénom'),
  dateNaissance('dateNaissance', 'Date de naissance'),
  numeroSecu('numeroSecu', 'NIR'),
  email('email', 'Courriel'),
  sexe('sexe', 'Sexe'),
  medecinTraitant('medecinTraitant', 'Médecin traitant'),
  antecedents('antecedents', 'Antécédents'),
  antecedentsFamiliaux('antecedentsFamiliaux', 'Antécédents familiaux'),
  traitementsEnCours('traitementsEnCours', 'Traitements en cours'),
  activiteProfession('activiteProfession', 'Activité / profession'),
  loisirs('loisirs', 'Loisirs'),
  habitudesConsommation(
      'habitudesConsommation', 'Habitudes de consommation');

  const ChampPatientMemo(this.cle, this.libelle);

  /// Clé stockée en base.
  final String cle;

  /// Libellé affiché.
  final String libelle;

  /// Le champ de clé [cle], ou null si elle est inconnue (clé d'une version
  /// future : ignorée à l'affichage).
  static ChampPatientMemo? depuisCle(String cle) {
    for (final c in values) {
      if (c.cle == cle) return c;
    }
    return null;
  }

  /// Valeur de ce champ pour [p], prête à l'affichage ; null si elle n'est pas
  /// renseignée. Date au format `dd/MM/yyyy`, NIR formaté comme dans la fiche.
  String? valeur(Patient p) {
    String? texte(String? v) {
      final t = v?.trim();
      return t == null || t.isEmpty ? null : t;
    }

    return switch (this) {
      nom => texte(p.nom),
      prenom => texte(p.prenom),
      dateNaissance => DateFormat('dd/MM/yyyy').format(p.dateNaissance),
      numeroSecu => p.numeroSecu == null || p.numeroSecu!.trim().isEmpty
          ? null
          : InsValidator.format(p.numeroSecu!),
      email => texte(p.email),
      sexe => switch (p.sexe) {
          'M' => 'Homme',
          'F' => 'Femme',
          'ND' => 'Non défini',
          _ => null,
        },
      medecinTraitant => texte(p.medecinTraitant),
      antecedents => texte(p.antecedents),
      antecedentsFamiliaux => texte(p.antecedentsFamiliaux),
      traitementsEnCours => texte(p.traitementsEnCours),
      activiteProfession => texte(p.activiteProfession),
      loisirs => texte(p.loisirs),
      habitudesConsommation => texte(p.habitudesConsommation),
    };
  }
}
