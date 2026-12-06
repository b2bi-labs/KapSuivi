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
  static const VerificationMeta _patientUuidMeta = const VerificationMeta(
    'patientUuid',
  );
  @override
  late final GeneratedColumn<String> patientUuid = GeneratedColumn<String>(
    'patient_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES patients (uuid) ON DELETE CASCADE',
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
  static const VerificationMeta _exportPdfNoteMeta = const VerificationMeta(
    'exportPdfNote',
  );
  @override
  late final GeneratedColumn<String> exportPdfNote = GeneratedColumn<String>(
    'export_pdf_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exportPdfAnnexesScoresMeta =
      const VerificationMeta('exportPdfAnnexesScores');
  @override
  late final GeneratedColumn<bool> exportPdfAnnexesScores =
      GeneratedColumn<bool>(
        'export_pdf_annexes_scores',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("export_pdf_annexes_scores" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _exportPdfIgnorerVidesMeta =
      const VerificationMeta('exportPdfIgnorerVides');
  @override
  late final GeneratedColumn<bool> exportPdfIgnorerVides =
      GeneratedColumn<bool>(
        'export_pdf_ignorer_vides',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("export_pdf_ignorer_vides" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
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
    patientUuid,
    titre,
    dateDebut,
    dateFin,
    notesLibres,
    exportPdfNote,
    exportPdfAnnexesScores,
    exportPdfIgnorerVides,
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
    if (data.containsKey('patient_uuid')) {
      context.handle(
        _patientUuidMeta,
        patientUuid.isAcceptableOrUnknown(
          data['patient_uuid']!,
          _patientUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_patientUuidMeta);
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
    if (data.containsKey('export_pdf_note')) {
      context.handle(
        _exportPdfNoteMeta,
        exportPdfNote.isAcceptableOrUnknown(
          data['export_pdf_note']!,
          _exportPdfNoteMeta,
        ),
      );
    }
    if (data.containsKey('export_pdf_annexes_scores')) {
      context.handle(
        _exportPdfAnnexesScoresMeta,
        exportPdfAnnexesScores.isAcceptableOrUnknown(
          data['export_pdf_annexes_scores']!,
          _exportPdfAnnexesScoresMeta,
        ),
      );
    }
    if (data.containsKey('export_pdf_ignorer_vides')) {
      context.handle(
        _exportPdfIgnorerVidesMeta,
        exportPdfIgnorerVides.isAcceptableOrUnknown(
          data['export_pdf_ignorer_vides']!,
          _exportPdfIgnorerVidesMeta,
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
      patientUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_uuid'],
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
      exportPdfNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}export_pdf_note'],
      ),
      exportPdfAnnexesScores: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}export_pdf_annexes_scores'],
      )!,
      exportPdfIgnorerVides: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}export_pdf_ignorer_vides'],
      )!,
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

  /// Patient auquel ce traitement est rattaché (FK par uuid → `patients.uuid`,
  /// règle sync-ready : le lien converge entre appareils).
  final String patientUuid;
  final String titre;
  final DateTime dateDebut;

  /// Null = traitement actif ; renseignée = traitement clôturé.
  final DateTime? dateFin;
  final String? notesLibres;

  /// Dernier choix d'export PDF d'un bilan du traitement, repris à l'export
  /// suivant : texte libre, détail des scores en annexe, omission des champs
  /// non remplis. Ajoutées en `schemaVersion` 7.
  final String? exportPdfNote;
  final bool exportPdfAnnexesScores;
  final bool exportPdfIgnorerVides;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const Traitement({
    required this.id,
    required this.uuid,
    required this.patientUuid,
    required this.titre,
    required this.dateDebut,
    this.dateFin,
    this.notesLibres,
    this.exportPdfNote,
    required this.exportPdfAnnexesScores,
    required this.exportPdfIgnorerVides,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['patient_uuid'] = Variable<String>(patientUuid);
    map['titre'] = Variable<String>(titre);
    map['date_debut'] = Variable<DateTime>(dateDebut);
    if (!nullToAbsent || dateFin != null) {
      map['date_fin'] = Variable<DateTime>(dateFin);
    }
    if (!nullToAbsent || notesLibres != null) {
      map['notes_libres'] = Variable<String>(notesLibres);
    }
    if (!nullToAbsent || exportPdfNote != null) {
      map['export_pdf_note'] = Variable<String>(exportPdfNote);
    }
    map['export_pdf_annexes_scores'] = Variable<bool>(exportPdfAnnexesScores);
    map['export_pdf_ignorer_vides'] = Variable<bool>(exportPdfIgnorerVides);
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  TraitementsCompanion toCompanion(bool nullToAbsent) {
    return TraitementsCompanion(
      id: Value(id),
      uuid: Value(uuid),
      patientUuid: Value(patientUuid),
      titre: Value(titre),
      dateDebut: Value(dateDebut),
      dateFin: dateFin == null && nullToAbsent
          ? const Value.absent()
          : Value(dateFin),
      notesLibres: notesLibres == null && nullToAbsent
          ? const Value.absent()
          : Value(notesLibres),
      exportPdfNote: exportPdfNote == null && nullToAbsent
          ? const Value.absent()
          : Value(exportPdfNote),
      exportPdfAnnexesScores: Value(exportPdfAnnexesScores),
      exportPdfIgnorerVides: Value(exportPdfIgnorerVides),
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
      patientUuid: serializer.fromJson<String>(json['patientUuid']),
      titre: serializer.fromJson<String>(json['titre']),
      dateDebut: serializer.fromJson<DateTime>(json['dateDebut']),
      dateFin: serializer.fromJson<DateTime?>(json['dateFin']),
      notesLibres: serializer.fromJson<String?>(json['notesLibres']),
      exportPdfNote: serializer.fromJson<String?>(json['exportPdfNote']),
      exportPdfAnnexesScores: serializer.fromJson<bool>(
        json['exportPdfAnnexesScores'],
      ),
      exportPdfIgnorerVides: serializer.fromJson<bool>(
        json['exportPdfIgnorerVides'],
      ),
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
      'patientUuid': serializer.toJson<String>(patientUuid),
      'titre': serializer.toJson<String>(titre),
      'dateDebut': serializer.toJson<DateTime>(dateDebut),
      'dateFin': serializer.toJson<DateTime?>(dateFin),
      'notesLibres': serializer.toJson<String?>(notesLibres),
      'exportPdfNote': serializer.toJson<String?>(exportPdfNote),
      'exportPdfAnnexesScores': serializer.toJson<bool>(exportPdfAnnexesScores),
      'exportPdfIgnorerVides': serializer.toJson<bool>(exportPdfIgnorerVides),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  Traitement copyWith({
    int? id,
    String? uuid,
    String? patientUuid,
    String? titre,
    DateTime? dateDebut,
    Value<DateTime?> dateFin = const Value.absent(),
    Value<String?> notesLibres = const Value.absent(),
    Value<String?> exportPdfNote = const Value.absent(),
    bool? exportPdfAnnexesScores,
    bool? exportPdfIgnorerVides,
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => Traitement(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    patientUuid: patientUuid ?? this.patientUuid,
    titre: titre ?? this.titre,
    dateDebut: dateDebut ?? this.dateDebut,
    dateFin: dateFin.present ? dateFin.value : this.dateFin,
    notesLibres: notesLibres.present ? notesLibres.value : this.notesLibres,
    exportPdfNote: exportPdfNote.present
        ? exportPdfNote.value
        : this.exportPdfNote,
    exportPdfAnnexesScores:
        exportPdfAnnexesScores ?? this.exportPdfAnnexesScores,
    exportPdfIgnorerVides: exportPdfIgnorerVides ?? this.exportPdfIgnorerVides,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  Traitement copyWithCompanion(TraitementsCompanion data) {
    return Traitement(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      patientUuid: data.patientUuid.present
          ? data.patientUuid.value
          : this.patientUuid,
      titre: data.titre.present ? data.titre.value : this.titre,
      dateDebut: data.dateDebut.present ? data.dateDebut.value : this.dateDebut,
      dateFin: data.dateFin.present ? data.dateFin.value : this.dateFin,
      notesLibres: data.notesLibres.present
          ? data.notesLibres.value
          : this.notesLibres,
      exportPdfNote: data.exportPdfNote.present
          ? data.exportPdfNote.value
          : this.exportPdfNote,
      exportPdfAnnexesScores: data.exportPdfAnnexesScores.present
          ? data.exportPdfAnnexesScores.value
          : this.exportPdfAnnexesScores,
      exportPdfIgnorerVides: data.exportPdfIgnorerVides.present
          ? data.exportPdfIgnorerVides.value
          : this.exportPdfIgnorerVides,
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
          ..write('patientUuid: $patientUuid, ')
          ..write('titre: $titre, ')
          ..write('dateDebut: $dateDebut, ')
          ..write('dateFin: $dateFin, ')
          ..write('notesLibres: $notesLibres, ')
          ..write('exportPdfNote: $exportPdfNote, ')
          ..write('exportPdfAnnexesScores: $exportPdfAnnexesScores, ')
          ..write('exportPdfIgnorerVides: $exportPdfIgnorerVides, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    patientUuid,
    titre,
    dateDebut,
    dateFin,
    notesLibres,
    exportPdfNote,
    exportPdfAnnexesScores,
    exportPdfIgnorerVides,
    dateCreation,
    dateMiseAJour,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Traitement &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.patientUuid == this.patientUuid &&
          other.titre == this.titre &&
          other.dateDebut == this.dateDebut &&
          other.dateFin == this.dateFin &&
          other.notesLibres == this.notesLibres &&
          other.exportPdfNote == this.exportPdfNote &&
          other.exportPdfAnnexesScores == this.exportPdfAnnexesScores &&
          other.exportPdfIgnorerVides == this.exportPdfIgnorerVides &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class TraitementsCompanion extends UpdateCompanion<Traitement> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> patientUuid;
  final Value<String> titre;
  final Value<DateTime> dateDebut;
  final Value<DateTime?> dateFin;
  final Value<String?> notesLibres;
  final Value<String?> exportPdfNote;
  final Value<bool> exportPdfAnnexesScores;
  final Value<bool> exportPdfIgnorerVides;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const TraitementsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.patientUuid = const Value.absent(),
    this.titre = const Value.absent(),
    this.dateDebut = const Value.absent(),
    this.dateFin = const Value.absent(),
    this.notesLibres = const Value.absent(),
    this.exportPdfNote = const Value.absent(),
    this.exportPdfAnnexesScores = const Value.absent(),
    this.exportPdfIgnorerVides = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  TraitementsCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String patientUuid,
    required String titre,
    required DateTime dateDebut,
    this.dateFin = const Value.absent(),
    this.notesLibres = const Value.absent(),
    this.exportPdfNote = const Value.absent(),
    this.exportPdfAnnexesScores = const Value.absent(),
    this.exportPdfIgnorerVides = const Value.absent(),
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       patientUuid = Value(patientUuid),
       titre = Value(titre),
       dateDebut = Value(dateDebut),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<Traitement> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? patientUuid,
    Expression<String>? titre,
    Expression<DateTime>? dateDebut,
    Expression<DateTime>? dateFin,
    Expression<String>? notesLibres,
    Expression<String>? exportPdfNote,
    Expression<bool>? exportPdfAnnexesScores,
    Expression<bool>? exportPdfIgnorerVides,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (patientUuid != null) 'patient_uuid': patientUuid,
      if (titre != null) 'titre': titre,
      if (dateDebut != null) 'date_debut': dateDebut,
      if (dateFin != null) 'date_fin': dateFin,
      if (notesLibres != null) 'notes_libres': notesLibres,
      if (exportPdfNote != null) 'export_pdf_note': exportPdfNote,
      if (exportPdfAnnexesScores != null)
        'export_pdf_annexes_scores': exportPdfAnnexesScores,
      if (exportPdfIgnorerVides != null)
        'export_pdf_ignorer_vides': exportPdfIgnorerVides,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  TraitementsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? patientUuid,
    Value<String>? titre,
    Value<DateTime>? dateDebut,
    Value<DateTime?>? dateFin,
    Value<String?>? notesLibres,
    Value<String?>? exportPdfNote,
    Value<bool>? exportPdfAnnexesScores,
    Value<bool>? exportPdfIgnorerVides,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return TraitementsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      patientUuid: patientUuid ?? this.patientUuid,
      titre: titre ?? this.titre,
      dateDebut: dateDebut ?? this.dateDebut,
      dateFin: dateFin ?? this.dateFin,
      notesLibres: notesLibres ?? this.notesLibres,
      exportPdfNote: exportPdfNote ?? this.exportPdfNote,
      exportPdfAnnexesScores:
          exportPdfAnnexesScores ?? this.exportPdfAnnexesScores,
      exportPdfIgnorerVides:
          exportPdfIgnorerVides ?? this.exportPdfIgnorerVides,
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
    if (patientUuid.present) {
      map['patient_uuid'] = Variable<String>(patientUuid.value);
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
    if (exportPdfNote.present) {
      map['export_pdf_note'] = Variable<String>(exportPdfNote.value);
    }
    if (exportPdfAnnexesScores.present) {
      map['export_pdf_annexes_scores'] = Variable<bool>(
        exportPdfAnnexesScores.value,
      );
    }
    if (exportPdfIgnorerVides.present) {
      map['export_pdf_ignorer_vides'] = Variable<bool>(
        exportPdfIgnorerVides.value,
      );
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
          ..write('patientUuid: $patientUuid, ')
          ..write('titre: $titre, ')
          ..write('dateDebut: $dateDebut, ')
          ..write('dateFin: $dateFin, ')
          ..write('notesLibres: $notesLibres, ')
          ..write('exportPdfNote: $exportPdfNote, ')
          ..write('exportPdfAnnexesScores: $exportPdfAnnexesScores, ')
          ..write('exportPdfIgnorerVides: $exportPdfIgnorerVides, ')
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
  static const VerificationMeta _traitementUuidMeta = const VerificationMeta(
    'traitementUuid',
  );
  @override
  late final GeneratedColumn<String> traitementUuid = GeneratedColumn<String>(
    'traitement_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES traitements (uuid) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tagUuidMeta = const VerificationMeta(
    'tagUuid',
  );
  @override
  late final GeneratedColumn<String> tagUuid = GeneratedColumn<String>(
    'tag_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES traitement_tags (uuid) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [traitementUuid, tagUuid];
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
    if (data.containsKey('traitement_uuid')) {
      context.handle(
        _traitementUuidMeta,
        traitementUuid.isAcceptableOrUnknown(
          data['traitement_uuid']!,
          _traitementUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_traitementUuidMeta);
    }
    if (data.containsKey('tag_uuid')) {
      context.handle(
        _tagUuidMeta,
        tagUuid.isAcceptableOrUnknown(data['tag_uuid']!, _tagUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_tagUuidMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {traitementUuid, tagUuid};
  @override
  TraitementTagLien map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TraitementTagLien(
      traitementUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}traitement_uuid'],
      )!,
      tagUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_uuid'],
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
  final String traitementUuid;
  final String tagUuid;
  const TraitementTagLien({
    required this.traitementUuid,
    required this.tagUuid,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['traitement_uuid'] = Variable<String>(traitementUuid);
    map['tag_uuid'] = Variable<String>(tagUuid);
    return map;
  }

  TraitementTagLiensCompanion toCompanion(bool nullToAbsent) {
    return TraitementTagLiensCompanion(
      traitementUuid: Value(traitementUuid),
      tagUuid: Value(tagUuid),
    );
  }

  factory TraitementTagLien.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TraitementTagLien(
      traitementUuid: serializer.fromJson<String>(json['traitementUuid']),
      tagUuid: serializer.fromJson<String>(json['tagUuid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'traitementUuid': serializer.toJson<String>(traitementUuid),
      'tagUuid': serializer.toJson<String>(tagUuid),
    };
  }

  TraitementTagLien copyWith({String? traitementUuid, String? tagUuid}) =>
      TraitementTagLien(
        traitementUuid: traitementUuid ?? this.traitementUuid,
        tagUuid: tagUuid ?? this.tagUuid,
      );
  TraitementTagLien copyWithCompanion(TraitementTagLiensCompanion data) {
    return TraitementTagLien(
      traitementUuid: data.traitementUuid.present
          ? data.traitementUuid.value
          : this.traitementUuid,
      tagUuid: data.tagUuid.present ? data.tagUuid.value : this.tagUuid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TraitementTagLien(')
          ..write('traitementUuid: $traitementUuid, ')
          ..write('tagUuid: $tagUuid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(traitementUuid, tagUuid);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TraitementTagLien &&
          other.traitementUuid == this.traitementUuid &&
          other.tagUuid == this.tagUuid);
}

class TraitementTagLiensCompanion extends UpdateCompanion<TraitementTagLien> {
  final Value<String> traitementUuid;
  final Value<String> tagUuid;
  final Value<int> rowid;
  const TraitementTagLiensCompanion({
    this.traitementUuid = const Value.absent(),
    this.tagUuid = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TraitementTagLiensCompanion.insert({
    required String traitementUuid,
    required String tagUuid,
    this.rowid = const Value.absent(),
  }) : traitementUuid = Value(traitementUuid),
       tagUuid = Value(tagUuid);
  static Insertable<TraitementTagLien> custom({
    Expression<String>? traitementUuid,
    Expression<String>? tagUuid,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (traitementUuid != null) 'traitement_uuid': traitementUuid,
      if (tagUuid != null) 'tag_uuid': tagUuid,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TraitementTagLiensCompanion copyWith({
    Value<String>? traitementUuid,
    Value<String>? tagUuid,
    Value<int>? rowid,
  }) {
    return TraitementTagLiensCompanion(
      traitementUuid: traitementUuid ?? this.traitementUuid,
      tagUuid: tagUuid ?? this.tagUuid,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (traitementUuid.present) {
      map['traitement_uuid'] = Variable<String>(traitementUuid.value);
    }
    if (tagUuid.present) {
      map['tag_uuid'] = Variable<String>(tagUuid.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TraitementTagLiensCompanion(')
          ..write('traitementUuid: $traitementUuid, ')
          ..write('tagUuid: $tagUuid, ')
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
    nomPrenom,
    profession,
    adresse,
    telephone,
    messagerieSecurisee,
    courriel,
    numeroAdeli,
    numeroRpps,
    signaturePath,
    dateCreation,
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
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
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
  Praticien map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Praticien(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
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
  $PraticiensTable createAlias(String alias) {
    return $PraticiensTable(attachedDatabase, alias);
  }
}

class Praticien extends DataClass implements Insertable<Praticien> {
  /// Toujours 1 : garantit une ligne unique (singleton).
  final int id;

  /// Identité stable (UUID v4, sync-ready) : la ligne unique converge entre
  /// appareils malgré le singleton `id = 1`.
  final String uuid;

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
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const Praticien({
    required this.id,
    required this.uuid,
    required this.nomPrenom,
    required this.profession,
    this.adresse,
    this.telephone,
    this.messagerieSecurisee,
    this.courriel,
    this.numeroAdeli,
    this.numeroRpps,
    this.signaturePath,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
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
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  PraticiensCompanion toCompanion(bool nullToAbsent) {
    return PraticiensCompanion(
      id: Value(id),
      uuid: Value(uuid),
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
      dateCreation: Value(dateCreation),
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
      uuid: serializer.fromJson<String>(json['uuid']),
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
      'nomPrenom': serializer.toJson<String>(nomPrenom),
      'profession': serializer.toJson<String>(profession),
      'adresse': serializer.toJson<String?>(adresse),
      'telephone': serializer.toJson<String?>(telephone),
      'messagerieSecurisee': serializer.toJson<String?>(messagerieSecurisee),
      'courriel': serializer.toJson<String?>(courriel),
      'numeroAdeli': serializer.toJson<String?>(numeroAdeli),
      'numeroRpps': serializer.toJson<String?>(numeroRpps),
      'signaturePath': serializer.toJson<String?>(signaturePath),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  Praticien copyWith({
    int? id,
    String? uuid,
    String? nomPrenom,
    String? profession,
    Value<String?> adresse = const Value.absent(),
    Value<String?> telephone = const Value.absent(),
    Value<String?> messagerieSecurisee = const Value.absent(),
    Value<String?> courriel = const Value.absent(),
    Value<String?> numeroAdeli = const Value.absent(),
    Value<String?> numeroRpps = const Value.absent(),
    Value<String?> signaturePath = const Value.absent(),
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => Praticien(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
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
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  Praticien copyWithCompanion(PraticiensCompanion data) {
    return Praticien(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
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
    return (StringBuffer('Praticien(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nomPrenom: $nomPrenom, ')
          ..write('profession: $profession, ')
          ..write('adresse: $adresse, ')
          ..write('telephone: $telephone, ')
          ..write('messagerieSecurisee: $messagerieSecurisee, ')
          ..write('courriel: $courriel, ')
          ..write('numeroAdeli: $numeroAdeli, ')
          ..write('numeroRpps: $numeroRpps, ')
          ..write('signaturePath: $signaturePath, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    nomPrenom,
    profession,
    adresse,
    telephone,
    messagerieSecurisee,
    courriel,
    numeroAdeli,
    numeroRpps,
    signaturePath,
    dateCreation,
    dateMiseAJour,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Praticien &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.nomPrenom == this.nomPrenom &&
          other.profession == this.profession &&
          other.adresse == this.adresse &&
          other.telephone == this.telephone &&
          other.messagerieSecurisee == this.messagerieSecurisee &&
          other.courriel == this.courriel &&
          other.numeroAdeli == this.numeroAdeli &&
          other.numeroRpps == this.numeroRpps &&
          other.signaturePath == this.signaturePath &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class PraticiensCompanion extends UpdateCompanion<Praticien> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> nomPrenom;
  final Value<String> profession;
  final Value<String?> adresse;
  final Value<String?> telephone;
  final Value<String?> messagerieSecurisee;
  final Value<String?> courriel;
  final Value<String?> numeroAdeli;
  final Value<String?> numeroRpps;
  final Value<String?> signaturePath;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const PraticiensCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.nomPrenom = const Value.absent(),
    this.profession = const Value.absent(),
    this.adresse = const Value.absent(),
    this.telephone = const Value.absent(),
    this.messagerieSecurisee = const Value.absent(),
    this.courriel = const Value.absent(),
    this.numeroAdeli = const Value.absent(),
    this.numeroRpps = const Value.absent(),
    this.signaturePath = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  PraticiensCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String nomPrenom,
    required String profession,
    this.adresse = const Value.absent(),
    this.telephone = const Value.absent(),
    this.messagerieSecurisee = const Value.absent(),
    this.courriel = const Value.absent(),
    this.numeroAdeli = const Value.absent(),
    this.numeroRpps = const Value.absent(),
    this.signaturePath = const Value.absent(),
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       nomPrenom = Value(nomPrenom),
       profession = Value(profession),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<Praticien> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? nomPrenom,
    Expression<String>? profession,
    Expression<String>? adresse,
    Expression<String>? telephone,
    Expression<String>? messagerieSecurisee,
    Expression<String>? courriel,
    Expression<String>? numeroAdeli,
    Expression<String>? numeroRpps,
    Expression<String>? signaturePath,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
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
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  PraticiensCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? nomPrenom,
    Value<String>? profession,
    Value<String?>? adresse,
    Value<String?>? telephone,
    Value<String?>? messagerieSecurisee,
    Value<String?>? courriel,
    Value<String?>? numeroAdeli,
    Value<String?>? numeroRpps,
    Value<String?>? signaturePath,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return PraticiensCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      nomPrenom: nomPrenom ?? this.nomPrenom,
      profession: profession ?? this.profession,
      adresse: adresse ?? this.adresse,
      telephone: telephone ?? this.telephone,
      messagerieSecurisee: messagerieSecurisee ?? this.messagerieSecurisee,
      courriel: courriel ?? this.courriel,
      numeroAdeli: numeroAdeli ?? this.numeroAdeli,
      numeroRpps: numeroRpps ?? this.numeroRpps,
      signaturePath: signaturePath ?? this.signaturePath,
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
    return (StringBuffer('PraticiensCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nomPrenom: $nomPrenom, ')
          ..write('profession: $profession, ')
          ..write('adresse: $adresse, ')
          ..write('telephone: $telephone, ')
          ..write('messagerieSecurisee: $messagerieSecurisee, ')
          ..write('courriel: $courriel, ')
          ..write('numeroAdeli: $numeroAdeli, ')
          ..write('numeroRpps: $numeroRpps, ')
          ..write('signaturePath: $signaturePath, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

class $TemplatesTable extends Templates
    with TableInfo<$TemplatesTable, Template> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TemplatesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _preLivreMeta = const VerificationMeta(
    'preLivre',
  );
  @override
  late final GeneratedColumn<bool> preLivre = GeneratedColumn<bool>(
    'pre_livre',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pre_livre" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _favoriMeta = const VerificationMeta('favori');
  @override
  late final GeneratedColumn<bool> favori = GeneratedColumn<bool>(
    'favori',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favori" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _structureMeta = const VerificationMeta(
    'structure',
  );
  @override
  late final GeneratedColumn<String> structure = GeneratedColumn<String>(
    'structure',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    nom,
    preLivre,
    favori,
    structure,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<Template> instance, {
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
    if (data.containsKey('pre_livre')) {
      context.handle(
        _preLivreMeta,
        preLivre.isAcceptableOrUnknown(data['pre_livre']!, _preLivreMeta),
      );
    }
    if (data.containsKey('favori')) {
      context.handle(
        _favoriMeta,
        favori.isAcceptableOrUnknown(data['favori']!, _favoriMeta),
      );
    }
    if (data.containsKey('structure')) {
      context.handle(
        _structureMeta,
        structure.isAcceptableOrUnknown(data['structure']!, _structureMeta),
      );
    } else if (isInserting) {
      context.missing(_structureMeta);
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
  Template map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Template(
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
      preLivre: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pre_livre'],
      )!,
      favori: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favori'],
      )!,
      structure: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}structure'],
      )!,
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
  $TemplatesTable createAlias(String alias) {
    return $TemplatesTable(attachedDatabase, alias);
  }
}

class Template extends DataClass implements Insertable<Template> {
  final int id;
  final String uuid;
  final String nom;

  /// Vrai pour les templates **pré-livrés** avec l'application (R1.3).
  final bool preLivre;

  /// Modèle **favori** : affiché en tête de la librairie (R1.11–R1.14).
  /// Colonne dédiée, hors JSON [structure] : basculée depuis la carte de la
  /// liste sans réécrire la structure, et champ LWW distinct pour la sync
  /// (design §9.1). Préférence de librairie : non exportée, remise à `false` à
  /// la duplication et à l'import. Ajoutée en `schemaVersion` 3.
  final bool favori;

  /// Structure complète du template, sérialisée en JSON :
  /// sections → blocs (classique | tableau) → champs typés + paramètres,
  /// valeurs PAR DÉFAUT des 4 attributs, références `scoreUuid` / `fondUuid`.
  final String structure;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const Template({
    required this.id,
    required this.uuid,
    required this.nom,
    required this.preLivre,
    required this.favori,
    required this.structure,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['nom'] = Variable<String>(nom);
    map['pre_livre'] = Variable<bool>(preLivre);
    map['favori'] = Variable<bool>(favori);
    map['structure'] = Variable<String>(structure);
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  TemplatesCompanion toCompanion(bool nullToAbsent) {
    return TemplatesCompanion(
      id: Value(id),
      uuid: Value(uuid),
      nom: Value(nom),
      preLivre: Value(preLivre),
      favori: Value(favori),
      structure: Value(structure),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory Template.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Template(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      nom: serializer.fromJson<String>(json['nom']),
      preLivre: serializer.fromJson<bool>(json['preLivre']),
      favori: serializer.fromJson<bool>(json['favori']),
      structure: serializer.fromJson<String>(json['structure']),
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
      'nom': serializer.toJson<String>(nom),
      'preLivre': serializer.toJson<bool>(preLivre),
      'favori': serializer.toJson<bool>(favori),
      'structure': serializer.toJson<String>(structure),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  Template copyWith({
    int? id,
    String? uuid,
    String? nom,
    bool? preLivre,
    bool? favori,
    String? structure,
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => Template(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    nom: nom ?? this.nom,
    preLivre: preLivre ?? this.preLivre,
    favori: favori ?? this.favori,
    structure: structure ?? this.structure,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  Template copyWithCompanion(TemplatesCompanion data) {
    return Template(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      nom: data.nom.present ? data.nom.value : this.nom,
      preLivre: data.preLivre.present ? data.preLivre.value : this.preLivre,
      favori: data.favori.present ? data.favori.value : this.favori,
      structure: data.structure.present ? data.structure.value : this.structure,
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
    return (StringBuffer('Template(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nom: $nom, ')
          ..write('preLivre: $preLivre, ')
          ..write('favori: $favori, ')
          ..write('structure: $structure, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    nom,
    preLivre,
    favori,
    structure,
    dateCreation,
    dateMiseAJour,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Template &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.nom == this.nom &&
          other.preLivre == this.preLivre &&
          other.favori == this.favori &&
          other.structure == this.structure &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class TemplatesCompanion extends UpdateCompanion<Template> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> nom;
  final Value<bool> preLivre;
  final Value<bool> favori;
  final Value<String> structure;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const TemplatesCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.nom = const Value.absent(),
    this.preLivre = const Value.absent(),
    this.favori = const Value.absent(),
    this.structure = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  TemplatesCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String nom,
    this.preLivre = const Value.absent(),
    this.favori = const Value.absent(),
    required String structure,
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       nom = Value(nom),
       structure = Value(structure),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<Template> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? nom,
    Expression<bool>? preLivre,
    Expression<bool>? favori,
    Expression<String>? structure,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (nom != null) 'nom': nom,
      if (preLivre != null) 'pre_livre': preLivre,
      if (favori != null) 'favori': favori,
      if (structure != null) 'structure': structure,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  TemplatesCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? nom,
    Value<bool>? preLivre,
    Value<bool>? favori,
    Value<String>? structure,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return TemplatesCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      nom: nom ?? this.nom,
      preLivre: preLivre ?? this.preLivre,
      favori: favori ?? this.favori,
      structure: structure ?? this.structure,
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
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (preLivre.present) {
      map['pre_livre'] = Variable<bool>(preLivre.value);
    }
    if (favori.present) {
      map['favori'] = Variable<bool>(favori.value);
    }
    if (structure.present) {
      map['structure'] = Variable<String>(structure.value);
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
    return (StringBuffer('TemplatesCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nom: $nom, ')
          ..write('preLivre: $preLivre, ')
          ..write('favori: $favori, ')
          ..write('structure: $structure, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

class $ScoresTable extends Scores with TableInfo<$ScoresTable, Score> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScoresTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _definitionMeta = const VerificationMeta(
    'definition',
  );
  @override
  late final GeneratedColumn<String> definition = GeneratedColumn<String>(
    'definition',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    nom,
    definition,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scores';
  @override
  VerificationContext validateIntegrity(
    Insertable<Score> instance, {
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
    if (data.containsKey('definition')) {
      context.handle(
        _definitionMeta,
        definition.isAcceptableOrUnknown(data['definition']!, _definitionMeta),
      );
    } else if (isInserting) {
      context.missing(_definitionMeta);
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
  Score map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Score(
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
      definition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition'],
      )!,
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
  $ScoresTable createAlias(String alias) {
    return $ScoresTable(attachedDatabase, alias);
  }
}

class Score extends DataClass implements Insertable<Score> {
  final int id;
  final String uuid;
  final String nom;

  /// Définition complète du score (sous-champs valués + formule + plages
  /// d'interprétation), sérialisée en JSON.
  final String definition;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const Score({
    required this.id,
    required this.uuid,
    required this.nom,
    required this.definition,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['nom'] = Variable<String>(nom);
    map['definition'] = Variable<String>(definition);
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  ScoresCompanion toCompanion(bool nullToAbsent) {
    return ScoresCompanion(
      id: Value(id),
      uuid: Value(uuid),
      nom: Value(nom),
      definition: Value(definition),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory Score.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Score(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      nom: serializer.fromJson<String>(json['nom']),
      definition: serializer.fromJson<String>(json['definition']),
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
      'nom': serializer.toJson<String>(nom),
      'definition': serializer.toJson<String>(definition),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  Score copyWith({
    int? id,
    String? uuid,
    String? nom,
    String? definition,
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => Score(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    nom: nom ?? this.nom,
    definition: definition ?? this.definition,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  Score copyWithCompanion(ScoresCompanion data) {
    return Score(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      nom: data.nom.present ? data.nom.value : this.nom,
      definition: data.definition.present
          ? data.definition.value
          : this.definition,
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
    return (StringBuffer('Score(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nom: $nom, ')
          ..write('definition: $definition, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, uuid, nom, definition, dateCreation, dateMiseAJour);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Score &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.nom == this.nom &&
          other.definition == this.definition &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class ScoresCompanion extends UpdateCompanion<Score> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> nom;
  final Value<String> definition;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const ScoresCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.nom = const Value.absent(),
    this.definition = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  ScoresCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String nom,
    required String definition,
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       nom = Value(nom),
       definition = Value(definition),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<Score> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? nom,
    Expression<String>? definition,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (nom != null) 'nom': nom,
      if (definition != null) 'definition': definition,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  ScoresCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? nom,
    Value<String>? definition,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return ScoresCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      nom: nom ?? this.nom,
      definition: definition ?? this.definition,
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
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (definition.present) {
      map['definition'] = Variable<String>(definition.value);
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
    return (StringBuffer('ScoresCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nom: $nom, ')
          ..write('definition: $definition, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

class $FondsBodyChartTable extends FondsBodyChart
    with TableInfo<$FondsBodyChartTable, FondBodyChart> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FondsBodyChartTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _origineMeta = const VerificationMeta(
    'origine',
  );
  @override
  late final GeneratedColumn<String> origine = GeneratedColumn<String>(
    'origine',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _masqueMeta = const VerificationMeta('masque');
  @override
  late final GeneratedColumn<bool> masque = GeneratedColumn<bool>(
    'masque',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("masque" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    nom,
    origine,
    imagePath,
    masque,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fonds_body_chart';
  @override
  VerificationContext validateIntegrity(
    Insertable<FondBodyChart> instance, {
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
    if (data.containsKey('origine')) {
      context.handle(
        _origineMeta,
        origine.isAcceptableOrUnknown(data['origine']!, _origineMeta),
      );
    } else if (isInserting) {
      context.missing(_origineMeta);
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    } else if (isInserting) {
      context.missing(_imagePathMeta);
    }
    if (data.containsKey('masque')) {
      context.handle(
        _masqueMeta,
        masque.isAcceptableOrUnknown(data['masque']!, _masqueMeta),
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
  FondBodyChart map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FondBodyChart(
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
      origine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origine'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      )!,
      masque: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}masque'],
      )!,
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
  $FondsBodyChartTable createAlias(String alias) {
    return $FondsBodyChartTable(attachedDatabase, alias);
  }
}

class FondBodyChart extends DataClass implements Insertable<FondBodyChart> {
  final int id;
  final String uuid;
  final String nom;

  /// Origine du fond : 'predefini' (asset packagé) | 'importe' (fichier copié).
  final String origine;

  /// Chemin vers l'image NON chiffrée : asset packagé (prédéfini) ou fichier
  /// importé (schéma générique, aucune donnée patient).
  final String imagePath;

  /// Masquage logique : retiré du picker (R5.3) sans suppression du fichier tant
  /// qu'il est référencé. La suppression physique relève du comptage de refs.
  final bool masque;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const FondBodyChart({
    required this.id,
    required this.uuid,
    required this.nom,
    required this.origine,
    required this.imagePath,
    required this.masque,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['nom'] = Variable<String>(nom);
    map['origine'] = Variable<String>(origine);
    map['image_path'] = Variable<String>(imagePath);
    map['masque'] = Variable<bool>(masque);
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  FondsBodyChartCompanion toCompanion(bool nullToAbsent) {
    return FondsBodyChartCompanion(
      id: Value(id),
      uuid: Value(uuid),
      nom: Value(nom),
      origine: Value(origine),
      imagePath: Value(imagePath),
      masque: Value(masque),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory FondBodyChart.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FondBodyChart(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      nom: serializer.fromJson<String>(json['nom']),
      origine: serializer.fromJson<String>(json['origine']),
      imagePath: serializer.fromJson<String>(json['imagePath']),
      masque: serializer.fromJson<bool>(json['masque']),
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
      'nom': serializer.toJson<String>(nom),
      'origine': serializer.toJson<String>(origine),
      'imagePath': serializer.toJson<String>(imagePath),
      'masque': serializer.toJson<bool>(masque),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  FondBodyChart copyWith({
    int? id,
    String? uuid,
    String? nom,
    String? origine,
    String? imagePath,
    bool? masque,
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => FondBodyChart(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    nom: nom ?? this.nom,
    origine: origine ?? this.origine,
    imagePath: imagePath ?? this.imagePath,
    masque: masque ?? this.masque,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  FondBodyChart copyWithCompanion(FondsBodyChartCompanion data) {
    return FondBodyChart(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      nom: data.nom.present ? data.nom.value : this.nom,
      origine: data.origine.present ? data.origine.value : this.origine,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      masque: data.masque.present ? data.masque.value : this.masque,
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
    return (StringBuffer('FondBodyChart(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nom: $nom, ')
          ..write('origine: $origine, ')
          ..write('imagePath: $imagePath, ')
          ..write('masque: $masque, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    nom,
    origine,
    imagePath,
    masque,
    dateCreation,
    dateMiseAJour,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FondBodyChart &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.nom == this.nom &&
          other.origine == this.origine &&
          other.imagePath == this.imagePath &&
          other.masque == this.masque &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class FondsBodyChartCompanion extends UpdateCompanion<FondBodyChart> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> nom;
  final Value<String> origine;
  final Value<String> imagePath;
  final Value<bool> masque;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const FondsBodyChartCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.nom = const Value.absent(),
    this.origine = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.masque = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  FondsBodyChartCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String nom,
    required String origine,
    required String imagePath,
    this.masque = const Value.absent(),
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       nom = Value(nom),
       origine = Value(origine),
       imagePath = Value(imagePath),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<FondBodyChart> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? nom,
    Expression<String>? origine,
    Expression<String>? imagePath,
    Expression<bool>? masque,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (nom != null) 'nom': nom,
      if (origine != null) 'origine': origine,
      if (imagePath != null) 'image_path': imagePath,
      if (masque != null) 'masque': masque,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  FondsBodyChartCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? nom,
    Value<String>? origine,
    Value<String>? imagePath,
    Value<bool>? masque,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return FondsBodyChartCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      nom: nom ?? this.nom,
      origine: origine ?? this.origine,
      imagePath: imagePath ?? this.imagePath,
      masque: masque ?? this.masque,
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
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (origine.present) {
      map['origine'] = Variable<String>(origine.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (masque.present) {
      map['masque'] = Variable<bool>(masque.value);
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
    return (StringBuffer('FondsBodyChartCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nom: $nom, ')
          ..write('origine: $origine, ')
          ..write('imagePath: $imagePath, ')
          ..write('masque: $masque, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

class $TraitementChampsBilanTable extends TraitementChampsBilan
    with TableInfo<$TraitementChampsBilanTable, TraitementChampsBilanData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TraitementChampsBilanTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _traitementUuidMeta = const VerificationMeta(
    'traitementUuid',
  );
  @override
  late final GeneratedColumn<String> traitementUuid = GeneratedColumn<String>(
    'traitement_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES traitements (uuid) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ligneeUuidMeta = const VerificationMeta(
    'ligneeUuid',
  );
  @override
  late final GeneratedColumn<String> ligneeUuid = GeneratedColumn<String>(
    'lignee_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _libelleMeta = const VerificationMeta(
    'libelle',
  );
  @override
  late final GeneratedColumn<String> libelle = GeneratedColumn<String>(
    'libelle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uniteMeta = const VerificationMeta('unite');
  @override
  late final GeneratedColumn<String> unite = GeneratedColumn<String>(
    'unite',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paramsRenduMeta = const VerificationMeta(
    'paramsRendu',
  );
  @override
  late final GeneratedColumn<String> paramsRendu = GeneratedColumn<String>(
    'params_rendu',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _suiviMeta = const VerificationMeta('suivi');
  @override
  late final GeneratedColumn<bool> suivi = GeneratedColumn<bool>(
    'suivi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("suivi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  @override
  late final GeneratedColumn<bool> memo = GeneratedColumn<bool>(
    'memo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("memo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _scoreUuidMeta = const VerificationMeta(
    'scoreUuid',
  );
  @override
  late final GeneratedColumn<String> scoreUuid = GeneratedColumn<String>(
    'score_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _definitionScoreFigeeMeta =
      const VerificationMeta('definitionScoreFigee');
  @override
  late final GeneratedColumn<String> definitionScoreFigee =
      GeneratedColumn<String>(
        'definition_score_figee',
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
    traitementUuid,
    ligneeUuid,
    libelle,
    type,
    unite,
    paramsRendu,
    suivi,
    memo,
    scoreUuid,
    definitionScoreFigee,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'traitement_champs_bilan';
  @override
  VerificationContext validateIntegrity(
    Insertable<TraitementChampsBilanData> instance, {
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
    if (data.containsKey('traitement_uuid')) {
      context.handle(
        _traitementUuidMeta,
        traitementUuid.isAcceptableOrUnknown(
          data['traitement_uuid']!,
          _traitementUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_traitementUuidMeta);
    }
    if (data.containsKey('lignee_uuid')) {
      context.handle(
        _ligneeUuidMeta,
        ligneeUuid.isAcceptableOrUnknown(data['lignee_uuid']!, _ligneeUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_ligneeUuidMeta);
    }
    if (data.containsKey('libelle')) {
      context.handle(
        _libelleMeta,
        libelle.isAcceptableOrUnknown(data['libelle']!, _libelleMeta),
      );
    } else if (isInserting) {
      context.missing(_libelleMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('unite')) {
      context.handle(
        _uniteMeta,
        unite.isAcceptableOrUnknown(data['unite']!, _uniteMeta),
      );
    }
    if (data.containsKey('params_rendu')) {
      context.handle(
        _paramsRenduMeta,
        paramsRendu.isAcceptableOrUnknown(
          data['params_rendu']!,
          _paramsRenduMeta,
        ),
      );
    }
    if (data.containsKey('suivi')) {
      context.handle(
        _suiviMeta,
        suivi.isAcceptableOrUnknown(data['suivi']!, _suiviMeta),
      );
    }
    if (data.containsKey('memo')) {
      context.handle(
        _memoMeta,
        memo.isAcceptableOrUnknown(data['memo']!, _memoMeta),
      );
    }
    if (data.containsKey('score_uuid')) {
      context.handle(
        _scoreUuidMeta,
        scoreUuid.isAcceptableOrUnknown(data['score_uuid']!, _scoreUuidMeta),
      );
    }
    if (data.containsKey('definition_score_figee')) {
      context.handle(
        _definitionScoreFigeeMeta,
        definitionScoreFigee.isAcceptableOrUnknown(
          data['definition_score_figee']!,
          _definitionScoreFigeeMeta,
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {traitementUuid, ligneeUuid},
  ];
  @override
  TraitementChampsBilanData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TraitementChampsBilanData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      traitementUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}traitement_uuid'],
      )!,
      ligneeUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lignee_uuid'],
      )!,
      libelle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}libelle'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      unite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unite'],
      ),
      paramsRendu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}params_rendu'],
      ),
      suivi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}suivi'],
      )!,
      memo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}memo'],
      )!,
      scoreUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}score_uuid'],
      ),
      definitionScoreFigee: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_score_figee'],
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
  $TraitementChampsBilanTable createAlias(String alias) {
    return $TraitementChampsBilanTable(attachedDatabase, alias);
  }
}

class TraitementChampsBilanData extends DataClass
    implements Insertable<TraitementChampsBilanData> {
  final int id;
  final String uuid;

  /// Traitement propriétaire (FK par uuid → `traitements.uuid`).
  final String traitementUuid;

  /// Identité de **lignée** du champ : commune aux copies successives du même
  /// champ de bilan en bilan (continuité généalogique du suivi — design §2).
  /// Générée à l'instanciation-template, conservée à la copie.
  final String ligneeUuid;

  /// Libellé affiché du champ (hérité du template à la création, immuable).
  final String libelle;

  /// Type de champ : `TypeChamp.name` (texteCourt, texteLong, mesure, echelle,
  /// choixMultiple, choixUnique, listeDeroulante, photo, video, bodyChart,
  /// score). Source de vérité du type.
  final String type;

  /// Unité fixée (pour les mesures), null sinon.
  final String? unite;

  /// Paramètres de rendu spécifiques au type (JSON) : options de liste, bornes
  /// et seuils d'échelle, cases/radios, etc. Immuable (hérité du template).
  final String? paramsRendu;

  /// Attribut **suivi** (niveau traitement) : déclenche l'affichage/agrégation
  /// rétroactif de l'historique. N'applicable qu'aux valeurs chiffrées (R6.6).
  final bool suivi;

  /// Attribut **mémo** (niveau traitement) : épinglage pour l'onglet Mémo
  /// (Phase 2c ; ici seule la métadonnée est posée — R6.5).
  final bool memo;

  /// Si `type = 'score'` : uuid du score d'origine en librairie (traçabilité).
  final String? scoreUuid;

  /// Si `type = 'score'` : copie **figée** de la définition du score à la
  /// naissance de la lignée (JSON), héritée par copie — gel au niveau lignée
  /// (design §9.4). Null pour les autres types.
  final String? definitionScoreFigee;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const TraitementChampsBilanData({
    required this.id,
    required this.uuid,
    required this.traitementUuid,
    required this.ligneeUuid,
    required this.libelle,
    required this.type,
    this.unite,
    this.paramsRendu,
    required this.suivi,
    required this.memo,
    this.scoreUuid,
    this.definitionScoreFigee,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['traitement_uuid'] = Variable<String>(traitementUuid);
    map['lignee_uuid'] = Variable<String>(ligneeUuid);
    map['libelle'] = Variable<String>(libelle);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || unite != null) {
      map['unite'] = Variable<String>(unite);
    }
    if (!nullToAbsent || paramsRendu != null) {
      map['params_rendu'] = Variable<String>(paramsRendu);
    }
    map['suivi'] = Variable<bool>(suivi);
    map['memo'] = Variable<bool>(memo);
    if (!nullToAbsent || scoreUuid != null) {
      map['score_uuid'] = Variable<String>(scoreUuid);
    }
    if (!nullToAbsent || definitionScoreFigee != null) {
      map['definition_score_figee'] = Variable<String>(definitionScoreFigee);
    }
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  TraitementChampsBilanCompanion toCompanion(bool nullToAbsent) {
    return TraitementChampsBilanCompanion(
      id: Value(id),
      uuid: Value(uuid),
      traitementUuid: Value(traitementUuid),
      ligneeUuid: Value(ligneeUuid),
      libelle: Value(libelle),
      type: Value(type),
      unite: unite == null && nullToAbsent
          ? const Value.absent()
          : Value(unite),
      paramsRendu: paramsRendu == null && nullToAbsent
          ? const Value.absent()
          : Value(paramsRendu),
      suivi: Value(suivi),
      memo: Value(memo),
      scoreUuid: scoreUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(scoreUuid),
      definitionScoreFigee: definitionScoreFigee == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionScoreFigee),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory TraitementChampsBilanData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TraitementChampsBilanData(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      traitementUuid: serializer.fromJson<String>(json['traitementUuid']),
      ligneeUuid: serializer.fromJson<String>(json['ligneeUuid']),
      libelle: serializer.fromJson<String>(json['libelle']),
      type: serializer.fromJson<String>(json['type']),
      unite: serializer.fromJson<String?>(json['unite']),
      paramsRendu: serializer.fromJson<String?>(json['paramsRendu']),
      suivi: serializer.fromJson<bool>(json['suivi']),
      memo: serializer.fromJson<bool>(json['memo']),
      scoreUuid: serializer.fromJson<String?>(json['scoreUuid']),
      definitionScoreFigee: serializer.fromJson<String?>(
        json['definitionScoreFigee'],
      ),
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
      'traitementUuid': serializer.toJson<String>(traitementUuid),
      'ligneeUuid': serializer.toJson<String>(ligneeUuid),
      'libelle': serializer.toJson<String>(libelle),
      'type': serializer.toJson<String>(type),
      'unite': serializer.toJson<String?>(unite),
      'paramsRendu': serializer.toJson<String?>(paramsRendu),
      'suivi': serializer.toJson<bool>(suivi),
      'memo': serializer.toJson<bool>(memo),
      'scoreUuid': serializer.toJson<String?>(scoreUuid),
      'definitionScoreFigee': serializer.toJson<String?>(definitionScoreFigee),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  TraitementChampsBilanData copyWith({
    int? id,
    String? uuid,
    String? traitementUuid,
    String? ligneeUuid,
    String? libelle,
    String? type,
    Value<String?> unite = const Value.absent(),
    Value<String?> paramsRendu = const Value.absent(),
    bool? suivi,
    bool? memo,
    Value<String?> scoreUuid = const Value.absent(),
    Value<String?> definitionScoreFigee = const Value.absent(),
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => TraitementChampsBilanData(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    traitementUuid: traitementUuid ?? this.traitementUuid,
    ligneeUuid: ligneeUuid ?? this.ligneeUuid,
    libelle: libelle ?? this.libelle,
    type: type ?? this.type,
    unite: unite.present ? unite.value : this.unite,
    paramsRendu: paramsRendu.present ? paramsRendu.value : this.paramsRendu,
    suivi: suivi ?? this.suivi,
    memo: memo ?? this.memo,
    scoreUuid: scoreUuid.present ? scoreUuid.value : this.scoreUuid,
    definitionScoreFigee: definitionScoreFigee.present
        ? definitionScoreFigee.value
        : this.definitionScoreFigee,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  TraitementChampsBilanData copyWithCompanion(
    TraitementChampsBilanCompanion data,
  ) {
    return TraitementChampsBilanData(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      traitementUuid: data.traitementUuid.present
          ? data.traitementUuid.value
          : this.traitementUuid,
      ligneeUuid: data.ligneeUuid.present
          ? data.ligneeUuid.value
          : this.ligneeUuid,
      libelle: data.libelle.present ? data.libelle.value : this.libelle,
      type: data.type.present ? data.type.value : this.type,
      unite: data.unite.present ? data.unite.value : this.unite,
      paramsRendu: data.paramsRendu.present
          ? data.paramsRendu.value
          : this.paramsRendu,
      suivi: data.suivi.present ? data.suivi.value : this.suivi,
      memo: data.memo.present ? data.memo.value : this.memo,
      scoreUuid: data.scoreUuid.present ? data.scoreUuid.value : this.scoreUuid,
      definitionScoreFigee: data.definitionScoreFigee.present
          ? data.definitionScoreFigee.value
          : this.definitionScoreFigee,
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
    return (StringBuffer('TraitementChampsBilanData(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('traitementUuid: $traitementUuid, ')
          ..write('ligneeUuid: $ligneeUuid, ')
          ..write('libelle: $libelle, ')
          ..write('type: $type, ')
          ..write('unite: $unite, ')
          ..write('paramsRendu: $paramsRendu, ')
          ..write('suivi: $suivi, ')
          ..write('memo: $memo, ')
          ..write('scoreUuid: $scoreUuid, ')
          ..write('definitionScoreFigee: $definitionScoreFigee, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    traitementUuid,
    ligneeUuid,
    libelle,
    type,
    unite,
    paramsRendu,
    suivi,
    memo,
    scoreUuid,
    definitionScoreFigee,
    dateCreation,
    dateMiseAJour,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TraitementChampsBilanData &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.traitementUuid == this.traitementUuid &&
          other.ligneeUuid == this.ligneeUuid &&
          other.libelle == this.libelle &&
          other.type == this.type &&
          other.unite == this.unite &&
          other.paramsRendu == this.paramsRendu &&
          other.suivi == this.suivi &&
          other.memo == this.memo &&
          other.scoreUuid == this.scoreUuid &&
          other.definitionScoreFigee == this.definitionScoreFigee &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class TraitementChampsBilanCompanion
    extends UpdateCompanion<TraitementChampsBilanData> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> traitementUuid;
  final Value<String> ligneeUuid;
  final Value<String> libelle;
  final Value<String> type;
  final Value<String?> unite;
  final Value<String?> paramsRendu;
  final Value<bool> suivi;
  final Value<bool> memo;
  final Value<String?> scoreUuid;
  final Value<String?> definitionScoreFigee;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const TraitementChampsBilanCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.traitementUuid = const Value.absent(),
    this.ligneeUuid = const Value.absent(),
    this.libelle = const Value.absent(),
    this.type = const Value.absent(),
    this.unite = const Value.absent(),
    this.paramsRendu = const Value.absent(),
    this.suivi = const Value.absent(),
    this.memo = const Value.absent(),
    this.scoreUuid = const Value.absent(),
    this.definitionScoreFigee = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  TraitementChampsBilanCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String traitementUuid,
    required String ligneeUuid,
    required String libelle,
    required String type,
    this.unite = const Value.absent(),
    this.paramsRendu = const Value.absent(),
    this.suivi = const Value.absent(),
    this.memo = const Value.absent(),
    this.scoreUuid = const Value.absent(),
    this.definitionScoreFigee = const Value.absent(),
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       traitementUuid = Value(traitementUuid),
       ligneeUuid = Value(ligneeUuid),
       libelle = Value(libelle),
       type = Value(type),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<TraitementChampsBilanData> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? traitementUuid,
    Expression<String>? ligneeUuid,
    Expression<String>? libelle,
    Expression<String>? type,
    Expression<String>? unite,
    Expression<String>? paramsRendu,
    Expression<bool>? suivi,
    Expression<bool>? memo,
    Expression<String>? scoreUuid,
    Expression<String>? definitionScoreFigee,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (traitementUuid != null) 'traitement_uuid': traitementUuid,
      if (ligneeUuid != null) 'lignee_uuid': ligneeUuid,
      if (libelle != null) 'libelle': libelle,
      if (type != null) 'type': type,
      if (unite != null) 'unite': unite,
      if (paramsRendu != null) 'params_rendu': paramsRendu,
      if (suivi != null) 'suivi': suivi,
      if (memo != null) 'memo': memo,
      if (scoreUuid != null) 'score_uuid': scoreUuid,
      if (definitionScoreFigee != null)
        'definition_score_figee': definitionScoreFigee,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  TraitementChampsBilanCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? traitementUuid,
    Value<String>? ligneeUuid,
    Value<String>? libelle,
    Value<String>? type,
    Value<String?>? unite,
    Value<String?>? paramsRendu,
    Value<bool>? suivi,
    Value<bool>? memo,
    Value<String?>? scoreUuid,
    Value<String?>? definitionScoreFigee,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return TraitementChampsBilanCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      traitementUuid: traitementUuid ?? this.traitementUuid,
      ligneeUuid: ligneeUuid ?? this.ligneeUuid,
      libelle: libelle ?? this.libelle,
      type: type ?? this.type,
      unite: unite ?? this.unite,
      paramsRendu: paramsRendu ?? this.paramsRendu,
      suivi: suivi ?? this.suivi,
      memo: memo ?? this.memo,
      scoreUuid: scoreUuid ?? this.scoreUuid,
      definitionScoreFigee: definitionScoreFigee ?? this.definitionScoreFigee,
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
    if (traitementUuid.present) {
      map['traitement_uuid'] = Variable<String>(traitementUuid.value);
    }
    if (ligneeUuid.present) {
      map['lignee_uuid'] = Variable<String>(ligneeUuid.value);
    }
    if (libelle.present) {
      map['libelle'] = Variable<String>(libelle.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (unite.present) {
      map['unite'] = Variable<String>(unite.value);
    }
    if (paramsRendu.present) {
      map['params_rendu'] = Variable<String>(paramsRendu.value);
    }
    if (suivi.present) {
      map['suivi'] = Variable<bool>(suivi.value);
    }
    if (memo.present) {
      map['memo'] = Variable<bool>(memo.value);
    }
    if (scoreUuid.present) {
      map['score_uuid'] = Variable<String>(scoreUuid.value);
    }
    if (definitionScoreFigee.present) {
      map['definition_score_figee'] = Variable<String>(
        definitionScoreFigee.value,
      );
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
    return (StringBuffer('TraitementChampsBilanCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('traitementUuid: $traitementUuid, ')
          ..write('ligneeUuid: $ligneeUuid, ')
          ..write('libelle: $libelle, ')
          ..write('type: $type, ')
          ..write('unite: $unite, ')
          ..write('paramsRendu: $paramsRendu, ')
          ..write('suivi: $suivi, ')
          ..write('memo: $memo, ')
          ..write('scoreUuid: $scoreUuid, ')
          ..write('definitionScoreFigee: $definitionScoreFigee, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

class $BilansTable extends Bilans with TableInfo<$BilansTable, Bilan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BilansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _traitementUuidMeta = const VerificationMeta(
    'traitementUuid',
  );
  @override
  late final GeneratedColumn<String> traitementUuid = GeneratedColumn<String>(
    'traitement_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES traitements (uuid) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _templateSourceUuidMeta =
      const VerificationMeta('templateSourceUuid');
  @override
  late final GeneratedColumn<String> templateSourceUuid =
      GeneratedColumn<String>(
        'template_source_uuid',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
    'statut',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('a_completer'),
  );
  static const VerificationMeta _agencementSnapshotMeta =
      const VerificationMeta('agencementSnapshot');
  @override
  late final GeneratedColumn<String> agencementSnapshot =
      GeneratedColumn<String>(
        'agencement_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.string,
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
    traitementUuid,
    templateSourceUuid,
    titre,
    date,
    statut,
    agencementSnapshot,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bilans';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bilan> instance, {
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
    if (data.containsKey('traitement_uuid')) {
      context.handle(
        _traitementUuidMeta,
        traitementUuid.isAcceptableOrUnknown(
          data['traitement_uuid']!,
          _traitementUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_traitementUuidMeta);
    }
    if (data.containsKey('template_source_uuid')) {
      context.handle(
        _templateSourceUuidMeta,
        templateSourceUuid.isAcceptableOrUnknown(
          data['template_source_uuid']!,
          _templateSourceUuidMeta,
        ),
      );
    }
    if (data.containsKey('titre')) {
      context.handle(
        _titreMeta,
        titre.isAcceptableOrUnknown(data['titre']!, _titreMeta),
      );
    } else if (isInserting) {
      context.missing(_titreMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('statut')) {
      context.handle(
        _statutMeta,
        statut.isAcceptableOrUnknown(data['statut']!, _statutMeta),
      );
    }
    if (data.containsKey('agencement_snapshot')) {
      context.handle(
        _agencementSnapshotMeta,
        agencementSnapshot.isAcceptableOrUnknown(
          data['agencement_snapshot']!,
          _agencementSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_agencementSnapshotMeta);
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
  Bilan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bilan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      traitementUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}traitement_uuid'],
      )!,
      templateSourceUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_source_uuid'],
      ),
      titre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titre'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      statut: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}statut'],
      )!,
      agencementSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}agencement_snapshot'],
      )!,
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
  $BilansTable createAlias(String alias) {
    return $BilansTable(attachedDatabase, alias);
  }
}

class Bilan extends DataClass implements Insertable<Bilan> {
  final int id;
  final String uuid;

  /// Traitement propriétaire (FK par uuid → `traitements.uuid`).
  final String traitementUuid;

  /// Template d'origine (traçabilité ; non FK dure car le template peut être
  /// supprimé sans affecter le bilan — snapshot figé, R1.5).
  final String? templateSourceUuid;
  final String titre;

  /// Date du bilan (par défaut le jour de création, modifiable — R7.3).
  final DateTime date;

  /// Statut manuel : 'a_completer' | 'a_finaliser' | 'a_envoyer' | 'a_jour'
  /// (R7.4/7.5). Aucune transition automatique en v1.
  final String statut;

  /// Agencement figé (JSON) : sections → blocs (classique|tableau) + liste
  /// ordonnée de { ligneeUuid, desactive, invisiblePdf }.
  final String agencementSnapshot;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const Bilan({
    required this.id,
    required this.uuid,
    required this.traitementUuid,
    this.templateSourceUuid,
    required this.titre,
    required this.date,
    required this.statut,
    required this.agencementSnapshot,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['traitement_uuid'] = Variable<String>(traitementUuid);
    if (!nullToAbsent || templateSourceUuid != null) {
      map['template_source_uuid'] = Variable<String>(templateSourceUuid);
    }
    map['titre'] = Variable<String>(titre);
    map['date'] = Variable<DateTime>(date);
    map['statut'] = Variable<String>(statut);
    map['agencement_snapshot'] = Variable<String>(agencementSnapshot);
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  BilansCompanion toCompanion(bool nullToAbsent) {
    return BilansCompanion(
      id: Value(id),
      uuid: Value(uuid),
      traitementUuid: Value(traitementUuid),
      templateSourceUuid: templateSourceUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(templateSourceUuid),
      titre: Value(titre),
      date: Value(date),
      statut: Value(statut),
      agencementSnapshot: Value(agencementSnapshot),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory Bilan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bilan(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      traitementUuid: serializer.fromJson<String>(json['traitementUuid']),
      templateSourceUuid: serializer.fromJson<String?>(
        json['templateSourceUuid'],
      ),
      titre: serializer.fromJson<String>(json['titre']),
      date: serializer.fromJson<DateTime>(json['date']),
      statut: serializer.fromJson<String>(json['statut']),
      agencementSnapshot: serializer.fromJson<String>(
        json['agencementSnapshot'],
      ),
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
      'traitementUuid': serializer.toJson<String>(traitementUuid),
      'templateSourceUuid': serializer.toJson<String?>(templateSourceUuid),
      'titre': serializer.toJson<String>(titre),
      'date': serializer.toJson<DateTime>(date),
      'statut': serializer.toJson<String>(statut),
      'agencementSnapshot': serializer.toJson<String>(agencementSnapshot),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  Bilan copyWith({
    int? id,
    String? uuid,
    String? traitementUuid,
    Value<String?> templateSourceUuid = const Value.absent(),
    String? titre,
    DateTime? date,
    String? statut,
    String? agencementSnapshot,
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => Bilan(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    traitementUuid: traitementUuid ?? this.traitementUuid,
    templateSourceUuid: templateSourceUuid.present
        ? templateSourceUuid.value
        : this.templateSourceUuid,
    titre: titre ?? this.titre,
    date: date ?? this.date,
    statut: statut ?? this.statut,
    agencementSnapshot: agencementSnapshot ?? this.agencementSnapshot,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  Bilan copyWithCompanion(BilansCompanion data) {
    return Bilan(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      traitementUuid: data.traitementUuid.present
          ? data.traitementUuid.value
          : this.traitementUuid,
      templateSourceUuid: data.templateSourceUuid.present
          ? data.templateSourceUuid.value
          : this.templateSourceUuid,
      titre: data.titre.present ? data.titre.value : this.titre,
      date: data.date.present ? data.date.value : this.date,
      statut: data.statut.present ? data.statut.value : this.statut,
      agencementSnapshot: data.agencementSnapshot.present
          ? data.agencementSnapshot.value
          : this.agencementSnapshot,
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
    return (StringBuffer('Bilan(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('traitementUuid: $traitementUuid, ')
          ..write('templateSourceUuid: $templateSourceUuid, ')
          ..write('titre: $titre, ')
          ..write('date: $date, ')
          ..write('statut: $statut, ')
          ..write('agencementSnapshot: $agencementSnapshot, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    traitementUuid,
    templateSourceUuid,
    titre,
    date,
    statut,
    agencementSnapshot,
    dateCreation,
    dateMiseAJour,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bilan &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.traitementUuid == this.traitementUuid &&
          other.templateSourceUuid == this.templateSourceUuid &&
          other.titre == this.titre &&
          other.date == this.date &&
          other.statut == this.statut &&
          other.agencementSnapshot == this.agencementSnapshot &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class BilansCompanion extends UpdateCompanion<Bilan> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> traitementUuid;
  final Value<String?> templateSourceUuid;
  final Value<String> titre;
  final Value<DateTime> date;
  final Value<String> statut;
  final Value<String> agencementSnapshot;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const BilansCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.traitementUuid = const Value.absent(),
    this.templateSourceUuid = const Value.absent(),
    this.titre = const Value.absent(),
    this.date = const Value.absent(),
    this.statut = const Value.absent(),
    this.agencementSnapshot = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  BilansCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String traitementUuid,
    this.templateSourceUuid = const Value.absent(),
    required String titre,
    required DateTime date,
    this.statut = const Value.absent(),
    required String agencementSnapshot,
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       traitementUuid = Value(traitementUuid),
       titre = Value(titre),
       date = Value(date),
       agencementSnapshot = Value(agencementSnapshot),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<Bilan> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? traitementUuid,
    Expression<String>? templateSourceUuid,
    Expression<String>? titre,
    Expression<DateTime>? date,
    Expression<String>? statut,
    Expression<String>? agencementSnapshot,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (traitementUuid != null) 'traitement_uuid': traitementUuid,
      if (templateSourceUuid != null)
        'template_source_uuid': templateSourceUuid,
      if (titre != null) 'titre': titre,
      if (date != null) 'date': date,
      if (statut != null) 'statut': statut,
      if (agencementSnapshot != null) 'agencement_snapshot': agencementSnapshot,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  BilansCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? traitementUuid,
    Value<String?>? templateSourceUuid,
    Value<String>? titre,
    Value<DateTime>? date,
    Value<String>? statut,
    Value<String>? agencementSnapshot,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return BilansCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      traitementUuid: traitementUuid ?? this.traitementUuid,
      templateSourceUuid: templateSourceUuid ?? this.templateSourceUuid,
      titre: titre ?? this.titre,
      date: date ?? this.date,
      statut: statut ?? this.statut,
      agencementSnapshot: agencementSnapshot ?? this.agencementSnapshot,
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
    if (traitementUuid.present) {
      map['traitement_uuid'] = Variable<String>(traitementUuid.value);
    }
    if (templateSourceUuid.present) {
      map['template_source_uuid'] = Variable<String>(templateSourceUuid.value);
    }
    if (titre.present) {
      map['titre'] = Variable<String>(titre.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (agencementSnapshot.present) {
      map['agencement_snapshot'] = Variable<String>(agencementSnapshot.value);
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
    return (StringBuffer('BilansCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('traitementUuid: $traitementUuid, ')
          ..write('templateSourceUuid: $templateSourceUuid, ')
          ..write('titre: $titre, ')
          ..write('date: $date, ')
          ..write('statut: $statut, ')
          ..write('agencementSnapshot: $agencementSnapshot, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

class $BilanValeursTable extends BilanValeurs
    with TableInfo<$BilanValeursTable, BilanValeur> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BilanValeursTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bilanUuidMeta = const VerificationMeta(
    'bilanUuid',
  );
  @override
  late final GeneratedColumn<String> bilanUuid = GeneratedColumn<String>(
    'bilan_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bilans (uuid) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ligneeUuidMeta = const VerificationMeta(
    'ligneeUuid',
  );
  @override
  late final GeneratedColumn<String> ligneeUuid = GeneratedColumn<String>(
    'lignee_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeValeurMeta = const VerificationMeta(
    'typeValeur',
  );
  @override
  late final GeneratedColumn<String> typeValeur = GeneratedColumn<String>(
    'type_valeur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valeurNumMeta = const VerificationMeta(
    'valeurNum',
  );
  @override
  late final GeneratedColumn<double> valeurNum = GeneratedColumn<double>(
    'valeur_num',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valeurDataMeta = const VerificationMeta(
    'valeurData',
  );
  @override
  late final GeneratedColumn<String> valeurData = GeneratedColumn<String>(
    'valeur_data',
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
    bilanUuid,
    ligneeUuid,
    typeValeur,
    valeurNum,
    valeurData,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bilan_valeurs';
  @override
  VerificationContext validateIntegrity(
    Insertable<BilanValeur> instance, {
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
    if (data.containsKey('bilan_uuid')) {
      context.handle(
        _bilanUuidMeta,
        bilanUuid.isAcceptableOrUnknown(data['bilan_uuid']!, _bilanUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_bilanUuidMeta);
    }
    if (data.containsKey('lignee_uuid')) {
      context.handle(
        _ligneeUuidMeta,
        ligneeUuid.isAcceptableOrUnknown(data['lignee_uuid']!, _ligneeUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_ligneeUuidMeta);
    }
    if (data.containsKey('type_valeur')) {
      context.handle(
        _typeValeurMeta,
        typeValeur.isAcceptableOrUnknown(data['type_valeur']!, _typeValeurMeta),
      );
    } else if (isInserting) {
      context.missing(_typeValeurMeta);
    }
    if (data.containsKey('valeur_num')) {
      context.handle(
        _valeurNumMeta,
        valeurNum.isAcceptableOrUnknown(data['valeur_num']!, _valeurNumMeta),
      );
    }
    if (data.containsKey('valeur_data')) {
      context.handle(
        _valeurDataMeta,
        valeurData.isAcceptableOrUnknown(data['valeur_data']!, _valeurDataMeta),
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {bilanUuid, ligneeUuid},
  ];
  @override
  BilanValeur map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BilanValeur(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      bilanUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bilan_uuid'],
      )!,
      ligneeUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lignee_uuid'],
      )!,
      typeValeur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_valeur'],
      )!,
      valeurNum: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}valeur_num'],
      ),
      valeurData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valeur_data'],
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
  $BilanValeursTable createAlias(String alias) {
    return $BilanValeursTable(attachedDatabase, alias);
  }
}

class BilanValeur extends DataClass implements Insertable<BilanValeur> {
  final int id;
  final String uuid;

  /// Bilan propriétaire (FK par uuid → `bilans.uuid`).
  final String bilanUuid;

  /// Lignée du champ valué (FK logique → `traitementChampsBilan.ligneeUuid`).
  final String ligneeUuid;
  final String typeValeur;
  final double? valeurNum;
  final String? valeurData;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const BilanValeur({
    required this.id,
    required this.uuid,
    required this.bilanUuid,
    required this.ligneeUuid,
    required this.typeValeur,
    this.valeurNum,
    this.valeurData,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['bilan_uuid'] = Variable<String>(bilanUuid);
    map['lignee_uuid'] = Variable<String>(ligneeUuid);
    map['type_valeur'] = Variable<String>(typeValeur);
    if (!nullToAbsent || valeurNum != null) {
      map['valeur_num'] = Variable<double>(valeurNum);
    }
    if (!nullToAbsent || valeurData != null) {
      map['valeur_data'] = Variable<String>(valeurData);
    }
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  BilanValeursCompanion toCompanion(bool nullToAbsent) {
    return BilanValeursCompanion(
      id: Value(id),
      uuid: Value(uuid),
      bilanUuid: Value(bilanUuid),
      ligneeUuid: Value(ligneeUuid),
      typeValeur: Value(typeValeur),
      valeurNum: valeurNum == null && nullToAbsent
          ? const Value.absent()
          : Value(valeurNum),
      valeurData: valeurData == null && nullToAbsent
          ? const Value.absent()
          : Value(valeurData),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory BilanValeur.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BilanValeur(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      bilanUuid: serializer.fromJson<String>(json['bilanUuid']),
      ligneeUuid: serializer.fromJson<String>(json['ligneeUuid']),
      typeValeur: serializer.fromJson<String>(json['typeValeur']),
      valeurNum: serializer.fromJson<double?>(json['valeurNum']),
      valeurData: serializer.fromJson<String?>(json['valeurData']),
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
      'bilanUuid': serializer.toJson<String>(bilanUuid),
      'ligneeUuid': serializer.toJson<String>(ligneeUuid),
      'typeValeur': serializer.toJson<String>(typeValeur),
      'valeurNum': serializer.toJson<double?>(valeurNum),
      'valeurData': serializer.toJson<String?>(valeurData),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  BilanValeur copyWith({
    int? id,
    String? uuid,
    String? bilanUuid,
    String? ligneeUuid,
    String? typeValeur,
    Value<double?> valeurNum = const Value.absent(),
    Value<String?> valeurData = const Value.absent(),
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => BilanValeur(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    bilanUuid: bilanUuid ?? this.bilanUuid,
    ligneeUuid: ligneeUuid ?? this.ligneeUuid,
    typeValeur: typeValeur ?? this.typeValeur,
    valeurNum: valeurNum.present ? valeurNum.value : this.valeurNum,
    valeurData: valeurData.present ? valeurData.value : this.valeurData,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  BilanValeur copyWithCompanion(BilanValeursCompanion data) {
    return BilanValeur(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      bilanUuid: data.bilanUuid.present ? data.bilanUuid.value : this.bilanUuid,
      ligneeUuid: data.ligneeUuid.present
          ? data.ligneeUuid.value
          : this.ligneeUuid,
      typeValeur: data.typeValeur.present
          ? data.typeValeur.value
          : this.typeValeur,
      valeurNum: data.valeurNum.present ? data.valeurNum.value : this.valeurNum,
      valeurData: data.valeurData.present
          ? data.valeurData.value
          : this.valeurData,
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
    return (StringBuffer('BilanValeur(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('bilanUuid: $bilanUuid, ')
          ..write('ligneeUuid: $ligneeUuid, ')
          ..write('typeValeur: $typeValeur, ')
          ..write('valeurNum: $valeurNum, ')
          ..write('valeurData: $valeurData, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    bilanUuid,
    ligneeUuid,
    typeValeur,
    valeurNum,
    valeurData,
    dateCreation,
    dateMiseAJour,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BilanValeur &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.bilanUuid == this.bilanUuid &&
          other.ligneeUuid == this.ligneeUuid &&
          other.typeValeur == this.typeValeur &&
          other.valeurNum == this.valeurNum &&
          other.valeurData == this.valeurData &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class BilanValeursCompanion extends UpdateCompanion<BilanValeur> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> bilanUuid;
  final Value<String> ligneeUuid;
  final Value<String> typeValeur;
  final Value<double?> valeurNum;
  final Value<String?> valeurData;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const BilanValeursCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.bilanUuid = const Value.absent(),
    this.ligneeUuid = const Value.absent(),
    this.typeValeur = const Value.absent(),
    this.valeurNum = const Value.absent(),
    this.valeurData = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  BilanValeursCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String bilanUuid,
    required String ligneeUuid,
    required String typeValeur,
    this.valeurNum = const Value.absent(),
    this.valeurData = const Value.absent(),
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       bilanUuid = Value(bilanUuid),
       ligneeUuid = Value(ligneeUuid),
       typeValeur = Value(typeValeur),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<BilanValeur> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? bilanUuid,
    Expression<String>? ligneeUuid,
    Expression<String>? typeValeur,
    Expression<double>? valeurNum,
    Expression<String>? valeurData,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (bilanUuid != null) 'bilan_uuid': bilanUuid,
      if (ligneeUuid != null) 'lignee_uuid': ligneeUuid,
      if (typeValeur != null) 'type_valeur': typeValeur,
      if (valeurNum != null) 'valeur_num': valeurNum,
      if (valeurData != null) 'valeur_data': valeurData,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  BilanValeursCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? bilanUuid,
    Value<String>? ligneeUuid,
    Value<String>? typeValeur,
    Value<double?>? valeurNum,
    Value<String?>? valeurData,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return BilanValeursCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      bilanUuid: bilanUuid ?? this.bilanUuid,
      ligneeUuid: ligneeUuid ?? this.ligneeUuid,
      typeValeur: typeValeur ?? this.typeValeur,
      valeurNum: valeurNum ?? this.valeurNum,
      valeurData: valeurData ?? this.valeurData,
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
    if (bilanUuid.present) {
      map['bilan_uuid'] = Variable<String>(bilanUuid.value);
    }
    if (ligneeUuid.present) {
      map['lignee_uuid'] = Variable<String>(ligneeUuid.value);
    }
    if (typeValeur.present) {
      map['type_valeur'] = Variable<String>(typeValeur.value);
    }
    if (valeurNum.present) {
      map['valeur_num'] = Variable<double>(valeurNum.value);
    }
    if (valeurData.present) {
      map['valeur_data'] = Variable<String>(valeurData.value);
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
    return (StringBuffer('BilanValeursCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('bilanUuid: $bilanUuid, ')
          ..write('ligneeUuid: $ligneeUuid, ')
          ..write('typeValeur: $typeValeur, ')
          ..write('valeurNum: $valeurNum, ')
          ..write('valeurData: $valeurData, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

class $SessionsSuiviTable extends SessionsSuivi
    with TableInfo<$SessionsSuiviTable, SessionsSuiviData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsSuiviTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _traitementUuidMeta = const VerificationMeta(
    'traitementUuid',
  );
  @override
  late final GeneratedColumn<String> traitementUuid = GeneratedColumn<String>(
    'traitement_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES traitements (uuid) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateSuiviMeta = const VerificationMeta(
    'dateSuivi',
  );
  @override
  late final GeneratedColumn<DateTime> dateSuivi = GeneratedColumn<DateTime>(
    'date_suivi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
    traitementUuid,
    dateSuivi,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions_suivi';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionsSuiviData> instance, {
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
    if (data.containsKey('traitement_uuid')) {
      context.handle(
        _traitementUuidMeta,
        traitementUuid.isAcceptableOrUnknown(
          data['traitement_uuid']!,
          _traitementUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_traitementUuidMeta);
    }
    if (data.containsKey('date_suivi')) {
      context.handle(
        _dateSuiviMeta,
        dateSuivi.isAcceptableOrUnknown(data['date_suivi']!, _dateSuiviMeta),
      );
    } else if (isInserting) {
      context.missing(_dateSuiviMeta);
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
  SessionsSuiviData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionsSuiviData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      traitementUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}traitement_uuid'],
      )!,
      dateSuivi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_suivi'],
      )!,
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
  $SessionsSuiviTable createAlias(String alias) {
    return $SessionsSuiviTable(attachedDatabase, alias);
  }
}

class SessionsSuiviData extends DataClass
    implements Insertable<SessionsSuiviData> {
  final int id;
  final String uuid;

  /// Traitement propriétaire (FK par uuid → `traitements.uuid`).
  final String traitementUuid;

  /// Date de la prise de valeurs.
  final DateTime dateSuivi;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const SessionsSuiviData({
    required this.id,
    required this.uuid,
    required this.traitementUuid,
    required this.dateSuivi,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['traitement_uuid'] = Variable<String>(traitementUuid);
    map['date_suivi'] = Variable<DateTime>(dateSuivi);
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  SessionsSuiviCompanion toCompanion(bool nullToAbsent) {
    return SessionsSuiviCompanion(
      id: Value(id),
      uuid: Value(uuid),
      traitementUuid: Value(traitementUuid),
      dateSuivi: Value(dateSuivi),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory SessionsSuiviData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionsSuiviData(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      traitementUuid: serializer.fromJson<String>(json['traitementUuid']),
      dateSuivi: serializer.fromJson<DateTime>(json['dateSuivi']),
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
      'traitementUuid': serializer.toJson<String>(traitementUuid),
      'dateSuivi': serializer.toJson<DateTime>(dateSuivi),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  SessionsSuiviData copyWith({
    int? id,
    String? uuid,
    String? traitementUuid,
    DateTime? dateSuivi,
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => SessionsSuiviData(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    traitementUuid: traitementUuid ?? this.traitementUuid,
    dateSuivi: dateSuivi ?? this.dateSuivi,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  SessionsSuiviData copyWithCompanion(SessionsSuiviCompanion data) {
    return SessionsSuiviData(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      traitementUuid: data.traitementUuid.present
          ? data.traitementUuid.value
          : this.traitementUuid,
      dateSuivi: data.dateSuivi.present ? data.dateSuivi.value : this.dateSuivi,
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
    return (StringBuffer('SessionsSuiviData(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('traitementUuid: $traitementUuid, ')
          ..write('dateSuivi: $dateSuivi, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    traitementUuid,
    dateSuivi,
    dateCreation,
    dateMiseAJour,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionsSuiviData &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.traitementUuid == this.traitementUuid &&
          other.dateSuivi == this.dateSuivi &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class SessionsSuiviCompanion extends UpdateCompanion<SessionsSuiviData> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> traitementUuid;
  final Value<DateTime> dateSuivi;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const SessionsSuiviCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.traitementUuid = const Value.absent(),
    this.dateSuivi = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  SessionsSuiviCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String traitementUuid,
    required DateTime dateSuivi,
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       traitementUuid = Value(traitementUuid),
       dateSuivi = Value(dateSuivi),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<SessionsSuiviData> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? traitementUuid,
    Expression<DateTime>? dateSuivi,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (traitementUuid != null) 'traitement_uuid': traitementUuid,
      if (dateSuivi != null) 'date_suivi': dateSuivi,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  SessionsSuiviCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? traitementUuid,
    Value<DateTime>? dateSuivi,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return SessionsSuiviCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      traitementUuid: traitementUuid ?? this.traitementUuid,
      dateSuivi: dateSuivi ?? this.dateSuivi,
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
    if (traitementUuid.present) {
      map['traitement_uuid'] = Variable<String>(traitementUuid.value);
    }
    if (dateSuivi.present) {
      map['date_suivi'] = Variable<DateTime>(dateSuivi.value);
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
    return (StringBuffer('SessionsSuiviCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('traitementUuid: $traitementUuid, ')
          ..write('dateSuivi: $dateSuivi, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

class $SuiviValeursTable extends SuiviValeurs
    with TableInfo<$SuiviValeursTable, SuiviValeur> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SuiviValeursTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionSuiviUuidMeta = const VerificationMeta(
    'sessionSuiviUuid',
  );
  @override
  late final GeneratedColumn<String> sessionSuiviUuid = GeneratedColumn<String>(
    'session_suivi_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions_suivi (uuid) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ligneeUuidMeta = const VerificationMeta(
    'ligneeUuid',
  );
  @override
  late final GeneratedColumn<String> ligneeUuid = GeneratedColumn<String>(
    'lignee_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeValeurMeta = const VerificationMeta(
    'typeValeur',
  );
  @override
  late final GeneratedColumn<String> typeValeur = GeneratedColumn<String>(
    'type_valeur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valeurNumMeta = const VerificationMeta(
    'valeurNum',
  );
  @override
  late final GeneratedColumn<double> valeurNum = GeneratedColumn<double>(
    'valeur_num',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valeurDataMeta = const VerificationMeta(
    'valeurData',
  );
  @override
  late final GeneratedColumn<String> valeurData = GeneratedColumn<String>(
    'valeur_data',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
    sessionSuiviUuid,
    ligneeUuid,
    typeValeur,
    valeurNum,
    valeurData,
    date,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'suivi_valeurs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SuiviValeur> instance, {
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
    if (data.containsKey('session_suivi_uuid')) {
      context.handle(
        _sessionSuiviUuidMeta,
        sessionSuiviUuid.isAcceptableOrUnknown(
          data['session_suivi_uuid']!,
          _sessionSuiviUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sessionSuiviUuidMeta);
    }
    if (data.containsKey('lignee_uuid')) {
      context.handle(
        _ligneeUuidMeta,
        ligneeUuid.isAcceptableOrUnknown(data['lignee_uuid']!, _ligneeUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_ligneeUuidMeta);
    }
    if (data.containsKey('type_valeur')) {
      context.handle(
        _typeValeurMeta,
        typeValeur.isAcceptableOrUnknown(data['type_valeur']!, _typeValeurMeta),
      );
    } else if (isInserting) {
      context.missing(_typeValeurMeta);
    }
    if (data.containsKey('valeur_num')) {
      context.handle(
        _valeurNumMeta,
        valeurNum.isAcceptableOrUnknown(data['valeur_num']!, _valeurNumMeta),
      );
    }
    if (data.containsKey('valeur_data')) {
      context.handle(
        _valeurDataMeta,
        valeurData.isAcceptableOrUnknown(data['valeur_data']!, _valeurDataMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sessionSuiviUuid, ligneeUuid},
  ];
  @override
  SuiviValeur map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SuiviValeur(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      sessionSuiviUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_suivi_uuid'],
      )!,
      ligneeUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lignee_uuid'],
      )!,
      typeValeur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_valeur'],
      )!,
      valeurNum: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}valeur_num'],
      ),
      valeurData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valeur_data'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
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
  $SuiviValeursTable createAlias(String alias) {
    return $SuiviValeursTable(attachedDatabase, alias);
  }
}

class SuiviValeur extends DataClass implements Insertable<SuiviValeur> {
  final int id;
  final String uuid;

  /// Session de suivi propriétaire (FK par uuid → `sessions_suivi.uuid`).
  final String sessionSuiviUuid;

  /// Lignée du champ valué (FK logique → `traitementChampsBilan.ligneeUuid`).
  final String ligneeUuid;
  final String typeValeur;
  final double? valeurNum;
  final String? valeurData;

  /// Date de la valeur (portée aussi au niveau session ; conservée ici pour
  /// l'uniformité de lecture via la vue).
  final DateTime date;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const SuiviValeur({
    required this.id,
    required this.uuid,
    required this.sessionSuiviUuid,
    required this.ligneeUuid,
    required this.typeValeur,
    this.valeurNum,
    this.valeurData,
    required this.date,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['session_suivi_uuid'] = Variable<String>(sessionSuiviUuid);
    map['lignee_uuid'] = Variable<String>(ligneeUuid);
    map['type_valeur'] = Variable<String>(typeValeur);
    if (!nullToAbsent || valeurNum != null) {
      map['valeur_num'] = Variable<double>(valeurNum);
    }
    if (!nullToAbsent || valeurData != null) {
      map['valeur_data'] = Variable<String>(valeurData);
    }
    map['date'] = Variable<DateTime>(date);
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  SuiviValeursCompanion toCompanion(bool nullToAbsent) {
    return SuiviValeursCompanion(
      id: Value(id),
      uuid: Value(uuid),
      sessionSuiviUuid: Value(sessionSuiviUuid),
      ligneeUuid: Value(ligneeUuid),
      typeValeur: Value(typeValeur),
      valeurNum: valeurNum == null && nullToAbsent
          ? const Value.absent()
          : Value(valeurNum),
      valeurData: valeurData == null && nullToAbsent
          ? const Value.absent()
          : Value(valeurData),
      date: Value(date),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory SuiviValeur.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SuiviValeur(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      sessionSuiviUuid: serializer.fromJson<String>(json['sessionSuiviUuid']),
      ligneeUuid: serializer.fromJson<String>(json['ligneeUuid']),
      typeValeur: serializer.fromJson<String>(json['typeValeur']),
      valeurNum: serializer.fromJson<double?>(json['valeurNum']),
      valeurData: serializer.fromJson<String?>(json['valeurData']),
      date: serializer.fromJson<DateTime>(json['date']),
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
      'sessionSuiviUuid': serializer.toJson<String>(sessionSuiviUuid),
      'ligneeUuid': serializer.toJson<String>(ligneeUuid),
      'typeValeur': serializer.toJson<String>(typeValeur),
      'valeurNum': serializer.toJson<double?>(valeurNum),
      'valeurData': serializer.toJson<String?>(valeurData),
      'date': serializer.toJson<DateTime>(date),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  SuiviValeur copyWith({
    int? id,
    String? uuid,
    String? sessionSuiviUuid,
    String? ligneeUuid,
    String? typeValeur,
    Value<double?> valeurNum = const Value.absent(),
    Value<String?> valeurData = const Value.absent(),
    DateTime? date,
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => SuiviValeur(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    sessionSuiviUuid: sessionSuiviUuid ?? this.sessionSuiviUuid,
    ligneeUuid: ligneeUuid ?? this.ligneeUuid,
    typeValeur: typeValeur ?? this.typeValeur,
    valeurNum: valeurNum.present ? valeurNum.value : this.valeurNum,
    valeurData: valeurData.present ? valeurData.value : this.valeurData,
    date: date ?? this.date,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  SuiviValeur copyWithCompanion(SuiviValeursCompanion data) {
    return SuiviValeur(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      sessionSuiviUuid: data.sessionSuiviUuid.present
          ? data.sessionSuiviUuid.value
          : this.sessionSuiviUuid,
      ligneeUuid: data.ligneeUuid.present
          ? data.ligneeUuid.value
          : this.ligneeUuid,
      typeValeur: data.typeValeur.present
          ? data.typeValeur.value
          : this.typeValeur,
      valeurNum: data.valeurNum.present ? data.valeurNum.value : this.valeurNum,
      valeurData: data.valeurData.present
          ? data.valeurData.value
          : this.valeurData,
      date: data.date.present ? data.date.value : this.date,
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
    return (StringBuffer('SuiviValeur(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('sessionSuiviUuid: $sessionSuiviUuid, ')
          ..write('ligneeUuid: $ligneeUuid, ')
          ..write('typeValeur: $typeValeur, ')
          ..write('valeurNum: $valeurNum, ')
          ..write('valeurData: $valeurData, ')
          ..write('date: $date, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    sessionSuiviUuid,
    ligneeUuid,
    typeValeur,
    valeurNum,
    valeurData,
    date,
    dateCreation,
    dateMiseAJour,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SuiviValeur &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.sessionSuiviUuid == this.sessionSuiviUuid &&
          other.ligneeUuid == this.ligneeUuid &&
          other.typeValeur == this.typeValeur &&
          other.valeurNum == this.valeurNum &&
          other.valeurData == this.valeurData &&
          other.date == this.date &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class SuiviValeursCompanion extends UpdateCompanion<SuiviValeur> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> sessionSuiviUuid;
  final Value<String> ligneeUuid;
  final Value<String> typeValeur;
  final Value<double?> valeurNum;
  final Value<String?> valeurData;
  final Value<DateTime> date;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const SuiviValeursCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.sessionSuiviUuid = const Value.absent(),
    this.ligneeUuid = const Value.absent(),
    this.typeValeur = const Value.absent(),
    this.valeurNum = const Value.absent(),
    this.valeurData = const Value.absent(),
    this.date = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  SuiviValeursCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String sessionSuiviUuid,
    required String ligneeUuid,
    required String typeValeur,
    this.valeurNum = const Value.absent(),
    this.valeurData = const Value.absent(),
    required DateTime date,
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       sessionSuiviUuid = Value(sessionSuiviUuid),
       ligneeUuid = Value(ligneeUuid),
       typeValeur = Value(typeValeur),
       date = Value(date),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<SuiviValeur> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? sessionSuiviUuid,
    Expression<String>? ligneeUuid,
    Expression<String>? typeValeur,
    Expression<double>? valeurNum,
    Expression<String>? valeurData,
    Expression<DateTime>? date,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (sessionSuiviUuid != null) 'session_suivi_uuid': sessionSuiviUuid,
      if (ligneeUuid != null) 'lignee_uuid': ligneeUuid,
      if (typeValeur != null) 'type_valeur': typeValeur,
      if (valeurNum != null) 'valeur_num': valeurNum,
      if (valeurData != null) 'valeur_data': valeurData,
      if (date != null) 'date': date,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  SuiviValeursCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? sessionSuiviUuid,
    Value<String>? ligneeUuid,
    Value<String>? typeValeur,
    Value<double?>? valeurNum,
    Value<String?>? valeurData,
    Value<DateTime>? date,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return SuiviValeursCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      sessionSuiviUuid: sessionSuiviUuid ?? this.sessionSuiviUuid,
      ligneeUuid: ligneeUuid ?? this.ligneeUuid,
      typeValeur: typeValeur ?? this.typeValeur,
      valeurNum: valeurNum ?? this.valeurNum,
      valeurData: valeurData ?? this.valeurData,
      date: date ?? this.date,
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
    if (sessionSuiviUuid.present) {
      map['session_suivi_uuid'] = Variable<String>(sessionSuiviUuid.value);
    }
    if (ligneeUuid.present) {
      map['lignee_uuid'] = Variable<String>(ligneeUuid.value);
    }
    if (typeValeur.present) {
      map['type_valeur'] = Variable<String>(typeValeur.value);
    }
    if (valeurNum.present) {
      map['valeur_num'] = Variable<double>(valeurNum.value);
    }
    if (valeurData.present) {
      map['valeur_data'] = Variable<String>(valeurData.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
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
    return (StringBuffer('SuiviValeursCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('sessionSuiviUuid: $sessionSuiviUuid, ')
          ..write('ligneeUuid: $ligneeUuid, ')
          ..write('typeValeur: $typeValeur, ')
          ..write('valeurNum: $valeurNum, ')
          ..write('valeurData: $valeurData, ')
          ..write('date: $date, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

class $BilanTagsTable extends BilanTags
    with TableInfo<$BilanTagsTable, BilanTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BilanTagsTable(this.attachedDatabase, [this._alias]);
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
    nom,
    couleur,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bilan_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<BilanTag> instance, {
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
  BilanTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BilanTag(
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
      dateMiseAJour: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_mise_a_jour'],
      )!,
    );
  }

  @override
  $BilanTagsTable createAlias(String alias) {
    return $BilanTagsTable(attachedDatabase, alias);
  }
}

class BilanTag extends DataClass implements Insertable<BilanTag> {
  final int id;
  final String uuid;
  final String nom;

  /// Couleur stockée en entier ARGB (ex. 0xFF005F73).
  final int couleur;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const BilanTag({
    required this.id,
    required this.uuid,
    required this.nom,
    required this.couleur,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['nom'] = Variable<String>(nom);
    map['couleur'] = Variable<int>(couleur);
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  BilanTagsCompanion toCompanion(bool nullToAbsent) {
    return BilanTagsCompanion(
      id: Value(id),
      uuid: Value(uuid),
      nom: Value(nom),
      couleur: Value(couleur),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory BilanTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BilanTag(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      nom: serializer.fromJson<String>(json['nom']),
      couleur: serializer.fromJson<int>(json['couleur']),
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
      'nom': serializer.toJson<String>(nom),
      'couleur': serializer.toJson<int>(couleur),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  BilanTag copyWith({
    int? id,
    String? uuid,
    String? nom,
    int? couleur,
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => BilanTag(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    nom: nom ?? this.nom,
    couleur: couleur ?? this.couleur,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  BilanTag copyWithCompanion(BilanTagsCompanion data) {
    return BilanTag(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      nom: data.nom.present ? data.nom.value : this.nom,
      couleur: data.couleur.present ? data.couleur.value : this.couleur,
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
    return (StringBuffer('BilanTag(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nom: $nom, ')
          ..write('couleur: $couleur, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, uuid, nom, couleur, dateCreation, dateMiseAJour);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BilanTag &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.nom == this.nom &&
          other.couleur == this.couleur &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class BilanTagsCompanion extends UpdateCompanion<BilanTag> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> nom;
  final Value<int> couleur;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const BilanTagsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.nom = const Value.absent(),
    this.couleur = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  BilanTagsCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String nom,
    required int couleur,
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       nom = Value(nom),
       couleur = Value(couleur),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<BilanTag> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? nom,
    Expression<int>? couleur,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (nom != null) 'nom': nom,
      if (couleur != null) 'couleur': couleur,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  BilanTagsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? nom,
    Value<int>? couleur,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return BilanTagsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      nom: nom ?? this.nom,
      couleur: couleur ?? this.couleur,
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
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (couleur.present) {
      map['couleur'] = Variable<int>(couleur.value);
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
    return (StringBuffer('BilanTagsCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nom: $nom, ')
          ..write('couleur: $couleur, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

class $BilanTagLiensTable extends BilanTagLiens
    with TableInfo<$BilanTagLiensTable, BilanTagLien> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BilanTagLiensTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bilanUuidMeta = const VerificationMeta(
    'bilanUuid',
  );
  @override
  late final GeneratedColumn<String> bilanUuid = GeneratedColumn<String>(
    'bilan_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bilans (uuid) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tagUuidMeta = const VerificationMeta(
    'tagUuid',
  );
  @override
  late final GeneratedColumn<String> tagUuid = GeneratedColumn<String>(
    'tag_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bilan_tags (uuid) ON DELETE CASCADE',
    ),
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
    uuid,
    bilanUuid,
    tagUuid,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bilan_tag_liens';
  @override
  VerificationContext validateIntegrity(
    Insertable<BilanTagLien> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('bilan_uuid')) {
      context.handle(
        _bilanUuidMeta,
        bilanUuid.isAcceptableOrUnknown(data['bilan_uuid']!, _bilanUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_bilanUuidMeta);
    }
    if (data.containsKey('tag_uuid')) {
      context.handle(
        _tagUuidMeta,
        tagUuid.isAcceptableOrUnknown(data['tag_uuid']!, _tagUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_tagUuidMeta);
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
  Set<GeneratedColumn> get $primaryKey => {bilanUuid, tagUuid};
  @override
  BilanTagLien map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BilanTagLien(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      bilanUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bilan_uuid'],
      )!,
      tagUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_uuid'],
      )!,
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
  $BilanTagLiensTable createAlias(String alias) {
    return $BilanTagLiensTable(attachedDatabase, alias);
  }
}

class BilanTagLien extends DataClass implements Insertable<BilanTagLien> {
  final String uuid;
  final String bilanUuid;
  final String tagUuid;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const BilanTagLien({
    required this.uuid,
    required this.bilanUuid,
    required this.tagUuid,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['bilan_uuid'] = Variable<String>(bilanUuid);
    map['tag_uuid'] = Variable<String>(tagUuid);
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  BilanTagLiensCompanion toCompanion(bool nullToAbsent) {
    return BilanTagLiensCompanion(
      uuid: Value(uuid),
      bilanUuid: Value(bilanUuid),
      tagUuid: Value(tagUuid),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory BilanTagLien.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BilanTagLien(
      uuid: serializer.fromJson<String>(json['uuid']),
      bilanUuid: serializer.fromJson<String>(json['bilanUuid']),
      tagUuid: serializer.fromJson<String>(json['tagUuid']),
      dateCreation: serializer.fromJson<DateTime>(json['dateCreation']),
      dateMiseAJour: serializer.fromJson<DateTime>(json['dateMiseAJour']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'bilanUuid': serializer.toJson<String>(bilanUuid),
      'tagUuid': serializer.toJson<String>(tagUuid),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  BilanTagLien copyWith({
    String? uuid,
    String? bilanUuid,
    String? tagUuid,
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => BilanTagLien(
    uuid: uuid ?? this.uuid,
    bilanUuid: bilanUuid ?? this.bilanUuid,
    tagUuid: tagUuid ?? this.tagUuid,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  BilanTagLien copyWithCompanion(BilanTagLiensCompanion data) {
    return BilanTagLien(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      bilanUuid: data.bilanUuid.present ? data.bilanUuid.value : this.bilanUuid,
      tagUuid: data.tagUuid.present ? data.tagUuid.value : this.tagUuid,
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
    return (StringBuffer('BilanTagLien(')
          ..write('uuid: $uuid, ')
          ..write('bilanUuid: $bilanUuid, ')
          ..write('tagUuid: $tagUuid, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(uuid, bilanUuid, tagUuid, dateCreation, dateMiseAJour);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BilanTagLien &&
          other.uuid == this.uuid &&
          other.bilanUuid == this.bilanUuid &&
          other.tagUuid == this.tagUuid &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class BilanTagLiensCompanion extends UpdateCompanion<BilanTagLien> {
  final Value<String> uuid;
  final Value<String> bilanUuid;
  final Value<String> tagUuid;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  final Value<int> rowid;
  const BilanTagLiensCompanion({
    this.uuid = const Value.absent(),
    this.bilanUuid = const Value.absent(),
    this.tagUuid = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BilanTagLiensCompanion.insert({
    required String uuid,
    required String bilanUuid,
    required String tagUuid,
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       bilanUuid = Value(bilanUuid),
       tagUuid = Value(tagUuid),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<BilanTagLien> custom({
    Expression<String>? uuid,
    Expression<String>? bilanUuid,
    Expression<String>? tagUuid,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (bilanUuid != null) 'bilan_uuid': bilanUuid,
      if (tagUuid != null) 'tag_uuid': tagUuid,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BilanTagLiensCompanion copyWith({
    Value<String>? uuid,
    Value<String>? bilanUuid,
    Value<String>? tagUuid,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
    Value<int>? rowid,
  }) {
    return BilanTagLiensCompanion(
      uuid: uuid ?? this.uuid,
      bilanUuid: bilanUuid ?? this.bilanUuid,
      tagUuid: tagUuid ?? this.tagUuid,
      dateCreation: dateCreation ?? this.dateCreation,
      dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (bilanUuid.present) {
      map['bilan_uuid'] = Variable<String>(bilanUuid.value);
    }
    if (tagUuid.present) {
      map['tag_uuid'] = Variable<String>(tagUuid.value);
    }
    if (dateCreation.present) {
      map['date_creation'] = Variable<DateTime>(dateCreation.value);
    }
    if (dateMiseAJour.present) {
      map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BilanTagLiensCompanion(')
          ..write('uuid: $uuid, ')
          ..write('bilanUuid: $bilanUuid, ')
          ..write('tagUuid: $tagUuid, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PassSauvegardesTable extends PassSauvegardes
    with TableInfo<$PassSauvegardesTable, PassSauvegardeLigne> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PassSauvegardesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _secretMeta = const VerificationMeta('secret');
  @override
  late final GeneratedColumn<String> secret = GeneratedColumn<String>(
    'secret',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    secret,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pass_sauvegarde';
  @override
  VerificationContext validateIntegrity(
    Insertable<PassSauvegardeLigne> instance, {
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
    if (data.containsKey('secret')) {
      context.handle(
        _secretMeta,
        secret.isAcceptableOrUnknown(data['secret']!, _secretMeta),
      );
    } else if (isInserting) {
      context.missing(_secretMeta);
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
  PassSauvegardeLigne map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PassSauvegardeLigne(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      secret: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secret'],
      )!,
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
  $PassSauvegardesTable createAlias(String alias) {
    return $PassSauvegardesTable(attachedDatabase, alias);
  }
}

class PassSauvegardeLigne extends DataClass
    implements Insertable<PassSauvegardeLigne> {
  /// Toujours 1 : garantit une ligne unique.
  final int id;

  /// Identité du pass ; seule valeur inscrite en clair dans un `.ksbak`.
  final String uuid;

  /// Secret : 26 caractères Crockford Base32 normalisés, sans somme de contrôle.
  final String secret;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const PassSauvegardeLigne({
    required this.id,
    required this.uuid,
    required this.secret,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['secret'] = Variable<String>(secret);
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  PassSauvegardesCompanion toCompanion(bool nullToAbsent) {
    return PassSauvegardesCompanion(
      id: Value(id),
      uuid: Value(uuid),
      secret: Value(secret),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory PassSauvegardeLigne.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PassSauvegardeLigne(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      secret: serializer.fromJson<String>(json['secret']),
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
      'secret': serializer.toJson<String>(secret),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  PassSauvegardeLigne copyWith({
    int? id,
    String? uuid,
    String? secret,
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => PassSauvegardeLigne(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    secret: secret ?? this.secret,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  PassSauvegardeLigne copyWithCompanion(PassSauvegardesCompanion data) {
    return PassSauvegardeLigne(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      secret: data.secret.present ? data.secret.value : this.secret,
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
    return (StringBuffer('PassSauvegardeLigne(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('secret: $secret, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, uuid, secret, dateCreation, dateMiseAJour);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PassSauvegardeLigne &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.secret == this.secret &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class PassSauvegardesCompanion extends UpdateCompanion<PassSauvegardeLigne> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> secret;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const PassSauvegardesCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.secret = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  PassSauvegardesCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String secret,
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       secret = Value(secret),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<PassSauvegardeLigne> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? secret,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (secret != null) 'secret': secret,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  PassSauvegardesCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? secret,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return PassSauvegardesCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      secret: secret ?? this.secret,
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
    if (secret.present) {
      map['secret'] = Variable<String>(secret.value);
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
    return (StringBuffer('PassSauvegardesCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('secret: $secret, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

class $InstancesTable extends Instances
    with TableInfo<$InstancesTable, InstanceLigne> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstancesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _instanceIdMeta = const VerificationMeta(
    'instanceId',
  );
  @override
  late final GeneratedColumn<String> instanceId = GeneratedColumn<String>(
    'instance_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
    instanceId,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'instance';
  @override
  VerificationContext validateIntegrity(
    Insertable<InstanceLigne> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('instance_id')) {
      context.handle(
        _instanceIdMeta,
        instanceId.isAcceptableOrUnknown(data['instance_id']!, _instanceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_instanceIdMeta);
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
  InstanceLigne map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InstanceLigne(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      instanceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instance_id'],
      )!,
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
  $InstancesTable createAlias(String alias) {
    return $InstancesTable(attachedDatabase, alias);
  }
}

class InstanceLigne extends DataClass implements Insertable<InstanceLigne> {
  final int id;
  final String instanceId;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const InstanceLigne({
    required this.id,
    required this.instanceId,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['instance_id'] = Variable<String>(instanceId);
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  InstancesCompanion toCompanion(bool nullToAbsent) {
    return InstancesCompanion(
      id: Value(id),
      instanceId: Value(instanceId),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory InstanceLigne.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InstanceLigne(
      id: serializer.fromJson<int>(json['id']),
      instanceId: serializer.fromJson<String>(json['instanceId']),
      dateCreation: serializer.fromJson<DateTime>(json['dateCreation']),
      dateMiseAJour: serializer.fromJson<DateTime>(json['dateMiseAJour']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'instanceId': serializer.toJson<String>(instanceId),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  InstanceLigne copyWith({
    int? id,
    String? instanceId,
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => InstanceLigne(
    id: id ?? this.id,
    instanceId: instanceId ?? this.instanceId,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  InstanceLigne copyWithCompanion(InstancesCompanion data) {
    return InstanceLigne(
      id: data.id.present ? data.id.value : this.id,
      instanceId: data.instanceId.present
          ? data.instanceId.value
          : this.instanceId,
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
    return (StringBuffer('InstanceLigne(')
          ..write('id: $id, ')
          ..write('instanceId: $instanceId, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, instanceId, dateCreation, dateMiseAJour);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InstanceLigne &&
          other.id == this.id &&
          other.instanceId == this.instanceId &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class InstancesCompanion extends UpdateCompanion<InstanceLigne> {
  final Value<int> id;
  final Value<String> instanceId;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const InstancesCompanion({
    this.id = const Value.absent(),
    this.instanceId = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  InstancesCompanion.insert({
    this.id = const Value.absent(),
    required String instanceId,
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : instanceId = Value(instanceId),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<InstanceLigne> custom({
    Expression<int>? id,
    Expression<String>? instanceId,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (instanceId != null) 'instance_id': instanceId,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  InstancesCompanion copyWith({
    Value<int>? id,
    Value<String>? instanceId,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return InstancesCompanion(
      id: id ?? this.id,
      instanceId: instanceId ?? this.instanceId,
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
    if (instanceId.present) {
      map['instance_id'] = Variable<String>(instanceId.value);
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
    return (StringBuffer('InstancesCompanion(')
          ..write('id: $id, ')
          ..write('instanceId: $instanceId, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

class $RequetesDocumentsTable extends RequetesDocuments
    with TableInfo<$RequetesDocumentsTable, RequeteDocument> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RequetesDocumentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _filtreMeta = const VerificationMeta('filtre');
  @override
  late final GeneratedColumn<String> filtre = GeneratedColumn<String>(
    'filtre',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    nom,
    filtre,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'requetes_documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<RequeteDocument> instance, {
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
    if (data.containsKey('filtre')) {
      context.handle(
        _filtreMeta,
        filtre.isAcceptableOrUnknown(data['filtre']!, _filtreMeta),
      );
    } else if (isInserting) {
      context.missing(_filtreMeta);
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
  RequeteDocument map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RequeteDocument(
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
      filtre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filtre'],
      )!,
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
  $RequetesDocumentsTable createAlias(String alias) {
    return $RequetesDocumentsTable(attachedDatabase, alias);
  }
}

class RequeteDocument extends DataClass implements Insertable<RequeteDocument> {
  final int id;
  final String uuid;
  final String nom;

  /// `FiltreDocuments` encodé en JSON (versionné), tri compris.
  final String filtre;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const RequeteDocument({
    required this.id,
    required this.uuid,
    required this.nom,
    required this.filtre,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['nom'] = Variable<String>(nom);
    map['filtre'] = Variable<String>(filtre);
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  RequetesDocumentsCompanion toCompanion(bool nullToAbsent) {
    return RequetesDocumentsCompanion(
      id: Value(id),
      uuid: Value(uuid),
      nom: Value(nom),
      filtre: Value(filtre),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory RequeteDocument.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RequeteDocument(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      nom: serializer.fromJson<String>(json['nom']),
      filtre: serializer.fromJson<String>(json['filtre']),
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
      'nom': serializer.toJson<String>(nom),
      'filtre': serializer.toJson<String>(filtre),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  RequeteDocument copyWith({
    int? id,
    String? uuid,
    String? nom,
    String? filtre,
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => RequeteDocument(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    nom: nom ?? this.nom,
    filtre: filtre ?? this.filtre,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  RequeteDocument copyWithCompanion(RequetesDocumentsCompanion data) {
    return RequeteDocument(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      nom: data.nom.present ? data.nom.value : this.nom,
      filtre: data.filtre.present ? data.filtre.value : this.filtre,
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
    return (StringBuffer('RequeteDocument(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nom: $nom, ')
          ..write('filtre: $filtre, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, uuid, nom, filtre, dateCreation, dateMiseAJour);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RequeteDocument &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.nom == this.nom &&
          other.filtre == this.filtre &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class RequetesDocumentsCompanion extends UpdateCompanion<RequeteDocument> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> nom;
  final Value<String> filtre;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const RequetesDocumentsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.nom = const Value.absent(),
    this.filtre = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  RequetesDocumentsCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String nom,
    required String filtre,
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       nom = Value(nom),
       filtre = Value(filtre),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<RequeteDocument> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? nom,
    Expression<String>? filtre,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (nom != null) 'nom': nom,
      if (filtre != null) 'filtre': filtre,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  RequetesDocumentsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? nom,
    Value<String>? filtre,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return RequetesDocumentsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      nom: nom ?? this.nom,
      filtre: filtre ?? this.filtre,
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
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (filtre.present) {
      map['filtre'] = Variable<String>(filtre.value);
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
    return (StringBuffer('RequetesDocumentsCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('nom: $nom, ')
          ..write('filtre: $filtre, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

class $TraitementMemoPatientTable extends TraitementMemoPatient
    with TableInfo<$TraitementMemoPatientTable, MemoPatient> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TraitementMemoPatientTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _traitementUuidMeta = const VerificationMeta(
    'traitementUuid',
  );
  @override
  late final GeneratedColumn<String> traitementUuid = GeneratedColumn<String>(
    'traitement_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES traitements (uuid) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _champPatientMeta = const VerificationMeta(
    'champPatient',
  );
  @override
  late final GeneratedColumn<String> champPatient = GeneratedColumn<String>(
    'champ_patient',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actifMeta = const VerificationMeta('actif');
  @override
  late final GeneratedColumn<bool> actif = GeneratedColumn<bool>(
    'actif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("actif" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    traitementUuid,
    champPatient,
    actif,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'traitement_memo_patient';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemoPatient> instance, {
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
    if (data.containsKey('traitement_uuid')) {
      context.handle(
        _traitementUuidMeta,
        traitementUuid.isAcceptableOrUnknown(
          data['traitement_uuid']!,
          _traitementUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_traitementUuidMeta);
    }
    if (data.containsKey('champ_patient')) {
      context.handle(
        _champPatientMeta,
        champPatient.isAcceptableOrUnknown(
          data['champ_patient']!,
          _champPatientMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_champPatientMeta);
    }
    if (data.containsKey('actif')) {
      context.handle(
        _actifMeta,
        actif.isAcceptableOrUnknown(data['actif']!, _actifMeta),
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {traitementUuid, champPatient},
  ];
  @override
  MemoPatient map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemoPatient(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      traitementUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}traitement_uuid'],
      )!,
      champPatient: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}champ_patient'],
      )!,
      actif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}actif'],
      )!,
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
  $TraitementMemoPatientTable createAlias(String alias) {
    return $TraitementMemoPatientTable(attachedDatabase, alias);
  }
}

class MemoPatient extends DataClass implements Insertable<MemoPatient> {
  final int id;
  final String uuid;

  /// Traitement propriétaire (FK par uuid → `traitements.uuid`).
  final String traitementUuid;

  /// Clé stable du champ de la fiche patient (`ChampPatientMemo.cle`), jamais le
  /// nom de colonne SQL : renommer une colonne ne casse pas les lignes.
  final String champPatient;
  final bool actif;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const MemoPatient({
    required this.id,
    required this.uuid,
    required this.traitementUuid,
    required this.champPatient,
    required this.actif,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['traitement_uuid'] = Variable<String>(traitementUuid);
    map['champ_patient'] = Variable<String>(champPatient);
    map['actif'] = Variable<bool>(actif);
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  TraitementMemoPatientCompanion toCompanion(bool nullToAbsent) {
    return TraitementMemoPatientCompanion(
      id: Value(id),
      uuid: Value(uuid),
      traitementUuid: Value(traitementUuid),
      champPatient: Value(champPatient),
      actif: Value(actif),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory MemoPatient.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemoPatient(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      traitementUuid: serializer.fromJson<String>(json['traitementUuid']),
      champPatient: serializer.fromJson<String>(json['champPatient']),
      actif: serializer.fromJson<bool>(json['actif']),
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
      'traitementUuid': serializer.toJson<String>(traitementUuid),
      'champPatient': serializer.toJson<String>(champPatient),
      'actif': serializer.toJson<bool>(actif),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  MemoPatient copyWith({
    int? id,
    String? uuid,
    String? traitementUuid,
    String? champPatient,
    bool? actif,
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => MemoPatient(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    traitementUuid: traitementUuid ?? this.traitementUuid,
    champPatient: champPatient ?? this.champPatient,
    actif: actif ?? this.actif,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  MemoPatient copyWithCompanion(TraitementMemoPatientCompanion data) {
    return MemoPatient(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      traitementUuid: data.traitementUuid.present
          ? data.traitementUuid.value
          : this.traitementUuid,
      champPatient: data.champPatient.present
          ? data.champPatient.value
          : this.champPatient,
      actif: data.actif.present ? data.actif.value : this.actif,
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
    return (StringBuffer('MemoPatient(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('traitementUuid: $traitementUuid, ')
          ..write('champPatient: $champPatient, ')
          ..write('actif: $actif, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    traitementUuid,
    champPatient,
    actif,
    dateCreation,
    dateMiseAJour,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemoPatient &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.traitementUuid == this.traitementUuid &&
          other.champPatient == this.champPatient &&
          other.actif == this.actif &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class TraitementMemoPatientCompanion extends UpdateCompanion<MemoPatient> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> traitementUuid;
  final Value<String> champPatient;
  final Value<bool> actif;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const TraitementMemoPatientCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.traitementUuid = const Value.absent(),
    this.champPatient = const Value.absent(),
    this.actif = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  TraitementMemoPatientCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String traitementUuid,
    required String champPatient,
    this.actif = const Value.absent(),
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       traitementUuid = Value(traitementUuid),
       champPatient = Value(champPatient),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<MemoPatient> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? traitementUuid,
    Expression<String>? champPatient,
    Expression<bool>? actif,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (traitementUuid != null) 'traitement_uuid': traitementUuid,
      if (champPatient != null) 'champ_patient': champPatient,
      if (actif != null) 'actif': actif,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  TraitementMemoPatientCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? traitementUuid,
    Value<String>? champPatient,
    Value<bool>? actif,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return TraitementMemoPatientCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      traitementUuid: traitementUuid ?? this.traitementUuid,
      champPatient: champPatient ?? this.champPatient,
      actif: actif ?? this.actif,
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
    if (traitementUuid.present) {
      map['traitement_uuid'] = Variable<String>(traitementUuid.value);
    }
    if (champPatient.present) {
      map['champ_patient'] = Variable<String>(champPatient.value);
    }
    if (actif.present) {
      map['actif'] = Variable<bool>(actif.value);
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
    return (StringBuffer('TraitementMemoPatientCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('traitementUuid: $traitementUuid, ')
          ..write('champPatient: $champPatient, ')
          ..write('actif: $actif, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }
}

class $SuiviNotesTable extends SuiviNotes
    with TableInfo<$SuiviNotesTable, SuiviNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SuiviNotesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _traitementUuidMeta = const VerificationMeta(
    'traitementUuid',
  );
  @override
  late final GeneratedColumn<String> traitementUuid = GeneratedColumn<String>(
    'traitement_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES traitements (uuid) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateNoteMeta = const VerificationMeta(
    'dateNote',
  );
  @override
  late final GeneratedColumn<DateTime> dateNote = GeneratedColumn<DateTime>(
    'date_note',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _texteMeta = const VerificationMeta('texte');
  @override
  late final GeneratedColumn<String> texte = GeneratedColumn<String>(
    'texte',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoIdMeta = const VerificationMeta(
    'photoId',
  );
  @override
  late final GeneratedColumn<String> photoId = GeneratedColumn<String>(
    'photo_id',
    aliasedName,
    true,
    check: () => texte.isNotNull() | photoId.isNotNull(),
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
    traitementUuid,
    dateNote,
    texte,
    photoId,
    dateCreation,
    dateMiseAJour,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'suivi_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<SuiviNote> instance, {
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
    if (data.containsKey('traitement_uuid')) {
      context.handle(
        _traitementUuidMeta,
        traitementUuid.isAcceptableOrUnknown(
          data['traitement_uuid']!,
          _traitementUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_traitementUuidMeta);
    }
    if (data.containsKey('date_note')) {
      context.handle(
        _dateNoteMeta,
        dateNote.isAcceptableOrUnknown(data['date_note']!, _dateNoteMeta),
      );
    } else if (isInserting) {
      context.missing(_dateNoteMeta);
    }
    if (data.containsKey('texte')) {
      context.handle(
        _texteMeta,
        texte.isAcceptableOrUnknown(data['texte']!, _texteMeta),
      );
    }
    if (data.containsKey('photo_id')) {
      context.handle(
        _photoIdMeta,
        photoId.isAcceptableOrUnknown(data['photo_id']!, _photoIdMeta),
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
  SuiviNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SuiviNote(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      traitementUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}traitement_uuid'],
      )!,
      dateNote: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_note'],
      )!,
      texte: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}texte'],
      ),
      photoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_id'],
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
  $SuiviNotesTable createAlias(String alias) {
    return $SuiviNotesTable(attachedDatabase, alias);
  }
}

class SuiviNote extends DataClass implements Insertable<SuiviNote> {
  final int id;
  final String uuid;

  /// Traitement propriétaire (FK par uuid → `traitements.uuid`).
  final String traitementUuid;

  /// Date et heure d'envoi.
  final DateTime dateNote;

  /// Texte libre multiligne ; null pour une photo seule.
  final String? texte;

  /// Identifiant (uuid) du média chiffré ; null s'il n'y a pas de photo. La
  /// contrainte CHECK porte sur la ligne : texte ou photo, au moins l'un.
  final String? photoId;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  const SuiviNote({
    required this.id,
    required this.uuid,
    required this.traitementUuid,
    required this.dateNote,
    this.texte,
    this.photoId,
    required this.dateCreation,
    required this.dateMiseAJour,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['traitement_uuid'] = Variable<String>(traitementUuid);
    map['date_note'] = Variable<DateTime>(dateNote);
    if (!nullToAbsent || texte != null) {
      map['texte'] = Variable<String>(texte);
    }
    if (!nullToAbsent || photoId != null) {
      map['photo_id'] = Variable<String>(photoId);
    }
    map['date_creation'] = Variable<DateTime>(dateCreation);
    map['date_mise_a_jour'] = Variable<DateTime>(dateMiseAJour);
    return map;
  }

  SuiviNotesCompanion toCompanion(bool nullToAbsent) {
    return SuiviNotesCompanion(
      id: Value(id),
      uuid: Value(uuid),
      traitementUuid: Value(traitementUuid),
      dateNote: Value(dateNote),
      texte: texte == null && nullToAbsent
          ? const Value.absent()
          : Value(texte),
      photoId: photoId == null && nullToAbsent
          ? const Value.absent()
          : Value(photoId),
      dateCreation: Value(dateCreation),
      dateMiseAJour: Value(dateMiseAJour),
    );
  }

  factory SuiviNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SuiviNote(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      traitementUuid: serializer.fromJson<String>(json['traitementUuid']),
      dateNote: serializer.fromJson<DateTime>(json['dateNote']),
      texte: serializer.fromJson<String?>(json['texte']),
      photoId: serializer.fromJson<String?>(json['photoId']),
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
      'traitementUuid': serializer.toJson<String>(traitementUuid),
      'dateNote': serializer.toJson<DateTime>(dateNote),
      'texte': serializer.toJson<String?>(texte),
      'photoId': serializer.toJson<String?>(photoId),
      'dateCreation': serializer.toJson<DateTime>(dateCreation),
      'dateMiseAJour': serializer.toJson<DateTime>(dateMiseAJour),
    };
  }

  SuiviNote copyWith({
    int? id,
    String? uuid,
    String? traitementUuid,
    DateTime? dateNote,
    Value<String?> texte = const Value.absent(),
    Value<String?> photoId = const Value.absent(),
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
  }) => SuiviNote(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    traitementUuid: traitementUuid ?? this.traitementUuid,
    dateNote: dateNote ?? this.dateNote,
    texte: texte.present ? texte.value : this.texte,
    photoId: photoId.present ? photoId.value : this.photoId,
    dateCreation: dateCreation ?? this.dateCreation,
    dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
  );
  SuiviNote copyWithCompanion(SuiviNotesCompanion data) {
    return SuiviNote(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      traitementUuid: data.traitementUuid.present
          ? data.traitementUuid.value
          : this.traitementUuid,
      dateNote: data.dateNote.present ? data.dateNote.value : this.dateNote,
      texte: data.texte.present ? data.texte.value : this.texte,
      photoId: data.photoId.present ? data.photoId.value : this.photoId,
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
    return (StringBuffer('SuiviNote(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('traitementUuid: $traitementUuid, ')
          ..write('dateNote: $dateNote, ')
          ..write('texte: $texte, ')
          ..write('photoId: $photoId, ')
          ..write('dateCreation: $dateCreation, ')
          ..write('dateMiseAJour: $dateMiseAJour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    traitementUuid,
    dateNote,
    texte,
    photoId,
    dateCreation,
    dateMiseAJour,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SuiviNote &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.traitementUuid == this.traitementUuid &&
          other.dateNote == this.dateNote &&
          other.texte == this.texte &&
          other.photoId == this.photoId &&
          other.dateCreation == this.dateCreation &&
          other.dateMiseAJour == this.dateMiseAJour);
}

class SuiviNotesCompanion extends UpdateCompanion<SuiviNote> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> traitementUuid;
  final Value<DateTime> dateNote;
  final Value<String?> texte;
  final Value<String?> photoId;
  final Value<DateTime> dateCreation;
  final Value<DateTime> dateMiseAJour;
  const SuiviNotesCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.traitementUuid = const Value.absent(),
    this.dateNote = const Value.absent(),
    this.texte = const Value.absent(),
    this.photoId = const Value.absent(),
    this.dateCreation = const Value.absent(),
    this.dateMiseAJour = const Value.absent(),
  });
  SuiviNotesCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String traitementUuid,
    required DateTime dateNote,
    this.texte = const Value.absent(),
    this.photoId = const Value.absent(),
    required DateTime dateCreation,
    required DateTime dateMiseAJour,
  }) : uuid = Value(uuid),
       traitementUuid = Value(traitementUuid),
       dateNote = Value(dateNote),
       dateCreation = Value(dateCreation),
       dateMiseAJour = Value(dateMiseAJour);
  static Insertable<SuiviNote> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? traitementUuid,
    Expression<DateTime>? dateNote,
    Expression<String>? texte,
    Expression<String>? photoId,
    Expression<DateTime>? dateCreation,
    Expression<DateTime>? dateMiseAJour,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (traitementUuid != null) 'traitement_uuid': traitementUuid,
      if (dateNote != null) 'date_note': dateNote,
      if (texte != null) 'texte': texte,
      if (photoId != null) 'photo_id': photoId,
      if (dateCreation != null) 'date_creation': dateCreation,
      if (dateMiseAJour != null) 'date_mise_a_jour': dateMiseAJour,
    });
  }

  SuiviNotesCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? traitementUuid,
    Value<DateTime>? dateNote,
    Value<String?>? texte,
    Value<String?>? photoId,
    Value<DateTime>? dateCreation,
    Value<DateTime>? dateMiseAJour,
  }) {
    return SuiviNotesCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      traitementUuid: traitementUuid ?? this.traitementUuid,
      dateNote: dateNote ?? this.dateNote,
      texte: texte ?? this.texte,
      photoId: photoId ?? this.photoId,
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
    if (traitementUuid.present) {
      map['traitement_uuid'] = Variable<String>(traitementUuid.value);
    }
    if (dateNote.present) {
      map['date_note'] = Variable<DateTime>(dateNote.value);
    }
    if (texte.present) {
      map['texte'] = Variable<String>(texte.value);
    }
    if (photoId.present) {
      map['photo_id'] = Variable<String>(photoId.value);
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
    return (StringBuffer('SuiviNotesCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('traitementUuid: $traitementUuid, ')
          ..write('dateNote: $dateNote, ')
          ..write('texte: $texte, ')
          ..write('photoId: $photoId, ')
          ..write('dateCreation: $dateCreation, ')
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
  late final $TemplatesTable templates = $TemplatesTable(this);
  late final $ScoresTable scores = $ScoresTable(this);
  late final $FondsBodyChartTable fondsBodyChart = $FondsBodyChartTable(this);
  late final $TraitementChampsBilanTable traitementChampsBilan =
      $TraitementChampsBilanTable(this);
  late final $BilansTable bilans = $BilansTable(this);
  late final $BilanValeursTable bilanValeurs = $BilanValeursTable(this);
  late final $SessionsSuiviTable sessionsSuivi = $SessionsSuiviTable(this);
  late final $SuiviValeursTable suiviValeurs = $SuiviValeursTable(this);
  late final $BilanTagsTable bilanTags = $BilanTagsTable(this);
  late final $BilanTagLiensTable bilanTagLiens = $BilanTagLiensTable(this);
  late final $PassSauvegardesTable passSauvegardes = $PassSauvegardesTable(
    this,
  );
  late final $InstancesTable instances = $InstancesTable(this);
  late final $RequetesDocumentsTable requetesDocuments =
      $RequetesDocumentsTable(this);
  late final $TraitementMemoPatientTable traitementMemoPatient =
      $TraitementMemoPatientTable(this);
  late final $SuiviNotesTable suiviNotes = $SuiviNotesTable(this);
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
    templates,
    scores,
    fondsBodyChart,
    traitementChampsBilan,
    bilans,
    bilanValeurs,
    sessionsSuivi,
    suiviValeurs,
    bilanTags,
    bilanTagLiens,
    passSauvegardes,
    instances,
    requetesDocuments,
    traitementMemoPatient,
    suiviNotes,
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
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'traitements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('traitement_champs_bilan', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'traitements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bilans', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bilans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bilan_valeurs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'traitements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sessions_suivi', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions_suivi',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('suivi_valeurs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bilans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bilan_tag_liens', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bilan_tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bilan_tag_liens', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'traitements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('traitement_memo_patient', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'traitements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('suivi_notes', kind: UpdateKind.delete)],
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
    aliasName: 'patients__uuid__traitements__patient_uuid',
  );

  $$TraitementsTableProcessedTableManager get traitementsRefs {
    final manager = $$TraitementsTableTableManager($_db, $_db.traitements)
        .filter(
          (f) => f.patientUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!),
        );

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
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.patientUuid,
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
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.patientUuid,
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
                    await $_getPrefetchedDataByColumns<
                      Patient,
                      $PatientsTable,
                      Traitement,
                      $TraitementsTable
                    >(
                      currentTable: table,
                      referencedTable: $$PatientsTableReferences
                          ._traitementsRefsTable(db),
                      managerFromTypedResult: (p0) => $$PatientsTableReferences(
                        db,
                        table,
                        p0,
                      ).traitementsRefs,
                      currentColumn: 'uuid',
                      referencedColumn: 'patient_uuid',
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
      required String patientUuid,
      required String titre,
      required DateTime dateDebut,
      Value<DateTime?> dateFin,
      Value<String?> notesLibres,
      Value<String?> exportPdfNote,
      Value<bool> exportPdfAnnexesScores,
      Value<bool> exportPdfIgnorerVides,
      required DateTime dateCreation,
      required DateTime dateMiseAJour,
    });
typedef $$TraitementsTableUpdateCompanionBuilder =
    TraitementsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<String> patientUuid,
      Value<String> titre,
      Value<DateTime> dateDebut,
      Value<DateTime?> dateFin,
      Value<String?> notesLibres,
      Value<String?> exportPdfNote,
      Value<bool> exportPdfAnnexesScores,
      Value<bool> exportPdfIgnorerVides,
      Value<DateTime> dateCreation,
      Value<DateTime> dateMiseAJour,
    });

final class $$TraitementsTableReferences
    extends BaseReferences<_$AppDatabase, $TraitementsTable, Traitement> {
  $$TraitementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PatientsTable _patientUuidTable(_$AppDatabase db) =>
      db.patients.createAlias('traitements__patient_uuid__patients__uuid');

  $$PatientsTableProcessedTableManager get patientUuid {
    final $_column = $_itemColumn<String>('patient_uuid')!;

    final manager = $$PatientsTableTableManager(
      $_db,
      $_db.patients,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_patientUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TraitementTagLiensTable, List<TraitementTagLien>>
  _traitementTagLiensRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.traitementTagLiens,
        aliasName: 'traitements__uuid__traitement_tag_liens__traitement_uuid',
      );

  $$TraitementTagLiensTableProcessedTableManager get traitementTagLiensRefs {
    final manager =
        $$TraitementTagLiensTableTableManager(
          $_db,
          $_db.traitementTagLiens,
        ).filter(
          (f) => f.traitementUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _traitementTagLiensRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $TraitementChampsBilanTable,
    List<TraitementChampsBilanData>
  >
  _traitementChampsBilanRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.traitementChampsBilan,
        aliasName:
            'traitements__uuid__traitement_champs_bilan__traitement_uuid',
      );

  $$TraitementChampsBilanTableProcessedTableManager
  get traitementChampsBilanRefs {
    final manager =
        $$TraitementChampsBilanTableTableManager(
          $_db,
          $_db.traitementChampsBilan,
        ).filter(
          (f) => f.traitementUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _traitementChampsBilanRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BilansTable, List<Bilan>> _bilansRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.bilans,
    aliasName: 'traitements__uuid__bilans__traitement_uuid',
  );

  $$BilansTableProcessedTableManager get bilansRefs {
    final manager = $$BilansTableTableManager($_db, $_db.bilans).filter(
      (f) => f.traitementUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!),
    );

    final cache = $_typedResult.readTableOrNull(_bilansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionsSuiviTable, List<SessionsSuiviData>>
  _sessionsSuiviRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionsSuivi,
    aliasName: 'traitements__uuid__sessions_suivi__traitement_uuid',
  );

  $$SessionsSuiviTableProcessedTableManager get sessionsSuiviRefs {
    final manager = $$SessionsSuiviTableTableManager($_db, $_db.sessionsSuivi)
        .filter(
          (f) => f.traitementUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!),
        );

    final cache = $_typedResult.readTableOrNull(_sessionsSuiviRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TraitementMemoPatientTable, List<MemoPatient>>
  _traitementMemoPatientRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.traitementMemoPatient,
        aliasName:
            'traitements__uuid__traitement_memo_patient__traitement_uuid',
      );

  $$TraitementMemoPatientTableProcessedTableManager
  get traitementMemoPatientRefs {
    final manager =
        $$TraitementMemoPatientTableTableManager(
          $_db,
          $_db.traitementMemoPatient,
        ).filter(
          (f) => f.traitementUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _traitementMemoPatientRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SuiviNotesTable, List<SuiviNote>>
  _suiviNotesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.suiviNotes,
    aliasName: 'traitements__uuid__suivi_notes__traitement_uuid',
  );

  $$SuiviNotesTableProcessedTableManager get suiviNotesRefs {
    final manager = $$SuiviNotesTableTableManager($_db, $_db.suiviNotes).filter(
      (f) => f.traitementUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!),
    );

    final cache = $_typedResult.readTableOrNull(_suiviNotesRefsTable($_db));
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

  ColumnFilters<String> get exportPdfNote => $composableBuilder(
    column: $table.exportPdfNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get exportPdfAnnexesScores => $composableBuilder(
    column: $table.exportPdfAnnexesScores,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get exportPdfIgnorerVides => $composableBuilder(
    column: $table.exportPdfIgnorerVides,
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

  $$PatientsTableFilterComposer get patientUuid {
    final $$PatientsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.patientUuid,
      referencedTable: $db.patients,
      getReferencedColumn: (t) => t.uuid,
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
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.traitementTagLiens,
      getReferencedColumn: (t) => t.traitementUuid,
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

  Expression<bool> traitementChampsBilanRefs(
    Expression<bool> Function($$TraitementChampsBilanTableFilterComposer f) f,
  ) {
    final $$TraitementChampsBilanTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.uuid,
          referencedTable: $db.traitementChampsBilan,
          getReferencedColumn: (t) => t.traitementUuid,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TraitementChampsBilanTableFilterComposer(
                $db: $db,
                $table: $db.traitementChampsBilan,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> bilansRefs(
    Expression<bool> Function($$BilansTableFilterComposer f) f,
  ) {
    final $$BilansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.bilans,
      getReferencedColumn: (t) => t.traitementUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilansTableFilterComposer(
            $db: $db,
            $table: $db.bilans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionsSuiviRefs(
    Expression<bool> Function($$SessionsSuiviTableFilterComposer f) f,
  ) {
    final $$SessionsSuiviTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.sessionsSuivi,
      getReferencedColumn: (t) => t.traitementUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsSuiviTableFilterComposer(
            $db: $db,
            $table: $db.sessionsSuivi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> traitementMemoPatientRefs(
    Expression<bool> Function($$TraitementMemoPatientTableFilterComposer f) f,
  ) {
    final $$TraitementMemoPatientTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.uuid,
          referencedTable: $db.traitementMemoPatient,
          getReferencedColumn: (t) => t.traitementUuid,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TraitementMemoPatientTableFilterComposer(
                $db: $db,
                $table: $db.traitementMemoPatient,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> suiviNotesRefs(
    Expression<bool> Function($$SuiviNotesTableFilterComposer f) f,
  ) {
    final $$SuiviNotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.suiviNotes,
      getReferencedColumn: (t) => t.traitementUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SuiviNotesTableFilterComposer(
            $db: $db,
            $table: $db.suiviNotes,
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

  ColumnOrderings<String> get exportPdfNote => $composableBuilder(
    column: $table.exportPdfNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get exportPdfAnnexesScores => $composableBuilder(
    column: $table.exportPdfAnnexesScores,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get exportPdfIgnorerVides => $composableBuilder(
    column: $table.exportPdfIgnorerVides,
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

  $$PatientsTableOrderingComposer get patientUuid {
    final $$PatientsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.patientUuid,
      referencedTable: $db.patients,
      getReferencedColumn: (t) => t.uuid,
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

  GeneratedColumn<String> get exportPdfNote => $composableBuilder(
    column: $table.exportPdfNote,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get exportPdfAnnexesScores => $composableBuilder(
    column: $table.exportPdfAnnexesScores,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get exportPdfIgnorerVides => $composableBuilder(
    column: $table.exportPdfIgnorerVides,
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

  $$PatientsTableAnnotationComposer get patientUuid {
    final $$PatientsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.patientUuid,
      referencedTable: $db.patients,
      getReferencedColumn: (t) => t.uuid,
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
          getCurrentColumn: (t) => t.uuid,
          referencedTable: $db.traitementTagLiens,
          getReferencedColumn: (t) => t.traitementUuid,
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

  Expression<T> traitementChampsBilanRefs<T extends Object>(
    Expression<T> Function($$TraitementChampsBilanTableAnnotationComposer a) f,
  ) {
    final $$TraitementChampsBilanTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.uuid,
          referencedTable: $db.traitementChampsBilan,
          getReferencedColumn: (t) => t.traitementUuid,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TraitementChampsBilanTableAnnotationComposer(
                $db: $db,
                $table: $db.traitementChampsBilan,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> bilansRefs<T extends Object>(
    Expression<T> Function($$BilansTableAnnotationComposer a) f,
  ) {
    final $$BilansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.bilans,
      getReferencedColumn: (t) => t.traitementUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilansTableAnnotationComposer(
            $db: $db,
            $table: $db.bilans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionsSuiviRefs<T extends Object>(
    Expression<T> Function($$SessionsSuiviTableAnnotationComposer a) f,
  ) {
    final $$SessionsSuiviTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.sessionsSuivi,
      getReferencedColumn: (t) => t.traitementUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsSuiviTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionsSuivi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> traitementMemoPatientRefs<T extends Object>(
    Expression<T> Function($$TraitementMemoPatientTableAnnotationComposer a) f,
  ) {
    final $$TraitementMemoPatientTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.uuid,
          referencedTable: $db.traitementMemoPatient,
          getReferencedColumn: (t) => t.traitementUuid,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TraitementMemoPatientTableAnnotationComposer(
                $db: $db,
                $table: $db.traitementMemoPatient,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> suiviNotesRefs<T extends Object>(
    Expression<T> Function($$SuiviNotesTableAnnotationComposer a) f,
  ) {
    final $$SuiviNotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.suiviNotes,
      getReferencedColumn: (t) => t.traitementUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SuiviNotesTableAnnotationComposer(
            $db: $db,
            $table: $db.suiviNotes,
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
          PrefetchHooks Function({
            bool patientUuid,
            bool traitementTagLiensRefs,
            bool traitementChampsBilanRefs,
            bool bilansRefs,
            bool sessionsSuiviRefs,
            bool traitementMemoPatientRefs,
            bool suiviNotesRefs,
          })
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
                Value<String> patientUuid = const Value.absent(),
                Value<String> titre = const Value.absent(),
                Value<DateTime> dateDebut = const Value.absent(),
                Value<DateTime?> dateFin = const Value.absent(),
                Value<String?> notesLibres = const Value.absent(),
                Value<String?> exportPdfNote = const Value.absent(),
                Value<bool> exportPdfAnnexesScores = const Value.absent(),
                Value<bool> exportPdfIgnorerVides = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => TraitementsCompanion(
                id: id,
                uuid: uuid,
                patientUuid: patientUuid,
                titre: titre,
                dateDebut: dateDebut,
                dateFin: dateFin,
                notesLibres: notesLibres,
                exportPdfNote: exportPdfNote,
                exportPdfAnnexesScores: exportPdfAnnexesScores,
                exportPdfIgnorerVides: exportPdfIgnorerVides,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String patientUuid,
                required String titre,
                required DateTime dateDebut,
                Value<DateTime?> dateFin = const Value.absent(),
                Value<String?> notesLibres = const Value.absent(),
                Value<String?> exportPdfNote = const Value.absent(),
                Value<bool> exportPdfAnnexesScores = const Value.absent(),
                Value<bool> exportPdfIgnorerVides = const Value.absent(),
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => TraitementsCompanion.insert(
                id: id,
                uuid: uuid,
                patientUuid: patientUuid,
                titre: titre,
                dateDebut: dateDebut,
                dateFin: dateFin,
                notesLibres: notesLibres,
                exportPdfNote: exportPdfNote,
                exportPdfAnnexesScores: exportPdfAnnexesScores,
                exportPdfIgnorerVides: exportPdfIgnorerVides,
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
              ({
                patientUuid = false,
                traitementTagLiensRefs = false,
                traitementChampsBilanRefs = false,
                bilansRefs = false,
                sessionsSuiviRefs = false,
                traitementMemoPatientRefs = false,
                suiviNotesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (traitementTagLiensRefs) db.traitementTagLiens,
                    if (traitementChampsBilanRefs) db.traitementChampsBilan,
                    if (bilansRefs) db.bilans,
                    if (sessionsSuiviRefs) db.sessionsSuivi,
                    if (traitementMemoPatientRefs) db.traitementMemoPatient,
                    if (suiviNotesRefs) db.suiviNotes,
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
                        if (patientUuid) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.patientUuid,
                            referencedTable: $$TraitementsTableReferences
                                ._patientUuidTable(db),
                            referencedColumn: $$TraitementsTableReferences
                                ._patientUuidTable(db)
                                .uuid,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (traitementTagLiensRefs)
                        await $_getPrefetchedDataByColumns<
                          Traitement,
                          $TraitementsTable,
                          TraitementTagLien,
                          $TraitementTagLiensTable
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
                          currentColumn: 'uuid',
                          referencedColumn: 'traitement_uuid',
                          typedResults: items,
                        ),
                      if (traitementChampsBilanRefs)
                        await $_getPrefetchedDataByColumns<
                          Traitement,
                          $TraitementsTable,
                          TraitementChampsBilanData,
                          $TraitementChampsBilanTable
                        >(
                          currentTable: table,
                          referencedTable: $$TraitementsTableReferences
                              ._traitementChampsBilanRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TraitementsTableReferences(
                                db,
                                table,
                                p0,
                              ).traitementChampsBilanRefs,
                          currentColumn: 'uuid',
                          referencedColumn: 'traitement_uuid',
                          typedResults: items,
                        ),
                      if (bilansRefs)
                        await $_getPrefetchedDataByColumns<
                          Traitement,
                          $TraitementsTable,
                          Bilan,
                          $BilansTable
                        >(
                          currentTable: table,
                          referencedTable: $$TraitementsTableReferences
                              ._bilansRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TraitementsTableReferences(
                                db,
                                table,
                                p0,
                              ).bilansRefs,
                          currentColumn: 'uuid',
                          referencedColumn: 'traitement_uuid',
                          typedResults: items,
                        ),
                      if (sessionsSuiviRefs)
                        await $_getPrefetchedDataByColumns<
                          Traitement,
                          $TraitementsTable,
                          SessionsSuiviData,
                          $SessionsSuiviTable
                        >(
                          currentTable: table,
                          referencedTable: $$TraitementsTableReferences
                              ._sessionsSuiviRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TraitementsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionsSuiviRefs,
                          currentColumn: 'uuid',
                          referencedColumn: 'traitement_uuid',
                          typedResults: items,
                        ),
                      if (traitementMemoPatientRefs)
                        await $_getPrefetchedDataByColumns<
                          Traitement,
                          $TraitementsTable,
                          MemoPatient,
                          $TraitementMemoPatientTable
                        >(
                          currentTable: table,
                          referencedTable: $$TraitementsTableReferences
                              ._traitementMemoPatientRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TraitementsTableReferences(
                                db,
                                table,
                                p0,
                              ).traitementMemoPatientRefs,
                          currentColumn: 'uuid',
                          referencedColumn: 'traitement_uuid',
                          typedResults: items,
                        ),
                      if (suiviNotesRefs)
                        await $_getPrefetchedDataByColumns<
                          Traitement,
                          $TraitementsTable,
                          SuiviNote,
                          $SuiviNotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TraitementsTableReferences
                              ._suiviNotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TraitementsTableReferences(
                                db,
                                table,
                                p0,
                              ).suiviNotesRefs,
                          currentColumn: 'uuid',
                          referencedColumn: 'traitement_uuid',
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
      PrefetchHooks Function({
        bool patientUuid,
        bool traitementTagLiensRefs,
        bool traitementChampsBilanRefs,
        bool bilansRefs,
        bool sessionsSuiviRefs,
        bool traitementMemoPatientRefs,
        bool suiviNotesRefs,
      })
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
        aliasName: 'traitement_tags__uuid__traitement_tag_liens__tag_uuid',
      );

  $$TraitementTagLiensTableProcessedTableManager get traitementTagLiensRefs {
    final manager = $$TraitementTagLiensTableTableManager(
      $_db,
      $_db.traitementTagLiens,
    ).filter((f) => f.tagUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!));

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
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.traitementTagLiens,
      getReferencedColumn: (t) => t.tagUuid,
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
          getCurrentColumn: (t) => t.uuid,
          referencedTable: $db.traitementTagLiens,
          getReferencedColumn: (t) => t.tagUuid,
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
                    await $_getPrefetchedDataByColumns<
                      TraitementTag,
                      $TraitementTagsTable,
                      TraitementTagLien,
                      $TraitementTagLiensTable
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
                      currentColumn: 'uuid',
                      referencedColumn: 'tag_uuid',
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
      required String traitementUuid,
      required String tagUuid,
      Value<int> rowid,
    });
typedef $$TraitementTagLiensTableUpdateCompanionBuilder =
    TraitementTagLiensCompanion Function({
      Value<String> traitementUuid,
      Value<String> tagUuid,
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

  static $TraitementsTable _traitementUuidTable(_$AppDatabase db) => db
      .traitements
      .createAlias('traitement_tag_liens__traitement_uuid__traitements__uuid');

  $$TraitementsTableProcessedTableManager get traitementUuid {
    final $_column = $_itemColumn<String>('traitement_uuid')!;

    final manager = $$TraitementsTableTableManager(
      $_db,
      $_db.traitements,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_traitementUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TraitementTagsTable _tagUuidTable(_$AppDatabase db) => db
      .traitementTags
      .createAlias('traitement_tag_liens__tag_uuid__traitement_tags__uuid');

  $$TraitementTagsTableProcessedTableManager get tagUuid {
    final $_column = $_itemColumn<String>('tag_uuid')!;

    final manager = $$TraitementTagsTableTableManager(
      $_db,
      $_db.traitementTags,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagUuidTable($_db));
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
  $$TraitementsTableFilterComposer get traitementUuid {
    final $$TraitementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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

  $$TraitementTagsTableFilterComposer get tagUuid {
    final $$TraitementTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagUuid,
      referencedTable: $db.traitementTags,
      getReferencedColumn: (t) => t.uuid,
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
  $$TraitementsTableOrderingComposer get traitementUuid {
    final $$TraitementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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

  $$TraitementTagsTableOrderingComposer get tagUuid {
    final $$TraitementTagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagUuid,
      referencedTable: $db.traitementTags,
      getReferencedColumn: (t) => t.uuid,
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
  $$TraitementsTableAnnotationComposer get traitementUuid {
    final $$TraitementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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

  $$TraitementTagsTableAnnotationComposer get tagUuid {
    final $$TraitementTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagUuid,
      referencedTable: $db.traitementTags,
      getReferencedColumn: (t) => t.uuid,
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
          PrefetchHooks Function({bool traitementUuid, bool tagUuid})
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
                Value<String> traitementUuid = const Value.absent(),
                Value<String> tagUuid = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TraitementTagLiensCompanion(
                traitementUuid: traitementUuid,
                tagUuid: tagUuid,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String traitementUuid,
                required String tagUuid,
                Value<int> rowid = const Value.absent(),
              }) => TraitementTagLiensCompanion.insert(
                traitementUuid: traitementUuid,
                tagUuid: tagUuid,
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
          prefetchHooksCallback: ({traitementUuid = false, tagUuid = false}) {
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
                    if (traitementUuid) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.traitementUuid,
                        referencedTable: $$TraitementTagLiensTableReferences
                            ._traitementUuidTable(db),
                        referencedColumn: $$TraitementTagLiensTableReferences
                            ._traitementUuidTable(db)
                            .uuid,
                      ) as T;
                    }
                    if (tagUuid) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tagUuid,
                        referencedTable: $$TraitementTagLiensTableReferences
                            ._tagUuidTable(db),
                        referencedColumn: $$TraitementTagLiensTableReferences
                            ._tagUuidTable(db)
                            .uuid,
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
      PrefetchHooks Function({bool traitementUuid, bool tagUuid})
    >;
typedef $$PraticiensTableCreateCompanionBuilder = PraticiensCompanion Function({
  Value<int> id,
  required String uuid,
  required String nomPrenom,
  required String profession,
  Value<String?> adresse,
  Value<String?> telephone,
  Value<String?> messagerieSecurisee,
  Value<String?> courriel,
  Value<String?> numeroAdeli,
  Value<String?> numeroRpps,
  Value<String?> signaturePath,
  required DateTime dateCreation,
  required DateTime dateMiseAJour,
});
typedef $$PraticiensTableUpdateCompanionBuilder = PraticiensCompanion Function({
  Value<int> id,
  Value<String> uuid,
  Value<String> nomPrenom,
  Value<String> profession,
  Value<String?> adresse,
  Value<String?> telephone,
  Value<String?> messagerieSecurisee,
  Value<String?> courriel,
  Value<String?> numeroAdeli,
  Value<String?> numeroRpps,
  Value<String?> signaturePath,
  Value<DateTime> dateCreation,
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

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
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

  ColumnFilters<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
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

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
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

  ColumnOrderings<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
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

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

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

  GeneratedColumn<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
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
                Value<String> uuid = const Value.absent(),
                Value<String> nomPrenom = const Value.absent(),
                Value<String> profession = const Value.absent(),
                Value<String?> adresse = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
                Value<String?> messagerieSecurisee = const Value.absent(),
                Value<String?> courriel = const Value.absent(),
                Value<String?> numeroAdeli = const Value.absent(),
                Value<String?> numeroRpps = const Value.absent(),
                Value<String?> signaturePath = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => PraticiensCompanion(
                id: id,
                uuid: uuid,
                nomPrenom: nomPrenom,
                profession: profession,
                adresse: adresse,
                telephone: telephone,
                messagerieSecurisee: messagerieSecurisee,
                courriel: courriel,
                numeroAdeli: numeroAdeli,
                numeroRpps: numeroRpps,
                signaturePath: signaturePath,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String nomPrenom,
                required String profession,
                Value<String?> adresse = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
                Value<String?> messagerieSecurisee = const Value.absent(),
                Value<String?> courriel = const Value.absent(),
                Value<String?> numeroAdeli = const Value.absent(),
                Value<String?> numeroRpps = const Value.absent(),
                Value<String?> signaturePath = const Value.absent(),
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => PraticiensCompanion.insert(
                id: id,
                uuid: uuid,
                nomPrenom: nomPrenom,
                profession: profession,
                adresse: adresse,
                telephone: telephone,
                messagerieSecurisee: messagerieSecurisee,
                courriel: courriel,
                numeroAdeli: numeroAdeli,
                numeroRpps: numeroRpps,
                signaturePath: signaturePath,
                dateCreation: dateCreation,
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
typedef $$TemplatesTableCreateCompanionBuilder = TemplatesCompanion Function({
  Value<int> id,
  required String uuid,
  required String nom,
  Value<bool> preLivre,
  Value<bool> favori,
  required String structure,
  required DateTime dateCreation,
  required DateTime dateMiseAJour,
});
typedef $$TemplatesTableUpdateCompanionBuilder = TemplatesCompanion Function({
  Value<int> id,
  Value<String> uuid,
  Value<String> nom,
  Value<bool> preLivre,
  Value<bool> favori,
  Value<String> structure,
  Value<DateTime> dateCreation,
  Value<DateTime> dateMiseAJour,
});

class $$TemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $TemplatesTable> {
  $$TemplatesTableFilterComposer({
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

  ColumnFilters<bool> get preLivre => $composableBuilder(
    column: $table.preLivre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favori => $composableBuilder(
    column: $table.favori,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get structure => $composableBuilder(
    column: $table.structure,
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
}

class $$TemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $TemplatesTable> {
  $$TemplatesTableOrderingComposer({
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

  ColumnOrderings<bool> get preLivre => $composableBuilder(
    column: $table.preLivre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favori => $composableBuilder(
    column: $table.favori,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get structure => $composableBuilder(
    column: $table.structure,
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
}

class $$TemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TemplatesTable> {
  $$TemplatesTableAnnotationComposer({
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

  GeneratedColumn<bool> get preLivre =>
      $composableBuilder(column: $table.preLivre, builder: (column) => column);

  GeneratedColumn<bool> get favori =>
      $composableBuilder(column: $table.favori, builder: (column) => column);

  GeneratedColumn<String> get structure =>
      $composableBuilder(column: $table.structure, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => column,
  );
}

class $$TemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TemplatesTable,
          Template,
          $$TemplatesTableFilterComposer,
          $$TemplatesTableOrderingComposer,
          $$TemplatesTableAnnotationComposer,
          $$TemplatesTableCreateCompanionBuilder,
          $$TemplatesTableUpdateCompanionBuilder,
          (Template, BaseReferences<_$AppDatabase, $TemplatesTable, Template>),
          Template,
          PrefetchHooks Function()
        > {
  $$TemplatesTableTableManager(_$AppDatabase db, $TemplatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<bool> preLivre = const Value.absent(),
                Value<bool> favori = const Value.absent(),
                Value<String> structure = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => TemplatesCompanion(
                id: id,
                uuid: uuid,
                nom: nom,
                preLivre: preLivre,
                favori: favori,
                structure: structure,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String nom,
                Value<bool> preLivre = const Value.absent(),
                Value<bool> favori = const Value.absent(),
                required String structure,
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => TemplatesCompanion.insert(
                id: id,
                uuid: uuid,
                nom: nom,
                preLivre: preLivre,
                favori: favori,
                structure: structure,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TemplatesTable, Template>(table),
                  BaseReferences<_$AppDatabase, $TemplatesTable, Template>(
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

typedef $$TemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TemplatesTable,
      Template,
      $$TemplatesTableFilterComposer,
      $$TemplatesTableOrderingComposer,
      $$TemplatesTableAnnotationComposer,
      $$TemplatesTableCreateCompanionBuilder,
      $$TemplatesTableUpdateCompanionBuilder,
      (Template, BaseReferences<_$AppDatabase, $TemplatesTable, Template>),
      Template,
      PrefetchHooks Function()
    >;
typedef $$ScoresTableCreateCompanionBuilder = ScoresCompanion Function({
  Value<int> id,
  required String uuid,
  required String nom,
  required String definition,
  required DateTime dateCreation,
  required DateTime dateMiseAJour,
});
typedef $$ScoresTableUpdateCompanionBuilder = ScoresCompanion Function({
  Value<int> id,
  Value<String> uuid,
  Value<String> nom,
  Value<String> definition,
  Value<DateTime> dateCreation,
  Value<DateTime> dateMiseAJour,
});

class $$ScoresTableFilterComposer
    extends Composer<_$AppDatabase, $ScoresTable> {
  $$ScoresTableFilterComposer({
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

  ColumnFilters<String> get definition => $composableBuilder(
    column: $table.definition,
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
}

class $$ScoresTableOrderingComposer
    extends Composer<_$AppDatabase, $ScoresTable> {
  $$ScoresTableOrderingComposer({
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

  ColumnOrderings<String> get definition => $composableBuilder(
    column: $table.definition,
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
}

class $$ScoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScoresTable> {
  $$ScoresTableAnnotationComposer({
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

  GeneratedColumn<String> get definition => $composableBuilder(
    column: $table.definition,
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
}

class $$ScoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScoresTable,
          Score,
          $$ScoresTableFilterComposer,
          $$ScoresTableOrderingComposer,
          $$ScoresTableAnnotationComposer,
          $$ScoresTableCreateCompanionBuilder,
          $$ScoresTableUpdateCompanionBuilder,
          (Score, BaseReferences<_$AppDatabase, $ScoresTable, Score>),
          Score,
          PrefetchHooks Function()
        > {
  $$ScoresTableTableManager(_$AppDatabase db, $ScoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String> definition = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => ScoresCompanion(
                id: id,
                uuid: uuid,
                nom: nom,
                definition: definition,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String nom,
                required String definition,
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => ScoresCompanion.insert(
                id: id,
                uuid: uuid,
                nom: nom,
                definition: definition,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScoresTable, Score>(table),
                  BaseReferences<_$AppDatabase, $ScoresTable, Score>(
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

typedef $$ScoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScoresTable,
      Score,
      $$ScoresTableFilterComposer,
      $$ScoresTableOrderingComposer,
      $$ScoresTableAnnotationComposer,
      $$ScoresTableCreateCompanionBuilder,
      $$ScoresTableUpdateCompanionBuilder,
      (Score, BaseReferences<_$AppDatabase, $ScoresTable, Score>),
      Score,
      PrefetchHooks Function()
    >;
typedef $$FondsBodyChartTableCreateCompanionBuilder =
    FondsBodyChartCompanion Function({
      Value<int> id,
      required String uuid,
      required String nom,
      required String origine,
      required String imagePath,
      Value<bool> masque,
      required DateTime dateCreation,
      required DateTime dateMiseAJour,
    });
typedef $$FondsBodyChartTableUpdateCompanionBuilder =
    FondsBodyChartCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<String> nom,
      Value<String> origine,
      Value<String> imagePath,
      Value<bool> masque,
      Value<DateTime> dateCreation,
      Value<DateTime> dateMiseAJour,
    });

class $$FondsBodyChartTableFilterComposer
    extends Composer<_$AppDatabase, $FondsBodyChartTable> {
  $$FondsBodyChartTableFilterComposer({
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

  ColumnFilters<String> get origine => $composableBuilder(
    column: $table.origine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get masque => $composableBuilder(
    column: $table.masque,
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
}

class $$FondsBodyChartTableOrderingComposer
    extends Composer<_$AppDatabase, $FondsBodyChartTable> {
  $$FondsBodyChartTableOrderingComposer({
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

  ColumnOrderings<String> get origine => $composableBuilder(
    column: $table.origine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get masque => $composableBuilder(
    column: $table.masque,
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
}

class $$FondsBodyChartTableAnnotationComposer
    extends Composer<_$AppDatabase, $FondsBodyChartTable> {
  $$FondsBodyChartTableAnnotationComposer({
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

  GeneratedColumn<String> get origine =>
      $composableBuilder(column: $table.origine, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<bool> get masque =>
      $composableBuilder(column: $table.masque, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => column,
  );
}

class $$FondsBodyChartTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FondsBodyChartTable,
          FondBodyChart,
          $$FondsBodyChartTableFilterComposer,
          $$FondsBodyChartTableOrderingComposer,
          $$FondsBodyChartTableAnnotationComposer,
          $$FondsBodyChartTableCreateCompanionBuilder,
          $$FondsBodyChartTableUpdateCompanionBuilder,
          (
            FondBodyChart,
            BaseReferences<_$AppDatabase, $FondsBodyChartTable, FondBodyChart>,
          ),
          FondBodyChart,
          PrefetchHooks Function()
        > {
  $$FondsBodyChartTableTableManager(
    _$AppDatabase db,
    $FondsBodyChartTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FondsBodyChartTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FondsBodyChartTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FondsBodyChartTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String> origine = const Value.absent(),
                Value<String> imagePath = const Value.absent(),
                Value<bool> masque = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => FondsBodyChartCompanion(
                id: id,
                uuid: uuid,
                nom: nom,
                origine: origine,
                imagePath: imagePath,
                masque: masque,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String nom,
                required String origine,
                required String imagePath,
                Value<bool> masque = const Value.absent(),
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => FondsBodyChartCompanion.insert(
                id: id,
                uuid: uuid,
                nom: nom,
                origine: origine,
                imagePath: imagePath,
                masque: masque,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FondsBodyChartTable, FondBodyChart>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FondsBodyChartTable,
                    FondBodyChart
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FondsBodyChartTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FondsBodyChartTable,
      FondBodyChart,
      $$FondsBodyChartTableFilterComposer,
      $$FondsBodyChartTableOrderingComposer,
      $$FondsBodyChartTableAnnotationComposer,
      $$FondsBodyChartTableCreateCompanionBuilder,
      $$FondsBodyChartTableUpdateCompanionBuilder,
      (
        FondBodyChart,
        BaseReferences<_$AppDatabase, $FondsBodyChartTable, FondBodyChart>,
      ),
      FondBodyChart,
      PrefetchHooks Function()
    >;
typedef $$TraitementChampsBilanTableCreateCompanionBuilder =
    TraitementChampsBilanCompanion Function({
      Value<int> id,
      required String uuid,
      required String traitementUuid,
      required String ligneeUuid,
      required String libelle,
      required String type,
      Value<String?> unite,
      Value<String?> paramsRendu,
      Value<bool> suivi,
      Value<bool> memo,
      Value<String?> scoreUuid,
      Value<String?> definitionScoreFigee,
      required DateTime dateCreation,
      required DateTime dateMiseAJour,
    });
typedef $$TraitementChampsBilanTableUpdateCompanionBuilder =
    TraitementChampsBilanCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<String> traitementUuid,
      Value<String> ligneeUuid,
      Value<String> libelle,
      Value<String> type,
      Value<String?> unite,
      Value<String?> paramsRendu,
      Value<bool> suivi,
      Value<bool> memo,
      Value<String?> scoreUuid,
      Value<String?> definitionScoreFigee,
      Value<DateTime> dateCreation,
      Value<DateTime> dateMiseAJour,
    });

final class $$TraitementChampsBilanTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TraitementChampsBilanTable,
          TraitementChampsBilanData
        > {
  $$TraitementChampsBilanTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TraitementsTable _traitementUuidTable(_$AppDatabase db) =>
      db.traitements.createAlias(
        'traitement_champs_bilan__traitement_uuid__traitements__uuid',
      );

  $$TraitementsTableProcessedTableManager get traitementUuid {
    final $_column = $_itemColumn<String>('traitement_uuid')!;

    final manager = $$TraitementsTableTableManager(
      $_db,
      $_db.traitements,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_traitementUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TraitementChampsBilanTableFilterComposer
    extends Composer<_$AppDatabase, $TraitementChampsBilanTable> {
  $$TraitementChampsBilanTableFilterComposer({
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

  ColumnFilters<String> get ligneeUuid => $composableBuilder(
    column: $table.ligneeUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get libelle => $composableBuilder(
    column: $table.libelle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unite => $composableBuilder(
    column: $table.unite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paramsRendu => $composableBuilder(
    column: $table.paramsRendu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get suivi => $composableBuilder(
    column: $table.suivi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scoreUuid => $composableBuilder(
    column: $table.scoreUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionScoreFigee => $composableBuilder(
    column: $table.definitionScoreFigee,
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

  $$TraitementsTableFilterComposer get traitementUuid {
    final $$TraitementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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
}

class $$TraitementChampsBilanTableOrderingComposer
    extends Composer<_$AppDatabase, $TraitementChampsBilanTable> {
  $$TraitementChampsBilanTableOrderingComposer({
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

  ColumnOrderings<String> get ligneeUuid => $composableBuilder(
    column: $table.ligneeUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get libelle => $composableBuilder(
    column: $table.libelle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unite => $composableBuilder(
    column: $table.unite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paramsRendu => $composableBuilder(
    column: $table.paramsRendu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get suivi => $composableBuilder(
    column: $table.suivi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get memo => $composableBuilder(
    column: $table.memo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scoreUuid => $composableBuilder(
    column: $table.scoreUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionScoreFigee => $composableBuilder(
    column: $table.definitionScoreFigee,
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

  $$TraitementsTableOrderingComposer get traitementUuid {
    final $$TraitementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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
}

class $$TraitementChampsBilanTableAnnotationComposer
    extends Composer<_$AppDatabase, $TraitementChampsBilanTable> {
  $$TraitementChampsBilanTableAnnotationComposer({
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

  GeneratedColumn<String> get ligneeUuid => $composableBuilder(
    column: $table.ligneeUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get libelle =>
      $composableBuilder(column: $table.libelle, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get unite =>
      $composableBuilder(column: $table.unite, builder: (column) => column);

  GeneratedColumn<String> get paramsRendu => $composableBuilder(
    column: $table.paramsRendu,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get suivi =>
      $composableBuilder(column: $table.suivi, builder: (column) => column);

  GeneratedColumn<bool> get memo =>
      $composableBuilder(column: $table.memo, builder: (column) => column);

  GeneratedColumn<String> get scoreUuid =>
      $composableBuilder(column: $table.scoreUuid, builder: (column) => column);

  GeneratedColumn<String> get definitionScoreFigee => $composableBuilder(
    column: $table.definitionScoreFigee,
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

  $$TraitementsTableAnnotationComposer get traitementUuid {
    final $$TraitementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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
}

class $$TraitementChampsBilanTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TraitementChampsBilanTable,
          TraitementChampsBilanData,
          $$TraitementChampsBilanTableFilterComposer,
          $$TraitementChampsBilanTableOrderingComposer,
          $$TraitementChampsBilanTableAnnotationComposer,
          $$TraitementChampsBilanTableCreateCompanionBuilder,
          $$TraitementChampsBilanTableUpdateCompanionBuilder,
          (TraitementChampsBilanData, $$TraitementChampsBilanTableReferences),
          TraitementChampsBilanData,
          PrefetchHooks Function({bool traitementUuid})
        > {
  $$TraitementChampsBilanTableTableManager(
    _$AppDatabase db,
    $TraitementChampsBilanTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TraitementChampsBilanTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$TraitementChampsBilanTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$TraitementChampsBilanTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> traitementUuid = const Value.absent(),
                Value<String> ligneeUuid = const Value.absent(),
                Value<String> libelle = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> unite = const Value.absent(),
                Value<String?> paramsRendu = const Value.absent(),
                Value<bool> suivi = const Value.absent(),
                Value<bool> memo = const Value.absent(),
                Value<String?> scoreUuid = const Value.absent(),
                Value<String?> definitionScoreFigee = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => TraitementChampsBilanCompanion(
                id: id,
                uuid: uuid,
                traitementUuid: traitementUuid,
                ligneeUuid: ligneeUuid,
                libelle: libelle,
                type: type,
                unite: unite,
                paramsRendu: paramsRendu,
                suivi: suivi,
                memo: memo,
                scoreUuid: scoreUuid,
                definitionScoreFigee: definitionScoreFigee,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String traitementUuid,
                required String ligneeUuid,
                required String libelle,
                required String type,
                Value<String?> unite = const Value.absent(),
                Value<String?> paramsRendu = const Value.absent(),
                Value<bool> suivi = const Value.absent(),
                Value<bool> memo = const Value.absent(),
                Value<String?> scoreUuid = const Value.absent(),
                Value<String?> definitionScoreFigee = const Value.absent(),
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => TraitementChampsBilanCompanion.insert(
                id: id,
                uuid: uuid,
                traitementUuid: traitementUuid,
                ligneeUuid: ligneeUuid,
                libelle: libelle,
                type: type,
                unite: unite,
                paramsRendu: paramsRendu,
                suivi: suivi,
                memo: memo,
                scoreUuid: scoreUuid,
                definitionScoreFigee: definitionScoreFigee,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $TraitementChampsBilanTable,
                    TraitementChampsBilanData
                  >(table),
                  $$TraitementChampsBilanTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({traitementUuid = false}) {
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
                    if (traitementUuid) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.traitementUuid,
                        referencedTable: $$TraitementChampsBilanTableReferences
                            ._traitementUuidTable(db),
                        referencedColumn: $$TraitementChampsBilanTableReferences
                            ._traitementUuidTable(db)
                            .uuid,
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

typedef $$TraitementChampsBilanTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TraitementChampsBilanTable,
      TraitementChampsBilanData,
      $$TraitementChampsBilanTableFilterComposer,
      $$TraitementChampsBilanTableOrderingComposer,
      $$TraitementChampsBilanTableAnnotationComposer,
      $$TraitementChampsBilanTableCreateCompanionBuilder,
      $$TraitementChampsBilanTableUpdateCompanionBuilder,
      (TraitementChampsBilanData, $$TraitementChampsBilanTableReferences),
      TraitementChampsBilanData,
      PrefetchHooks Function({bool traitementUuid})
    >;
typedef $$BilansTableCreateCompanionBuilder = BilansCompanion Function({
  Value<int> id,
  required String uuid,
  required String traitementUuid,
  Value<String?> templateSourceUuid,
  required String titre,
  required DateTime date,
  Value<String> statut,
  required String agencementSnapshot,
  required DateTime dateCreation,
  required DateTime dateMiseAJour,
});
typedef $$BilansTableUpdateCompanionBuilder = BilansCompanion Function({
  Value<int> id,
  Value<String> uuid,
  Value<String> traitementUuid,
  Value<String?> templateSourceUuid,
  Value<String> titre,
  Value<DateTime> date,
  Value<String> statut,
  Value<String> agencementSnapshot,
  Value<DateTime> dateCreation,
  Value<DateTime> dateMiseAJour,
});

final class $$BilansTableReferences
    extends BaseReferences<_$AppDatabase, $BilansTable, Bilan> {
  $$BilansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TraitementsTable _traitementUuidTable(_$AppDatabase db) =>
      db.traitements.createAlias('bilans__traitement_uuid__traitements__uuid');

  $$TraitementsTableProcessedTableManager get traitementUuid {
    final $_column = $_itemColumn<String>('traitement_uuid')!;

    final manager = $$TraitementsTableTableManager(
      $_db,
      $_db.traitements,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_traitementUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$BilanValeursTable, List<BilanValeur>>
  _bilanValeursRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bilanValeurs,
    aliasName: 'bilans__uuid__bilan_valeurs__bilan_uuid',
  );

  $$BilanValeursTableProcessedTableManager get bilanValeursRefs {
    final manager = $$BilanValeursTableTableManager(
      $_db,
      $_db.bilanValeurs,
    ).filter((f) => f.bilanUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!));

    final cache = $_typedResult.readTableOrNull(_bilanValeursRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BilanTagLiensTable, List<BilanTagLien>>
  _bilanTagLiensRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bilanTagLiens,
    aliasName: 'bilans__uuid__bilan_tag_liens__bilan_uuid',
  );

  $$BilanTagLiensTableProcessedTableManager get bilanTagLiensRefs {
    final manager = $$BilanTagLiensTableTableManager(
      $_db,
      $_db.bilanTagLiens,
    ).filter((f) => f.bilanUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!));

    final cache = $_typedResult.readTableOrNull(_bilanTagLiensRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BilansTableFilterComposer
    extends Composer<_$AppDatabase, $BilansTable> {
  $$BilansTableFilterComposer({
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

  ColumnFilters<String> get templateSourceUuid => $composableBuilder(
    column: $table.templateSourceUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titre => $composableBuilder(
    column: $table.titre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statut => $composableBuilder(
    column: $table.statut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get agencementSnapshot => $composableBuilder(
    column: $table.agencementSnapshot,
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

  $$TraitementsTableFilterComposer get traitementUuid {
    final $$TraitementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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

  Expression<bool> bilanValeursRefs(
    Expression<bool> Function($$BilanValeursTableFilterComposer f) f,
  ) {
    final $$BilanValeursTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.bilanValeurs,
      getReferencedColumn: (t) => t.bilanUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilanValeursTableFilterComposer(
            $db: $db,
            $table: $db.bilanValeurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bilanTagLiensRefs(
    Expression<bool> Function($$BilanTagLiensTableFilterComposer f) f,
  ) {
    final $$BilanTagLiensTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.bilanTagLiens,
      getReferencedColumn: (t) => t.bilanUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilanTagLiensTableFilterComposer(
            $db: $db,
            $table: $db.bilanTagLiens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BilansTableOrderingComposer
    extends Composer<_$AppDatabase, $BilansTable> {
  $$BilansTableOrderingComposer({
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

  ColumnOrderings<String> get templateSourceUuid => $composableBuilder(
    column: $table.templateSourceUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titre => $composableBuilder(
    column: $table.titre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statut => $composableBuilder(
    column: $table.statut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get agencementSnapshot => $composableBuilder(
    column: $table.agencementSnapshot,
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

  $$TraitementsTableOrderingComposer get traitementUuid {
    final $$TraitementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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
}

class $$BilansTableAnnotationComposer
    extends Composer<_$AppDatabase, $BilansTable> {
  $$BilansTableAnnotationComposer({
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

  GeneratedColumn<String> get templateSourceUuid => $composableBuilder(
    column: $table.templateSourceUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get titre =>
      $composableBuilder(column: $table.titre, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get statut =>
      $composableBuilder(column: $table.statut, builder: (column) => column);

  GeneratedColumn<String> get agencementSnapshot => $composableBuilder(
    column: $table.agencementSnapshot,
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

  $$TraitementsTableAnnotationComposer get traitementUuid {
    final $$TraitementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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

  Expression<T> bilanValeursRefs<T extends Object>(
    Expression<T> Function($$BilanValeursTableAnnotationComposer a) f,
  ) {
    final $$BilanValeursTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.bilanValeurs,
      getReferencedColumn: (t) => t.bilanUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilanValeursTableAnnotationComposer(
            $db: $db,
            $table: $db.bilanValeurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bilanTagLiensRefs<T extends Object>(
    Expression<T> Function($$BilanTagLiensTableAnnotationComposer a) f,
  ) {
    final $$BilanTagLiensTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.bilanTagLiens,
      getReferencedColumn: (t) => t.bilanUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilanTagLiensTableAnnotationComposer(
            $db: $db,
            $table: $db.bilanTagLiens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BilansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BilansTable,
          Bilan,
          $$BilansTableFilterComposer,
          $$BilansTableOrderingComposer,
          $$BilansTableAnnotationComposer,
          $$BilansTableCreateCompanionBuilder,
          $$BilansTableUpdateCompanionBuilder,
          (Bilan, $$BilansTableReferences),
          Bilan,
          PrefetchHooks Function({
            bool traitementUuid,
            bool bilanValeursRefs,
            bool bilanTagLiensRefs,
          })
        > {
  $$BilansTableTableManager(_$AppDatabase db, $BilansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BilansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BilansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BilansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> traitementUuid = const Value.absent(),
                Value<String?> templateSourceUuid = const Value.absent(),
                Value<String> titre = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> statut = const Value.absent(),
                Value<String> agencementSnapshot = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => BilansCompanion(
                id: id,
                uuid: uuid,
                traitementUuid: traitementUuid,
                templateSourceUuid: templateSourceUuid,
                titre: titre,
                date: date,
                statut: statut,
                agencementSnapshot: agencementSnapshot,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String traitementUuid,
                Value<String?> templateSourceUuid = const Value.absent(),
                required String titre,
                required DateTime date,
                Value<String> statut = const Value.absent(),
                required String agencementSnapshot,
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => BilansCompanion.insert(
                id: id,
                uuid: uuid,
                traitementUuid: traitementUuid,
                templateSourceUuid: templateSourceUuid,
                titre: titre,
                date: date,
                statut: statut,
                agencementSnapshot: agencementSnapshot,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BilansTable, Bilan>(table),
                  $$BilansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                traitementUuid = false,
                bilanValeursRefs = false,
                bilanTagLiensRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (bilanValeursRefs) db.bilanValeurs,
                    if (bilanTagLiensRefs) db.bilanTagLiens,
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
                        if (traitementUuid) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.traitementUuid,
                            referencedTable: $$BilansTableReferences
                                ._traitementUuidTable(db),
                            referencedColumn: $$BilansTableReferences
                                ._traitementUuidTable(db)
                                .uuid,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (bilanValeursRefs)
                        await $_getPrefetchedDataByColumns<
                          Bilan,
                          $BilansTable,
                          BilanValeur,
                          $BilanValeursTable
                        >(
                          currentTable: table,
                          referencedTable: $$BilansTableReferences
                              ._bilanValeursRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BilansTableReferences(
                                db,
                                table,
                                p0,
                              ).bilanValeursRefs,
                          currentColumn: 'uuid',
                          referencedColumn: 'bilan_uuid',
                          typedResults: items,
                        ),
                      if (bilanTagLiensRefs)
                        await $_getPrefetchedDataByColumns<
                          Bilan,
                          $BilansTable,
                          BilanTagLien,
                          $BilanTagLiensTable
                        >(
                          currentTable: table,
                          referencedTable: $$BilansTableReferences
                              ._bilanTagLiensRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BilansTableReferences(
                                db,
                                table,
                                p0,
                              ).bilanTagLiensRefs,
                          currentColumn: 'uuid',
                          referencedColumn: 'bilan_uuid',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BilansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BilansTable,
      Bilan,
      $$BilansTableFilterComposer,
      $$BilansTableOrderingComposer,
      $$BilansTableAnnotationComposer,
      $$BilansTableCreateCompanionBuilder,
      $$BilansTableUpdateCompanionBuilder,
      (Bilan, $$BilansTableReferences),
      Bilan,
      PrefetchHooks Function({
        bool traitementUuid,
        bool bilanValeursRefs,
        bool bilanTagLiensRefs,
      })
    >;
typedef $$BilanValeursTableCreateCompanionBuilder =
    BilanValeursCompanion Function({
      Value<int> id,
      required String uuid,
      required String bilanUuid,
      required String ligneeUuid,
      required String typeValeur,
      Value<double?> valeurNum,
      Value<String?> valeurData,
      required DateTime dateCreation,
      required DateTime dateMiseAJour,
    });
typedef $$BilanValeursTableUpdateCompanionBuilder =
    BilanValeursCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<String> bilanUuid,
      Value<String> ligneeUuid,
      Value<String> typeValeur,
      Value<double?> valeurNum,
      Value<String?> valeurData,
      Value<DateTime> dateCreation,
      Value<DateTime> dateMiseAJour,
    });

final class $$BilanValeursTableReferences
    extends BaseReferences<_$AppDatabase, $BilanValeursTable, BilanValeur> {
  $$BilanValeursTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BilansTable _bilanUuidTable(_$AppDatabase db) =>
      db.bilans.createAlias('bilan_valeurs__bilan_uuid__bilans__uuid');

  $$BilansTableProcessedTableManager get bilanUuid {
    final $_column = $_itemColumn<String>('bilan_uuid')!;

    final manager = $$BilansTableTableManager(
      $_db,
      $_db.bilans,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bilanUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BilanValeursTableFilterComposer
    extends Composer<_$AppDatabase, $BilanValeursTable> {
  $$BilanValeursTableFilterComposer({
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

  ColumnFilters<String> get ligneeUuid => $composableBuilder(
    column: $table.ligneeUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeValeur => $composableBuilder(
    column: $table.typeValeur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valeurNum => $composableBuilder(
    column: $table.valeurNum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valeurData => $composableBuilder(
    column: $table.valeurData,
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

  $$BilansTableFilterComposer get bilanUuid {
    final $$BilansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bilanUuid,
      referencedTable: $db.bilans,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilansTableFilterComposer(
            $db: $db,
            $table: $db.bilans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BilanValeursTableOrderingComposer
    extends Composer<_$AppDatabase, $BilanValeursTable> {
  $$BilanValeursTableOrderingComposer({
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

  ColumnOrderings<String> get ligneeUuid => $composableBuilder(
    column: $table.ligneeUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeValeur => $composableBuilder(
    column: $table.typeValeur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valeurNum => $composableBuilder(
    column: $table.valeurNum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valeurData => $composableBuilder(
    column: $table.valeurData,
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

  $$BilansTableOrderingComposer get bilanUuid {
    final $$BilansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bilanUuid,
      referencedTable: $db.bilans,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilansTableOrderingComposer(
            $db: $db,
            $table: $db.bilans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BilanValeursTableAnnotationComposer
    extends Composer<_$AppDatabase, $BilanValeursTable> {
  $$BilanValeursTableAnnotationComposer({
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

  GeneratedColumn<String> get ligneeUuid => $composableBuilder(
    column: $table.ligneeUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get typeValeur => $composableBuilder(
    column: $table.typeValeur,
    builder: (column) => column,
  );

  GeneratedColumn<double> get valeurNum =>
      $composableBuilder(column: $table.valeurNum, builder: (column) => column);

  GeneratedColumn<String> get valeurData => $composableBuilder(
    column: $table.valeurData,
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

  $$BilansTableAnnotationComposer get bilanUuid {
    final $$BilansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bilanUuid,
      referencedTable: $db.bilans,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilansTableAnnotationComposer(
            $db: $db,
            $table: $db.bilans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BilanValeursTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BilanValeursTable,
          BilanValeur,
          $$BilanValeursTableFilterComposer,
          $$BilanValeursTableOrderingComposer,
          $$BilanValeursTableAnnotationComposer,
          $$BilanValeursTableCreateCompanionBuilder,
          $$BilanValeursTableUpdateCompanionBuilder,
          (BilanValeur, $$BilanValeursTableReferences),
          BilanValeur,
          PrefetchHooks Function({bool bilanUuid})
        > {
  $$BilanValeursTableTableManager(_$AppDatabase db, $BilanValeursTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BilanValeursTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BilanValeursTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BilanValeursTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> bilanUuid = const Value.absent(),
                Value<String> ligneeUuid = const Value.absent(),
                Value<String> typeValeur = const Value.absent(),
                Value<double?> valeurNum = const Value.absent(),
                Value<String?> valeurData = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => BilanValeursCompanion(
                id: id,
                uuid: uuid,
                bilanUuid: bilanUuid,
                ligneeUuid: ligneeUuid,
                typeValeur: typeValeur,
                valeurNum: valeurNum,
                valeurData: valeurData,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String bilanUuid,
                required String ligneeUuid,
                required String typeValeur,
                Value<double?> valeurNum = const Value.absent(),
                Value<String?> valeurData = const Value.absent(),
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => BilanValeursCompanion.insert(
                id: id,
                uuid: uuid,
                bilanUuid: bilanUuid,
                ligneeUuid: ligneeUuid,
                typeValeur: typeValeur,
                valeurNum: valeurNum,
                valeurData: valeurData,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BilanValeursTable, BilanValeur>(table),
                  $$BilanValeursTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bilanUuid = false}) {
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
                    if (bilanUuid) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.bilanUuid,
                        referencedTable: $$BilanValeursTableReferences
                            ._bilanUuidTable(db),
                        referencedColumn: $$BilanValeursTableReferences
                            ._bilanUuidTable(db)
                            .uuid,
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

typedef $$BilanValeursTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BilanValeursTable,
      BilanValeur,
      $$BilanValeursTableFilterComposer,
      $$BilanValeursTableOrderingComposer,
      $$BilanValeursTableAnnotationComposer,
      $$BilanValeursTableCreateCompanionBuilder,
      $$BilanValeursTableUpdateCompanionBuilder,
      (BilanValeur, $$BilanValeursTableReferences),
      BilanValeur,
      PrefetchHooks Function({bool bilanUuid})
    >;
typedef $$SessionsSuiviTableCreateCompanionBuilder =
    SessionsSuiviCompanion Function({
      Value<int> id,
      required String uuid,
      required String traitementUuid,
      required DateTime dateSuivi,
      required DateTime dateCreation,
      required DateTime dateMiseAJour,
    });
typedef $$SessionsSuiviTableUpdateCompanionBuilder =
    SessionsSuiviCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<String> traitementUuid,
      Value<DateTime> dateSuivi,
      Value<DateTime> dateCreation,
      Value<DateTime> dateMiseAJour,
    });

final class $$SessionsSuiviTableReferences
    extends
        BaseReferences<_$AppDatabase, $SessionsSuiviTable, SessionsSuiviData> {
  $$SessionsSuiviTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TraitementsTable _traitementUuidTable(_$AppDatabase db) => db
      .traitements
      .createAlias('sessions_suivi__traitement_uuid__traitements__uuid');

  $$TraitementsTableProcessedTableManager get traitementUuid {
    final $_column = $_itemColumn<String>('traitement_uuid')!;

    final manager = $$TraitementsTableTableManager(
      $_db,
      $_db.traitements,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_traitementUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SuiviValeursTable, List<SuiviValeur>>
  _suiviValeursRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.suiviValeurs,
    aliasName: 'sessions_suivi__uuid__suivi_valeurs__session_suivi_uuid',
  );

  $$SuiviValeursTableProcessedTableManager get suiviValeursRefs {
    final manager = $$SuiviValeursTableTableManager($_db, $_db.suiviValeurs)
        .filter(
          (f) =>
              f.sessionSuiviUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!),
        );

    final cache = $_typedResult.readTableOrNull(_suiviValeursRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionsSuiviTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsSuiviTable> {
  $$SessionsSuiviTableFilterComposer({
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

  ColumnFilters<DateTime> get dateSuivi => $composableBuilder(
    column: $table.dateSuivi,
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

  $$TraitementsTableFilterComposer get traitementUuid {
    final $$TraitementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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

  Expression<bool> suiviValeursRefs(
    Expression<bool> Function($$SuiviValeursTableFilterComposer f) f,
  ) {
    final $$SuiviValeursTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.suiviValeurs,
      getReferencedColumn: (t) => t.sessionSuiviUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SuiviValeursTableFilterComposer(
            $db: $db,
            $table: $db.suiviValeurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsSuiviTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsSuiviTable> {
  $$SessionsSuiviTableOrderingComposer({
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

  ColumnOrderings<DateTime> get dateSuivi => $composableBuilder(
    column: $table.dateSuivi,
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

  $$TraitementsTableOrderingComposer get traitementUuid {
    final $$TraitementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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
}

class $$SessionsSuiviTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsSuiviTable> {
  $$SessionsSuiviTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get dateSuivi =>
      $composableBuilder(column: $table.dateSuivi, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => column,
  );

  $$TraitementsTableAnnotationComposer get traitementUuid {
    final $$TraitementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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

  Expression<T> suiviValeursRefs<T extends Object>(
    Expression<T> Function($$SuiviValeursTableAnnotationComposer a) f,
  ) {
    final $$SuiviValeursTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.suiviValeurs,
      getReferencedColumn: (t) => t.sessionSuiviUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SuiviValeursTableAnnotationComposer(
            $db: $db,
            $table: $db.suiviValeurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsSuiviTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionsSuiviTable,
          SessionsSuiviData,
          $$SessionsSuiviTableFilterComposer,
          $$SessionsSuiviTableOrderingComposer,
          $$SessionsSuiviTableAnnotationComposer,
          $$SessionsSuiviTableCreateCompanionBuilder,
          $$SessionsSuiviTableUpdateCompanionBuilder,
          (SessionsSuiviData, $$SessionsSuiviTableReferences),
          SessionsSuiviData,
          PrefetchHooks Function({bool traitementUuid, bool suiviValeursRefs})
        > {
  $$SessionsSuiviTableTableManager(_$AppDatabase db, $SessionsSuiviTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsSuiviTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsSuiviTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsSuiviTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> traitementUuid = const Value.absent(),
                Value<DateTime> dateSuivi = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => SessionsSuiviCompanion(
                id: id,
                uuid: uuid,
                traitementUuid: traitementUuid,
                dateSuivi: dateSuivi,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String traitementUuid,
                required DateTime dateSuivi,
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => SessionsSuiviCompanion.insert(
                id: id,
                uuid: uuid,
                traitementUuid: traitementUuid,
                dateSuivi: dateSuivi,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsSuiviTable, SessionsSuiviData>(table),
                  $$SessionsSuiviTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({traitementUuid = false, suiviValeursRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (suiviValeursRefs) db.suiviValeurs,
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
                        if (traitementUuid) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.traitementUuid,
                            referencedTable: $$SessionsSuiviTableReferences
                                ._traitementUuidTable(db),
                            referencedColumn: $$SessionsSuiviTableReferences
                                ._traitementUuidTable(db)
                                .uuid,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (suiviValeursRefs)
                        await $_getPrefetchedDataByColumns<
                          SessionsSuiviData,
                          $SessionsSuiviTable,
                          SuiviValeur,
                          $SuiviValeursTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsSuiviTableReferences
                              ._suiviValeursRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsSuiviTableReferences(
                                db,
                                table,
                                p0,
                              ).suiviValeursRefs,
                          currentColumn: 'uuid',
                          referencedColumn: 'session_suivi_uuid',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SessionsSuiviTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionsSuiviTable,
      SessionsSuiviData,
      $$SessionsSuiviTableFilterComposer,
      $$SessionsSuiviTableOrderingComposer,
      $$SessionsSuiviTableAnnotationComposer,
      $$SessionsSuiviTableCreateCompanionBuilder,
      $$SessionsSuiviTableUpdateCompanionBuilder,
      (SessionsSuiviData, $$SessionsSuiviTableReferences),
      SessionsSuiviData,
      PrefetchHooks Function({bool traitementUuid, bool suiviValeursRefs})
    >;
typedef $$SuiviValeursTableCreateCompanionBuilder =
    SuiviValeursCompanion Function({
      Value<int> id,
      required String uuid,
      required String sessionSuiviUuid,
      required String ligneeUuid,
      required String typeValeur,
      Value<double?> valeurNum,
      Value<String?> valeurData,
      required DateTime date,
      required DateTime dateCreation,
      required DateTime dateMiseAJour,
    });
typedef $$SuiviValeursTableUpdateCompanionBuilder =
    SuiviValeursCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<String> sessionSuiviUuid,
      Value<String> ligneeUuid,
      Value<String> typeValeur,
      Value<double?> valeurNum,
      Value<String?> valeurData,
      Value<DateTime> date,
      Value<DateTime> dateCreation,
      Value<DateTime> dateMiseAJour,
    });

final class $$SuiviValeursTableReferences
    extends BaseReferences<_$AppDatabase, $SuiviValeursTable, SuiviValeur> {
  $$SuiviValeursTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SessionsSuiviTable _sessionSuiviUuidTable(_$AppDatabase db) => db
      .sessionsSuivi
      .createAlias('suivi_valeurs__session_suivi_uuid__sessions_suivi__uuid');

  $$SessionsSuiviTableProcessedTableManager get sessionSuiviUuid {
    final $_column = $_itemColumn<String>('session_suivi_uuid')!;

    final manager = $$SessionsSuiviTableTableManager(
      $_db,
      $_db.sessionsSuivi,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionSuiviUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SuiviValeursTableFilterComposer
    extends Composer<_$AppDatabase, $SuiviValeursTable> {
  $$SuiviValeursTableFilterComposer({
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

  ColumnFilters<String> get ligneeUuid => $composableBuilder(
    column: $table.ligneeUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeValeur => $composableBuilder(
    column: $table.typeValeur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get valeurNum => $composableBuilder(
    column: $table.valeurNum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valeurData => $composableBuilder(
    column: $table.valeurData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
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

  $$SessionsSuiviTableFilterComposer get sessionSuiviUuid {
    final $$SessionsSuiviTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionSuiviUuid,
      referencedTable: $db.sessionsSuivi,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsSuiviTableFilterComposer(
            $db: $db,
            $table: $db.sessionsSuivi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SuiviValeursTableOrderingComposer
    extends Composer<_$AppDatabase, $SuiviValeursTable> {
  $$SuiviValeursTableOrderingComposer({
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

  ColumnOrderings<String> get ligneeUuid => $composableBuilder(
    column: $table.ligneeUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeValeur => $composableBuilder(
    column: $table.typeValeur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get valeurNum => $composableBuilder(
    column: $table.valeurNum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valeurData => $composableBuilder(
    column: $table.valeurData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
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

  $$SessionsSuiviTableOrderingComposer get sessionSuiviUuid {
    final $$SessionsSuiviTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionSuiviUuid,
      referencedTable: $db.sessionsSuivi,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsSuiviTableOrderingComposer(
            $db: $db,
            $table: $db.sessionsSuivi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SuiviValeursTableAnnotationComposer
    extends Composer<_$AppDatabase, $SuiviValeursTable> {
  $$SuiviValeursTableAnnotationComposer({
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

  GeneratedColumn<String> get ligneeUuid => $composableBuilder(
    column: $table.ligneeUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get typeValeur => $composableBuilder(
    column: $table.typeValeur,
    builder: (column) => column,
  );

  GeneratedColumn<double> get valeurNum =>
      $composableBuilder(column: $table.valeurNum, builder: (column) => column);

  GeneratedColumn<String> get valeurData => $composableBuilder(
    column: $table.valeurData,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => column,
  );

  $$SessionsSuiviTableAnnotationComposer get sessionSuiviUuid {
    final $$SessionsSuiviTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionSuiviUuid,
      referencedTable: $db.sessionsSuivi,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsSuiviTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionsSuivi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SuiviValeursTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SuiviValeursTable,
          SuiviValeur,
          $$SuiviValeursTableFilterComposer,
          $$SuiviValeursTableOrderingComposer,
          $$SuiviValeursTableAnnotationComposer,
          $$SuiviValeursTableCreateCompanionBuilder,
          $$SuiviValeursTableUpdateCompanionBuilder,
          (SuiviValeur, $$SuiviValeursTableReferences),
          SuiviValeur,
          PrefetchHooks Function({bool sessionSuiviUuid})
        > {
  $$SuiviValeursTableTableManager(_$AppDatabase db, $SuiviValeursTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SuiviValeursTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SuiviValeursTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SuiviValeursTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> sessionSuiviUuid = const Value.absent(),
                Value<String> ligneeUuid = const Value.absent(),
                Value<String> typeValeur = const Value.absent(),
                Value<double?> valeurNum = const Value.absent(),
                Value<String?> valeurData = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => SuiviValeursCompanion(
                id: id,
                uuid: uuid,
                sessionSuiviUuid: sessionSuiviUuid,
                ligneeUuid: ligneeUuid,
                typeValeur: typeValeur,
                valeurNum: valeurNum,
                valeurData: valeurData,
                date: date,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String sessionSuiviUuid,
                required String ligneeUuid,
                required String typeValeur,
                Value<double?> valeurNum = const Value.absent(),
                Value<String?> valeurData = const Value.absent(),
                required DateTime date,
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => SuiviValeursCompanion.insert(
                id: id,
                uuid: uuid,
                sessionSuiviUuid: sessionSuiviUuid,
                ligneeUuid: ligneeUuid,
                typeValeur: typeValeur,
                valeurNum: valeurNum,
                valeurData: valeurData,
                date: date,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SuiviValeursTable, SuiviValeur>(table),
                  $$SuiviValeursTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionSuiviUuid = false}) {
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
                    if (sessionSuiviUuid) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionSuiviUuid,
                        referencedTable: $$SuiviValeursTableReferences
                            ._sessionSuiviUuidTable(db),
                        referencedColumn: $$SuiviValeursTableReferences
                            ._sessionSuiviUuidTable(db)
                            .uuid,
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

typedef $$SuiviValeursTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SuiviValeursTable,
      SuiviValeur,
      $$SuiviValeursTableFilterComposer,
      $$SuiviValeursTableOrderingComposer,
      $$SuiviValeursTableAnnotationComposer,
      $$SuiviValeursTableCreateCompanionBuilder,
      $$SuiviValeursTableUpdateCompanionBuilder,
      (SuiviValeur, $$SuiviValeursTableReferences),
      SuiviValeur,
      PrefetchHooks Function({bool sessionSuiviUuid})
    >;
typedef $$BilanTagsTableCreateCompanionBuilder = BilanTagsCompanion Function({
  Value<int> id,
  required String uuid,
  required String nom,
  required int couleur,
  required DateTime dateCreation,
  required DateTime dateMiseAJour,
});
typedef $$BilanTagsTableUpdateCompanionBuilder = BilanTagsCompanion Function({
  Value<int> id,
  Value<String> uuid,
  Value<String> nom,
  Value<int> couleur,
  Value<DateTime> dateCreation,
  Value<DateTime> dateMiseAJour,
});

final class $$BilanTagsTableReferences
    extends BaseReferences<_$AppDatabase, $BilanTagsTable, BilanTag> {
  $$BilanTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BilanTagLiensTable, List<BilanTagLien>>
  _bilanTagLiensRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bilanTagLiens,
    aliasName: 'bilan_tags__uuid__bilan_tag_liens__tag_uuid',
  );

  $$BilanTagLiensTableProcessedTableManager get bilanTagLiensRefs {
    final manager = $$BilanTagLiensTableTableManager(
      $_db,
      $_db.bilanTagLiens,
    ).filter((f) => f.tagUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!));

    final cache = $_typedResult.readTableOrNull(_bilanTagLiensRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BilanTagsTableFilterComposer
    extends Composer<_$AppDatabase, $BilanTagsTable> {
  $$BilanTagsTableFilterComposer({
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

  ColumnFilters<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> bilanTagLiensRefs(
    Expression<bool> Function($$BilanTagLiensTableFilterComposer f) f,
  ) {
    final $$BilanTagLiensTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.bilanTagLiens,
      getReferencedColumn: (t) => t.tagUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilanTagLiensTableFilterComposer(
            $db: $db,
            $table: $db.bilanTagLiens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BilanTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $BilanTagsTable> {
  $$BilanTagsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BilanTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BilanTagsTable> {
  $$BilanTagsTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => column,
  );

  Expression<T> bilanTagLiensRefs<T extends Object>(
    Expression<T> Function($$BilanTagLiensTableAnnotationComposer a) f,
  ) {
    final $$BilanTagLiensTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.bilanTagLiens,
      getReferencedColumn: (t) => t.tagUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilanTagLiensTableAnnotationComposer(
            $db: $db,
            $table: $db.bilanTagLiens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BilanTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BilanTagsTable,
          BilanTag,
          $$BilanTagsTableFilterComposer,
          $$BilanTagsTableOrderingComposer,
          $$BilanTagsTableAnnotationComposer,
          $$BilanTagsTableCreateCompanionBuilder,
          $$BilanTagsTableUpdateCompanionBuilder,
          (BilanTag, $$BilanTagsTableReferences),
          BilanTag,
          PrefetchHooks Function({bool bilanTagLiensRefs})
        > {
  $$BilanTagsTableTableManager(_$AppDatabase db, $BilanTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BilanTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BilanTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BilanTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<int> couleur = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => BilanTagsCompanion(
                id: id,
                uuid: uuid,
                nom: nom,
                couleur: couleur,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String nom,
                required int couleur,
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => BilanTagsCompanion.insert(
                id: id,
                uuid: uuid,
                nom: nom,
                couleur: couleur,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BilanTagsTable, BilanTag>(table),
                  $$BilanTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bilanTagLiensRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (bilanTagLiensRefs) db.bilanTagLiens,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (bilanTagLiensRefs)
                    await $_getPrefetchedDataByColumns<
                      BilanTag,
                      $BilanTagsTable,
                      BilanTagLien,
                      $BilanTagLiensTable
                    >(
                      currentTable: table,
                      referencedTable: $$BilanTagsTableReferences
                          ._bilanTagLiensRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$BilanTagsTableReferences(
                            db,
                            table,
                            p0,
                          ).bilanTagLiensRefs,
                      currentColumn: 'uuid',
                      referencedColumn: 'tag_uuid',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$BilanTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BilanTagsTable,
      BilanTag,
      $$BilanTagsTableFilterComposer,
      $$BilanTagsTableOrderingComposer,
      $$BilanTagsTableAnnotationComposer,
      $$BilanTagsTableCreateCompanionBuilder,
      $$BilanTagsTableUpdateCompanionBuilder,
      (BilanTag, $$BilanTagsTableReferences),
      BilanTag,
      PrefetchHooks Function({bool bilanTagLiensRefs})
    >;
typedef $$BilanTagLiensTableCreateCompanionBuilder =
    BilanTagLiensCompanion Function({
      required String uuid,
      required String bilanUuid,
      required String tagUuid,
      required DateTime dateCreation,
      required DateTime dateMiseAJour,
      Value<int> rowid,
    });
typedef $$BilanTagLiensTableUpdateCompanionBuilder =
    BilanTagLiensCompanion Function({
      Value<String> uuid,
      Value<String> bilanUuid,
      Value<String> tagUuid,
      Value<DateTime> dateCreation,
      Value<DateTime> dateMiseAJour,
      Value<int> rowid,
    });

final class $$BilanTagLiensTableReferences
    extends BaseReferences<_$AppDatabase, $BilanTagLiensTable, BilanTagLien> {
  $$BilanTagLiensTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BilansTable _bilanUuidTable(_$AppDatabase db) =>
      db.bilans.createAlias('bilan_tag_liens__bilan_uuid__bilans__uuid');

  $$BilansTableProcessedTableManager get bilanUuid {
    final $_column = $_itemColumn<String>('bilan_uuid')!;

    final manager = $$BilansTableTableManager(
      $_db,
      $_db.bilans,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bilanUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BilanTagsTable _tagUuidTable(_$AppDatabase db) =>
      db.bilanTags.createAlias('bilan_tag_liens__tag_uuid__bilan_tags__uuid');

  $$BilanTagsTableProcessedTableManager get tagUuid {
    final $_column = $_itemColumn<String>('tag_uuid')!;

    final manager = $$BilanTagsTableTableManager(
      $_db,
      $_db.bilanTags,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BilanTagLiensTableFilterComposer
    extends Composer<_$AppDatabase, $BilanTagLiensTable> {
  $$BilanTagLiensTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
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

  $$BilansTableFilterComposer get bilanUuid {
    final $$BilansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bilanUuid,
      referencedTable: $db.bilans,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilansTableFilterComposer(
            $db: $db,
            $table: $db.bilans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BilanTagsTableFilterComposer get tagUuid {
    final $$BilanTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagUuid,
      referencedTable: $db.bilanTags,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilanTagsTableFilterComposer(
            $db: $db,
            $table: $db.bilanTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BilanTagLiensTableOrderingComposer
    extends Composer<_$AppDatabase, $BilanTagLiensTable> {
  $$BilanTagLiensTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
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

  $$BilansTableOrderingComposer get bilanUuid {
    final $$BilansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bilanUuid,
      referencedTable: $db.bilans,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilansTableOrderingComposer(
            $db: $db,
            $table: $db.bilans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BilanTagsTableOrderingComposer get tagUuid {
    final $$BilanTagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagUuid,
      referencedTable: $db.bilanTags,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilanTagsTableOrderingComposer(
            $db: $db,
            $table: $db.bilanTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BilanTagLiensTableAnnotationComposer
    extends Composer<_$AppDatabase, $BilanTagLiensTable> {
  $$BilanTagLiensTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => column,
  );

  $$BilansTableAnnotationComposer get bilanUuid {
    final $$BilansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bilanUuid,
      referencedTable: $db.bilans,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilansTableAnnotationComposer(
            $db: $db,
            $table: $db.bilans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BilanTagsTableAnnotationComposer get tagUuid {
    final $$BilanTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagUuid,
      referencedTable: $db.bilanTags,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BilanTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.bilanTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BilanTagLiensTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BilanTagLiensTable,
          BilanTagLien,
          $$BilanTagLiensTableFilterComposer,
          $$BilanTagLiensTableOrderingComposer,
          $$BilanTagLiensTableAnnotationComposer,
          $$BilanTagLiensTableCreateCompanionBuilder,
          $$BilanTagLiensTableUpdateCompanionBuilder,
          (BilanTagLien, $$BilanTagLiensTableReferences),
          BilanTagLien,
          PrefetchHooks Function({bool bilanUuid, bool tagUuid})
        > {
  $$BilanTagLiensTableTableManager(_$AppDatabase db, $BilanTagLiensTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BilanTagLiensTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BilanTagLiensTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BilanTagLiensTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> bilanUuid = const Value.absent(),
                Value<String> tagUuid = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BilanTagLiensCompanion(
                uuid: uuid,
                bilanUuid: bilanUuid,
                tagUuid: tagUuid,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String bilanUuid,
                required String tagUuid,
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
                Value<int> rowid = const Value.absent(),
              }) => BilanTagLiensCompanion.insert(
                uuid: uuid,
                bilanUuid: bilanUuid,
                tagUuid: tagUuid,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BilanTagLiensTable, BilanTagLien>(table),
                  $$BilanTagLiensTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bilanUuid = false, tagUuid = false}) {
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
                    if (bilanUuid) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.bilanUuid,
                        referencedTable: $$BilanTagLiensTableReferences
                            ._bilanUuidTable(db),
                        referencedColumn: $$BilanTagLiensTableReferences
                            ._bilanUuidTable(db)
                            .uuid,
                      ) as T;
                    }
                    if (tagUuid) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tagUuid,
                        referencedTable: $$BilanTagLiensTableReferences
                            ._tagUuidTable(db),
                        referencedColumn: $$BilanTagLiensTableReferences
                            ._tagUuidTable(db)
                            .uuid,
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

typedef $$BilanTagLiensTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BilanTagLiensTable,
      BilanTagLien,
      $$BilanTagLiensTableFilterComposer,
      $$BilanTagLiensTableOrderingComposer,
      $$BilanTagLiensTableAnnotationComposer,
      $$BilanTagLiensTableCreateCompanionBuilder,
      $$BilanTagLiensTableUpdateCompanionBuilder,
      (BilanTagLien, $$BilanTagLiensTableReferences),
      BilanTagLien,
      PrefetchHooks Function({bool bilanUuid, bool tagUuid})
    >;
typedef $$PassSauvegardesTableCreateCompanionBuilder =
    PassSauvegardesCompanion Function({
      Value<int> id,
      required String uuid,
      required String secret,
      required DateTime dateCreation,
      required DateTime dateMiseAJour,
    });
typedef $$PassSauvegardesTableUpdateCompanionBuilder =
    PassSauvegardesCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<String> secret,
      Value<DateTime> dateCreation,
      Value<DateTime> dateMiseAJour,
    });

class $$PassSauvegardesTableFilterComposer
    extends Composer<_$AppDatabase, $PassSauvegardesTable> {
  $$PassSauvegardesTableFilterComposer({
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

  ColumnFilters<String> get secret => $composableBuilder(
    column: $table.secret,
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
}

class $$PassSauvegardesTableOrderingComposer
    extends Composer<_$AppDatabase, $PassSauvegardesTable> {
  $$PassSauvegardesTableOrderingComposer({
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

  ColumnOrderings<String> get secret => $composableBuilder(
    column: $table.secret,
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
}

class $$PassSauvegardesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PassSauvegardesTable> {
  $$PassSauvegardesTableAnnotationComposer({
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

  GeneratedColumn<String> get secret =>
      $composableBuilder(column: $table.secret, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => column,
  );
}

class $$PassSauvegardesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PassSauvegardesTable,
          PassSauvegardeLigne,
          $$PassSauvegardesTableFilterComposer,
          $$PassSauvegardesTableOrderingComposer,
          $$PassSauvegardesTableAnnotationComposer,
          $$PassSauvegardesTableCreateCompanionBuilder,
          $$PassSauvegardesTableUpdateCompanionBuilder,
          (
            PassSauvegardeLigne,
            BaseReferences<
              _$AppDatabase,
              $PassSauvegardesTable,
              PassSauvegardeLigne
            >,
          ),
          PassSauvegardeLigne,
          PrefetchHooks Function()
        > {
  $$PassSauvegardesTableTableManager(
    _$AppDatabase db,
    $PassSauvegardesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PassSauvegardesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PassSauvegardesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PassSauvegardesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> secret = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => PassSauvegardesCompanion(
                id: id,
                uuid: uuid,
                secret: secret,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String secret,
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => PassSauvegardesCompanion.insert(
                id: id,
                uuid: uuid,
                secret: secret,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PassSauvegardesTable, PassSauvegardeLigne>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PassSauvegardesTable,
                    PassSauvegardeLigne
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PassSauvegardesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PassSauvegardesTable,
      PassSauvegardeLigne,
      $$PassSauvegardesTableFilterComposer,
      $$PassSauvegardesTableOrderingComposer,
      $$PassSauvegardesTableAnnotationComposer,
      $$PassSauvegardesTableCreateCompanionBuilder,
      $$PassSauvegardesTableUpdateCompanionBuilder,
      (
        PassSauvegardeLigne,
        BaseReferences<
          _$AppDatabase,
          $PassSauvegardesTable,
          PassSauvegardeLigne
        >,
      ),
      PassSauvegardeLigne,
      PrefetchHooks Function()
    >;
typedef $$InstancesTableCreateCompanionBuilder = InstancesCompanion Function({
  Value<int> id,
  required String instanceId,
  required DateTime dateCreation,
  required DateTime dateMiseAJour,
});
typedef $$InstancesTableUpdateCompanionBuilder = InstancesCompanion Function({
  Value<int> id,
  Value<String> instanceId,
  Value<DateTime> dateCreation,
  Value<DateTime> dateMiseAJour,
});

class $$InstancesTableFilterComposer
    extends Composer<_$AppDatabase, $InstancesTable> {
  $$InstancesTableFilterComposer({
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

  ColumnFilters<String> get instanceId => $composableBuilder(
    column: $table.instanceId,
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
}

class $$InstancesTableOrderingComposer
    extends Composer<_$AppDatabase, $InstancesTable> {
  $$InstancesTableOrderingComposer({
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

  ColumnOrderings<String> get instanceId => $composableBuilder(
    column: $table.instanceId,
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
}

class $$InstancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InstancesTable> {
  $$InstancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get instanceId => $composableBuilder(
    column: $table.instanceId,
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
}

class $$InstancesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InstancesTable,
          InstanceLigne,
          $$InstancesTableFilterComposer,
          $$InstancesTableOrderingComposer,
          $$InstancesTableAnnotationComposer,
          $$InstancesTableCreateCompanionBuilder,
          $$InstancesTableUpdateCompanionBuilder,
          (
            InstanceLigne,
            BaseReferences<_$AppDatabase, $InstancesTable, InstanceLigne>,
          ),
          InstanceLigne,
          PrefetchHooks Function()
        > {
  $$InstancesTableTableManager(_$AppDatabase db, $InstancesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InstancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InstancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InstancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> instanceId = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => InstancesCompanion(
                id: id,
                instanceId: instanceId,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String instanceId,
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => InstancesCompanion.insert(
                id: id,
                instanceId: instanceId,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InstancesTable, InstanceLigne>(table),
                  BaseReferences<_$AppDatabase, $InstancesTable, InstanceLigne>(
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

typedef $$InstancesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InstancesTable,
      InstanceLigne,
      $$InstancesTableFilterComposer,
      $$InstancesTableOrderingComposer,
      $$InstancesTableAnnotationComposer,
      $$InstancesTableCreateCompanionBuilder,
      $$InstancesTableUpdateCompanionBuilder,
      (
        InstanceLigne,
        BaseReferences<_$AppDatabase, $InstancesTable, InstanceLigne>,
      ),
      InstanceLigne,
      PrefetchHooks Function()
    >;
typedef $$RequetesDocumentsTableCreateCompanionBuilder =
    RequetesDocumentsCompanion Function({
      Value<int> id,
      required String uuid,
      required String nom,
      required String filtre,
      required DateTime dateCreation,
      required DateTime dateMiseAJour,
    });
typedef $$RequetesDocumentsTableUpdateCompanionBuilder =
    RequetesDocumentsCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<String> nom,
      Value<String> filtre,
      Value<DateTime> dateCreation,
      Value<DateTime> dateMiseAJour,
    });

class $$RequetesDocumentsTableFilterComposer
    extends Composer<_$AppDatabase, $RequetesDocumentsTable> {
  $$RequetesDocumentsTableFilterComposer({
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

  ColumnFilters<String> get filtre => $composableBuilder(
    column: $table.filtre,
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
}

class $$RequetesDocumentsTableOrderingComposer
    extends Composer<_$AppDatabase, $RequetesDocumentsTable> {
  $$RequetesDocumentsTableOrderingComposer({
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

  ColumnOrderings<String> get filtre => $composableBuilder(
    column: $table.filtre,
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
}

class $$RequetesDocumentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RequetesDocumentsTable> {
  $$RequetesDocumentsTableAnnotationComposer({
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

  GeneratedColumn<String> get filtre =>
      $composableBuilder(column: $table.filtre, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => column,
  );
}

class $$RequetesDocumentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RequetesDocumentsTable,
          RequeteDocument,
          $$RequetesDocumentsTableFilterComposer,
          $$RequetesDocumentsTableOrderingComposer,
          $$RequetesDocumentsTableAnnotationComposer,
          $$RequetesDocumentsTableCreateCompanionBuilder,
          $$RequetesDocumentsTableUpdateCompanionBuilder,
          (
            RequeteDocument,
            BaseReferences<
              _$AppDatabase,
              $RequetesDocumentsTable,
              RequeteDocument
            >,
          ),
          RequeteDocument,
          PrefetchHooks Function()
        > {
  $$RequetesDocumentsTableTableManager(
    _$AppDatabase db,
    $RequetesDocumentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RequetesDocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RequetesDocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RequetesDocumentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String> filtre = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => RequetesDocumentsCompanion(
                id: id,
                uuid: uuid,
                nom: nom,
                filtre: filtre,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String nom,
                required String filtre,
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => RequetesDocumentsCompanion.insert(
                id: id,
                uuid: uuid,
                nom: nom,
                filtre: filtre,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RequetesDocumentsTable, RequeteDocument>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RequetesDocumentsTable,
                    RequeteDocument
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RequetesDocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RequetesDocumentsTable,
      RequeteDocument,
      $$RequetesDocumentsTableFilterComposer,
      $$RequetesDocumentsTableOrderingComposer,
      $$RequetesDocumentsTableAnnotationComposer,
      $$RequetesDocumentsTableCreateCompanionBuilder,
      $$RequetesDocumentsTableUpdateCompanionBuilder,
      (
        RequeteDocument,
        BaseReferences<_$AppDatabase, $RequetesDocumentsTable, RequeteDocument>,
      ),
      RequeteDocument,
      PrefetchHooks Function()
    >;
typedef $$TraitementMemoPatientTableCreateCompanionBuilder =
    TraitementMemoPatientCompanion Function({
      Value<int> id,
      required String uuid,
      required String traitementUuid,
      required String champPatient,
      Value<bool> actif,
      required DateTime dateCreation,
      required DateTime dateMiseAJour,
    });
typedef $$TraitementMemoPatientTableUpdateCompanionBuilder =
    TraitementMemoPatientCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<String> traitementUuid,
      Value<String> champPatient,
      Value<bool> actif,
      Value<DateTime> dateCreation,
      Value<DateTime> dateMiseAJour,
    });

final class $$TraitementMemoPatientTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TraitementMemoPatientTable,
          MemoPatient
        > {
  $$TraitementMemoPatientTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TraitementsTable _traitementUuidTable(_$AppDatabase db) =>
      db.traitements.createAlias(
        'traitement_memo_patient__traitement_uuid__traitements__uuid',
      );

  $$TraitementsTableProcessedTableManager get traitementUuid {
    final $_column = $_itemColumn<String>('traitement_uuid')!;

    final manager = $$TraitementsTableTableManager(
      $_db,
      $_db.traitements,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_traitementUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TraitementMemoPatientTableFilterComposer
    extends Composer<_$AppDatabase, $TraitementMemoPatientTable> {
  $$TraitementMemoPatientTableFilterComposer({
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

  ColumnFilters<String> get champPatient => $composableBuilder(
    column: $table.champPatient,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get actif => $composableBuilder(
    column: $table.actif,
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

  $$TraitementsTableFilterComposer get traitementUuid {
    final $$TraitementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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
}

class $$TraitementMemoPatientTableOrderingComposer
    extends Composer<_$AppDatabase, $TraitementMemoPatientTable> {
  $$TraitementMemoPatientTableOrderingComposer({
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

  ColumnOrderings<String> get champPatient => $composableBuilder(
    column: $table.champPatient,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get actif => $composableBuilder(
    column: $table.actif,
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

  $$TraitementsTableOrderingComposer get traitementUuid {
    final $$TraitementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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
}

class $$TraitementMemoPatientTableAnnotationComposer
    extends Composer<_$AppDatabase, $TraitementMemoPatientTable> {
  $$TraitementMemoPatientTableAnnotationComposer({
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

  GeneratedColumn<String> get champPatient => $composableBuilder(
    column: $table.champPatient,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get actif =>
      $composableBuilder(column: $table.actif, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => column,
  );

  $$TraitementsTableAnnotationComposer get traitementUuid {
    final $$TraitementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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
}

class $$TraitementMemoPatientTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TraitementMemoPatientTable,
          MemoPatient,
          $$TraitementMemoPatientTableFilterComposer,
          $$TraitementMemoPatientTableOrderingComposer,
          $$TraitementMemoPatientTableAnnotationComposer,
          $$TraitementMemoPatientTableCreateCompanionBuilder,
          $$TraitementMemoPatientTableUpdateCompanionBuilder,
          (MemoPatient, $$TraitementMemoPatientTableReferences),
          MemoPatient,
          PrefetchHooks Function({bool traitementUuid})
        > {
  $$TraitementMemoPatientTableTableManager(
    _$AppDatabase db,
    $TraitementMemoPatientTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TraitementMemoPatientTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$TraitementMemoPatientTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$TraitementMemoPatientTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> traitementUuid = const Value.absent(),
                Value<String> champPatient = const Value.absent(),
                Value<bool> actif = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => TraitementMemoPatientCompanion(
                id: id,
                uuid: uuid,
                traitementUuid: traitementUuid,
                champPatient: champPatient,
                actif: actif,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String traitementUuid,
                required String champPatient,
                Value<bool> actif = const Value.absent(),
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => TraitementMemoPatientCompanion.insert(
                id: id,
                uuid: uuid,
                traitementUuid: traitementUuid,
                champPatient: champPatient,
                actif: actif,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TraitementMemoPatientTable, MemoPatient>(table),
                  $$TraitementMemoPatientTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({traitementUuid = false}) {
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
                    if (traitementUuid) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.traitementUuid,
                        referencedTable: $$TraitementMemoPatientTableReferences
                            ._traitementUuidTable(db),
                        referencedColumn: $$TraitementMemoPatientTableReferences
                            ._traitementUuidTable(db)
                            .uuid,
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

typedef $$TraitementMemoPatientTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TraitementMemoPatientTable,
      MemoPatient,
      $$TraitementMemoPatientTableFilterComposer,
      $$TraitementMemoPatientTableOrderingComposer,
      $$TraitementMemoPatientTableAnnotationComposer,
      $$TraitementMemoPatientTableCreateCompanionBuilder,
      $$TraitementMemoPatientTableUpdateCompanionBuilder,
      (MemoPatient, $$TraitementMemoPatientTableReferences),
      MemoPatient,
      PrefetchHooks Function({bool traitementUuid})
    >;
typedef $$SuiviNotesTableCreateCompanionBuilder = SuiviNotesCompanion Function({
  Value<int> id,
  required String uuid,
  required String traitementUuid,
  required DateTime dateNote,
  Value<String?> texte,
  Value<String?> photoId,
  required DateTime dateCreation,
  required DateTime dateMiseAJour,
});
typedef $$SuiviNotesTableUpdateCompanionBuilder = SuiviNotesCompanion Function({
  Value<int> id,
  Value<String> uuid,
  Value<String> traitementUuid,
  Value<DateTime> dateNote,
  Value<String?> texte,
  Value<String?> photoId,
  Value<DateTime> dateCreation,
  Value<DateTime> dateMiseAJour,
});

final class $$SuiviNotesTableReferences
    extends BaseReferences<_$AppDatabase, $SuiviNotesTable, SuiviNote> {
  $$SuiviNotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TraitementsTable _traitementUuidTable(_$AppDatabase db) => db
      .traitements
      .createAlias('suivi_notes__traitement_uuid__traitements__uuid');

  $$TraitementsTableProcessedTableManager get traitementUuid {
    final $_column = $_itemColumn<String>('traitement_uuid')!;

    final manager = $$TraitementsTableTableManager(
      $_db,
      $_db.traitements,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_traitementUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SuiviNotesTableFilterComposer
    extends Composer<_$AppDatabase, $SuiviNotesTable> {
  $$SuiviNotesTableFilterComposer({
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

  ColumnFilters<DateTime> get dateNote => $composableBuilder(
    column: $table.dateNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get texte => $composableBuilder(
    column: $table.texte,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoId => $composableBuilder(
    column: $table.photoId,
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

  $$TraitementsTableFilterComposer get traitementUuid {
    final $$TraitementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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
}

class $$SuiviNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $SuiviNotesTable> {
  $$SuiviNotesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get dateNote => $composableBuilder(
    column: $table.dateNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get texte => $composableBuilder(
    column: $table.texte,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoId => $composableBuilder(
    column: $table.photoId,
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

  $$TraitementsTableOrderingComposer get traitementUuid {
    final $$TraitementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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
}

class $$SuiviNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SuiviNotesTable> {
  $$SuiviNotesTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get dateNote =>
      $composableBuilder(column: $table.dateNote, builder: (column) => column);

  GeneratedColumn<String> get texte =>
      $composableBuilder(column: $table.texte, builder: (column) => column);

  GeneratedColumn<String> get photoId =>
      $composableBuilder(column: $table.photoId, builder: (column) => column);

  GeneratedColumn<DateTime> get dateCreation => $composableBuilder(
    column: $table.dateCreation,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateMiseAJour => $composableBuilder(
    column: $table.dateMiseAJour,
    builder: (column) => column,
  );

  $$TraitementsTableAnnotationComposer get traitementUuid {
    final $$TraitementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.traitementUuid,
      referencedTable: $db.traitements,
      getReferencedColumn: (t) => t.uuid,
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
}

class $$SuiviNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SuiviNotesTable,
          SuiviNote,
          $$SuiviNotesTableFilterComposer,
          $$SuiviNotesTableOrderingComposer,
          $$SuiviNotesTableAnnotationComposer,
          $$SuiviNotesTableCreateCompanionBuilder,
          $$SuiviNotesTableUpdateCompanionBuilder,
          (SuiviNote, $$SuiviNotesTableReferences),
          SuiviNote,
          PrefetchHooks Function({bool traitementUuid})
        > {
  $$SuiviNotesTableTableManager(_$AppDatabase db, $SuiviNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SuiviNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SuiviNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SuiviNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> traitementUuid = const Value.absent(),
                Value<DateTime> dateNote = const Value.absent(),
                Value<String?> texte = const Value.absent(),
                Value<String?> photoId = const Value.absent(),
                Value<DateTime> dateCreation = const Value.absent(),
                Value<DateTime> dateMiseAJour = const Value.absent(),
              }) => SuiviNotesCompanion(
                id: id,
                uuid: uuid,
                traitementUuid: traitementUuid,
                dateNote: dateNote,
                texte: texte,
                photoId: photoId,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String traitementUuid,
                required DateTime dateNote,
                Value<String?> texte = const Value.absent(),
                Value<String?> photoId = const Value.absent(),
                required DateTime dateCreation,
                required DateTime dateMiseAJour,
              }) => SuiviNotesCompanion.insert(
                id: id,
                uuid: uuid,
                traitementUuid: traitementUuid,
                dateNote: dateNote,
                texte: texte,
                photoId: photoId,
                dateCreation: dateCreation,
                dateMiseAJour: dateMiseAJour,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SuiviNotesTable, SuiviNote>(table),
                  $$SuiviNotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({traitementUuid = false}) {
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
                    if (traitementUuid) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.traitementUuid,
                        referencedTable: $$SuiviNotesTableReferences
                            ._traitementUuidTable(db),
                        referencedColumn: $$SuiviNotesTableReferences
                            ._traitementUuidTable(db)
                            .uuid,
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

typedef $$SuiviNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SuiviNotesTable,
      SuiviNote,
      $$SuiviNotesTableFilterComposer,
      $$SuiviNotesTableOrderingComposer,
      $$SuiviNotesTableAnnotationComposer,
      $$SuiviNotesTableCreateCompanionBuilder,
      $$SuiviNotesTableUpdateCompanionBuilder,
      (SuiviNote, $$SuiviNotesTableReferences),
      SuiviNote,
      PrefetchHooks Function({bool traitementUuid})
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
  $$TemplatesTableTableManager get templates =>
      $$TemplatesTableTableManager(_db, _db.templates);
  $$ScoresTableTableManager get scores =>
      $$ScoresTableTableManager(_db, _db.scores);
  $$FondsBodyChartTableTableManager get fondsBodyChart =>
      $$FondsBodyChartTableTableManager(_db, _db.fondsBodyChart);
  $$TraitementChampsBilanTableTableManager get traitementChampsBilan =>
      $$TraitementChampsBilanTableTableManager(_db, _db.traitementChampsBilan);
  $$BilansTableTableManager get bilans =>
      $$BilansTableTableManager(_db, _db.bilans);
  $$BilanValeursTableTableManager get bilanValeurs =>
      $$BilanValeursTableTableManager(_db, _db.bilanValeurs);
  $$SessionsSuiviTableTableManager get sessionsSuivi =>
      $$SessionsSuiviTableTableManager(_db, _db.sessionsSuivi);
  $$SuiviValeursTableTableManager get suiviValeurs =>
      $$SuiviValeursTableTableManager(_db, _db.suiviValeurs);
  $$BilanTagsTableTableManager get bilanTags =>
      $$BilanTagsTableTableManager(_db, _db.bilanTags);
  $$BilanTagLiensTableTableManager get bilanTagLiens =>
      $$BilanTagLiensTableTableManager(_db, _db.bilanTagLiens);
  $$PassSauvegardesTableTableManager get passSauvegardes =>
      $$PassSauvegardesTableTableManager(_db, _db.passSauvegardes);
  $$InstancesTableTableManager get instances =>
      $$InstancesTableTableManager(_db, _db.instances);
  $$RequetesDocumentsTableTableManager get requetesDocuments =>
      $$RequetesDocumentsTableTableManager(_db, _db.requetesDocuments);
  $$TraitementMemoPatientTableTableManager get traitementMemoPatient =>
      $$TraitementMemoPatientTableTableManager(_db, _db.traitementMemoPatient);
  $$SuiviNotesTableTableManager get suiviNotes =>
      $$SuiviNotesTableTableManager(_db, _db.suiviNotes);
}
