// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PatientsTable extends Patients with TableInfo<$PatientsTable, Patient> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PatientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prenomMeta = const VerificationMeta('prenom');
  @override
  late final GeneratedColumn<String> prenom = GeneratedColumn<String>(
    'prenom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateNaissanceMeta = const VerificationMeta(
    'dateNaissance',
  );
  @override
  late final GeneratedColumn<DateTime> dateNaissance =
      GeneratedColumn<DateTime>(
        'date_naissance',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _numeroSecuMeta = const VerificationMeta(
    'numeroSecu',
  );
  @override
  late final GeneratedColumn<String> numeroSecu = GeneratedColumn<String>(
    'numero_secu',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sexeMeta = const VerificationMeta('sexe');
  @override
  late final GeneratedColumn<String> sexe = GeneratedColumn<String>(
    'sexe',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _medecinTraitantMeta = const VerificationMeta(
    'medecinTraitant',
  );
  @override
  late final GeneratedColumn<String> medecinTraitant = GeneratedColumn<String>(
    'medecin_traitant',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _antecedentsMeta = const VerificationMeta(
    'antecedents',
  );
  @override
  late final GeneratedColumn<String> antecedents = GeneratedColumn<String>(
    'antecedents',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _antecedentsFamiliauxMeta =
      const VerificationMeta('antecedentsFamiliaux');
  @override
  late final GeneratedColumn<String> antecedentsFamiliaux =
      GeneratedColumn<String>(
        'antecedents_familiaux',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _traitementsEnCoursMeta =
      const VerificationMeta('traitementsEnCours');
  @override
  late final GeneratedColumn<String> traitementsEnCours =
      GeneratedColumn<String>(
        'traitements_en_cours',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _activiteProfessionMeta =
      const VerificationMeta('activiteProfession');
  @override
  late final GeneratedColumn<String> activiteProfession =
      GeneratedColumn<String>(
        'activite_profession',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _loisirsMeta = const VerificationMeta(
    'loisirs',
  );
  @override
  late final GeneratedColumn<String> loisirs = GeneratedColumn<String>(
    'loisirs',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _habitudesConsommationMeta =
      const VerificationMeta('habitudesConsommation');
  @override
  late final GeneratedColumn<String> habitudesConsommation =
      GeneratedColumn<String>(
        'habitudes_consommation',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _avatarPathMeta = const VerificationMeta(
    'avatarPath',
  );
  @override
  late final GeneratedColumn<String> avatarPath = GeneratedColumn<String>(
    'avatar_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateCreationMeta = const VerificationMeta(
    'dateCreation',
  );
  @override
  late final GeneratedColumn<DateTime> dateCreation = GeneratedColumn<DateTime>(
    'date_creation',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMiseAJourMeta = const VerificationMeta(
    'dateMiseAJour',
  );
  @override
  late final GeneratedColumn<DateTime> dateMiseAJour =
      GeneratedColumn<DateTime>(
        'date_mise_a_jour',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _archiveMeta = const VerificationMeta(
    'archive',
  );
  @override
  late final GeneratedColumn<bool> archive = GeneratedColumn<bool>(
    'archive',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archive" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    nom,
    prenom,
    dateNaissance,
    numeroSecu,
    email,
    sexe,
    medecinTraitant,
    antecedents,
    antecedentsFamiliaux,
    traitementsEnCours,
    activiteProfession,
    loisirs,
    habitudesConsommation,
    avatarPath,
    dateCreation,
    dateMiseAJour,
    archive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'patients';
  @override
  VerificationContext validateIntegrity(
    Insertable<Patient> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('prenom')) {
      context.handle(
        _prenomMeta,
        prenom.isAcceptableOrUnknown(data['prenom']!, _prenomMeta),
      );
    } else if (isInserting) {
      context.missing(_prenomMeta);
    }
    if (data.containsKey('date_naissance')) {
      context.handle(
        _dateNaissanceMeta,
        dateNaissance.isAcceptableOrUnknown(
          data['date_naissance']!,
          _dateNaissanceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dateNaissanceMeta);
    }
    if (data.containsKey('numero_secu')) {
      context.handle(
        _numeroSecuMeta,
        numeroSecu.isAcceptableOrUnknown(data['numero_secu']!, _numeroSecuMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('sexe')) {
      context.handle(
        _sexeMeta,
        sexe.isAcceptableOrUnknown(data['sexe']!, _sexeMeta),
      );
    }
    if (data.containsKey('medecin_traitant')) {
      context.handle(
        _medecinTraitantMeta,
        medecinTraitant.isAcceptableOrUnknown(
          data['medecin_traitant']!,
          _medecinTraitantMeta,
        ),
      );
    }
    if (data.containsKey('antecedents')) {
      context.handle(
        _antecedentsMeta,
        antecedents.isAcceptableOrUnknown(
          data['antecedents']!,
          _antecedentsMeta,
        ),
      );
    }
    if (data.containsKey('antecedents_familiaux')) {
      context.handle(
        _antecedentsFamiliauxMeta,
        antecedentsFamiliaux.isAcceptableOrUnknown(
          data['antecedents_familiaux']!,
          _antecedentsFamiliauxMeta,
        ),
      );
    }
    if (data.containsKey('traitements_en_cours')) {
      context.handle(
        _traitementsEnCoursMeta,
        traitementsEnCours.isAcceptableOrUnknown(
          data['traitements_en_cours']!,
          _traitementsEnCoursMeta,
        ),
      );
    }
    if (data.containsKey('activite_profession')) {
      context.handle(
        _activiteProfessionMeta,
        activiteProfession.isAcceptableOrUnknown(
          data['activite_profession']!,
          _activiteProfessionMeta,
        ),
      );
    }
    if (data.containsKey('loisirs')) {
      context.handle(
        _loisirsMeta,
        loisirs.isAcceptableOrUnknown(data['loisirs']!, _loisirsMeta),
      );
    }
    if (data.containsKey('habitudes_consommation')) {
      context.handle(
        _habitudesConsommationMeta,
        habitudesConsommation.isAcceptableOrUnknown(
          data['habitudes_consommation']!,
          _habitudesConsommationMeta,
        ),
      );
    }
    if (data.containsKey('avatar_path')) {
      context.handle(
        _avatarPathMeta,
        avatarPath.isAcceptableOrUnknown(data['avatar_path']!, _avatarPathMeta),
      );
    }
    if (data.containsKey('date_creation')) {
      context.handle(
        _dateCreationMeta,
        dateCreation.isAcceptableOrUnknown(
          data['date_creation']!,
          _dateCreationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dateCreationMeta);
    }
    if (data.containsKey('date_mise_a_jour')) {
      context.handle(
        _dateMiseAJourMeta,
        dateMiseAJour.isAcceptableOrUnknown(
          data['date_mise_a_jour']!,
          _dateMiseAJourMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dateMiseAJourMeta);
    }
    if (data.containsKey('archive')) {
      context.handle(
        _archiveMeta,
        archive.isAcceptableOrUnknown(data['archive']!, _archiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Patient map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Patient(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      prenom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prenom'],
      )!,
      dateNaissance: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_naissance'],
      )!,
      numeroSecu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero_secu'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      sexe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sexe'],
      ),
      medecinTraitant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medecin_traitant'],
      ),
      antecedents: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}antecedents'],
      ),
      antecedentsFamiliaux: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}antecedents_familiaux'],
      ),
      traitementsEnCours: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}traitements_en_cours'],
      ),
      activiteProfession: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activite_profession'],
      ),
      loisirs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loisirs'],
      ),
      habitudesConsommation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}habitudes_consommation'],
      ),
      avatarPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_path'],
      ),
      dateCreation: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_creation'],
      )!,
      dateMiseAJour: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_mise_a_jour'],
      )!,
      archive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archive'],
      )!,
    );
  }

  @override
  $PatientsTable createAlias(String alias) {
    return $PatientsTable(attachedDatabase, alias);
  }
}

class Patient extends DataClass implements Insertable<Patient> {
  final int id;
  final String uuid;
  final String nom;
  final String prenom;
  final DateTime dateNaissance;
  final String? numeroSecu;
  final String? email;

  /// Genre : 'M', 'F', 'ND' (non déterminé), ou null si jamais renseigné.
  final String? sexe;
  final String? medecinTraitant;
  final String? antecedents;
  final String? antecedentsFamiliaux;
  final String? traitementsEnCours;
  final String? activiteProfession;
  final String? loisirs;
  final String? habitudesConsommation;

  /// Chemin relatif vers la photo avatar (ex: `avatars/<uuid>.jpg`)
  final String? avatarPath;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  final bool archive;
  const Patient({
    required this.id,
    required this.uuid,
    required this.nom,
    required this.prenom,
    required this.dateNaissance,
    this.numeroSecu,
    this.email,
    this.sexe,
    this.medecinTraitant,
    this.antecedents,
    this.antecedentsFamiliaux,
    this.traitementsEnCours,
    this.activiteProfession,
    this.loisirs,
    this.habitudesConsommation,
    this.avatarPath,
    required this.dateCreation,
    required this.dateMiseAJour,
    required this.archive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['nom'] = Variable<String>(nom);
    map['prenom'] = Variable<String>(prenom);
    map['date_naissance'] = Variable<DateTime>(dateNaissance);
    if (!nullToAbsent || numeroSecu != null) {
      map['numero_secu'] = Variable<String>(numeroSecu);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || sexe != null) {
      map['sexe'] = Variable<String>(sexe);
    }
    if (!nullToAbsent || medecinTraitant != null) {
      map['medecin_traitant'] = Variable<String>(medecinTraitant);
    }
    if (!nullToAbsent || antecedents != null) {
      map['antecedents'] = Variable<String>(antecedents);
    }
    if (!nullToAbsent || antecedentsFamiliaux != null) {
      map['antecedents_familiaux'] = Variable<String>(antecedentsFamiliaux);
    }
    if (!nullToAbsent || traitementsEnCours != null) {
      map['traitements_en_cours'] = Variable<String>(traitementsEnCours);
    }
    if (!nullToAbsent || activiteProfession != null) {
      map['activite_profession'] = Variable<String>(activiteProfession);
    }
    if (!nullToAbsent || loisirs != null) {
      map['loisirs'] = Variable<String>(loisirs);
    }
    if (!nullToAbsent || habitudesConsommation != null) {
      map['habitudes_consommation'] = Variable<String>(habitudesConsommation);
    }
    if (!nullToAbsent || avatarPath != null) {
      map['avatar_path'] = Variable<String>(avatarPath);
    }
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    map['archive'] = Variable<bool>(archive);
    return map;
  }

  PatientsCompanion toCompanion(bool nullToAbsent) {
    return PatientsCompanion(
      id: Value(id),
      uuid: Value(uuid),
      nom: Value(nom),
      prenom: Value(prenom),
      dateNaissance: Value(dateNaissance),
      numeroSecu: numeroSecu == null && nullToAbsent
          ? const Value.absent()
          : Value(numeroSecu),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      sexe: sexe == null && nullToAbsent ? const Value.absent() : Value(sexe),
      medecinTraitant: medecinTraitant == null && nullToAbsent
          ? const Value.absent()
          : Value(medecinTraitant),
      antecedents: antecedents == null && nullToAbsent
          ? const Value.absent()
          : Value(antecedents),
      antecedentsFamiliaux: antecedentsFamiliaux == null && nullToAbsent
          ? const Value.absent()
          : Value(antecedentsFamiliaux),
      traitementsEnCours: traitementsEnCours == null && nullToAbsent
          ? const Value.absent()
          : Value(traitementsEnCours),
      activiteProfession: activiteProfession == null && nullToAbsent
          ? const Value.absent()
          : Value(activiteProfession),
      loisirs: loisirs == null && nullToAbsent
          ? const Value.absent()
          : Value(loisirs),
      habitudesConsommation: habitudesConsommation == null && nullToAbsent
          ? const Value.absent()
          : Value(habitudesConsommation),
      avatarPath: avatarPath == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarPath),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
      archive: Value(archive),
    );
  }

  factory Patient.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Patient(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      nom: serializer.fromJson<String>(json['nom']),
      prenom: serializer.fromJson<String>(json['prenom']),
      dateNaissance: serializer.fromJson<DateTime>(json['dateNaissance']),
      numeroSecu: serializer.fromJson<String?>(json['numeroSecu']),
      email: serializer.fromJson<String?>(json['email']),
      sexe: serializer.fromJson<String?>(json['sexe']),
      medecinTraitant: serializer.fromJson<String?>(json['medecinTraitant']),
      antecedents: serializer.fromJson<String?>(json['antecedents']),
      antecedentsFamiliaux: serializer.fromJson<String?>(
        json['antecedentsFamiliaux'],
      ),
      traitementsEnCours: serializer.fromJson<String?>(
        json['traitementsEnCours'],
      ),
      activiteProfession: serializer.fromJson<String?>(
        json['activiteProfession'],
      ),
      loisirs: serializer.fromJson<String?>(json['loisirs']),
      habitudesConsommation: serializer.fromJson<String?>(
        json['habitudesConsommation'],
      ),
      avatarPath: serializer.fromJson<String?>(json['avatarPath']),
      dateCreation: serializer.fromJson<DateTime>(json['dateCreation']),
      dateMiseAJour: serializer.fromJson<DateTime>(json['dateMiseAJour']),
      archive: serializer.fromJson<bool>(json['archive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'nom': serializer.toJson<String>(nom),
      'prenom': serializer.toJson<String>(prenom),
      'dateNaissance': serializer.toJson<DateTime>(dateNaissance),
      'numeroSecu': serializer.toJson<String?>(numeroSecu),
      'email': serializer.toJson<String?>(email),
      'sexe': serializer.toJson<String?>(sexe),
      'medecinTraitant': serializer.toJson<String?>(medecinTraitant),
      'antecedents': serializer.toJson<String?>(antecedents),
      'antecedentsFamiliaux': serializer.toJson<String?>(antecedentsFamiliaux),
      'traitementsEnCours': serializer.toJson<String?>(traitementsEnCours),
      'activiteProfession': serializer.toJson<String?>(activiteProfession),
      'loisirs': serializer.toJson<String?>(loisirs),
      'habitudesConsommation': serializer.toJson<String?>(
        habitudesConsommation,
      ),
      'avatarPath': serializer.toJson<String?>(avatarPath),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
      'archive': serializer.toJson<bool>(archive),
    };
  }

  Patient copyWith({
    int? id,
    String? uuid,
    String? nom,
    String? prenom,
    DateTime? dateNaissance,
    Value<String?> numeroSecu = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> sexe = const Value.absent(),
    Value<String?> medecinTraitant = const Value.absent(),
    Value<String?> antecedents = const Value.absent(),
    Value<String?> antecedentsFamiliaux = const Value.absent(),
    Value<String?> traitementsEnCours = const Value.absent(),
    Value<String?> activiteProfession = const Value.absent(),
    Value<String?> loisirs = const Value.absent(),
    Value<String?> habitudesConsommation = const Value.absent(),
    Value<String?> avatarPath = const Value.absent(),
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
    bool? archive,
  }) => Patient(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    nom: nom ?? this.nom,
    prenom: prenom ?? this.prenom,
    dateNaissance: dateNaissance ?? this.dateNaissance,
    numeroSecu: numeroSecu.present ? numeroSecu.value : this.numeroSecu,
    email: email.present ? email.value : this.email,
    sexe: sexe.present ? sexe.value : this.sexe,
    medecinTraitant: medecinTraitant.present
        ? medecinTraitant.value
        : this.medecinTraitant,
    antecedents: antecedents.present ? antecedents.value : this.antecedents,
    antecedentsFamiliaux: antecedentsFamiliaux.present
        ? antecedentsFamiliaux.value
        : this.antecedentsFamiliaux,
    traitementsEnCours: traitementsEnCours.present
        ? traitementsEnCours.value
        : this.traitementsEnCours,
    activiteProfession: activiteProfession.present
        ? activiteProfession.value
        : this.activiteProfession,
    loisirs: loisirs.present ? loisirs.value : this.loisirs,
    habitudesConsommation: habitudesConsommation.present
        ? habitudesConsommation.value
        : this.habitudesConsommation,
    avatarPath: avatarPath.present ? avatarPath.value : this.avatarPath,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
    archive: archive ?? this.archive,
  );
  Patient copyWithCompanion(PatientsCompanion data) {
    return Patient(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      nom: data.nom.present ? data.nom.value : this.nom,
      prenom: data.prenom.present ? data.prenom.value : this.prenom,
      dateNaissance: data.dateNaissance.present
          ? data.dateNaissance.value
          : this.dateNaissance,
      numeroSecu: data.numeroSecu.present
          ? data.numeroSecu.value
          : this.numeroSecu,
      email: data.email.present ? data.email.value : this.email,
      sexe: data.sexe.present ? data.sexe.value : this.sexe,
      medecinTraitant: data.medecinTraitant.present
          ? data.medecinTraitant.value
          : this.medecinTraitant,
      antecedents: data.antecedents.present
          ? data.antecedents.value
          : this.antecedents,
      antecedentsFamiliaux: data.antecedentsFamiliaux.present
          ? data.antecedentsFamiliaux.value
          : this.antecedentsFamiliaux,
      traitementsEnCours: data.traitementsEnCours.present
          ? data.traitementsEnCours.value
          : this.traitementsEnCours,
      activiteProfession: data.activiteProfession.present
          ? data.activiteProfession.value
          : this.activiteProfession,
      loisirs: data.loisirs.present ? data.loisirs.value : this.loisirs,
      habitudesConsommation: data.habitudesConsommation.present
          ? data.habitudesConsommation.value
          : this.habitudesConsommation,
      avatarPath: data.avatarPath.present
          ? data.avatarPath.value
          : this.avatarPath,
      dateCreation: data.dateCreation.present
          ? data.dateCreation.value
          : this.dateCreation,
      dateMiseAJour: data.dateMiseAJour.present
          ? data.dateMiseAJour.value
          : this.dateMiseAJour,
      archive: data.archive.present ? data.archive.value : this.archive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Patient(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nom: $nom, ')
          ..write('prenom: $prenom, ')
          ..write('dateNaissance: $dateNaissance, ')
          ..write('numeroSecu: $numeroSecu, ')
          ..write('email: $email, ')
          ..write('sexe: $sexe, ')
          ..write('medecinTraitant: $medecinTraitant, ')
          ..write('antecedents: $antecedents, ')
          ..write('antecedentsFamiliaux: $antecedentsFamiliaux, ')
          ..write('traitementsEnCours: $traitementsEnCours, ')
          ..write('activiteProfession: $activiteProfession, ')
          ..write('loisirs: $loisirs, ')
          ..write('habitudesConsommation: $habitudesConsommation, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour, ')
          ..write('archive: $archive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    nom,
    prenom,
    dateNaissance,
    numeroSecu,
    email,
    sexe,
    medecinTraitant,
    antecedents,
    antecedentsFamiliaux,
    traitementsEnCours,
    activiteProfession,
    loisirs,
    habitudesConsommation,
    avatarPath,
    dateCreation,
    dateMiseAJour,
    archive,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Patient &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.nom == this.nom &&
          other.prenom == this.prenom &&
          other.dateNaissance == this.dateNaissance &&
          other.numeroSecu == this.numeroSecu &&
          other.email == this.email &&
          other.sexe == this.sexe &&
          other.medecinTraitant == this.medecinTraitant &&
          other.antecedents == this.antecedents &&
          other.antecedentsFamiliaux == this.antecedentsFamiliaux &&
          other.traitementsEnCours == this.traitementsEnCours &&
          other.activiteProfession == this.activiteProfession &&
          other.loisirs == this.loisirs &&
          other.habitudesConsommation == this.habitudesConsommation &&
          other.avatarPath == this.avatarPath &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour &&
          other.archive == this.archive);
}

class PatientsCompanion extends UpdateCompanion<Patient> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> nom;
  final Value<String> prenom;
  final Value<DateTime> dateNaissance;
  final Value<String?> numeroSecu;
  final Value<String?> email;
  final Value<String?> sexe;
  final Value<String?> medecinTraitant;
  final Value<String?> antecedents;
  final Value<String?> antecedentsFamiliaux;
  final Value<String?> traitementsEnCours;
  final Value<String?> activiteProfession;
  final Value<String?> loisirs;
  final Value<String?> habitudesConsommation;
  final Value<String?> avatarPath;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  final Value<bool> archive;
  const PatientsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.nom = const Value.absent(),
    this.prenom = const Value.absent(),
    this.dateNaissance = const Value.absent(),
    this.numeroSecu = const Value.absent(),
    this.email = const Value.absent(),
    this.sexe = const Value.absent(),
    this.medecinTraitant = const Value.absent(),
    this.antecedents = const Value.absent(),
    this.antecedentsFamiliaux = const Value.absent(),
    this.traitementsEnCours = const Value.absent(),
    this.activiteProfession = const Value.absent(),
    this.loisirs = const Value.absent(),
    this.habitudesConsommation = const Value.absent(),
    this.avatarPath = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
    this.archive = const Value.absent(),
  });
  PatientsCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String nom,
    required String prenom,
    required DateTime dateNaissance,
    this.numeroSecu = const Value.absent(),
    this.email = const Value.absent(),
    this.sexe = const Value.absent(),
    this.medecinTraitant = const Value.absent(),
    this.antecedents = const Value.absent(),
    this.antecedentsFamiliaux = const Value.absent(),
    this.traitementsEnCours = const Value.absent(),
    this.activiteProfession = const Value.absent(),
    this.loisirs = const Value.absent(),
    this.habitudesConsommation = const Value.absent(),
    this.avatarPath = const Value.absent(),
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
    this.archive = const Value.absent(),
  }) : uuid = Value(uuid),
       nom = Value(nom),
       prenom = Value(prenom),
       dateNaissance = Value(dateNaissance),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<Patient> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? nom,
    Expression<String>? prenom,
    Expression<DateTime>? dateNaissance,
    Expression<String>? numeroSecu,
    Expression<String>? email,
    Expression<String>? sexe,
    Expression<String>? medecinTraitant,
    Expression<String>? antecedents,
    Expression<String>? antecedentsFamiliaux,
    Expression<String>? traitementsEnCours,
    Expression<String>? activiteProfession,
    Expression<String>? loisirs,
    Expression<String>? habitudesConsommation,
    Expression<String>? avatarPath,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
    Expression<bool>? archive,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (nom != null) 'nom': nom,
      if (prenom != null) 'prenom': prenom,
      if (dateNaissance != null) 'date_naissance': dateNaissance,
      if (numeroSecu != null) 'numero_secu': numeroSecu,
      if (email != null) 'email': email,
      if (sexe != null) 'sexe': sexe,
      if (medecinTraitant != null) 'medecin_traitant': medecinTraitant,
      if (antecedents != null) 'antecedents': antecedents,
      if (antecedentsFamiliaux != null)
        'antecedents_familiaux': antecedentsFamiliaux,
      if (traitementsEnCours != null)
        'traitements_en_cours': traitementsEnCours,
      if (activiteProfession != null) 'activite_profession': activiteProfession,
      if (loisirs != null) 'loisirs': loisirs,
      if (habitudesConsommation != null)
        'habitudes_consommation': habitudesConsommation,
      if (avatarPath != null) 'avatar_path': avatarPath,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
      if (archive != null) 'archive': archive,
    });
  }

  PatientsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? nom,
    Value<String>? prenom,
    Value<DateTime>? dateNaissance,
    Value<String?>? numeroSecu,
    Value<String?>? email,
    Value<String?>? sexe,
    Value<String?>? medecinTraitant,
    Value<String?>? antecedents,
    Value<String?>? antecedentsFamiliaux,
    Value<String?>? traitementsEnCours,
    Value<String?>? activiteProfession,
    Value<String?>? loisirs,
    Value<String?>? habitudesConsommation,
    Value<String?>? avatarPath,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
    Value<bool>? archive,
  }) {
    return PatientsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      dateNaissance: dateNaissance ?? this.dateNaissance,
      numeroSecu: numeroSecu ?? this.numeroSecu,
      email: email ?? this.email,
      sexe: sexe ?? this.sexe,
      medecinTraitant: medecinTraitant ?? this.medecinTraitant,
      antecedents: antecedents ?? this.antecedents,
      antecedentsFamiliaux: antecedentsFamiliaux ?? this.antecedentsFamiliaux,
      traitementsEnCours: traitementsEnCours ?? this.traitementsEnCours,
      activiteProfession: activiteProfession ?? this.activiteProfession,
      loisirs: loisirs ?? this.loisirs,
      habitudesConsommation:
          habitudesConsommation ?? this.habitudesConsommation,
      avatarPath: avatarPath ?? this.avatarPath,
      dateCreation: dateCreation ?? this.dateCreation,
      dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
      archive: archive ?? this.archive,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (prenom.present) {
      map['prenom'] = Variable<String>(prenom.value);
    }
    if (dateNaissance.present) {
      map['date_naissance'] = Variable<DateTime>(dateNaissance.value);
    }
    if (numeroSecu.present) {
      map['numero_secu'] = Variable<String>(numeroSecu.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (sexe.present) {
      map['sexe'] = Variable<String>(sexe.value);
    }
    if (medecinTraitant.present) {
      map['medecin_traitant'] = Variable<String>(medecinTraitant.value);
    }
    if (antecedents.present) {
      map['antecedents'] = Variable<String>(antecedents.value);
    }
    if (antecedentsFamiliaux.present) {
      map['antecedents_familiaux'] = Variable<String>(
        antecedentsFamiliaux.value,
      );
    }
    if (traitementsEnCours.present) {
      map['traitements_en_cours'] = Variable<String>(traitementsEnCours.value);
    }
    if (activiteProfession.present) {
      map['activite_profession'] = Variable<String>(activiteProfession.value);
    }
    if (loisirs.present) {
      map['loisirs'] = Variable<String>(loisirs.value);
    }
    if (habitudesConsommation.present) {
      map['habitudes_consommation'] = Variable<String>(
        habitudesConsommation.value,
      );
    }
    if (avatarPath.present) {
      map['avatar_path'] = Variable<String>(avatarPath.value);
    }
    if (dateCreation.present) {
      map['date_creation'] = Variable<DateTime>(dateCreation.value);
    }
    if (dateMiseAJour.present) {
      map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour.value);
    }
    if (archive.present) {
      map['archive'] = Variable<bool>(archive.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PatientsCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nom: $nom, ')
          ..write('prenom: $prenom, ')
          ..write('dateNaissance: $dateNaissance, ')
          ..write('numeroSecu: $numeroSecu, ')
          ..write('email: $email, ')
          ..write('sexe: $sexe, ')
          ..write('medecinTraitant: $medecinTraitant, ')
          ..write('antecedents: $antecedents, ')
          ..write('antecedentsFamiliaux: $antecedentsFamiliaux, ')
          ..write('traitementsEnCours: $traitementsEnCours, ')
          ..write('activiteProfession: $activiteProfession, ')
          ..write('loisirs: $loisirs, ')
          ..write('habitudesConsommation: $habitudesConsommation, ')
          ..write('avatarPath: $avatarPath, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour, ')
          ..write('archive: $archive')
          ..write(')'))
        .toString();
  }
}

class $TraitementsTable extends Traitements
    with TableInfo<$TraitementsTable, Traitement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TraitementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<int> patientId = GeneratedColumn<int>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES patients (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titreMeta = const VerificationMeta('titre');
  @override
  late final GeneratedColumn<String> titre = GeneratedColumn<String>(
    'titre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateDebutMeta = const VerificationMeta(
    'dateDebut',
  );
  @override
  late final GeneratedColumn<DateTime> dateDebut = GeneratedColumn<DateTime>(
    'date_debut',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateFinMeta = const VerificationMeta(
    'dateFin',
  );
  @override
  late final GeneratedColumn<DateTime> dateFin = GeneratedColumn<DateTime>(
    'date_fin',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesLibresMeta = const VerificationMeta(
    'notesLibres',
  );
  @override
  late final GeneratedColumn<String> notesLibres = GeneratedColumn<String>(
    'notes_libres',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateCreationMeta = const VerificationMeta(
    'dateCreation',
  );
  @override
  late final GeneratedColumn<DateTime> dateCreation = GeneratedColumn<DateTime>(
    'date_creation',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMiseAJourMeta = const VerificationMeta(
    'dateMiseAJour',
  );
  @override
  late final GeneratedColumn<DateTime> dateMiseAJour =
      GeneratedColumn<DateTime>(
        'date_mise_a_jour',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    patientId,
    titre,
    dateDebut,
    dateFin,
    notesLibres,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'traitements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Traitement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('titre')) {
      context.handle(
        _titreMeta,
        titre.isAcceptableOrUnknown(data['titre']!, _titreMeta),
      );
    } else if (isInserting) {
      context.missing(_titreMeta);
    }
    if (data.containsKey('date_debut')) {
      context.handle(
        _dateDebutMeta,
        dateDebut.isAcceptableOrUnknown(data['date_debut']!, _dateDebutMeta),
      );
    } else if (isInserting) {
      context.missing(_dateDebutMeta);
    }
    if (data.containsKey('date_fin')) {
      context.handle(
        _dateFinMeta,
        dateFin.isAcceptableOrUnknown(data['date_fin']!, _dateFinMeta),
      );
    }
    if (data.containsKey('notes_libres')) {
      context.handle(
        _notesLibresMeta,
        notesLibres.isAcceptableOrUnknown(
          data['notes_libres']!,
          _notesLibresMeta,
        ),
      );
    }
    if (data.containsKey('date_creation')) {
      context.handle(
        _dateCreationMeta,
        dateCreation.isAcceptableOrUnknown(
          data['date_creation']!,
          _dateCreationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dateCreationMeta);
    }
    if (data.containsKey('date_mise_a_jour')) {
      context.handle(
        _dateMiseAJourMeta,
        dateMiseAJour.isAcceptableOrUnknown(
          data['date_mise_a_jour']!,
          _dateMiseAJourMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dateMiseAJourMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Traitement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Traitement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}patient_id'],
      )!,
      titre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titre'],
      )!,
      dateDebut: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_debut'],
      )!,
      dateFin: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_fin'],
      ),
      notesLibres: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes_libres'],
      ),
      dateCreation: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_creation'],
      )!,
      dateMiseAJour: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_mise_a_jour'],
      )!,
    );
  }

  @override
  $TraitementsTable createAlias(String alias) {
    return $TraitementsTable(attachedDatabase, alias);
  }
}

class Traitement extends DataClass implements Insertable<Traitement> {
  final int id;
  final String uuid;

  /// Patient auquel ce traitement est rattaché.
  final int patientId;
  final String titre;
  final DateTime dateDebut;

  /// Null = traitement actif ; renseignée = traitement clôturé.
  final DateTime? dateFin;
  final String? notesLibres;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const Traitement({
    required this.id,
    required this.uuid,
    required this.patientId,
    required this.titre,
    required this.dateDebut,
    this.dateFin,
    this.notesLibres,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['patient_id'] = Variable<int>(patientId);
    map['titre'] = Variable<String>(titre);
    map['date_debut'] = Variable<DateTime>(dateDebut);
    if (!nullToAbsent || dateFin != null) {
      map['date_fin'] = Variable<DateTime>(dateFin);
    }
    if (!nullToAbsent || notesLibres != null) {
      map['notes_libres'] = Variable<String>(notesLibres);
    }
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  TraitementsCompanion toCompanion(bool nullToAbsent) {
    return TraitementsCompanion(
      id: Value(id),
      uuid: Value(uuid),
      patientId: Value(patientId),
      titre: Value(titre),
      dateDebut: Value(dateDebut),
      dateFin: dateFin == null && nullToAbsent
          ? const Value.absent()
          : Value(dateFin),
      notesLibres: notesLibres == null && nullToAbsent
          ? const Value.absent()
          : Value(notesLibres),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory Traitement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Traitement(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      patientId: serializer.fromJson<int>(json['patientId']),
      titre: serializer.fromJson<String>(json['titre']),
      dateDebut: serializer.fromJson<DateTime>(json['dateDebut']),
      dateFin: serializer.fromJson<DateTime?>(json['dateFin']),
      notesLibres: serializer.fromJson<String?>(json['notesLibres']),
      dateCreation: serializer.fromJson<DateTime>(json['dateCreation']),
      dateMiseAJour: serializer.fromJson<DateTime>(json['dateMiseAJour']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'patientId': serializer.toJson<int>(patientId),
      'titre': serializer.toJson<String>(titre),
      'dateDebut': serializer.toJson<DateTime>(dateDebut),
      'dateFin': serializer.toJson<DateTime?>(dateFin),
      'notesLibres': serializer.toJson<String?>(notesLibres),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  Traitement copyWith({
    int? id,
    String? uuid,
    int? patientId,
    String? titre,
    DateTime? dateDebut,
    Value<DateTime?> dateFin = const Value.absent(),
    Value<String?> notesLibres = const Value.absent(),
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => Traitement(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    patientId: patientId ?? this.patientId,
    titre: titre ?? this.titre,
    dateDebut: dateDebut ?? this.dateDebut,
    dateFin: dateFin.present ? dateFin.value : this.dateFin,
    notesLibres: notesLibres.present ? notesLibres.value : this.notesLibres,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  Traitement copyWithCompanion(TraitementsCompanion data) {
    return Traitement(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      titre: data.titre.present ? data.titre.value : this.titre,
      dateDebut: data.dateDebut.present ? data.dateDebut.value : this.dateDebut,
      dateFin: data.dateFin.present ? data.dateFin.value : this.dateFin,
      notesLibres: data.notesLibres.present
          ? data.notesLibres.value
          : this.notesLibres,
      dateCreation: data.dateCreation.present
          ? data.dateCreation.value
          : this.dateCreation,
      dateMiseAJour: data.dateMiseAJour.present
          ? data.dateMiseAJour.value
          : this.dateMiseAJour,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Traitement(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('patientId: $patientId, ')
          ..write('titre: $titre, ')
          ..write('dateDebut: $dateDebut, ')
          ..write('dateFin: $dateFin, ')
          ..write('notesLibres: $notesLibres, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    patientId,
    titre,
    dateDebut,
    dateFin,
    notesLibres,
    dateCreation,
    dateMiseAJour,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Traitement &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.patientId == this.patientId &&
          other.titre == this.titre &&
          other.dateDebut == this.dateDebut &&
          other.dateFin == this.dateFin &&
          other.notesLibres == this.notesLibres &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class TraitementsCompanion extends UpdateCompanion<Traitement> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int> patientId;
  final Value<String> titre;
  final Value<DateTime> dateDebut;
  final Value<DateTime?> dateFin;
  final Value<String?> notesLibres;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const TraitementsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.patientId = const Value.absent(),
    this.titre = const Value.absent(),
    this.dateDebut = const Value.absent(),
    this.dateFin = const Value.absent(),
    this.notesLibres = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  TraitementsCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required int patientId,
    required String titre,
    required DateTime dateDebut,
    this.dateFin = const Value.absent(),
    this.notesLibres = const Value.absent(),
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       patientId = Value(patientId),
       titre = Value(titre),
       dateDebut = Value(dateDebut),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<Traitement> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<int>? patientId,
    Expression<String>? titre,
    Expression<DateTime>? dateDebut,
    Expression<DateTime>? dateFin,
    Expression<String>? notesLibres,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (patientId != null) 'patient_id': patientId,
      if (titre != null) 'titre': titre,
      if (dateDebut != null) 'date_debut': dateDebut,
      if (dateFin != null) 'date_fin': dateFin,
      if (notesLibres != null) 'notes_libres': notesLibres,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  TraitementsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<int>? patientId,
    Value<String>? titre,
    Value<DateTime>? dateDebut,
    Value<DateTime?>? dateFin,
    Value<String?>? notesLibres,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return TraitementsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      patientId: patientId ?? this.patientId,
      titre: titre ?? this.titre,
      dateDebut: dateDebut ?? this.dateDebut,
      dateFin: dateFin ?? this.dateFin,
      notesLibres: notesLibres ?? this.notesLibres,
      dateCreation: dateCreation ?? this.dateCreation,
      dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<int>(patientId.value);
    }
    if (titre.present) {
      map['titre'] = Variable<String>(titre.value);
    }
    if (dateDebut.present) {
      map['date_debut'] = Variable<DateTime>(dateDebut.value);
    }
    if (dateFin.present) {
      map['date_fin'] = Variable<DateTime>(dateFin.value);
    }
    if (notesLibres.present) {
      map['notes_libres'] = Variable<String>(notesLibres.value);
    }
    if (dateCreation.present) {
      map['date_creation'] = Variable<DateTime>(dateCreation.value);
    }
    if (dateMiseAJour.present) {
      map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TraitementsCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('patientId: $patientId, ')
          ..write('titre: $titre, ')
          ..write('dateDebut: $dateDebut, ')
          ..write('dateFin: $dateFin, ')
          ..write('notesLibres: $notesLibres, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

class $TraitementTagsTable extends TraitementTags
    with TableInfo<$TraitementTagsTable, TraitementTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TraitementTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _couleurMeta = const VerificationMeta(
    'couleur',
  );
  @override
  late final GeneratedColumn<int> couleur = GeneratedColumn<int>(
    'couleur',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateCreationMeta = const VerificationMeta(
    'dateCreation',
  );
  @override
  late final GeneratedColumn<DateTime> dateCreation = GeneratedColumn<DateTime>(
    'date_creation',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, uuid, nom, couleur, dateCreation];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'traitement_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<TraitementTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('couleur')) {
      context.handle(
        _couleurMeta,
        couleur.isAcceptableOrUnknown(data['couleur']!, _couleurMeta),
      );
    } else if (isInserting) {
      context.missing(_couleurMeta);
    }
    if (data.containsKey('date_creation')) {
      context.handle(
        _dateCreationMeta,
        dateCreation.isAcceptableOrUnknown(
          data['date_creation']!,
          _dateCreationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dateCreationMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TraitementTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TraitementTag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      couleur: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}couleur'],
      )!,
      dateCreation: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_creation'],
      )!,
    );
  }

  @override
  $TraitementTagsTable createAlias(String alias) {
    return $TraitementTagsTable(attachedDatabase, alias);
  }
}

class TraitementTag extends DataClass implements Insertable<TraitementTag> {
  final int id;
  final String uuid;
  final String nom;

  /// Couleur stockée en entier ARGB (ex: 0xFF005F73).
  final int couleur;
  final DateTime dateCreation;
  const TraitementTag({
    required this.id,
    required this.uuid,
    required this.nom,
    required this.couleur,
    required this.dateCreation,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['nom'] = Variable<String>(nom);
    map['couleur'] = Variable<int>(couleur);
    map['date_creation'] = Variable<DateTime>(dateCreation);
    return map;
  }

  TraitementTagsCompanion toCompanion(bool nullToAbsent) {
    return TraitementTagsCompanion(
      id: Value(id),
      uuid: Value(uuid),
      nom: Value(nom),
      couleur: Value(couleur),
      dateCreation: Value(dateCreation),
    );
  }

  factory TraitementTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TraitementTag(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      nom: serializer.fromJson<String>(json['nom']),
      couleur: serializer.fromJson<int>(json['couleur']),
      dateCreation: serializer.fromJson<DateTime>(json['dateCreation']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'nom': serializer.toJson<String>(nom),
      'couleur': serializer.toJson<int>(couleur),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
    };
  }

  TraitementTag copyWith({
    int? id,
    String? uuid,
    String? nom,
    int? couleur,
    DateTime? dateCreation,
  }) => TraitementTag(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    nom: nom ?? this.nom,
    couleur: couleur ?? this.couleur,
    dateCreation: dateCreation ?? this.dateCreation,
  );
  TraitementTag copyWithCompanion(TraitementTagsCompanion data) {
    return TraitementTag(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      nom: data.nom.present ? data.nom.value : this.nom,
      couleur: data.couleur.present ? data.couleur.value : this.couleur,
      dateCreation: data.dateCreation.present
          ? data.dateCreation.value
          : this.dateCreation,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TraitementTag(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nom: $nom, ')
          ..write('couleur: $couleur, ')
          ..write('dateCreation: $dateCreation')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, uuid, nom, couleur, dateCreation);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TraitementTag &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.nom == this.nom &&
          other.couleur == this.couleur &&
          other.dateCreation == this.dateCreation);
}

class TraitementTagsCompanion extends UpdateCompanion<TraitementTag> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> nom;
  final Value<int> couleur;
  final Value<DateTime> dateCreation;
  const TraitementTagsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.nom = const Value.absent(),
    this.couleur = const Value.absent(),
    this.dateCreation = const Value.absent(),
  });
  TraitementTagsCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String nom,
    required int couleur,
    required DateTime dateCreation,
  }) : uuid = Value(uuid),
       nom = Value(nom),
       couleur = Value(couleur),
       dateCreation = Value(dateCreation);
  static Insertable<TraitementTag> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? nom,
    Expression<int>? couleur,
    Expression<DateTime>? dateCreation,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (nom != null) 'nom': nom,
      if (couleur != null) 'couleur': couleur,
      if (dateCreation != null) 'date_creation': dateCreation,
    });
  }

  TraitementTagsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? nom,
    Value<int>? couleur,
    Value<DateTime>? dateCreation,
  }) {
    return TraitementTagsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      nom: nom ?? this.nom,
      couleur: couleur ?? this.couleur,
      dateCreation: dateCreation ?? this.dateCreation,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (couleur.present) {
      map['couleur'] = Variable<int>(couleur.value);
    }
    if (dateCreation.present) {
      map['date_creation'] = Variable<DateTime>(dateCreation.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TraitementTagsCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nom: $nom, ')
          ..write('couleur: $couleur, ')
          ..write('dateCreation: $dateCreation')
          ..write(')'))
        .toString();
  }
}

class $TraitementTagLiensTable extends TraitementTagLiens
    with TableInfo<$TraitementTagLiensTable, TraitementTagLien> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TraitementTagLiensTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _traitementIdMeta = const VerificationMeta(
    'traitementId',
  );
  @override
  late final GeneratedColumn<int> traitementId = GeneratedColumn<int>(
    'traitement_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES traitements (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES traitement_tags (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [traitementId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'traitement_tag_liens';
  @override
  VerificationContext validateIntegrity(
    Insertable<TraitementTagLien> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('traitement_id')) {
      context.handle(
        _traitementIdMeta,
        traitementId.isAcceptableOrUnknown(
          data['traitement_id']!,
          _traitementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_traitementIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {traitementId, tagId};
  @override
  TraitementTagLien map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TraitementTagLien(
      traitementId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}traitement_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  $TraitementTagLiensTable createAlias(String alias) {
    return $TraitementTagLiensTable(attachedDatabase, alias);
  }
}

class TraitementTagLien extends DataClass
    implements Insertable<TraitementTagLien> {
  final int traitementId;
  final int tagId;
  const TraitementTagLien({required this.traitementId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['traitement_id'] = Variable<int>(traitementId);
    map['tag_id'] = Variable<int>(tagId);
    return map;
  }

  TraitementTagLiensCompanion toCompanion(bool nullToAbsent) {
    return TraitementTagLiensCompanion(
      traitementId: Value(traitementId),
      tagId: Value(tagId),
    );
  }

  factory TraitementTagLien.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TraitementTagLien(
      traitementId: serializer.fromJson<int>(json['traitementId']),
      tagId: serializer.fromJson<int>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'traitementId': serializer.toJson<int>(traitementId),
      'tagId': serializer.toJson<int>(tagId),
    };
  }

  TraitementTagLien copyWith({int? traitementId, int? tagId}) =>
      TraitementTagLien(
        traitementId: traitementId ?? this.traitementId,
        tagId: tagId ?? this.tagId,
      );
  TraitementTagLien copyWithCompanion(TraitementTagLiensCompanion data) {
    return TraitementTagLien(
      traitementId: data.traitementId.present
          ? data.traitementId.value
          : this.traitementId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TraitementTagLien(')
          ..write('traitementId: $traitementId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(traitementId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TraitementTagLien &&
          other.traitementId == this.traitementId &&
          other.tagId == this.tagId);
}

class TraitementTagLiensCompanion extends UpdateCompanion<TraitementTagLien> {
  final Value<int> traitementId;
  final Value<int> tagId;
  final Value<int> rowid;
  const TraitementTagLiensCompanion({
    this.traitementId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TraitementTagLiensCompanion.insert({
    required int traitementId,
    required int tagId,
    this.rowid = const Value.absent(),
  }) : traitementId = Value(traitementId),
       tagId = Value(tagId);
  static Insertable<TraitementTagLien> custom({
    Expression<int>? traitementId,
    Expression<int>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (traitementId != null) 'traitement_id': traitementId,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TraitementTagLiensCompanion copyWith({
    Value<int>? traitementId,
    Value<int>? tagId,
    Value<int>? rowid,
  }) {
    return TraitementTagLiensCompanion(
      traitementId: traitementId ?? this.traitementId,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (traitementId.present) {
      map['traitement_id'] = Variable<int>(traitementId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TraitementTagLiensCompanion(')
          ..write('traitementId: $traitementId, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PraticiensTable extends Praticiens
    with TableInfo<$PraticiensTable, Praticien> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PraticiensTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _nomPrenomMeta = const VerificationMeta(
    'nomPrenom',
  );
  @override
  late final GeneratedColumn<String> nomPrenom = GeneratedColumn<String>(
    'nom_prenom',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _professionMeta = const VerificationMeta(
    'profession',
  );
  @override
  late final GeneratedColumn<String> profession = GeneratedColumn<String>(
    'profession',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _adresseMeta = const VerificationMeta(
    'adresse',
  );
  @override
  late final GeneratedColumn<String> adresse = GeneratedColumn<String>(
    'adresse',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _telephoneMeta = const VerificationMeta(
    'telephone',
  );
  @override
  late final GeneratedColumn<String> telephone = GeneratedColumn<String>(
    'telephone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _messagerieSecuriseeMeta =
      const VerificationMeta('messagerieSecurisee');
  @override
  late final GeneratedColumn<String> messagerieSecurisee =
      GeneratedColumn<String>(
        'messagerie_securisee',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _courrielMeta = const VerificationMeta(
    'courriel',
  );
  @override
  late final GeneratedColumn<String> courriel = GeneratedColumn<String>(
    'courriel',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _numeroAdeliMeta = const VerificationMeta(
    'numeroAdeli',
  );
  @override
  late final GeneratedColumn<String> numeroAdeli = GeneratedColumn<String>(
    'numero_adeli',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _numeroRppsMeta = const VerificationMeta(
    'numeroRpps',
  );
  @override
  late final GeneratedColumn<String> numeroRpps = GeneratedColumn<String>(
    'numero_rpps',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _signaturePathMeta = const VerificationMeta(
    'signaturePath',
  );
  @override
  late final GeneratedColumn<String> signaturePath = GeneratedColumn<String>(
    'signature_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMiseAJourMeta = const VerificationMeta(
    'dateMiseAJour',
  );
  @override
  late final GeneratedColumn<DateTime> dateMiseAJour =
      GeneratedColumn<DateTime>(
        'date_mise_a_jour',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nomPrenom,
    profession,
    adresse,
    telephone,
    messagerieSecurisee,
    courriel,
    numeroAdeli,
    numeroRpps,
    signaturePath,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'praticiens';
  @override
  VerificationContext validateIntegrity(
    Insertable<Praticien> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nom_prenom')) {
      context.handle(
        _nomPrenomMeta,
        nomPrenom.isAcceptableOrUnknown(data['nom_prenom']!, _nomPrenomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomPrenomMeta);
    }
    if (data.containsKey('profession')) {
      context.handle(
        _professionMeta,
        profession.isAcceptableOrUnknown(data['profession']!, _professionMeta),
      );
    } else if (isInserting) {
      context.missing(_professionMeta);
    }
    if (data.containsKey('adresse')) {
      context.handle(
        _adresseMeta,
        adresse.isAcceptableOrUnknown(data['adresse']!, _adresseMeta),
      );
    }
    if (data.containsKey('telephone')) {
      context.handle(
        _telephoneMeta,
        telephone.isAcceptableOrUnknown(data['telephone']!, _telephoneMeta),
      );
    }
    if (data.containsKey('messagerie_securisee')) {
      context.handle(
        _messagerieSecuriseeMeta,
        messagerieSecurisee.isAcceptableOrUnknown(
          data['messagerie_securisee']!,
          _messagerieSecuriseeMeta,
        ),
      );
    }
    if (data.containsKey('courriel')) {
      context.handle(
        _courrielMeta,
        courriel.isAcceptableOrUnknown(data['courriel']!, _courrielMeta),
      );
    }
    if (data.containsKey('numero_adeli')) {
      context.handle(
        _numeroAdeliMeta,
        numeroAdeli.isAcceptableOrUnknown(
          data['numero_adeli']!,
          _numeroAdeliMeta,
        ),
      );
    }
    if (data.containsKey('numero_rpps')) {
      context.handle(
        _numeroRppsMeta,
        numeroRpps.isAcceptableOrUnknown(data['numero_rpps']!, _numeroRppsMeta),
      );
    }
    if (data.containsKey('signature_path')) {
      context.handle(
        _signaturePathMeta,
        signaturePath.isAcceptableOrUnknown(
          data['signature_path']!,
          _signaturePathMeta,
        ),
      );
    }
    if (data.containsKey('date_mise_a_jour')) {
      context.handle(
        _dateMiseAJourMeta,
        dateMiseAJour.isAcceptableOrUnknown(
          data['date_mise_a_jour']!,
          _dateMiseAJourMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dateMiseAJourMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Praticien map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Praticien(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nomPrenom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom_prenom'],
      )!,
      profession: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profession'],
      )!,
      adresse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adresse'],
      ),
      telephone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telephone'],
      ),
      messagerieSecurisee: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}messagerie_securisee'],
      ),
      courriel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}courriel'],
      ),
      numeroAdeli: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero_adeli'],
      ),
      numeroRpps: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero_rpps'],
      ),
      signaturePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signature_path'],
      ),
      dateMiseAJour: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_mise_a_jour'],
      )!,
    );
  }

  @override
  $PraticiensTable createAlias(String alias) {
    return $PraticiensTable(attachedDatabase, alias);
  }
}

class Praticien extends DataClass implements Insertable<Praticien> {
  /// Toujours 1 : garantit une ligne unique (singleton).
  final int id;

  /// NOM Prénom du praticien (obligatoire).
  final String nomPrenom;

  /// Profession (obligatoire).
  final String profession;
  final String? adresse;
  final String? telephone;

  /// Messagerie sécurisée de santé (MSSanté).
  final String? messagerieSecurisee;
  final String? courriel;

  /// Numéro ADELI.
  final String? numeroAdeli;

  /// Numéro RPPS.
  final String? numeroRpps;

  /// Chemin relatif vers l'image de signature chiffrée (ex: `signatures/praticien.enc`).
  final String? signaturePath;
  final DateTime dateMiseAJour;
  const Praticien({
    required this.id,
    required this.nomPrenom,
    required this.profession,
    this.adresse,
    this.telephone,
    this.messagerieSecurisee,
    this.courriel,
    this.numeroAdeli,
    this.numeroRpps,
    this.signaturePath,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nom_prenom'] = Variable<String>(nomPrenom);
    map['profession'] = Variable<String>(profession);
    if (!nullToAbsent || adresse != null) {
      map['adresse'] = Variable<String>(adresse);
    }
    if (!nullToAbsent || telephone != null) {
      map['telephone'] = Variable<String>(telephone);
    }
    if (!nullToAbsent || messagerieSecurisee != null) {
      map['messagerie_securisee'] = Variable<String>(messagerieSecurisee);
    }
    if (!nullToAbsent || courriel != null) {
      map['courriel'] = Variable<String>(courriel);
    }
    if (!nullToAbsent || numeroAdeli != null) {
      map['numero_adeli'] = Variable<String>(numeroAdeli);
    }
    if (!nullToAbsent || numeroRpps != null) {
      map['numero_rpps'] = Variable<String>(numeroRpps);
    }
    if (!nullToAbsent || signaturePath != null) {
      map['signature_path'] = Variable<String>(signaturePath);
    }
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  PraticiensCompanion toCompanion(bool nullToAbsent) {
    return PraticiensCompanion(
      id: Value(id),
      nomPrenom: Value(nomPrenom),
      profession: Value(profession),
      adresse: adresse == null && nullToAbsent
          ? const Value.absent()
          : Value(adresse),
      telephone: telephone == null && nullToAbsent
          ? const Value.absent()
          : Value(telephone),
      messagerieSecurisee: messagerieSecurisee == null && nullToAbsent
          ? const Value.absent()
          : Value(messagerieSecurisee),
      courriel: courriel == null && nullToAbsent
          ? const Value.absent()
          : Value(courriel),
      numeroAdeli: numeroAdeli == null && nullToAbsent
          ? const Value.absent()
          : Value(numeroAdeli),
      numeroRpps: numeroRpps == null && nullToAbsent
          ? const Value.absent()
          : Value(numeroRpps),
      signaturePath: signaturePath == null && nullToAbsent
          ? const Value.absent()
          : Value(signaturePath),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory Praticien.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Praticien(
      id: serializer.fromJson<int>(json['id']),
      nomPrenom: serializer.fromJson<String>(json['nomPrenom']),
      profession: serializer.fromJson<String>(json['profession']),
      adresse: serializer.fromJson<String?>(json['adresse']),
      telephone: serializer.fromJson<String?>(json['telephone']),
      messagerieSecurisee: serializer.fromJson<String?>(
        json['messagerieSecurisee'],
      ),
      courriel: serializer.fromJson<String?>(json['courriel']),
      numeroAdeli: serializer.fromJson<String?>(json['numeroAdeli']),
      numeroRpps: serializer.fromJson<String?>(json['numeroRpps']),
      signaturePath: serializer.fromJson<String?>(json['signaturePath']),
      dateMiseAJour: serializer.fromJson<DateTime>(json['dateMiseAJour']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nomPrenom': serializer.toJson<String>(nomPrenom),
      'profession': serializer.toJson<String>(profession),
      'adresse': serializer.toJson<String?>(adresse),
      'telephone': serializer.toJson<String?>(telephone),
      'messagerieSecurisee': serializer.toJson<String?>(messagerieSecurisee),
      'courriel': serializer.toJson<String?>(courriel),
      'numeroAdeli': serializer.toJson<String?>(numeroAdeli),
      'numeroRpps': serializer.toJson<String?>(numeroRpps),
      'signaturePath': serializer.toJson<String?>(signaturePath),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  Praticien copyWith({
    int? id,
    String? nomPrenom,
    String? profession,
    Value<String?> adresse = const Value.absent(),
    Value<String?> telephone = const Value.absent(),
    Value<String?> messagerieSecurisee = const Value.absent(),
    Value<String?> courriel = const Value.absent(),
    Value<String?> numeroAdeli = const Value.absent(),
    Value<String?> numeroRpps = const Value.absent(),
    Value<String?> signaturePath = const Value.absent(),
    DateTime? dateMiseAJour,
  }) => Praticien(
    id: id ?? this.id,
    nomPrenom: nomPrenom ?? this.nomPrenom,
    profession: profession ?? this.profession,
    adresse: adresse.present ? adresse.value : this.adresse,
    telephone: telephone.present ? telephone.value : this.telephone,
    messagerieSecurisee: messagerieSecurisee.present
        ? messagerieSecurisee.value
        : this.messagerieSecurisee,
    courriel: courriel.present ? courriel.value : this.courriel,
    numeroAdeli: numeroAdeli.present ? numeroAdeli.value : this.numeroAdeli,
    numeroRpps: numeroRpps.present ? numeroRpps.value : this.numeroRpps,
    signaturePath: signaturePath.present
        ? signaturePath.value
        : this.signaturePath,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  Praticien copyWithCompanion(PraticiensCompanion data) {
    return Praticien(
      id: data.id.present ? data.id.value : this.id,
      nomPrenom: data.nomPrenom.present ? data.nomPrenom.value : this.nomPrenom,
      profession: data.profession.present
          ? data.profession.value
          : this.profession,
      adresse: data.adresse.present ? data.adresse.value : this.adresse,
      telephone: data.telephone.present ? data.telephone.value : this.telephone,
      messagerieSecurisee: data.messagerieSecurisee.present
          ? data.messagerieSecurisee.value
          : this.messagerieSecurisee,
      courriel: data.courriel.present ? data.courriel.value : this.courriel,
      numeroAdeli: data.numeroAdeli.present
          ? data.numeroAdeli.value
          : this.numeroAdeli,
      numeroRpps: data.numeroRpps.present
          ? data.numeroRpps.value
          : this.numeroRpps,
      signaturePath: data.signaturePath.present
          ? data.signaturePath.value
          : this.signaturePath,
      dateMiseAJour: data.dateMiseAJour.present
          ? data.dateMiseAJour.value
          : this.dateMiseAJour,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Praticien(')
          ..write('id: $id, ')
          ..write('nomPrenom: $nomPrenom, ')
          ..write('profession: $profession, ')
          ..write('adresse: $adresse, ')
          ..write('telephone: $telephone, ')
          ..write('messagerieSecurisee: $messagerieSecurisee, ')
          ..write('courriel: $courriel, ')
          ..write('numeroAdeli: $numeroAdeli, ')
          ..write('numeroRpps: $numeroRpps, ')
          ..write('signaturePath: $signaturePath, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nomPrenom,
    profession,
    adresse,
    telephone,
    messagerieSecurisee,
    courriel,
    numeroAdeli,
    numeroRpps,
    signaturePath,
    dateMiseAJour,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Praticien &&
          other.id == this.id &&
          other.nomPrenom == this.nomPrenom &&
          other.profession == this.profession &&
          other.adresse == this.adresse &&
          other.telephone == this.telephone &&
          other.messagerieSecurisee == this.messagerieSecurisee &&
          other.courriel == this.courriel &&
          other.numeroAdeli == this.numeroAdeli &&
          other.numeroRpps == this.numeroRpps &&
          other.signaturePath == this.signaturePath &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class PraticiensCompanion extends UpdateCompanion<Praticien> {
  final Value<int> id;
  final Value<String> nomPrenom;
  final Value<String> profession;
  final Value<String?> adresse;
  final Value<String?> telephone;
  final Value<String?> messagerieSecurisee;
  final Value<String?> courriel;
  final Value<String?> numeroAdeli;
  final Value<String?> numeroRpps;
  final Value<String?> signaturePath;
  final Value<DateTime> dateMiseAJour;
  const PraticiensCompanion({
    this.id = const Value.absent(),
    this.nomPrenom = const Value.absent(),
    this.profession = const Value.absent(),
    this.adresse = const Value.absent(),
    this.telephone = const Value.absent(),
    this.messagerieSecurisee = const Value.absent(),
    this.courriel = const Value.absent(),
    this.numeroAdeli = const Value.absent(),
    this.numeroRpps = const Value.absent(),
    this.signaturePath = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  PraticiensCompanion.insert({
    this.id = const Value.absent(),
    required String nomPrenom,
    required String profession,
    this.adresse = const Value.absent(),
    this.telephone = const Value.absent(),
    this.messagerieSecurisee = const Value.absent(),
    this.courriel = const Value.absent(),
    this.numeroAdeli = const Value.absent(),
    this.numeroRpps = const Value.absent(),
    this.signaturePath = const Value.absent(),
    required DateTime dateMiseAJour,
  }) : nomPrenom = Value(nomPrenom),
       profession = Value(profession),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<Praticien> custom({
    Expression<int>? id,
    Expression<String>? nomPrenom,
    Expression<String>? profession,
    Expression<String>? adresse,
    Expression<String>? telephone,
    Expression<String>? messagerieSecurisee,
    Expression<String>? courriel,
    Expression<String>? numeroAdeli,
    Expression<String>? numeroRpps,
    Expression<String>? signaturePath,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nomPrenom != null) 'nom_prenom': nomPrenom,
      if (profession != null) 'profession': profession,
      if (adresse != null) 'adresse': adresse,
      if (telephone != null) 'telephone': telephone,
      if (messagerieSecurisee != null)
        'messagerie_securisee': messagerieSecurisee,
      if (courriel != null) 'courriel': courriel,
      if (numeroAdeli != null) 'numero_adeli': numeroAdeli,
      if (numeroRpps != null) 'numero_rpps': numeroRpps,
      if (signaturePath != null) 'signature_path': signaturePath,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  PraticiensCompanion copyWith({
    Value<int>? id,
    Value<String>? nomPrenom,
    Value<String>? profession,
    Value<String?>? adresse,
    Value<String?>? telephone,
    Value<String?>? messagerieSecurisee,
    Value<String?>? courriel,
    Value<String?>? numeroAdeli,
    Value<String?>? numeroRpps,
    Value<String?>? signaturePath,
    Value<DateTime>? dateMiseAJour,
  }) {
    return PraticiensCompanion(
      id: id ?? this.id,
      nomPrenom: nomPrenom ?? this.nomPrenom,
      profession: profession ?? this.profession,
      adresse: adresse ?? this.adresse,
      telephone: telephone ?? this.telephone,
      messagerieSecurisee: messagerieSecurisee ?? this.messagerieSecurisee,
      courriel: courriel ?? this.courriel,
      numeroAdeli: numeroAdeli ?? this.numeroAdeli,
      numeroRpps: numeroRpps ?? this.numeroRpps,
      signaturePath: signaturePath ?? this.signaturePath,
      dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nomPrenom.present) {
      map['nom_prenom'] = Variable<String>(nomPrenom.value);
    }
    if (profession.present) {
      map['profession'] = Variable<String>(profession.value);
    }
    if (adresse.present) {
      map['adresse'] = Variable<String>(adresse.value);
    }
    if (telephone.present) {
      map['telephone'] = Variable<String>(telephone.value);
    }
    if (messagerieSecurisee.present) {
      map['messagerie_securisee'] = Variable<String>(messagerieSecurisee.value);
    }
    if (courriel.present) {
      map['courriel'] = Variable<String>(courriel.value);
    }
    if (numeroAdeli.present) {
      map['numero_adeli'] = Variable<String>(numeroAdeli.value);
    }
    if (numeroRpps.present) {
      map['numero_rpps'] = Variable<String>(numeroRpps.value);
    }
    if (signaturePath.present) {
      map['signature_path'] = Variable<String>(signaturePath.value);
    }
    if (dateMiseAJour.present) {
      map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PraticiensCompanion(')
          ..write('id: $id, ')
          ..write('nomPrenom: $nomPrenom, ')
          ..write('profession: $profession, ')
          ..write('adresse: $adresse, ')
          ..write('telephone: $telephone, ')
          ..write('messagerieSecurisee: $messagerieSecurisee, ')
          ..write('courriel: $courriel, ')
          ..write('numeroAdeli: $numeroAdeli, ')
          ..write('numeroRpps: $numeroRpps, ')
          ..write('signaturePath: $signaturePath, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PatientsTable patients = $PatientsTable(this);
  late final $TraitementsTable traitements = $TraitementsTable(this);
  late final $TraitementTagsTable traitementTags = $TraitementTagsTable(this);
  late final $TraitementTagLiensTable traitementTagLiens =
      $TraitementTagLiensTable(this);
  late final $PraticiensTable praticiens = $PraticiensTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    patients,
    traitements,
    traitementTags,
    traitementTagLiens,
    praticiens,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'patients',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('traitements', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'traitements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('traitement_tag_liens', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'traitement_tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('traitement_tag_liens', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$PatientsTableCreateCompanionBuilder = PatientsCompanion Function({
  Value<int> id,
  required String uuid,
  required String nom,
  required String prenom,
  required DateTime dateNaissance,
  Value<String?> numeroSecu,
  Value<String?> email,
  Value<String?> sexe,
  Value<String?> medecinTraitant,
  Value<String?> antecedents,
  Value<String?> antecedentsFamiliaux,
  Value<String?> traitementsEnCours,
  Value<String?> activiteProfession,
  Value<String?> loisirs,
  Value<String?> habitudesConsommation,
  Value<String?> avatarPath,
  required DateTime dateCreation,
  required DateTime dateMiseAJour,
  Value<bool> archive,
});
typedef $$PatientsTableUpdateCompanionBuilder = PatientsCompanion Function({
  Value<int> id,
  Value<String> uuid,
  Value<String> nom,
  Value<String> prenom,
  Value<DateTime> dateNaissance,
  Value<String?> numeroSecu,
  Value<String?> email,
  Value<String?> sexe,
  Value<String?> medecinTraitant,
  Value<String?> antecedents,
  Value<String?> antecedentsFamiliaux,
  Value<String?> traitementsEnCours,
  Value<String?> activiteProfession,
  Value<String?> loisirs,
  Value<String?> habitudesConsommation,
  Value<String?> avatarPath,
  Value<DateTime> dateCreation,
  Value<DateTime> dateMiseAJour,
  Value<bool> archive,
});

final class $$PatientsTableReferences
    extends BaseReferences<_$AppDatabase, $PatientsTable, Patient> {
  $$PatientsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TraitementsTable, List<Traitement>>
  _traitementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.traitements,
    aliasName: 'patients__id__traitements__patient_id',
  );

  $$TraitementsTableProcessedTableManager get traitementsRefs {
    final manager = $$TraitementsTableTableManager(
      $_db,
      $_db.traitements,
    ).filter((f) => f.patientId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_traitementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PatientsTableFilterComposer
    extends Composer<_$AppDatabase, $PatientsTable> {
  $$PatientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prenom => $composableBuilder(
    column: $table.prenom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateNaissance => $composableBuilder(
    column: $table.dateNaissance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numeroSecu => $composableBuilder(
    column: $table.numeroSecu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sexe => $composableBuilder(
    column: $table.sexe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get medecinTraitant => $composableBuilder(
    column: $table.medecinTraitant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get antecedents => $composableBuilder(
    column: $table.antecedents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get antecedentsFamiliaux => $composableBuilder(
    column: $table.antecedentsFamiliaux,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get traitementsEnCours => $composableBuilder(
    column: $table.traitementsEnCours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activiteProfession => $composableBuilder(
    column: $table.activiteProfession,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loisirs => $composableBuilder(
    column: $table.loisirs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get habitudesConsommation => $composableBuilder(
    column: $table.habitudesConsommation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archive => $composableBuilder(
    column: $table.archive,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> traitementsRefs(
    Expression<bool> Function($$TraitementsTableFilterComposer f) f,
  ) {
    final $$TraitementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.patientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TraitementsTableFilterComposer(
            $db: $db,
            $table: $db.traitements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PatientsTableOrderingComposer
    extends Composer<_$AppDatabase, $PatientsTable> {
  $$PatientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prenom => $composableBuilder(
    column: $table.prenom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateNaissance => $composableBuilder(
    column: $table.dateNaissance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numeroSecu => $composableBuilder(
    column: $table.numeroSecu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sexe => $composableBuilder(
    column: $table.sexe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get medecinTraitant => $composableBuilder(
    column: $table.medecinTraitant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get antecedents => $composableBuilder(
    column: $table.antecedents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get antecedentsFamiliaux => $composableBuilder(
    column: $table.antecedentsFamiliaux,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get traitementsEnCours => $composableBuilder(
    column: $table.traitementsEnCours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activiteProfession => $composableBuilder(
    column: $table.activiteProfession,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loisirs => $composableBuilder(
    column: $table.loisirs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get habitudesConsommation => $composableBuilder(
    column: $table.habitudesConsommation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archive => $composableBuilder(
    column: $table.archive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PatientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PatientsTable> {
  $$PatientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get prenom =>
      $composableBuilder(column: $table.prenom, builder: (column) => column);

  GeneratedColumn<DateTime> get dateNaissance => $composableBuilder(
    column: $table.dateNaissance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get numeroSecu => $composableBuilder(
    column: $table.numeroSecu,
    builder: (column) => column,
  );

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get sexe =>
      $composableBuilder(column: $table.sexe, builder: (column) => column);

  GeneratedColumn<String> get medecinTraitant => $composableBuilder(
    column: $table.medecinTraitant,
    builder: (column) => column,
  );

  GeneratedColumn<String> get antecedents => $composableBuilder(
    column: $table.antecedents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get antecedentsFamiliaux => $composableBuilder(
    column: $table.antecedentsFamiliaux,
    builder: (column) => column,
  );

  GeneratedColumn<String> get traitementsEnCours => $composableBuilder(
    column: $table.traitementsEnCours,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activiteProfession => $composableBuilder(
    column: $table.activiteProfession,
    builder: (column) => column,
  );

  GeneratedColumn<String> get loisirs =>
      $composableBuilder(column: $table.loisirs, builder: (column) => column);

  GeneratedColumn<String> get habitudesConsommation => $composableBuilder(
    column: $table.habitudesConsommation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarPath => $composableBuilder(
    column: $table.avatarPath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get archive =>
      $composableBuilder(column: $table.archive, builder: (column) => column);

  Expression<T> traitementsRefs<T extends Object>(
    Expression<T> Function($$TraitementsTableAnnotationComposer a) f,
  ) {
    final $$TraitementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.patientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TraitementsTableAnnotationComposer(
            $db: $db,
            $table: $db.traitements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PatientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PatientsTable,
          Patient,
          $$PatientsTableFilterComposer,
          $$PatientsTableOrderingComposer,
          $$PatientsTableAnnotationComposer,
          $$PatientsTableCreateCompanionBuilder,
          $$PatientsTableUpdateCompanionBuilder,
          (Patient, $$PatientsTableReferences),
          Patient,
          PrefetchHooks Function({bool traitementsRefs})
        > {
  $$PatientsTableTableManager(_$AppDatabase db, $PatientsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PatientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PatientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PatientsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String> prenom = const Value.absent(),
                Value<DateTime> dateNaissance = const Value.absent(),
                Value<String?> numeroSecu = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> sexe = const Value.absent(),
                Value<String?> medecinTraitant = const Value.absent(),
                Value<String?> antecedents = const Value.absent(),
                Value<String?> antecedentsFamiliaux = const Value.absent(),
                Value<String?> traitementsEnCours = const Value.absent(),
                Value<String?> activiteProfession = const Value.absent(),
                Value<String?> loisirs = const Value.absent(),
                Value<String?> habitudesConsommation = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
                Value<bool> archive = const Value.absent(),
              }) => PatientsCompanion(
                id: id,
                uuid: uuid,
                nom: nom,
                prenom: prenom,
                dateNaissance: dateNaissance,
                numeroSecu: numeroSecu,
                email: email,
                sexe: sexe,
                medecinTraitant: medecinTraitant,
                antecedents: antecedents,
                antecedentsFamiliaux: antecedentsFamiliaux,
                traitementsEnCours: traitementsEnCours,
                activiteProfession: activiteProfession,
                loisirs: loisirs,
                habitudesConsommation: habitudesConsommation,
                avatarPath: avatarPath,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
                archive: archive,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String nom,
                required String prenom,
                required DateTime dateNaissance,
                Value<String?> numeroSecu = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> sexe = const Value.absent(),
                Value<String?> medecinTraitant = const Value.absent(),
                Value<String?> antecedents = const Value.absent(),
                Value<String?> antecedentsFamiliaux = const Value.absent(),
                Value<String?> traitementsEnCours = const Value.absent(),
                Value<String?> activiteProfession = const Value.absent(),
                Value<String?> loisirs = const Value.absent(),
                Value<String?> habitudesConsommation = const Value.absent(),
                Value<String?> avatarPath = const Value.absent(),
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
                Value<bool> archive = const Value.absent(),
              }) => PatientsCompanion.insert(
                id: id,
                uuid: uuid,
                nom: nom,
                prenom: prenom,
                dateNaissance: dateNaissance,
                numeroSecu: numeroSecu,
                email: email,
                sexe: sexe,
                medecinTraitant: medecinTraitant,
                antecedents: antecedents,
                antecedentsFamiliaux: antecedentsFamiliaux,
                traitementsEnCours: traitementsEnCours,
                activiteProfession: activiteProfession,
                loisirs: loisirs,
                habitudesConsommation: habitudesConsommation,
                avatarPath: avatarPath,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
                archive: archive,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PatientsTable, Patient>(table),
                  $$PatientsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({traitementsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (traitementsRefs) db.traitements],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (traitementsRefs)
                    await $_getPrefetchedData<
                      Patient,
                      $PatientsTable,
                      Traitement
                    >(
                      currentTable: table,
                      referencedTable: $$PatientsTableReferences
                          ._traitementsRefsTable(db),
                      managerFromTypedResult: (p0) => $$PatientsTableReferences(
                        db,
                        table,
                        p0,
                      ).traitementsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.patientId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PatientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PatientsTable,
      Patient,
      $$PatientsTableFilterComposer,
      $$PatientsTableOrderingComposer,
      $$PatientsTableAnnotationComposer,
      $$PatientsTableCreateCompanionBuilder,
      $$PatientsTableUpdateCompanionBuilder,
      (Patient, $$PatientsTableReferences),
      Patient,
      PrefetchHooks Function({bool traitementsRefs})
    >;
typedef $$TraitementsTableCreateCompanionBuilder =
    TraitementsCompanion Function({
      Value<int> id,
      required String uuid,
      required int patientId,
      required String titre,
      required DateTime dateDebut,
      Value<DateTime?> dateFin,
      Value<String?> notesLibres,
      required DateTime dateCreation,
      required DateTime dateMiseAJour,
    });
typedef $$TraitementsTableUpdateCompanionBuilder =
    TraitementsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<int> patientId,
      Value<String> titre,
      Value<DateTime> dateDebut,
      Value<DateTime?> dateFin,
      Value<String?> notesLibres,
      Value<DateTime> dateCreation,
      Value<DateTime> dateMiseAJour,
    });

final class $$TraitementsTableReferences
    extends BaseReferences<_$AppDatabase, $TraitementsTable, Traitement> {
  $$TraitementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PatientsTable _patientIdTable(_$AppDatabase db) =>
      db.patients.createAlias('traitements__patient_id__patients__id');

  $$PatientsTableProcessedTableManager get patientId {
    final $_column = $_itemColumn<int>('patient_id')!;

    final manager = $$PatientsTableTableManager(
      $_db,
      $_db.patients,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_patientIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TraitementTagLiensTable, List<TraitementTagLien>>
  _traitementTagLiensRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.traitementTagLiens,
        aliasName: 'traitements__id__traitement_tag_liens__traitement_id',
      );

  $$TraitementTagLiensTableProcessedTableManager get traitementTagLiensRefs {
    final manager = $$TraitementTagLiensTableTableManager(
      $_db,
      $_db.traitementTagLiens,
    ).filter((f) => f.traitementId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _traitementTagLiensRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TraitementsTableFilterComposer
    extends Composer<_$AppDatabase, $TraitementsTable> {
  $$TraitementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titre => $composableBuilder(
    column: $table.titre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateDebut => $composableBuilder(
    column: $table.dateDebut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateFin => $composableBuilder(
    column: $table.dateFin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notesLibres => $composableBuilder(
    column: $table.notesLibres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => ColumnFilters(column),
  );

  $$PatientsTableFilterComposer get patientId {
    final $$PatientsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.patientId,
      referencedTable: $db.patients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientsTableFilterComposer(
            $db: $db,
            $table: $db.patients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> traitementTagLiensRefs(
    Expression<bool> Function($$TraitementTagLiensTableFilterComposer f) f,
  ) {
    final $$TraitementTagLiensTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.traitementTagLiens,
      getReferencedColumn: (t) => t.traitementId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TraitementTagLiensTableFilterComposer(
            $db: $db,
            $table: $db.traitementTagLiens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TraitementsTableOrderingComposer
    extends Composer<_$AppDatabase, $TraitementsTable> {
  $$TraitementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titre => $composableBuilder(
    column: $table.titre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateDebut => $composableBuilder(
    column: $table.dateDebut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateFin => $composableBuilder(
    column: $table.dateFin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notesLibres => $composableBuilder(
    column: $table.notesLibres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => ColumnOrderings(column),
  );

  $$PatientsTableOrderingComposer get patientId {
    final $$PatientsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.patientId,
      referencedTable: $db.patients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientsTableOrderingComposer(
            $db: $db,
            $table: $db.patients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TraitementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TraitementsTable> {
  $$TraitementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get titre =>
      $composableBuilder(column: $table.titre, builder: (column) => column);

  GeneratedColumn<DateTime> get dateDebut =>
      $composableBuilder(column: $table.dateDebut, builder: (column) => column);

  GeneratedColumn<DateTime> get dateFin =>
      $composableBuilder(column: $table.dateFin, builder: (column) => column);

  GeneratedColumn<String> get notesLibres => $composableBuilder(
    column: $table.notesLibres,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => column,
  );

  $$PatientsTableAnnotationComposer get patientId {
    final $$PatientsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.patientId,
      referencedTable: $db.patients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PatientsTableAnnotationComposer(
            $db: $db,
            $table: $db.patients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> traitementTagLiensRefs<T extends Object>(
    Expression<T> Function($$TraitementTagLiensTableAnnotationComposer a) f,
  ) {
    final $$TraitementTagLiensTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.traitementTagLiens,
          getReferencedColumn: (t) => t.traitementId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TraitementTagLiensTableAnnotationComposer(
                $db: $db,
                $table: $db.traitementTagLiens,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$TraitementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TraitementsTable,
          Traitement,
          $$TraitementsTableFilterComposer,
          $$TraitementsTableOrderingComposer,
          $$TraitementsTableAnnotationComposer,
          $$TraitementsTableCreateCompanionBuilder,
          $$TraitementsTableUpdateCompanionBuilder,
          (Traitement, $$TraitementsTableReferences),
          Traitement,
          PrefetchHooks Function({bool patientId, bool traitementTagLiensRefs})
        > {
  $$TraitementsTableTableManager(_$AppDatabase db, $TraitementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TraitementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TraitementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TraitementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<int> patientId = const Value.absent(),
                Value<String> titre = const Value.absent(),
                Value<DateTime> dateDebut = const Value.absent(),
                Value<DateTime?> dateFin = const Value.absent(),
                Value<String?> notesLibres = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => TraitementsCompanion(
                id: id,
                uuid: uuid,
                patientId: patientId,
                titre: titre,
                dateDebut: dateDebut,
                dateFin: dateFin,
                notesLibres: notesLibres,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required int patientId,
                required String titre,
                required DateTime dateDebut,
                Value<DateTime?> dateFin = const Value.absent(),
                Value<String?> notesLibres = const Value.absent(),
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => TraitementsCompanion.insert(
                id: id,
                uuid: uuid,
                patientId: patientId,
                titre: titre,
                dateDebut: dateDebut,
                dateFin: dateFin,
                notesLibres: notesLibres,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TraitementsTable, Traitement>(table),
                  $$TraitementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({patientId = false, traitementTagLiensRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (traitementTagLiensRefs) db.traitementTagLiens,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (patientId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.patientId,
                            referencedTable: $$TraitementsTableReferences
                                ._patientIdTable(db),
                            referencedColumn: $$TraitementsTableReferences
                                ._patientIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (traitementTagLiensRefs)
                        await $_getPrefetchedData<
                          Traitement,
                          $TraitementsTable,
                          TraitementTagLien
                        >(
                          currentTable: table,
                          referencedTable: $$TraitementsTableReferences
                              ._traitementTagLiensRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TraitementsTableReferences(
                                db,
                                table,
                                p0,
                              ).traitementTagLiensRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.traitementId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TraitementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TraitementsTable,
      Traitement,
      $$TraitementsTableFilterComposer,
      $$TraitementsTableOrderingComposer,
      $$TraitementsTableAnnotationComposer,
      $$TraitementsTableCreateCompanionBuilder,
      $$TraitementsTableUpdateCompanionBuilder,
      (Traitement, $$TraitementsTableReferences),
      Traitement,
      PrefetchHooks Function({bool patientId, bool traitementTagLiensRefs})
    >;
typedef $$TraitementTagsTableCreateCompanionBuilder =
    TraitementTagsCompanion Function({
      Value<int> id,
      required String uuid,
      required String nom,
      required int couleur,
      required DateTime dateCreation,
    });
typedef $$TraitementTagsTableUpdateCompanionBuilder =
    TraitementTagsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<String> nom,
      Value<int> couleur,
      Value<DateTime> dateCreation,
    });

final class $$TraitementTagsTableReferences
    extends BaseReferences<_$AppDatabase, $TraitementTagsTable, TraitementTag> {
  $$TraitementTagsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$TraitementTagLiensTable, List<TraitementTagLien>>
  _traitementTagLiensRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.traitementTagLiens,
        aliasName: 'traitement_tags__id__traitement_tag_liens__tag_id',
      );

  $$TraitementTagLiensTableProcessedTableManager get traitementTagLiensRefs {
    final manager = $$TraitementTagLiensTableTableManager(
      $_db,
      $_db.traitementTagLiens,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _traitementTagLiensRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TraitementTagsTableFilterComposer
    extends Composer<_$AppDatabase, $TraitementTagsTable> {
  $$TraitementTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get couleur => $composableBuilder(
    column: $table.couleur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> traitementTagLiensRefs(
    Expression<bool> Function($$TraitementTagLiensTableFilterComposer f) f,
  ) {
    final $$TraitementTagLiensTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.traitementTagLiens,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TraitementTagLiensTableFilterComposer(
            $db: $db,
            $table: $db.traitementTagLiens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TraitementTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $TraitementTagsTable> {
  $$TraitementTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get couleur => $composableBuilder(
    column: $table.couleur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TraitementTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TraitementTagsTable> {
  $$TraitementTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<int> get couleur =>
      $composableBuilder(column: $table.couleur, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => column,
  );

  Expression<T> traitementTagLiensRefs<T extends Object>(
    Expression<T> Function($$TraitementTagLiensTableAnnotationComposer a) f,
  ) {
    final $$TraitementTagLiensTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.traitementTagLiens,
          getReferencedColumn: (t) => t.tagId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TraitementTagLiensTableAnnotationComposer(
                $db: $db,
                $table: $db.traitementTagLiens,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$TraitementTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TraitementTagsTable,
          TraitementTag,
          $$TraitementTagsTableFilterComposer,
          $$TraitementTagsTableOrderingComposer,
          $$TraitementTagsTableAnnotationComposer,
          $$TraitementTagsTableCreateCompanionBuilder,
          $$TraitementTagsTableUpdateCompanionBuilder,
          (TraitementTag, $$TraitementTagsTableReferences),
          TraitementTag,
          PrefetchHooks Function({bool traitementTagLiensRefs})
        > {
  $$TraitementTagsTableTableManager(
    _$AppDatabase db,
    $TraitementTagsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TraitementTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TraitementTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TraitementTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<int> couleur = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
              }) => TraitementTagsCompanion(
                id: id,
                uuid: uuid,
                nom: nom,
                couleur: couleur,
                dateCreation: dateCreation,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String nom,
                required int couleur,
                required DateTime dateCreation,
              }) => TraitementTagsCompanion.insert(
                id: id,
                uuid: uuid,
                nom: nom,
                couleur: couleur,
                dateCreation: dateCreation,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TraitementTagsTable, TraitementTag>(table),
                  $$TraitementTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({traitementTagLiensRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (traitementTagLiensRefs) db.traitementTagLiens,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (traitementTagLiensRefs)
                    await $_getPrefetchedData<
                      TraitementTag,
                      $TraitementTagsTable,
                      TraitementTagLien
                    >(
                      currentTable: table,
                      referencedTable: $$TraitementTagsTableReferences
                          ._traitementTagLiensRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TraitementTagsTableReferences(
                            db,
                            table,
                            p0,
                          ).traitementTagLiensRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.tagId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TraitementTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TraitementTagsTable,
      TraitementTag,
      $$TraitementTagsTableFilterComposer,
      $$TraitementTagsTableOrderingComposer,
      $$TraitementTagsTableAnnotationComposer,
      $$TraitementTagsTableCreateCompanionBuilder,
      $$TraitementTagsTableUpdateCompanionBuilder,
      (TraitementTag, $$TraitementTagsTableReferences),
      TraitementTag,
      PrefetchHooks Function({bool traitementTagLiensRefs})
    >;
typedef $$TraitementTagLiensTableCreateCompanionBuilder =
    TraitementTagLiensCompanion Function({
      required int traitementId,
      required int tagId,
      Value<int> rowid,
    });
typedef $$TraitementTagLiensTableUpdateCompanionBuilder =
    TraitementTagLiensCompanion Function({
      Value<int> traitementId,
      Value<int> tagId,
      Value<int> rowid,
    });

final class $$TraitementTagLiensTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TraitementTagLiensTable,
          TraitementTagLien
        > {
  $$TraitementTagLiensTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TraitementsTable _traitementIdTable(_$AppDatabase db) => db
      .traitements
      .createAlias('traitement_tag_liens__traitement_id__traitements__id');

  $$TraitementsTableProcessedTableManager get traitementId {
    final $_column = $_itemColumn<int>('traitement_id')!;

    final manager = $$TraitementsTableTableManager(
      $_db,
      $_db.traitements,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_traitementIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TraitementTagsTable _tagIdTable(_$AppDatabase db) => db.traitementTags
      .createAlias('traitement_tag_liens__tag_id__traitement_tags__id');

  $$TraitementTagsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<int>('tag_id')!;

    final manager = $$TraitementTagsTableTableManager(
      $_db,
      $_db.traitementTags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TraitementTagLiensTableFilterComposer
    extends Composer<_$AppDatabase, $TraitementTagLiensTable> {
  $$TraitementTagLiensTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$TraitementsTableFilterComposer get traitementId {
    final $$TraitementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementId,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TraitementsTableFilterComposer(
            $db: $db,
            $table: $db.traitements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TraitementTagsTableFilterComposer get tagId {
    final $$TraitementTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.traitementTags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TraitementTagsTableFilterComposer(
            $db: $db,
            $table: $db.traitementTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TraitementTagLiensTableOrderingComposer
    extends Composer<_$AppDatabase, $TraitementTagLiensTable> {
  $$TraitementTagLiensTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$TraitementsTableOrderingComposer get traitementId {
    final $$TraitementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementId,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TraitementsTableOrderingComposer(
            $db: $db,
            $table: $db.traitements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TraitementTagsTableOrderingComposer get tagId {
    final $$TraitementTagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.traitementTags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TraitementTagsTableOrderingComposer(
            $db: $db,
            $table: $db.traitementTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TraitementTagLiensTableAnnotationComposer
    extends Composer<_$AppDatabase, $TraitementTagLiensTable> {
  $$TraitementTagLiensTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$TraitementsTableAnnotationComposer get traitementId {
    final $$TraitementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementId,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TraitementsTableAnnotationComposer(
            $db: $db,
            $table: $db.traitements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TraitementTagsTableAnnotationComposer get tagId {
    final $$TraitementTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.traitementTags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TraitementTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.traitementTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TraitementTagLiensTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TraitementTagLiensTable,
          TraitementTagLien,
          $$TraitementTagLiensTableFilterComposer,
          $$TraitementTagLiensTableOrderingComposer,
          $$TraitementTagLiensTableAnnotationComposer,
          $$TraitementTagLiensTableCreateCompanionBuilder,
          $$TraitementTagLiensTableUpdateCompanionBuilder,
          (TraitementTagLien, $$TraitementTagLiensTableReferences),
          TraitementTagLien,
          PrefetchHooks Function({bool traitementId, bool tagId})
        > {
  $$TraitementTagLiensTableTableManager(
    _$AppDatabase db,
    $TraitementTagLiensTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TraitementTagLiensTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TraitementTagLiensTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TraitementTagLiensTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> traitementId = const Value.absent(),
                Value<int> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TraitementTagLiensCompanion(
                traitementId: traitementId,
                tagId: tagId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int traitementId,
                required int tagId,
                Value<int> rowid = const Value.absent(),
              }) => TraitementTagLiensCompanion.insert(
                traitementId: traitementId,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TraitementTagLiensTable, TraitementTagLien>(
                    table,
                  ),
                  $$TraitementTagLiensTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({traitementId = false, tagId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (traitementId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.traitementId,
                        referencedTable: $$TraitementTagLiensTableReferences
                            ._traitementIdTable(db),
                        referencedColumn: $$TraitementTagLiensTableReferences
                            ._traitementIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (tagId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tagId,
                        referencedTable: $$TraitementTagLiensTableReferences
                            ._tagIdTable(db),
                        referencedColumn: $$TraitementTagLiensTableReferences
                            ._tagIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TraitementTagLiensTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TraitementTagLiensTable,
      TraitementTagLien,
      $$TraitementTagLiensTableFilterComposer,
      $$TraitementTagLiensTableOrderingComposer,
      $$TraitementTagLiensTableAnnotationComposer,
      $$TraitementTagLiensTableCreateCompanionBuilder,
      $$TraitementTagLiensTableUpdateCompanionBuilder,
      (TraitementTagLien, $$TraitementTagLiensTableReferences),
      TraitementTagLien,
      PrefetchHooks Function({bool traitementId, bool tagId})
    >;
typedef $$PraticiensTableCreateCompanionBuilder = PraticiensCompanion Function({
  Value<int> id,
  required String nomPrenom,
  required String profession,
  Value<String?> adresse,
  Value<String?> telephone,
  Value<String?> messagerieSecurisee,
  Value<String?> courriel,
  Value<String?> numeroAdeli,
  Value<String?> numeroRpps,
  Value<String?> signaturePath,
  required DateTime dateMiseAJour,
});
typedef $$PraticiensTableUpdateCompanionBuilder = PraticiensCompanion Function({
  Value<int> id,
  Value<String> nomPrenom,
  Value<String> profession,
  Value<String?> adresse,
  Value<String?> telephone,
  Value<String?> messagerieSecurisee,
  Value<String?> courriel,
  Value<String?> numeroAdeli,
  Value<String?> numeroRpps,
  Value<String?> signaturePath,
  Value<DateTime> dateMiseAJour,
});

class $$PraticiensTableFilterComposer
    extends Composer<_$AppDatabase, $PraticiensTable> {
  $$PraticiensTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nomPrenom => $composableBuilder(
    column: $table.nomPrenom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profession => $composableBuilder(
    column: $table.profession,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adresse => $composableBuilder(
    column: $table.adresse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get messagerieSecurisee => $composableBuilder(
    column: $table.messagerieSecurisee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courriel => $composableBuilder(
    column: $table.courriel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numeroAdeli => $composableBuilder(
    column: $table.numeroAdeli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numeroRpps => $composableBuilder(
    column: $table.numeroRpps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get signaturePath => $composableBuilder(
    column: $table.signaturePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PraticiensTableOrderingComposer
    extends Composer<_$AppDatabase, $PraticiensTable> {
  $$PraticiensTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomPrenom => $composableBuilder(
    column: $table.nomPrenom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profession => $composableBuilder(
    column: $table.profession,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adresse => $composableBuilder(
    column: $table.adresse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messagerieSecurisee => $composableBuilder(
    column: $table.messagerieSecurisee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courriel => $composableBuilder(
    column: $table.courriel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numeroAdeli => $composableBuilder(
    column: $table.numeroAdeli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numeroRpps => $composableBuilder(
    column: $table.numeroRpps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signaturePath => $composableBuilder(
    column: $table.signaturePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PraticiensTableAnnotationComposer
    extends Composer<_$AppDatabase, $PraticiensTable> {
  $$PraticiensTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nomPrenom =>
      $composableBuilder(column: $table.nomPrenom, builder: (column) => column);

  GeneratedColumn<String> get profession => $composableBuilder(
    column: $table.profession,
    builder: (column) => column,
  );

  GeneratedColumn<String> get adresse =>
      $composableBuilder(column: $table.adresse, builder: (column) => column);

  GeneratedColumn<String> get telephone =>
      $composableBuilder(column: $table.telephone, builder: (column) => column);

  GeneratedColumn<String> get messagerieSecurisee => $composableBuilder(
    column: $table.messagerieSecurisee,
    builder: (column) => column,
  );

  GeneratedColumn<String> get courriel =>
      $composableBuilder(column: $table.courriel, builder: (column) => column);

  GeneratedColumn<String> get numeroAdeli => $composableBuilder(
    column: $table.numeroAdeli,
    builder: (column) => column,
  );

  GeneratedColumn<String> get numeroRpps => $composableBuilder(
    column: $table.numeroRpps,
    builder: (column) => column,
  );

  GeneratedColumn<String> get signaturePath => $composableBuilder(
    column: $table.signaturePath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => column,
  );
}

class $$PraticiensTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PraticiensTable,
          Praticien,
          $$PraticiensTableFilterComposer,
          $$PraticiensTableOrderingComposer,
          $$PraticiensTableAnnotationComposer,
          $$PraticiensTableCreateCompanionBuilder,
          $$PraticiensTableUpdateCompanionBuilder,
          (
            Praticien,
            BaseReferences<_$AppDatabase, $PraticiensTable, Praticien>,
          ),
          Praticien,
          PrefetchHooks Function()
        > {
  $$PraticiensTableTableManager(_$AppDatabase db, $PraticiensTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PraticiensTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PraticiensTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PraticiensTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nomPrenom = const Value.absent(),
                Value<String> profession = const Value.absent(),
                Value<String?> adresse = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
                Value<String?> messagerieSecurisee = const Value.absent(),
                Value<String?> courriel = const Value.absent(),
                Value<String?> numeroAdeli = const Value.absent(),
                Value<String?> numeroRpps = const Value.absent(),
                Value<String?> signaturePath = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => PraticiensCompanion(
                id: id,
                nomPrenom: nomPrenom,
                profession: profession,
                adresse: adresse,
                telephone: telephone,
                messagerieSecurisee: messagerieSecurisee,
                courriel: courriel,
                numeroAdeli: numeroAdeli,
                numeroRpps: numeroRpps,
                signaturePath: signaturePath,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nomPrenom,
                required String profession,
                Value<String?> adresse = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
                Value<String?> messagerieSecurisee = const Value.absent(),
                Value<String?> courriel = const Value.absent(),
                Value<String?> numeroAdeli = const Value.absent(),
                Value<String?> numeroRpps = const Value.absent(),
                Value<String?> signaturePath = const Value.absent(),
                required DateTime dateMiseAJour,
              }) => PraticiensCompanion.insert(
                id: id,
                nomPrenom: nomPrenom,
                profession: profession,
                adresse: adresse,
                telephone: telephone,
                messagerieSecurisee: messagerieSecurisee,
                courriel: courriel,
                numeroAdeli: numeroAdeli,
                numeroRpps: numeroRpps,
                signaturePath: signaturePath,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PraticiensTable, Praticien>(table),
                  BaseReferences<_$AppDatabase, $PraticiensTable, Praticien>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PraticiensTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PraticiensTable,
      Praticien,
      $$PraticiensTableFilterComposer,
      $$PraticiensTableOrderingComposer,
      $$PraticiensTableAnnotationComposer,
      $$PraticiensTableCreateCompanionBuilder,
      $$PraticiensTableUpdateCompanionBuilder,
      (Praticien, BaseReferences<_$AppDatabase, $PraticiensTable, Praticien>),
      Praticien,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PatientsTableTableManager get patients =>
      $$PatientsTableTableManager(_db, _db.patients);
  $$TraitementsTableTableManager get traitements =>
      $$TraitementsTableTableManager(_db, _db.traitements);
  $$TraitementTagsTableTableManager get traitementTags =>
      $$TraitementTagsTableTableManager(_db, _db.traitementTags);
  $$TraitementTagLiensTableTableManager get traitementTagLiens =>
      $$TraitementTagLiensTableTableManager(_db, _db.traitementTagLiens);
  $$PraticiensTableTableManager get praticiens =>
      $$PraticiensTableTableManager(_db, _db.praticiens);
}
