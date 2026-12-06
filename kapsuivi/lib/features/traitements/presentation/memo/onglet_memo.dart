import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../../patients/data/repositories/patient_repository.dart';
import '../../data/repositories/memo_repository.dart';
import '../../data/repositories/suivi_repository.dart';
import 'carte_bilan_memo.dart';
import 'carte_note.dart';
import 'carte_rappel_patient.dart';
import 'carte_suivi.dart';
import 'colonnes_cartes.dart';

/// Onglet **Mémo** d'un traitement (spec `memo-suivi`) : un tableau de bord
/// rapide en quatre cartes, dans cet ordre : **Rappel patient**, **Note**,
/// **Bilan mémo**, **Suivi** (R3.1).
///
/// Une carte sans contenu est **masquée**, sans état vide (R3.3) : Rappel
/// patient sans champ marqué ni anniversaire proche, Bilan mémo sans valeur,
/// Suivi sans note. La carte **Note** est toujours affichée (R3.4).
///
/// Mise en page **en colonnes** comme la fiche patient (une à trois selon la
/// largeur, [largeurColonneMin] chacune) : chaque carte, **mesurée à sa hauteur
/// réelle**, va dans la colonne la moins haute ([ColonnesCartes]), donc **aucun
/// vide** entre deux cartes d'une même colonne et des colonnes équilibrées.
class OngletMemo extends ConsumerWidget {
  const OngletMemo({
    super.key,
    required this.traitement,
    required this.patientId,
    required this.onOuvrirSuivi,
    this.aujourdhui,
  });

  final Traitement traitement;

  /// `id` local du patient du traitement (null si l'écran n'a pas pu le lire).
  final int? patientId;

  /// Ouvre l'onglet Suivi (clic sur la carte Suivi, R7.2).
  final VoidCallback onOuvrirSuivi;

  /// Date du jour, injectable pour les tests ; sinon `DateTime.now()`.
  final DateTime? aujourdhui;

  /// Largeur minimale d'une colonne (px), comme les blocs de la fiche patient.
  static const double largeurColonneMin = 360;


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uuid = traitement.uuid;
    final jour = aujourdhui ?? DateTime.now();
    final patient = patientId == null
        ? null
        : ref.watch(patientByIdProvider(patientId!)).valueOrNull;
    final actifs = ref.watch(champsPatientMemoProvider(uuid)).valueOrNull ??
        const <String>{};
    final bilanMemo = ref.watch(bilanMemoProvider(uuid)).valueOrNull ??
        const <LigneBilanMemo>[];
    final notesDuJour = ref.watch(notesDernierJourProvider(uuid));

    final cartes = <Widget>[
      if (patient != null && CarteRappelPatient.aContenu(patient, actifs, jour))
        CarteRappelPatient(
            patient: patient, champsActifs: actifs, aujourdhui: jour),
      CarteNote(traitementUuid: uuid, note: traitement.notesLibres),
      if (bilanMemo.isNotEmpty) CarteBilanMemo(lignes: bilanMemo),
      if (notesDuJour.isNotEmpty)
        CarteSuivi(notes: notesDuJour, onOuvrir: onOuvrirSuivi),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      child: ColonnesCartes(
        largeurColonneMin: largeurColonneMin,
        children: cartes,
      ),
    );
  }
}