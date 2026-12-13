// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AnggotaTable extends Anggota with TableInfo<$AnggotaTable, AnggotaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnggotaTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _warnaMeta = const VerificationMeta('warna');
  @override
  late final GeneratedColumn<int> warna = GeneratedColumn<int>(
    'warna',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urutanMeta = const VerificationMeta('urutan');
  @override
  late final GeneratedColumn<int> urutan = GeneratedColumn<int>(
    'urutan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sejakMeta = const VerificationMeta('sejak');
  @override
  late final GeneratedColumn<String> sejak = GeneratedColumn<String>(
    'sejak',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dibuatPadaMeta = const VerificationMeta(
    'dibuatPada',
  );
  @override
  late final GeneratedColumn<DateTime> dibuatPada = GeneratedColumn<DateTime>(
    'dibuat_pada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
    'avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _akunMeta = const VerificationMeta('akun');
  @override
  late final GeneratedColumn<String> akun = GeneratedColumn<String>(
    'akun',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nomorWaMeta = const VerificationMeta(
    'nomorWa',
  );
  @override
  late final GeneratedColumn<String> nomorWa = GeneratedColumn<String>(
    'nomor_wa',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bagianMeta = const VerificationMeta('bagian');
  @override
  late final GeneratedColumn<int> bagian = GeneratedColumn<int>(
    'bagian',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _keluarMeta = const VerificationMeta('keluar');
  @override
  late final GeneratedColumn<String> keluar = GeneratedColumn<String>(
    'keluar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nama,
    warna,
    urutan,
    sejak,
    dibuatPada,
    avatar,
    akun,
    nomorWa,
    bagian,
    keluar,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'anggota';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnggotaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('warna')) {
      context.handle(
        _warnaMeta,
        warna.isAcceptableOrUnknown(data['warna']!, _warnaMeta),
      );
    } else if (isInserting) {
      context.missing(_warnaMeta);
    }
    if (data.containsKey('urutan')) {
      context.handle(
        _urutanMeta,
        urutan.isAcceptableOrUnknown(data['urutan']!, _urutanMeta),
      );
    }
    if (data.containsKey('sejak')) {
      context.handle(
        _sejakMeta,
        sejak.isAcceptableOrUnknown(data['sejak']!, _sejakMeta),
      );
    } else if (isInserting) {
      context.missing(_sejakMeta);
    }
    if (data.containsKey('dibuat_pada')) {
      context.handle(
        _dibuatPadaMeta,
        dibuatPada.isAcceptableOrUnknown(data['dibuat_pada']!, _dibuatPadaMeta),
      );
    }
    if (data.containsKey('avatar')) {
      context.handle(
        _avatarMeta,
        avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta),
      );
    }
    if (data.containsKey('akun')) {
      context.handle(
        _akunMeta,
        akun.isAcceptableOrUnknown(data['akun']!, _akunMeta),
      );
    }
    if (data.containsKey('nomor_wa')) {
      context.handle(
        _nomorWaMeta,
        nomorWa.isAcceptableOrUnknown(data['nomor_wa']!, _nomorWaMeta),
      );
    }
    if (data.containsKey('bagian')) {
      context.handle(
        _bagianMeta,
        bagian.isAcceptableOrUnknown(data['bagian']!, _bagianMeta),
      );
    }
    if (data.containsKey('keluar')) {
      context.handle(
        _keluarMeta,
        keluar.isAcceptableOrUnknown(data['keluar']!, _keluarMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnggotaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnggotaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      warna: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}warna'],
      )!,
      urutan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urutan'],
      )!,
      sejak: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sejak'],
      )!,
      dibuatPada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}dibuat_pada'],
      )!,
      avatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar'],
      ),
      akun: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}akun'],
      ),
      nomorWa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nomor_wa'],
      ),
      bagian: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bagian'],
      )!,
      keluar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keluar'],
      ),
    );
  }

  @override
  $AnggotaTable createAlias(String alias) {
    return $AnggotaTable(attachedDatabase, alias);
  }
}

class AnggotaData extends DataClass implements Insertable<AnggotaData> {
  final int id;
  final String nama;

  /// Warna avatar dalam format angka ARGB, misalnya 0xFFFFD6E8.
  final int warna;
  final int urutan;

  /// Periode pertama anggota ini wajib bayar (kunci periode, lihat periode.dart).
  /// Dipakai supaya anggota baru tidak memutus streak periode sebelumnya.
  final String sejak;
  final DateTime dibuatPada;

  /// Kode avatar rakitan (lihat avatar.dart), null = pakai huruf depan nama.
  final String? avatar;

  /// Id akun anggota di Firebase kalau dia sudah gabung lewat aplikasi.
  final String? akun;

  /// Nomor WhatsApp anggota (opsional), supaya tagihan langsung ke chat dia.
  final String? nomorWa;

  /// Ikut arisan berapa nomor, dalam satuan setengah: 1 = setengah (patungan
  /// berdua), 2 = satu nomor (biasa), 4 = dobel. Iurannya ikut dikali.
  final int bagian;

  /// Periode pertama anggota ini TIDAK wajib bayar lagi karena sudah keluar
  /// dari grup (kunci periode). Null = masih aktif. Riwayatnya tetap disimpan.
  final String? keluar;
  const AnggotaData({
    required this.id,
    required this.nama,
    required this.warna,
    required this.urutan,
    required this.sejak,
    required this.dibuatPada,
    this.avatar,
    this.akun,
    this.nomorWa,
    required this.bagian,
    this.keluar,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nama'] = Variable<String>(nama);
    map['warna'] = Variable<int>(warna);
    map['urutan'] = Variable<int>(urutan);
    map['sejak'] = Variable<String>(sejak);
    map['dibuat_pada'] = Variable<DateTime>(dibuatPada);
    if (!nullToAbsent || avatar != null) {
      map['avatar'] = Variable<String>(avatar);
    }
    if (!nullToAbsent || akun != null) {
      map['akun'] = Variable<String>(akun);
    }
    if (!nullToAbsent || nomorWa != null) {
      map['nomor_wa'] = Variable<String>(nomorWa);
    }
    map['bagian'] = Variable<int>(bagian);
    if (!nullToAbsent || keluar != null) {
      map['keluar'] = Variable<String>(keluar);
    }
    return map;
  }

  AnggotaCompanion toCompanion(bool nullToAbsent) {
    return AnggotaCompanion(
      id: Value(id),
      nama: Value(nama),
      warna: Value(warna),
      urutan: Value(urutan),
      sejak: Value(sejak),
      dibuatPada: Value(dibuatPada),
      avatar: avatar == null && nullToAbsent
          ? const Value.absent()
          : Value(avatar),
      akun: akun == null && nullToAbsent ? const Value.absent() : Value(akun),
      nomorWa: nomorWa == null && nullToAbsent
          ? const Value.absent()
          : Value(nomorWa),
      bagian: Value(bagian),
      keluar: keluar == null && nullToAbsent
          ? const Value.absent()
          : Value(keluar),
    );
  }

  factory AnggotaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnggotaData(
      id: serializer.fromJson<int>(json['id']),
      nama: serializer.fromJson<String>(json['nama']),
      warna: serializer.fromJson<int>(json['warna']),
      urutan: serializer.fromJson<int>(json['urutan']),
      sejak: serializer.fromJson<String>(json['sejak']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      avatar: serializer.fromJson<String?>(json['avatar']),
      akun: serializer.fromJson<String?>(json['akun']),
      nomorWa: serializer.fromJson<String?>(json['nomorWa']),
      bagian: serializer.fromJson<int>(json['bagian']),
      keluar: serializer.fromJson<String?>(json['keluar']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nama': serializer.toJson<String>(nama),
      'warna': serializer.toJson<int>(warna),
      'urutan': serializer.toJson<int>(urutan),
      'sejak': serializer.toJson<String>(sejak),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'avatar': serializer.toJson<String?>(avatar),
      'akun': serializer.toJson<String?>(akun),
      'nomorWa': serializer.toJson<String?>(nomorWa),
      'bagian': serializer.toJson<int>(bagian),
      'keluar': serializer.toJson<String?>(keluar),
    };
  }

  AnggotaData copyWith({
    int? id,
    String? nama,
    int? warna,
    int? urutan,
    String? sejak,
    DateTime? dibuatPada,
    Value<String?> avatar = const Value.absent(),
    Value<String?> akun = const Value.absent(),
    Value<String?> nomorWa = const Value.absent(),
    int? bagian,
    Value<String?> keluar = const Value.absent(),
  }) => AnggotaData(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    warna: warna ?? this.warna,
    urutan: urutan ?? this.urutan,
    sejak: sejak ?? this.sejak,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    avatar: avatar.present ? avatar.value : this.avatar,
    akun: akun.present ? akun.value : this.akun,
    nomorWa: nomorWa.present ? nomorWa.value : this.nomorWa,
    bagian: bagian ?? this.bagian,
    keluar: keluar.present ? keluar.value : this.keluar,
  );
  AnggotaData copyWithCompanion(AnggotaCompanion data) {
    return AnggotaData(
      id: data.id.present ? data.id.value : this.id,
      nama: data.nama.present ? data.nama.value : this.nama,
      warna: data.warna.present ? data.warna.value : this.warna,
      urutan: data.urutan.present ? data.urutan.value : this.urutan,
      sejak: data.sejak.present ? data.sejak.value : this.sejak,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      akun: data.akun.present ? data.akun.value : this.akun,
      nomorWa: data.nomorWa.present ? data.nomorWa.value : this.nomorWa,
      bagian: data.bagian.present ? data.bagian.value : this.bagian,
      keluar: data.keluar.present ? data.keluar.value : this.keluar,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnggotaData(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('warna: $warna, ')
          ..write('urutan: $urutan, ')
          ..write('sejak: $sejak, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('avatar: $avatar, ')
          ..write('akun: $akun, ')
          ..write('nomorWa: $nomorWa, ')
          ..write('bagian: $bagian, ')
          ..write('keluar: $keluar')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nama,
    warna,
    urutan,
    sejak,
    dibuatPada,
    avatar,
    akun,
    nomorWa,
    bagian,
    keluar,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnggotaData &&
          other.id == this.id &&
          other.nama == this.nama &&
          other.warna == this.warna &&
          other.urutan == this.urutan &&
          other.sejak == this.sejak &&
          other.dibuatPada == this.dibuatPada &&
          other.avatar == this.avatar &&
          other.akun == this.akun &&
          other.nomorWa == this.nomorWa &&
          other.bagian == this.bagian &&
          other.keluar == this.keluar);
}

class AnggotaCompanion extends UpdateCompanion<AnggotaData> {
  final Value<int> id;
  final Value<String> nama;
  final Value<int> warna;
  final Value<int> urutan;
  final Value<String> sejak;
  final Value<DateTime> dibuatPada;
  final Value<String?> avatar;
  final Value<String?> akun;
  final Value<String?> nomorWa;
  final Value<int> bagian;
  final Value<String?> keluar;
  const AnggotaCompanion({
    this.id = const Value.absent(),
    this.nama = const Value.absent(),
    this.warna = const Value.absent(),
    this.urutan = const Value.absent(),
    this.sejak = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.avatar = const Value.absent(),
    this.akun = const Value.absent(),
    this.nomorWa = const Value.absent(),
    this.bagian = const Value.absent(),
    this.keluar = const Value.absent(),
  });
  AnggotaCompanion.insert({
    this.id = const Value.absent(),
    required String nama,
    required int warna,
    this.urutan = const Value.absent(),
    required String sejak,
    this.dibuatPada = const Value.absent(),
    this.avatar = const Value.absent(),
    this.akun = const Value.absent(),
    this.nomorWa = const Value.absent(),
    this.bagian = const Value.absent(),
    this.keluar = const Value.absent(),
  }) : nama = Value(nama),
       warna = Value(warna),
       sejak = Value(sejak);
  static Insertable<AnggotaData> custom({
    Expression<int>? id,
    Expression<String>? nama,
    Expression<int>? warna,
    Expression<int>? urutan,
    Expression<String>? sejak,
    Expression<DateTime>? dibuatPada,
    Expression<String>? avatar,
    Expression<String>? akun,
    Expression<String>? nomorWa,
    Expression<int>? bagian,
    Expression<String>? keluar,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nama != null) 'nama': nama,
      if (warna != null) 'warna': warna,
      if (urutan != null) 'urutan': urutan,
      if (sejak != null) 'sejak': sejak,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (avatar != null) 'avatar': avatar,
      if (akun != null) 'akun': akun,
      if (nomorWa != null) 'nomor_wa': nomorWa,
      if (bagian != null) 'bagian': bagian,
      if (keluar != null) 'keluar': keluar,
    });
  }

  AnggotaCompanion copyWith({
    Value<int>? id,
    Value<String>? nama,
    Value<int>? warna,
    Value<int>? urutan,
    Value<String>? sejak,
    Value<DateTime>? dibuatPada,
    Value<String?>? avatar,
    Value<String?>? akun,
    Value<String?>? nomorWa,
    Value<int>? bagian,
    Value<String?>? keluar,
  }) {
    return AnggotaCompanion(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      warna: warna ?? this.warna,
      urutan: urutan ?? this.urutan,
      sejak: sejak ?? this.sejak,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      avatar: avatar ?? this.avatar,
      akun: akun ?? this.akun,
      nomorWa: nomorWa ?? this.nomorWa,
      bagian: bagian ?? this.bagian,
      keluar: keluar ?? this.keluar,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (warna.present) {
      map['warna'] = Variable<int>(warna.value);
    }
    if (urutan.present) {
      map['urutan'] = Variable<int>(urutan.value);
    }
    if (sejak.present) {
      map['sejak'] = Variable<String>(sejak.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<DateTime>(dibuatPada.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    if (akun.present) {
      map['akun'] = Variable<String>(akun.value);
    }
    if (nomorWa.present) {
      map['nomor_wa'] = Variable<String>(nomorWa.value);
    }
    if (bagian.present) {
      map['bagian'] = Variable<int>(bagian.value);
    }
    if (keluar.present) {
      map['keluar'] = Variable<String>(keluar.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnggotaCompanion(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('warna: $warna, ')
          ..write('urutan: $urutan, ')
          ..write('sejak: $sejak, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('avatar: $avatar, ')
          ..write('akun: $akun, ')
          ..write('nomorWa: $nomorWa, ')
          ..write('bagian: $bagian, ')
          ..write('keluar: $keluar')
          ..write(')'))
        .toString();
  }
}

class $TransaksiTable extends Transaksi
    with TableInfo<$TransaksiTable, TransaksiData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransaksiTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<JenisTransaksi, int> jenis =
      GeneratedColumn<int>(
        'jenis',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<JenisTransaksi>($TransaksiTable.$converterjenis);
  static const VerificationMeta _nominalMeta = const VerificationMeta(
    'nominal',
  );
  @override
  late final GeneratedColumn<int> nominal = GeneratedColumn<int>(
    'nominal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<DateTime> tanggal = GeneratedColumn<DateTime>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anggotaIdMeta = const VerificationMeta(
    'anggotaId',
  );
  @override
  late final GeneratedColumn<int> anggotaId = GeneratedColumn<int>(
    'anggota_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES anggota (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _periodeMeta = const VerificationMeta(
    'periode',
  );
  @override
  late final GeneratedColumn<String> periode = GeneratedColumn<String>(
    'periode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dibuatPadaMeta = const VerificationMeta(
    'dibuatPada',
  );
  @override
  late final GeneratedColumn<DateTime> dibuatPada = GeneratedColumn<DateTime>(
    'dibuat_pada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    jenis,
    nominal,
    catatan,
    tanggal,
    anggotaId,
    periode,
    dibuatPada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaksi';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransaksiData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nominal')) {
      context.handle(
        _nominalMeta,
        nominal.isAcceptableOrUnknown(data['nominal']!, _nominalMeta),
      );
    } else if (isInserting) {
      context.missing(_nominalMeta);
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    if (data.containsKey('anggota_id')) {
      context.handle(
        _anggotaIdMeta,
        anggotaId.isAcceptableOrUnknown(data['anggota_id']!, _anggotaIdMeta),
      );
    }
    if (data.containsKey('periode')) {
      context.handle(
        _periodeMeta,
        periode.isAcceptableOrUnknown(data['periode']!, _periodeMeta),
      );
    }
    if (data.containsKey('dibuat_pada')) {
      context.handle(
        _dibuatPadaMeta,
        dibuatPada.isAcceptableOrUnknown(data['dibuat_pada']!, _dibuatPadaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransaksiData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransaksiData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      jenis: $TransaksiTable.$converterjenis.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}jenis'],
        )!,
      ),
      nominal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nominal'],
      )!,
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tanggal'],
      )!,
      anggotaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anggota_id'],
      ),
      periode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}periode'],
      ),
      dibuatPada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}dibuat_pada'],
      )!,
    );
  }

  @override
  $TransaksiTable createAlias(String alias) {
    return $TransaksiTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<JenisTransaksi, int, int> $converterjenis =
      const EnumIndexConverter<JenisTransaksi>(JenisTransaksi.values);
}

class TransaksiData extends DataClass implements Insertable<TransaksiData> {
  final int id;
  final JenisTransaksi jenis;

  /// Nominal dalam Rupiah (bilangan bulat, tanpa sen).
  final int nominal;
  final String catatan;
  final DateTime tanggal;

  /// Diisi kalau transaksi ini iuran dari seorang anggota.
  /// Kalau anggota dihapus, iurannya tetap tercatat sebagai pemasukan biasa.
  final int? anggotaId;

  /// Periode iuran yang dibayar, misalnya "2026-12-07" (mingguan) atau "2026-12" (bulanan).
  final String? periode;
  final DateTime dibuatPada;
  const TransaksiData({
    required this.id,
    required this.jenis,
    required this.nominal,
    required this.catatan,
    required this.tanggal,
    this.anggotaId,
    this.periode,
    required this.dibuatPada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['jenis'] = Variable<int>(
        $TransaksiTable.$converterjenis.toSql(jenis),
      );
    }
    map['nominal'] = Variable<int>(nominal);
    map['catatan'] = Variable<String>(catatan);
    map['tanggal'] = Variable<DateTime>(tanggal);
    if (!nullToAbsent || anggotaId != null) {
      map['anggota_id'] = Variable<int>(anggotaId);
    }
    if (!nullToAbsent || periode != null) {
      map['periode'] = Variable<String>(periode);
    }
    map['dibuat_pada'] = Variable<DateTime>(dibuatPada);
    return map;
  }

  TransaksiCompanion toCompanion(bool nullToAbsent) {
    return TransaksiCompanion(
      id: Value(id),
      jenis: Value(jenis),
      nominal: Value(nominal),
      catatan: Value(catatan),
      tanggal: Value(tanggal),
      anggotaId: anggotaId == null && nullToAbsent
          ? const Value.absent()
          : Value(anggotaId),
      periode: periode == null && nullToAbsent
          ? const Value.absent()
          : Value(periode),
      dibuatPada: Value(dibuatPada),
    );
  }

  factory TransaksiData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransaksiData(
      id: serializer.fromJson<int>(json['id']),
      jenis: $TransaksiTable.$converterjenis.fromJson(
        serializer.fromJson<int>(json['jenis']),
      ),
      nominal: serializer.fromJson<int>(json['nominal']),
      catatan: serializer.fromJson<String>(json['catatan']),
      tanggal: serializer.fromJson<DateTime>(json['tanggal']),
      anggotaId: serializer.fromJson<int?>(json['anggotaId']),
      periode: serializer.fromJson<String?>(json['periode']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'jenis': serializer.toJson<int>(
        $TransaksiTable.$converterjenis.toJson(jenis),
      ),
      'nominal': serializer.toJson<int>(nominal),
      'catatan': serializer.toJson<String>(catatan),
      'tanggal': serializer.toJson<DateTime>(tanggal),
      'anggotaId': serializer.toJson<int?>(anggotaId),
      'periode': serializer.toJson<String?>(periode),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
    };
  }

  TransaksiData copyWith({
    int? id,
    JenisTransaksi? jenis,
    int? nominal,
    String? catatan,
    DateTime? tanggal,
    Value<int?> anggotaId = const Value.absent(),
    Value<String?> periode = const Value.absent(),
    DateTime? dibuatPada,
  }) => TransaksiData(
    id: id ?? this.id,
    jenis: jenis ?? this.jenis,
    nominal: nominal ?? this.nominal,
    catatan: catatan ?? this.catatan,
    tanggal: tanggal ?? this.tanggal,
    anggotaId: anggotaId.present ? anggotaId.value : this.anggotaId,
    periode: periode.present ? periode.value : this.periode,
    dibuatPada: dibuatPada ?? this.dibuatPada,
  );
  TransaksiData copyWithCompanion(TransaksiCompanion data) {
    return TransaksiData(
      id: data.id.present ? data.id.value : this.id,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      nominal: data.nominal.present ? data.nominal.value : this.nominal,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      anggotaId: data.anggotaId.present ? data.anggotaId.value : this.anggotaId,
      periode: data.periode.present ? data.periode.value : this.periode,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransaksiData(')
          ..write('id: $id, ')
          ..write('jenis: $jenis, ')
          ..write('nominal: $nominal, ')
          ..write('catatan: $catatan, ')
          ..write('tanggal: $tanggal, ')
          ..write('anggotaId: $anggotaId, ')
          ..write('periode: $periode, ')
          ..write('dibuatPada: $dibuatPada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    jenis,
    nominal,
    catatan,
    tanggal,
    anggotaId,
    periode,
    dibuatPada,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransaksiData &&
          other.id == this.id &&
          other.jenis == this.jenis &&
          other.nominal == this.nominal &&
          other.catatan == this.catatan &&
          other.tanggal == this.tanggal &&
          other.anggotaId == this.anggotaId &&
          other.periode == this.periode &&
          other.dibuatPada == this.dibuatPada);
}

class TransaksiCompanion extends UpdateCompanion<TransaksiData> {
  final Value<int> id;
  final Value<JenisTransaksi> jenis;
  final Value<int> nominal;
  final Value<String> catatan;
  final Value<DateTime> tanggal;
  final Value<int?> anggotaId;
  final Value<String?> periode;
  final Value<DateTime> dibuatPada;
  const TransaksiCompanion({
    this.id = const Value.absent(),
    this.jenis = const Value.absent(),
    this.nominal = const Value.absent(),
    this.catatan = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.anggotaId = const Value.absent(),
    this.periode = const Value.absent(),
    this.dibuatPada = const Value.absent(),
  });
  TransaksiCompanion.insert({
    this.id = const Value.absent(),
    required JenisTransaksi jenis,
    required int nominal,
    this.catatan = const Value.absent(),
    required DateTime tanggal,
    this.anggotaId = const Value.absent(),
    this.periode = const Value.absent(),
    this.dibuatPada = const Value.absent(),
  }) : jenis = Value(jenis),
       nominal = Value(nominal),
       tanggal = Value(tanggal);
  static Insertable<TransaksiData> custom({
    Expression<int>? id,
    Expression<int>? jenis,
    Expression<int>? nominal,
    Expression<String>? catatan,
    Expression<DateTime>? tanggal,
    Expression<int>? anggotaId,
    Expression<String>? periode,
    Expression<DateTime>? dibuatPada,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (jenis != null) 'jenis': jenis,
      if (nominal != null) 'nominal': nominal,
      if (catatan != null) 'catatan': catatan,
      if (tanggal != null) 'tanggal': tanggal,
      if (anggotaId != null) 'anggota_id': anggotaId,
      if (periode != null) 'periode': periode,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
    });
  }

  TransaksiCompanion copyWith({
    Value<int>? id,
    Value<JenisTransaksi>? jenis,
    Value<int>? nominal,
    Value<String>? catatan,
    Value<DateTime>? tanggal,
    Value<int?>? anggotaId,
    Value<String?>? periode,
    Value<DateTime>? dibuatPada,
  }) {
    return TransaksiCompanion(
      id: id ?? this.id,
      jenis: jenis ?? this.jenis,
      nominal: nominal ?? this.nominal,
      catatan: catatan ?? this.catatan,
      tanggal: tanggal ?? this.tanggal,
      anggotaId: anggotaId ?? this.anggotaId,
      periode: periode ?? this.periode,
      dibuatPada: dibuatPada ?? this.dibuatPada,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (jenis.present) {
      map['jenis'] = Variable<int>(
        $TransaksiTable.$converterjenis.toSql(jenis.value),
      );
    }
    if (nominal.present) {
      map['nominal'] = Variable<int>(nominal.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<DateTime>(tanggal.value);
    }
    if (anggotaId.present) {
      map['anggota_id'] = Variable<int>(anggotaId.value);
    }
    if (periode.present) {
      map['periode'] = Variable<String>(periode.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<DateTime>(dibuatPada.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransaksiCompanion(')
          ..write('id: $id, ')
          ..write('jenis: $jenis, ')
          ..write('nominal: $nominal, ')
          ..write('catatan: $catatan, ')
          ..write('tanggal: $tanggal, ')
          ..write('anggotaId: $anggotaId, ')
          ..write('periode: $periode, ')
          ..write('dibuatPada: $dibuatPada')
          ..write(')'))
        .toString();
  }
}

class $UndianTable extends Undian with TableInfo<$UndianTable, UndianData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UndianTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _anggotaIdMeta = const VerificationMeta(
    'anggotaId',
  );
  @override
  late final GeneratedColumn<int> anggotaId = GeneratedColumn<int>(
    'anggota_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES anggota (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _putaranMeta = const VerificationMeta(
    'putaran',
  );
  @override
  late final GeneratedColumn<int> putaran = GeneratedColumn<int>(
    'putaran',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nominalMeta = const VerificationMeta(
    'nominal',
  );
  @override
  late final GeneratedColumn<int> nominal = GeneratedColumn<int>(
    'nominal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<DateTime> tanggal = GeneratedColumn<DateTime>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    anggotaId,
    putaran,
    nominal,
    tanggal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'undian';
  @override
  VerificationContext validateIntegrity(
    Insertable<UndianData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('anggota_id')) {
      context.handle(
        _anggotaIdMeta,
        anggotaId.isAcceptableOrUnknown(data['anggota_id']!, _anggotaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_anggotaIdMeta);
    }
    if (data.containsKey('putaran')) {
      context.handle(
        _putaranMeta,
        putaran.isAcceptableOrUnknown(data['putaran']!, _putaranMeta),
      );
    } else if (isInserting) {
      context.missing(_putaranMeta);
    }
    if (data.containsKey('nominal')) {
      context.handle(
        _nominalMeta,
        nominal.isAcceptableOrUnknown(data['nominal']!, _nominalMeta),
      );
    } else if (isInserting) {
      context.missing(_nominalMeta);
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UndianData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UndianData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      anggotaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anggota_id'],
      )!,
      putaran: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}putaran'],
      )!,
      nominal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nominal'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tanggal'],
      )!,
    );
  }

  @override
  $UndianTable createAlias(String alias) {
    return $UndianTable(attachedDatabase, alias);
  }
}

class UndianData extends DataClass implements Insertable<UndianData> {
  final int id;

  /// Kalau anggota dihapus, riwayat undiannya ikut terhapus.
  final int anggotaId;

  /// Putaran ke berapa (1, 2, ...). Satu putaran selesai kalau semua anggota sudah menang.
  final int putaran;

  /// Uang yang diterima pemenang (iuran x jumlah peserta saat dikocok).
  final int nominal;
  final DateTime tanggal;
  const UndianData({
    required this.id,
    required this.anggotaId,
    required this.putaran,
    required this.nominal,
    required this.tanggal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['anggota_id'] = Variable<int>(anggotaId);
    map['putaran'] = Variable<int>(putaran);
    map['nominal'] = Variable<int>(nominal);
    map['tanggal'] = Variable<DateTime>(tanggal);
    return map;
  }

  UndianCompanion toCompanion(bool nullToAbsent) {
    return UndianCompanion(
      id: Value(id),
      anggotaId: Value(anggotaId),
      putaran: Value(putaran),
      nominal: Value(nominal),
      tanggal: Value(tanggal),
    );
  }

  factory UndianData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UndianData(
      id: serializer.fromJson<int>(json['id']),
      anggotaId: serializer.fromJson<int>(json['anggotaId']),
      putaran: serializer.fromJson<int>(json['putaran']),
      nominal: serializer.fromJson<int>(json['nominal']),
      tanggal: serializer.fromJson<DateTime>(json['tanggal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'anggotaId': serializer.toJson<int>(anggotaId),
      'putaran': serializer.toJson<int>(putaran),
      'nominal': serializer.toJson<int>(nominal),
      'tanggal': serializer.toJson<DateTime>(tanggal),
    };
  }

  UndianData copyWith({
    int? id,
    int? anggotaId,
    int? putaran,
    int? nominal,
    DateTime? tanggal,
  }) => UndianData(
    id: id ?? this.id,
    anggotaId: anggotaId ?? this.anggotaId,
    putaran: putaran ?? this.putaran,
    nominal: nominal ?? this.nominal,
    tanggal: tanggal ?? this.tanggal,
  );
  UndianData copyWithCompanion(UndianCompanion data) {
    return UndianData(
      id: data.id.present ? data.id.value : this.id,
      anggotaId: data.anggotaId.present ? data.anggotaId.value : this.anggotaId,
      putaran: data.putaran.present ? data.putaran.value : this.putaran,
      nominal: data.nominal.present ? data.nominal.value : this.nominal,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UndianData(')
          ..write('id: $id, ')
          ..write('anggotaId: $anggotaId, ')
          ..write('putaran: $putaran, ')
          ..write('nominal: $nominal, ')
          ..write('tanggal: $tanggal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, anggotaId, putaran, nominal, tanggal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UndianData &&
          other.id == this.id &&
          other.anggotaId == this.anggotaId &&
          other.putaran == this.putaran &&
          other.nominal == this.nominal &&
          other.tanggal == this.tanggal);
}

class UndianCompanion extends UpdateCompanion<UndianData> {
  final Value<int> id;
  final Value<int> anggotaId;
  final Value<int> putaran;
  final Value<int> nominal;
  final Value<DateTime> tanggal;
  const UndianCompanion({
    this.id = const Value.absent(),
    this.anggotaId = const Value.absent(),
    this.putaran = const Value.absent(),
    this.nominal = const Value.absent(),
    this.tanggal = const Value.absent(),
  });
  UndianCompanion.insert({
    this.id = const Value.absent(),
    required int anggotaId,
    required int putaran,
    required int nominal,
    required DateTime tanggal,
  }) : anggotaId = Value(anggotaId),
       putaran = Value(putaran),
       nominal = Value(nominal),
       tanggal = Value(tanggal);
  static Insertable<UndianData> custom({
    Expression<int>? id,
    Expression<int>? anggotaId,
    Expression<int>? putaran,
    Expression<int>? nominal,
    Expression<DateTime>? tanggal,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (anggotaId != null) 'anggota_id': anggotaId,
      if (putaran != null) 'putaran': putaran,
      if (nominal != null) 'nominal': nominal,
      if (tanggal != null) 'tanggal': tanggal,
    });
  }

  UndianCompanion copyWith({
    Value<int>? id,
    Value<int>? anggotaId,
    Value<int>? putaran,
    Value<int>? nominal,
    Value<DateTime>? tanggal,
  }) {
    return UndianCompanion(
      id: id ?? this.id,
      anggotaId: anggotaId ?? this.anggotaId,
      putaran: putaran ?? this.putaran,
      nominal: nominal ?? this.nominal,
      tanggal: tanggal ?? this.tanggal,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (anggotaId.present) {
      map['anggota_id'] = Variable<int>(anggotaId.value);
    }
    if (putaran.present) {
      map['putaran'] = Variable<int>(putaran.value);
    }
    if (nominal.present) {
      map['nominal'] = Variable<int>(nominal.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<DateTime>(tanggal.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UndianCompanion(')
          ..write('id: $id, ')
          ..write('anggotaId: $anggotaId, ')
          ..write('putaran: $putaran, ')
          ..write('nominal: $nominal, ')
          ..write('tanggal: $tanggal')
          ..write(')'))
        .toString();
  }
}

class $PengaturanTable extends Pengaturan
    with TableInfo<$PengaturanTable, PengaturanData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PengaturanTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kunciMeta = const VerificationMeta('kunci');
  @override
  late final GeneratedColumn<String> kunci = GeneratedColumn<String>(
    'kunci',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nilaiMeta = const VerificationMeta('nilai');
  @override
  late final GeneratedColumn<String> nilai = GeneratedColumn<String>(
    'nilai',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kunci, nilai];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pengaturan';
  @override
  VerificationContext validateIntegrity(
    Insertable<PengaturanData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kunci')) {
      context.handle(
        _kunciMeta,
        kunci.isAcceptableOrUnknown(data['kunci']!, _kunciMeta),
      );
    } else if (isInserting) {
      context.missing(_kunciMeta);
    }
    if (data.containsKey('nilai')) {
      context.handle(
        _nilaiMeta,
        nilai.isAcceptableOrUnknown(data['nilai']!, _nilaiMeta),
      );
    } else if (isInserting) {
      context.missing(_nilaiMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kunci};
  @override
  PengaturanData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PengaturanData(
      kunci: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kunci'],
      )!,
      nilai: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nilai'],
      )!,
    );
  }

  @override
  $PengaturanTable createAlias(String alias) {
    return $PengaturanTable(attachedDatabase, alias);
  }
}

class PengaturanData extends DataClass implements Insertable<PengaturanData> {
  final String kunci;
  final String nilai;
  const PengaturanData({required this.kunci, required this.nilai});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kunci'] = Variable<String>(kunci);
    map['nilai'] = Variable<String>(nilai);
    return map;
  }

  PengaturanCompanion toCompanion(bool nullToAbsent) {
    return PengaturanCompanion(kunci: Value(kunci), nilai: Value(nilai));
  }

  factory PengaturanData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PengaturanData(
      kunci: serializer.fromJson<String>(json['kunci']),
      nilai: serializer.fromJson<String>(json['nilai']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kunci': serializer.toJson<String>(kunci),
      'nilai': serializer.toJson<String>(nilai),
    };
  }

  PengaturanData copyWith({String? kunci, String? nilai}) =>
      PengaturanData(kunci: kunci ?? this.kunci, nilai: nilai ?? this.nilai);
  PengaturanData copyWithCompanion(PengaturanCompanion data) {
    return PengaturanData(
      kunci: data.kunci.present ? data.kunci.value : this.kunci,
      nilai: data.nilai.present ? data.nilai.value : this.nilai,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PengaturanData(')
          ..write('kunci: $kunci, ')
          ..write('nilai: $nilai')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kunci, nilai);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PengaturanData &&
          other.kunci == this.kunci &&
          other.nilai == this.nilai);
}

class PengaturanCompanion extends UpdateCompanion<PengaturanData> {
  final Value<String> kunci;
  final Value<String> nilai;
  final Value<int> rowid;
  const PengaturanCompanion({
    this.kunci = const Value.absent(),
    this.nilai = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PengaturanCompanion.insert({
    required String kunci,
    required String nilai,
    this.rowid = const Value.absent(),
  }) : kunci = Value(kunci),
       nilai = Value(nilai);
  static Insertable<PengaturanData> custom({
    Expression<String>? kunci,
    Expression<String>? nilai,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kunci != null) 'kunci': kunci,
      if (nilai != null) 'nilai': nilai,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PengaturanCompanion copyWith({
    Value<String>? kunci,
    Value<String>? nilai,
    Value<int>? rowid,
  }) {
    return PengaturanCompanion(
      kunci: kunci ?? this.kunci,
      nilai: nilai ?? this.nilai,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kunci.present) {
      map['kunci'] = Variable<String>(kunci.value);
    }
    if (nilai.present) {
      map['nilai'] = Variable<String>(nilai.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PengaturanCompanion(')
          ..write('kunci: $kunci, ')
          ..write('nilai: $nilai, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AnggotaTable anggota = $AnggotaTable(this);
  late final $TransaksiTable transaksi = $TransaksiTable(this);
  late final $UndianTable undian = $UndianTable(this);
  late final $PengaturanTable pengaturan = $PengaturanTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    anggota,
    transaksi,
    undian,
    pengaturan,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'anggota',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transaksi', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'anggota',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('undian', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$AnggotaTableCreateCompanionBuilder = AnggotaCompanion Function({
  Value<int> id,
  required String nama,
  required int warna,
  Value<int> urutan,
  required String sejak,
  Value<DateTime> dibuatPada,
  Value<String?> avatar,
  Value<String?> akun,
  Value<String?> nomorWa,
  Value<int> bagian,
  Value<String?> keluar,
});
typedef $$AnggotaTableUpdateCompanionBuilder = AnggotaCompanion Function({
  Value<int> id,
  Value<String> nama,
  Value<int> warna,
  Value<int> urutan,
  Value<String> sejak,
  Value<DateTime> dibuatPada,
  Value<String?> avatar,
  Value<String?> akun,
  Value<String?> nomorWa,
  Value<int> bagian,
  Value<String?> keluar,
});

final class $$AnggotaTableReferences
    extends BaseReferences<_$AppDatabase, $AnggotaTable, AnggotaData> {
  $$AnggotaTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TransaksiTable, List<TransaksiData>>
  _transaksiRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transaksi,
    aliasName: 'anggota__id__transaksi__anggota_id',
  );

  $$TransaksiTableProcessedTableManager get transaksiRefs {
    final manager = $$TransaksiTableTableManager(
      $_db,
      $_db.transaksi,
    ).filter((f) => f.anggotaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_transaksiRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$UndianTable, List<UndianData>> _undianRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.undian,
    aliasName: 'anggota__id__undian__anggota_id',
  );

  $$UndianTableProcessedTableManager get undianRefs {
    final manager = $$UndianTableTableManager(
      $_db,
      $_db.undian,
    ).filter((f) => f.anggotaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_undianRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AnggotaTableFilterComposer
    extends Composer<_$AppDatabase, $AnggotaTable> {
  $$AnggotaTableFilterComposer({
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

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get warna => $composableBuilder(
    column: $table.warna,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get urutan => $composableBuilder(
    column: $table.urutan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sejak => $composableBuilder(
    column: $table.sejak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dibuatPada => $composableBuilder(
    column: $table.dibuatPada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get akun => $composableBuilder(
    column: $table.akun,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nomorWa => $composableBuilder(
    column: $table.nomorWa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bagian => $composableBuilder(
    column: $table.bagian,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keluar => $composableBuilder(
    column: $table.keluar,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> transaksiRefs(
    Expression<bool> Function($$TransaksiTableFilterComposer f) f,
  ) {
    final $$TransaksiTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transaksi,
      getReferencedColumn: (t) => t.anggotaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransaksiTableFilterComposer(
            $db: $db,
            $table: $db.transaksi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> undianRefs(
    Expression<bool> Function($$UndianTableFilterComposer f) f,
  ) {
    final $$UndianTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.undian,
      getReferencedColumn: (t) => t.anggotaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UndianTableFilterComposer(
            $db: $db,
            $table: $db.undian,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AnggotaTableOrderingComposer
    extends Composer<_$AppDatabase, $AnggotaTable> {
  $$AnggotaTableOrderingComposer({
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

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get warna => $composableBuilder(
    column: $table.warna,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get urutan => $composableBuilder(
    column: $table.urutan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sejak => $composableBuilder(
    column: $table.sejak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dibuatPada => $composableBuilder(
    column: $table.dibuatPada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get akun => $composableBuilder(
    column: $table.akun,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomorWa => $composableBuilder(
    column: $table.nomorWa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bagian => $composableBuilder(
    column: $table.bagian,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keluar => $composableBuilder(
    column: $table.keluar,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnggotaTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnggotaTable> {
  $$AnggotaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<int> get warna =>
      $composableBuilder(column: $table.warna, builder: (column) => column);

  GeneratedColumn<int> get urutan =>
      $composableBuilder(column: $table.urutan, builder: (column) => column);

  GeneratedColumn<String> get sejak =>
      $composableBuilder(column: $table.sejak, builder: (column) => column);

  GeneratedColumn<DateTime> get dibuatPada => $composableBuilder(
    column: $table.dibuatPada,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<String> get akun =>
      $composableBuilder(column: $table.akun, builder: (column) => column);

  GeneratedColumn<String> get nomorWa =>
      $composableBuilder(column: $table.nomorWa, builder: (column) => column);

  GeneratedColumn<int> get bagian =>
      $composableBuilder(column: $table.bagian, builder: (column) => column);

  GeneratedColumn<String> get keluar =>
      $composableBuilder(column: $table.keluar, builder: (column) => column);

  Expression<T> transaksiRefs<T extends Object>(
    Expression<T> Function($$TransaksiTableAnnotationComposer a) f,
  ) {
    final $$TransaksiTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transaksi,
      getReferencedColumn: (t) => t.anggotaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransaksiTableAnnotationComposer(
            $db: $db,
            $table: $db.transaksi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> undianRefs<T extends Object>(
    Expression<T> Function($$UndianTableAnnotationComposer a) f,
  ) {
    final $$UndianTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.undian,
      getReferencedColumn: (t) => t.anggotaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UndianTableAnnotationComposer(
            $db: $db,
            $table: $db.undian,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AnggotaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnggotaTable,
          AnggotaData,
          $$AnggotaTableFilterComposer,
          $$AnggotaTableOrderingComposer,
          $$AnggotaTableAnnotationComposer,
          $$AnggotaTableCreateCompanionBuilder,
          $$AnggotaTableUpdateCompanionBuilder,
          (AnggotaData, $$AnggotaTableReferences),
          AnggotaData,
          PrefetchHooks Function({bool transaksiRefs, bool undianRefs})
        > {
  $$AnggotaTableTableManager(_$AppDatabase db, $AnggotaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnggotaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnggotaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnggotaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<int> warna = const Value.absent(),
                Value<int> urutan = const Value.absent(),
                Value<String> sejak = const Value.absent(),
                Value<DateTime> dibuatPada = const Value.absent(),
                Value<String?> avatar = const Value.absent(),
                Value<String?> akun = const Value.absent(),
                Value<String?> nomorWa = const Value.absent(),
                Value<int> bagian = const Value.absent(),
                Value<String?> keluar = const Value.absent(),
              }) => AnggotaCompanion(
                id: id,
                nama: nama,
                warna: warna,
                urutan: urutan,
                sejak: sejak,
                dibuatPada: dibuatPada,
                avatar: avatar,
                akun: akun,
                nomorWa: nomorWa,
                bagian: bagian,
                keluar: keluar,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nama,
                required int warna,
                Value<int> urutan = const Value.absent(),
                required String sejak,
                Value<DateTime> dibuatPada = const Value.absent(),
                Value<String?> avatar = const Value.absent(),
                Value<String?> akun = const Value.absent(),
                Value<String?> nomorWa = const Value.absent(),
                Value<int> bagian = const Value.absent(),
                Value<String?> keluar = const Value.absent(),
              }) => AnggotaCompanion.insert(
                id: id,
                nama: nama,
                warna: warna,
                urutan: urutan,
                sejak: sejak,
                dibuatPada: dibuatPada,
                avatar: avatar,
                akun: akun,
                nomorWa: nomorWa,
                bagian: bagian,
                keluar: keluar,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnggotaTable, AnggotaData>(table),
                  $$AnggotaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transaksiRefs = false, undianRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (transaksiRefs) db.transaksi,
                if (undianRefs) db.undian,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (transaksiRefs)
                    await $_getPrefetchedDataByColumns<
                      AnggotaData,
                      $AnggotaTable,
                      TransaksiData,
                      $TransaksiTable
                    >(
                      currentTable: table,
                      referencedTable: $$AnggotaTableReferences
                          ._transaksiRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AnggotaTableReferences(db, table, p0).transaksiRefs,
                      currentColumn: 'id',
                      referencedColumn: 'anggota_id',
                      typedResults: items,
                    ),
                  if (undianRefs)
                    await $_getPrefetchedDataByColumns<
                      AnggotaData,
                      $AnggotaTable,
                      UndianData,
                      $UndianTable
                    >(
                      currentTable: table,
                      referencedTable: $$AnggotaTableReferences
                          ._undianRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AnggotaTableReferences(db, table, p0).undianRefs,
                      currentColumn: 'id',
                      referencedColumn: 'anggota_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AnggotaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnggotaTable,
      AnggotaData,
      $$AnggotaTableFilterComposer,
      $$AnggotaTableOrderingComposer,
      $$AnggotaTableAnnotationComposer,
      $$AnggotaTableCreateCompanionBuilder,
      $$AnggotaTableUpdateCompanionBuilder,
      (AnggotaData, $$AnggotaTableReferences),
      AnggotaData,
      PrefetchHooks Function({bool transaksiRefs, bool undianRefs})
    >;
typedef $$TransaksiTableCreateCompanionBuilder = TransaksiCompanion Function({
  Value<int> id,
  required JenisTransaksi jenis,
  required int nominal,
  Value<String> catatan,
  required DateTime tanggal,
  Value<int?> anggotaId,
  Value<String?> periode,
  Value<DateTime> dibuatPada,
});
typedef $$TransaksiTableUpdateCompanionBuilder = TransaksiCompanion Function({
  Value<int> id,
  Value<JenisTransaksi> jenis,
  Value<int> nominal,
  Value<String> catatan,
  Value<DateTime> tanggal,
  Value<int?> anggotaId,
  Value<String?> periode,
  Value<DateTime> dibuatPada,
});

final class $$TransaksiTableReferences
    extends BaseReferences<_$AppDatabase, $TransaksiTable, TransaksiData> {
  $$TransaksiTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AnggotaTable _anggotaIdTable(_$AppDatabase db) =>
      db.anggota.createAlias('transaksi__anggota_id__anggota__id');

  $$AnggotaTableProcessedTableManager? get anggotaId {
    final $_column = $_itemColumn<int>('anggota_id');
    if ($_column == null) return null;
    final manager = $$AnggotaTableTableManager(
      $_db,
      $_db.anggota,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_anggotaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TransaksiTableFilterComposer
    extends Composer<_$AppDatabase, $TransaksiTable> {
  $$TransaksiTableFilterComposer({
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

  ColumnWithTypeConverterFilters<JenisTransaksi, JenisTransaksi, int>
  get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get nominal => $composableBuilder(
    column: $table.nominal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periode => $composableBuilder(
    column: $table.periode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dibuatPada => $composableBuilder(
    column: $table.dibuatPada,
    builder: (column) => ColumnFilters(column),
  );

  $$AnggotaTableFilterComposer get anggotaId {
    final $$AnggotaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anggotaId,
      referencedTable: $db.anggota,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnggotaTableFilterComposer(
            $db: $db,
            $table: $db.anggota,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransaksiTableOrderingComposer
    extends Composer<_$AppDatabase, $TransaksiTable> {
  $$TransaksiTableOrderingComposer({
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

  ColumnOrderings<int> get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nominal => $composableBuilder(
    column: $table.nominal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periode => $composableBuilder(
    column: $table.periode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dibuatPada => $composableBuilder(
    column: $table.dibuatPada,
    builder: (column) => ColumnOrderings(column),
  );

  $$AnggotaTableOrderingComposer get anggotaId {
    final $$AnggotaTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anggotaId,
      referencedTable: $db.anggota,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnggotaTableOrderingComposer(
            $db: $db,
            $table: $db.anggota,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransaksiTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransaksiTable> {
  $$TransaksiTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<JenisTransaksi, int> get jenis =>
      $composableBuilder(column: $table.jenis, builder: (column) => column);

  GeneratedColumn<int> get nominal =>
      $composableBuilder(column: $table.nominal, builder: (column) => column);

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);

  GeneratedColumn<DateTime> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<String> get periode =>
      $composableBuilder(column: $table.periode, builder: (column) => column);

  GeneratedColumn<DateTime> get dibuatPada => $composableBuilder(
    column: $table.dibuatPada,
    builder: (column) => column,
  );

  $$AnggotaTableAnnotationComposer get anggotaId {
    final $$AnggotaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anggotaId,
      referencedTable: $db.anggota,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnggotaTableAnnotationComposer(
            $db: $db,
            $table: $db.anggota,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransaksiTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransaksiTable,
          TransaksiData,
          $$TransaksiTableFilterComposer,
          $$TransaksiTableOrderingComposer,
          $$TransaksiTableAnnotationComposer,
          $$TransaksiTableCreateCompanionBuilder,
          $$TransaksiTableUpdateCompanionBuilder,
          (TransaksiData, $$TransaksiTableReferences),
          TransaksiData,
          PrefetchHooks Function({bool anggotaId})
        > {
  $$TransaksiTableTableManager(_$AppDatabase db, $TransaksiTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransaksiTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransaksiTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransaksiTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<JenisTransaksi> jenis = const Value.absent(),
                Value<int> nominal = const Value.absent(),
                Value<String> catatan = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
                Value<int?> anggotaId = const Value.absent(),
                Value<String?> periode = const Value.absent(),
                Value<DateTime> dibuatPada = const Value.absent(),
              }) => TransaksiCompanion(
                id: id,
                jenis: jenis,
                nominal: nominal,
                catatan: catatan,
                tanggal: tanggal,
                anggotaId: anggotaId,
                periode: periode,
                dibuatPada: dibuatPada,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required JenisTransaksi jenis,
                required int nominal,
                Value<String> catatan = const Value.absent(),
                required DateTime tanggal,
                Value<int?> anggotaId = const Value.absent(),
                Value<String?> periode = const Value.absent(),
                Value<DateTime> dibuatPada = const Value.absent(),
              }) => TransaksiCompanion.insert(
                id: id,
                jenis: jenis,
                nominal: nominal,
                catatan: catatan,
                tanggal: tanggal,
                anggotaId: anggotaId,
                periode: periode,
                dibuatPada: dibuatPada,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransaksiTable, TransaksiData>(table),
                  $$TransaksiTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({anggotaId = false}) {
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
                    if (anggotaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.anggotaId,
                        referencedTable: $$TransaksiTableReferences
                            ._anggotaIdTable(db),
                        referencedColumn: $$TransaksiTableReferences
                            ._anggotaIdTable(db)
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

typedef $$TransaksiTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransaksiTable,
      TransaksiData,
      $$TransaksiTableFilterComposer,
      $$TransaksiTableOrderingComposer,
      $$TransaksiTableAnnotationComposer,
      $$TransaksiTableCreateCompanionBuilder,
      $$TransaksiTableUpdateCompanionBuilder,
      (TransaksiData, $$TransaksiTableReferences),
      TransaksiData,
      PrefetchHooks Function({bool anggotaId})
    >;
typedef $$UndianTableCreateCompanionBuilder = UndianCompanion Function({
  Value<int> id,
  required int anggotaId,
  required int putaran,
  required int nominal,
  required DateTime tanggal,
});
typedef $$UndianTableUpdateCompanionBuilder = UndianCompanion Function({
  Value<int> id,
  Value<int> anggotaId,
  Value<int> putaran,
  Value<int> nominal,
  Value<DateTime> tanggal,
});

final class $$UndianTableReferences
    extends BaseReferences<_$AppDatabase, $UndianTable, UndianData> {
  $$UndianTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AnggotaTable _anggotaIdTable(_$AppDatabase db) =>
      db.anggota.createAlias('undian__anggota_id__anggota__id');

  $$AnggotaTableProcessedTableManager get anggotaId {
    final $_column = $_itemColumn<int>('anggota_id')!;

    final manager = $$AnggotaTableTableManager(
      $_db,
      $_db.anggota,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_anggotaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UndianTableFilterComposer
    extends Composer<_$AppDatabase, $UndianTable> {
  $$UndianTableFilterComposer({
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

  ColumnFilters<int> get putaran => $composableBuilder(
    column: $table.putaran,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nominal => $composableBuilder(
    column: $table.nominal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  $$AnggotaTableFilterComposer get anggotaId {
    final $$AnggotaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anggotaId,
      referencedTable: $db.anggota,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnggotaTableFilterComposer(
            $db: $db,
            $table: $db.anggota,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UndianTableOrderingComposer
    extends Composer<_$AppDatabase, $UndianTable> {
  $$UndianTableOrderingComposer({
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

  ColumnOrderings<int> get putaran => $composableBuilder(
    column: $table.putaran,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nominal => $composableBuilder(
    column: $table.nominal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  $$AnggotaTableOrderingComposer get anggotaId {
    final $$AnggotaTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anggotaId,
      referencedTable: $db.anggota,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnggotaTableOrderingComposer(
            $db: $db,
            $table: $db.anggota,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UndianTableAnnotationComposer
    extends Composer<_$AppDatabase, $UndianTable> {
  $$UndianTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get putaran =>
      $composableBuilder(column: $table.putaran, builder: (column) => column);

  GeneratedColumn<int> get nominal =>
      $composableBuilder(column: $table.nominal, builder: (column) => column);

  GeneratedColumn<DateTime> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  $$AnggotaTableAnnotationComposer get anggotaId {
    final $$AnggotaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anggotaId,
      referencedTable: $db.anggota,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnggotaTableAnnotationComposer(
            $db: $db,
            $table: $db.anggota,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UndianTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UndianTable,
          UndianData,
          $$UndianTableFilterComposer,
          $$UndianTableOrderingComposer,
          $$UndianTableAnnotationComposer,
          $$UndianTableCreateCompanionBuilder,
          $$UndianTableUpdateCompanionBuilder,
          (UndianData, $$UndianTableReferences),
          UndianData,
          PrefetchHooks Function({bool anggotaId})
        > {
  $$UndianTableTableManager(_$AppDatabase db, $UndianTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UndianTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UndianTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UndianTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> anggotaId = const Value.absent(),
                Value<int> putaran = const Value.absent(),
                Value<int> nominal = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
              }) => UndianCompanion(
                id: id,
                anggotaId: anggotaId,
                putaran: putaran,
                nominal: nominal,
                tanggal: tanggal,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int anggotaId,
                required int putaran,
                required int nominal,
                required DateTime tanggal,
              }) => UndianCompanion.insert(
                id: id,
                anggotaId: anggotaId,
                putaran: putaran,
                nominal: nominal,
                tanggal: tanggal,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UndianTable, UndianData>(table),
                  $$UndianTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({anggotaId = false}) {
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
                    if (anggotaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.anggotaId,
                        referencedTable: $$UndianTableReferences
                            ._anggotaIdTable(db),
                        referencedColumn: $$UndianTableReferences
                            ._anggotaIdTable(db)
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

typedef $$UndianTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UndianTable,
      UndianData,
      $$UndianTableFilterComposer,
      $$UndianTableOrderingComposer,
      $$UndianTableAnnotationComposer,
      $$UndianTableCreateCompanionBuilder,
      $$UndianTableUpdateCompanionBuilder,
      (UndianData, $$UndianTableReferences),
      UndianData,
      PrefetchHooks Function({bool anggotaId})
    >;
typedef $$PengaturanTableCreateCompanionBuilder = PengaturanCompanion Function({
  required String kunci,
  required String nilai,
  Value<int> rowid,
});
typedef $$PengaturanTableUpdateCompanionBuilder = PengaturanCompanion Function({
  Value<String> kunci,
  Value<String> nilai,
  Value<int> rowid,
});

class $$PengaturanTableFilterComposer
    extends Composer<_$AppDatabase, $PengaturanTable> {
  $$PengaturanTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kunci => $composableBuilder(
    column: $table.kunci,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nilai => $composableBuilder(
    column: $table.nilai,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PengaturanTableOrderingComposer
    extends Composer<_$AppDatabase, $PengaturanTable> {
  $$PengaturanTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kunci => $composableBuilder(
    column: $table.kunci,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nilai => $composableBuilder(
    column: $table.nilai,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PengaturanTableAnnotationComposer
    extends Composer<_$AppDatabase, $PengaturanTable> {
  $$PengaturanTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kunci =>
      $composableBuilder(column: $table.kunci, builder: (column) => column);

  GeneratedColumn<String> get nilai =>
      $composableBuilder(column: $table.nilai, builder: (column) => column);
}

class $$PengaturanTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PengaturanTable,
          PengaturanData,
          $$PengaturanTableFilterComposer,
          $$PengaturanTableOrderingComposer,
          $$PengaturanTableAnnotationComposer,
          $$PengaturanTableCreateCompanionBuilder,
          $$PengaturanTableUpdateCompanionBuilder,
          (
            PengaturanData,
            BaseReferences<_$AppDatabase, $PengaturanTable, PengaturanData>,
          ),
          PengaturanData,
          PrefetchHooks Function()
        > {
  $$PengaturanTableTableManager(_$AppDatabase db, $PengaturanTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PengaturanTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PengaturanTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PengaturanTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> kunci = const Value.absent(),
            Value<String> nilai = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PengaturanCompanion(kunci: kunci, nilai: nilai, rowid: rowid),
          createCompanionCallback:
              ({
                required String kunci,
                required String nilai,
                Value<int> rowid = const Value.absent(),
              }) => PengaturanCompanion.insert(
                kunci: kunci,
                nilai: nilai,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PengaturanTable, PengaturanData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PengaturanTable,
                    PengaturanData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PengaturanTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PengaturanTable,
      PengaturanData,
      $$PengaturanTableFilterComposer,
      $$PengaturanTableOrderingComposer,
      $$PengaturanTableAnnotationComposer,
      $$PengaturanTableCreateCompanionBuilder,
      $$PengaturanTableUpdateCompanionBuilder,
      (
        PengaturanData,
        BaseReferences<_$AppDatabase, $PengaturanTable, PengaturanData>,
      ),
      PengaturanData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AnggotaTableTableManager get anggota =>
      $$AnggotaTableTableManager(_db, _db.anggota);
  $$TransaksiTableTableManager get transaksi =>
      $$TransaksiTableTableManager(_db, _db.transaksi);
  $$UndianTableTableManager get undian =>
      $$UndianTableTableManager(_db, _db.undian);
  $$PengaturanTableTableManager get pengaturan =>
      $$PengaturanTableTableManager(_db, _db.pengaturan);
}
