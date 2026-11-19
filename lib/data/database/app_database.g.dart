// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PlayersTable extends Players with TableInfo<$PlayersTable, PlayerEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _apelidoMeta = const VerificationMeta(
    'apelido',
  );
  @override
  late final GeneratedColumn<String> apelido = GeneratedColumn<String>(
    'apelido',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _posicaoMeta = const VerificationMeta(
    'posicao',
  );
  @override
  late final GeneratedColumn<String> posicao = GeneratedColumn<String>(
    'posicao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maoMeta = const VerificationMeta('mao');
  @override
  late final GeneratedColumn<String> mao = GeneratedColumn<String>(
    'mao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _convidadoMeta = const VerificationMeta(
    'convidado',
  );
  @override
  late final GeneratedColumn<bool> convidado = GeneratedColumn<bool>(
    'convidado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("convidado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notasMeta = const VerificationMeta('notas');
  @override
  late final GeneratedColumn<String> notas = GeneratedColumn<String>(
    'notas',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _eloMeta = const VerificationMeta('elo');
  @override
  late final GeneratedColumn<double> elo = GeneratedColumn<double>(
    'elo',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1200.0),
  );
  static const VerificationMeta _jogosMeta = const VerificationMeta('jogos');
  @override
  late final GeneratedColumn<int> jogos = GeneratedColumn<int>(
    'jogos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    apelido,
    posicao,
    mao,
    convidado,
    notas,
    elo,
    jogos,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'players';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayerEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('apelido')) {
      context.handle(
        _apelidoMeta,
        apelido.isAcceptableOrUnknown(data['apelido']!, _apelidoMeta),
      );
    }
    if (data.containsKey('posicao')) {
      context.handle(
        _posicaoMeta,
        posicao.isAcceptableOrUnknown(data['posicao']!, _posicaoMeta),
      );
    } else if (isInserting) {
      context.missing(_posicaoMeta);
    }
    if (data.containsKey('mao')) {
      context.handle(
        _maoMeta,
        mao.isAcceptableOrUnknown(data['mao']!, _maoMeta),
      );
    } else if (isInserting) {
      context.missing(_maoMeta);
    }
    if (data.containsKey('convidado')) {
      context.handle(
        _convidadoMeta,
        convidado.isAcceptableOrUnknown(data['convidado']!, _convidadoMeta),
      );
    }
    if (data.containsKey('notas')) {
      context.handle(
        _notasMeta,
        notas.isAcceptableOrUnknown(data['notas']!, _notasMeta),
      );
    }
    if (data.containsKey('elo')) {
      context.handle(
        _eloMeta,
        elo.isAcceptableOrUnknown(data['elo']!, _eloMeta),
      );
    }
    if (data.containsKey('jogos')) {
      context.handle(
        _jogosMeta,
        jogos.isAcceptableOrUnknown(data['jogos']!, _jogosMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlayerEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayerEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      apelido: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}apelido'],
      )!,
      posicao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}posicao'],
      )!,
      mao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mao'],
      )!,
      convidado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}convidado'],
      )!,
      notas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas'],
      )!,
      elo: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}elo'],
      )!,
      jogos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jogos'],
      )!,
    );
  }

  @override
  $PlayersTable createAlias(String alias) {
    return $PlayersTable(attachedDatabase, alias);
  }
}

class PlayerEntry extends DataClass implements Insertable<PlayerEntry> {
  final String id;
  final String nome;
  final String apelido;
  final String posicao;
  final String mao;
  final bool convidado;
  final String notas;
  final double elo;
  final int jogos;
  const PlayerEntry({
    required this.id,
    required this.nome,
    required this.apelido,
    required this.posicao,
    required this.mao,
    required this.convidado,
    required this.notas,
    required this.elo,
    required this.jogos,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nome'] = Variable<String>(nome);
    map['apelido'] = Variable<String>(apelido);
    map['posicao'] = Variable<String>(posicao);
    map['mao'] = Variable<String>(mao);
    map['convidado'] = Variable<bool>(convidado);
    map['notas'] = Variable<String>(notas);
    map['elo'] = Variable<double>(elo);
    map['jogos'] = Variable<int>(jogos);
    return map;
  }

  PlayersCompanion toCompanion(bool nullToAbsent) {
    return PlayersCompanion(
      id: Value(id),
      nome: Value(nome),
      apelido: Value(apelido),
      posicao: Value(posicao),
      mao: Value(mao),
      convidado: Value(convidado),
      notas: Value(notas),
      elo: Value(elo),
      jogos: Value(jogos),
    );
  }

  factory PlayerEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayerEntry(
      id: serializer.fromJson<String>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      apelido: serializer.fromJson<String>(json['apelido']),
      posicao: serializer.fromJson<String>(json['posicao']),
      mao: serializer.fromJson<String>(json['mao']),
      convidado: serializer.fromJson<bool>(json['convidado']),
      notas: serializer.fromJson<String>(json['notas']),
      elo: serializer.fromJson<double>(json['elo']),
      jogos: serializer.fromJson<int>(json['jogos']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nome': serializer.toJson<String>(nome),
      'apelido': serializer.toJson<String>(apelido),
      'posicao': serializer.toJson<String>(posicao),
      'mao': serializer.toJson<String>(mao),
      'convidado': serializer.toJson<bool>(convidado),
      'notas': serializer.toJson<String>(notas),
      'elo': serializer.toJson<double>(elo),
      'jogos': serializer.toJson<int>(jogos),
    };
  }

  PlayerEntry copyWith({
    String? id,
    String? nome,
    String? apelido,
    String? posicao,
    String? mao,
    bool? convidado,
    String? notas,
    double? elo,
    int? jogos,
  }) => PlayerEntry(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    apelido: apelido ?? this.apelido,
    posicao: posicao ?? this.posicao,
    mao: mao ?? this.mao,
    convidado: convidado ?? this.convidado,
    notas: notas ?? this.notas,
    elo: elo ?? this.elo,
    jogos: jogos ?? this.jogos,
  );
  PlayerEntry copyWithCompanion(PlayersCompanion data) {
    return PlayerEntry(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      apelido: data.apelido.present ? data.apelido.value : this.apelido,
      posicao: data.posicao.present ? data.posicao.value : this.posicao,
      mao: data.mao.present ? data.mao.value : this.mao,
      convidado: data.convidado.present ? data.convidado.value : this.convidado,
      notas: data.notas.present ? data.notas.value : this.notas,
      elo: data.elo.present ? data.elo.value : this.elo,
      jogos: data.jogos.present ? data.jogos.value : this.jogos,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayerEntry(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('apelido: $apelido, ')
          ..write('posicao: $posicao, ')
          ..write('mao: $mao, ')
          ..write('convidado: $convidado, ')
          ..write('notas: $notas, ')
          ..write('elo: $elo, ')
          ..write('jogos: $jogos')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nome,
    apelido,
    posicao,
    mao,
    convidado,
    notas,
    elo,
    jogos,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayerEntry &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.apelido == this.apelido &&
          other.posicao == this.posicao &&
          other.mao == this.mao &&
          other.convidado == this.convidado &&
          other.notas == this.notas &&
          other.elo == this.elo &&
          other.jogos == this.jogos);
}

class PlayersCompanion extends UpdateCompanion<PlayerEntry> {
  final Value<String> id;
  final Value<String> nome;
  final Value<String> apelido;
  final Value<String> posicao;
  final Value<String> mao;
  final Value<bool> convidado;
  final Value<String> notas;
  final Value<double> elo;
  final Value<int> jogos;
  final Value<int> rowid;
  const PlayersCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.apelido = const Value.absent(),
    this.posicao = const Value.absent(),
    this.mao = const Value.absent(),
    this.convidado = const Value.absent(),
    this.notas = const Value.absent(),
    this.elo = const Value.absent(),
    this.jogos = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlayersCompanion.insert({
    required String id,
    required String nome,
    this.apelido = const Value.absent(),
    required String posicao,
    required String mao,
    this.convidado = const Value.absent(),
    this.notas = const Value.absent(),
    this.elo = const Value.absent(),
    this.jogos = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nome = Value(nome),
       posicao = Value(posicao),
       mao = Value(mao);
  static Insertable<PlayerEntry> custom({
    Expression<String>? id,
    Expression<String>? nome,
    Expression<String>? apelido,
    Expression<String>? posicao,
    Expression<String>? mao,
    Expression<bool>? convidado,
    Expression<String>? notas,
    Expression<double>? elo,
    Expression<int>? jogos,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (apelido != null) 'apelido': apelido,
      if (posicao != null) 'posicao': posicao,
      if (mao != null) 'mao': mao,
      if (convidado != null) 'convidado': convidado,
      if (notas != null) 'notas': notas,
      if (elo != null) 'elo': elo,
      if (jogos != null) 'jogos': jogos,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlayersCompanion copyWith({
    Value<String>? id,
    Value<String>? nome,
    Value<String>? apelido,
    Value<String>? posicao,
    Value<String>? mao,
    Value<bool>? convidado,
    Value<String>? notas,
    Value<double>? elo,
    Value<int>? jogos,
    Value<int>? rowid,
  }) {
    return PlayersCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      apelido: apelido ?? this.apelido,
      posicao: posicao ?? this.posicao,
      mao: mao ?? this.mao,
      convidado: convidado ?? this.convidado,
      notas: notas ?? this.notas,
      elo: elo ?? this.elo,
      jogos: jogos ?? this.jogos,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (apelido.present) {
      map['apelido'] = Variable<String>(apelido.value);
    }
    if (posicao.present) {
      map['posicao'] = Variable<String>(posicao.value);
    }
    if (mao.present) {
      map['mao'] = Variable<String>(mao.value);
    }
    if (convidado.present) {
      map['convidado'] = Variable<bool>(convidado.value);
    }
    if (notas.present) {
      map['notas'] = Variable<String>(notas.value);
    }
    if (elo.present) {
      map['elo'] = Variable<double>(elo.value);
    }
    if (jogos.present) {
      map['jogos'] = Variable<int>(jogos.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayersCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('apelido: $apelido, ')
          ..write('posicao: $posicao, ')
          ..write('mao: $mao, ')
          ..write('convidado: $convidado, ')
          ..write('notas: $notas, ')
          ..write('elo: $elo, ')
          ..write('jogos: $jogos, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TurmasTable extends Turmas with TableInfo<$TurmasTable, TurmaEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TurmasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localMeta = const VerificationMeta('local');
  @override
  late final GeneratedColumn<String> local = GeneratedColumn<String>(
    'local',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<int> hour = GeneratedColumn<int>(
    'hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
    'minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _capacityMeta = const VerificationMeta(
    'capacity',
  );
  @override
  late final GeneratedColumn<int> capacity = GeneratedColumn<int>(
    'capacity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(18),
  );
  static const VerificationMeta _openHoursBeforeMeta = const VerificationMeta(
    'openHoursBefore',
  );
  @override
  late final GeneratedColumn<int> openHoursBefore = GeneratedColumn<int>(
    'open_hours_before',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(48),
  );
  static const VerificationMeta _fixedPriorityHoursMeta =
      const VerificationMeta('fixedPriorityHours');
  @override
  late final GeneratedColumn<int> fixedPriorityHours = GeneratedColumn<int>(
    'fixed_priority_hours',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(24),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    local,
    weekday,
    hour,
    minute,
    capacity,
    openHoursBefore,
    fixedPriorityHours,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'turmas';
  @override
  VerificationContext validateIntegrity(
    Insertable<TurmaEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('local')) {
      context.handle(
        _localMeta,
        local.isAcceptableOrUnknown(data['local']!, _localMeta),
      );
    }
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdayMeta);
    }
    if (data.containsKey('hour')) {
      context.handle(
        _hourMeta,
        hour.isAcceptableOrUnknown(data['hour']!, _hourMeta),
      );
    } else if (isInserting) {
      context.missing(_hourMeta);
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    }
    if (data.containsKey('capacity')) {
      context.handle(
        _capacityMeta,
        capacity.isAcceptableOrUnknown(data['capacity']!, _capacityMeta),
      );
    }
    if (data.containsKey('open_hours_before')) {
      context.handle(
        _openHoursBeforeMeta,
        openHoursBefore.isAcceptableOrUnknown(
          data['open_hours_before']!,
          _openHoursBeforeMeta,
        ),
      );
    }
    if (data.containsKey('fixed_priority_hours')) {
      context.handle(
        _fixedPriorityHoursMeta,
        fixedPriorityHours.isAcceptableOrUnknown(
          data['fixed_priority_hours']!,
          _fixedPriorityHoursMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TurmaEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TurmaEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      local: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local'],
      ),
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      hour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hour'],
      )!,
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      )!,
      capacity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}capacity'],
      )!,
      openHoursBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}open_hours_before'],
      )!,
      fixedPriorityHours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fixed_priority_hours'],
      )!,
    );
  }

  @override
  $TurmasTable createAlias(String alias) {
    return $TurmasTable(attachedDatabase, alias);
  }
}

class TurmaEntry extends DataClass implements Insertable<TurmaEntry> {
  final String id;
  final String nome;
  final String? local;
  final int weekday;
  final int hour;
  final int minute;
  final int capacity;
  final int openHoursBefore;
  final int fixedPriorityHours;
  const TurmaEntry({
    required this.id,
    required this.nome,
    this.local,
    required this.weekday,
    required this.hour,
    required this.minute,
    required this.capacity,
    required this.openHoursBefore,
    required this.fixedPriorityHours,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || local != null) {
      map['local'] = Variable<String>(local);
    }
    map['weekday'] = Variable<int>(weekday);
    map['hour'] = Variable<int>(hour);
    map['minute'] = Variable<int>(minute);
    map['capacity'] = Variable<int>(capacity);
    map['open_hours_before'] = Variable<int>(openHoursBefore);
    map['fixed_priority_hours'] = Variable<int>(fixedPriorityHours);
    return map;
  }

  TurmasCompanion toCompanion(bool nullToAbsent) {
    return TurmasCompanion(
      id: Value(id),
      nome: Value(nome),
      local: local == null && nullToAbsent
          ? const Value.absent()
          : Value(local),
      weekday: Value(weekday),
      hour: Value(hour),
      minute: Value(minute),
      capacity: Value(capacity),
      openHoursBefore: Value(openHoursBefore),
      fixedPriorityHours: Value(fixedPriorityHours),
    );
  }

  factory TurmaEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TurmaEntry(
      id: serializer.fromJson<String>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      local: serializer.fromJson<String?>(json['local']),
      weekday: serializer.fromJson<int>(json['weekday']),
      hour: serializer.fromJson<int>(json['hour']),
      minute: serializer.fromJson<int>(json['minute']),
      capacity: serializer.fromJson<int>(json['capacity']),
      openHoursBefore: serializer.fromJson<int>(json['openHoursBefore']),
      fixedPriorityHours: serializer.fromJson<int>(json['fixedPriorityHours']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nome': serializer.toJson<String>(nome),
      'local': serializer.toJson<String?>(local),
      'weekday': serializer.toJson<int>(weekday),
      'hour': serializer.toJson<int>(hour),
      'minute': serializer.toJson<int>(minute),
      'capacity': serializer.toJson<int>(capacity),
      'openHoursBefore': serializer.toJson<int>(openHoursBefore),
      'fixedPriorityHours': serializer.toJson<int>(fixedPriorityHours),
    };
  }

  TurmaEntry copyWith({
    String? id,
    String? nome,
    Value<String?> local = const Value.absent(),
    int? weekday,
    int? hour,
    int? minute,
    int? capacity,
    int? openHoursBefore,
    int? fixedPriorityHours,
  }) => TurmaEntry(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    local: local.present ? local.value : this.local,
    weekday: weekday ?? this.weekday,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    capacity: capacity ?? this.capacity,
    openHoursBefore: openHoursBefore ?? this.openHoursBefore,
    fixedPriorityHours: fixedPriorityHours ?? this.fixedPriorityHours,
  );
  TurmaEntry copyWithCompanion(TurmasCompanion data) {
    return TurmaEntry(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      local: data.local.present ? data.local.value : this.local,
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      hour: data.hour.present ? data.hour.value : this.hour,
      minute: data.minute.present ? data.minute.value : this.minute,
      capacity: data.capacity.present ? data.capacity.value : this.capacity,
      openHoursBefore: data.openHoursBefore.present
          ? data.openHoursBefore.value
          : this.openHoursBefore,
      fixedPriorityHours: data.fixedPriorityHours.present
          ? data.fixedPriorityHours.value
          : this.fixedPriorityHours,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TurmaEntry(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('local: $local, ')
          ..write('weekday: $weekday, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('capacity: $capacity, ')
          ..write('openHoursBefore: $openHoursBefore, ')
          ..write('fixedPriorityHours: $fixedPriorityHours')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nome,
    local,
    weekday,
    hour,
    minute,
    capacity,
    openHoursBefore,
    fixedPriorityHours,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TurmaEntry &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.local == this.local &&
          other.weekday == this.weekday &&
          other.hour == this.hour &&
          other.minute == this.minute &&
          other.capacity == this.capacity &&
          other.openHoursBefore == this.openHoursBefore &&
          other.fixedPriorityHours == this.fixedPriorityHours);
}

class TurmasCompanion extends UpdateCompanion<TurmaEntry> {
  final Value<String> id;
  final Value<String> nome;
  final Value<String?> local;
  final Value<int> weekday;
  final Value<int> hour;
  final Value<int> minute;
  final Value<int> capacity;
  final Value<int> openHoursBefore;
  final Value<int> fixedPriorityHours;
  final Value<int> rowid;
  const TurmasCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.local = const Value.absent(),
    this.weekday = const Value.absent(),
    this.hour = const Value.absent(),
    this.minute = const Value.absent(),
    this.capacity = const Value.absent(),
    this.openHoursBefore = const Value.absent(),
    this.fixedPriorityHours = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TurmasCompanion.insert({
    required String id,
    required String nome,
    this.local = const Value.absent(),
    required int weekday,
    required int hour,
    this.minute = const Value.absent(),
    this.capacity = const Value.absent(),
    this.openHoursBefore = const Value.absent(),
    this.fixedPriorityHours = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nome = Value(nome),
       weekday = Value(weekday),
       hour = Value(hour);
  static Insertable<TurmaEntry> custom({
    Expression<String>? id,
    Expression<String>? nome,
    Expression<String>? local,
    Expression<int>? weekday,
    Expression<int>? hour,
    Expression<int>? minute,
    Expression<int>? capacity,
    Expression<int>? openHoursBefore,
    Expression<int>? fixedPriorityHours,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (local != null) 'local': local,
      if (weekday != null) 'weekday': weekday,
      if (hour != null) 'hour': hour,
      if (minute != null) 'minute': minute,
      if (capacity != null) 'capacity': capacity,
      if (openHoursBefore != null) 'open_hours_before': openHoursBefore,
      if (fixedPriorityHours != null)
        'fixed_priority_hours': fixedPriorityHours,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TurmasCompanion copyWith({
    Value<String>? id,
    Value<String>? nome,
    Value<String?>? local,
    Value<int>? weekday,
    Value<int>? hour,
    Value<int>? minute,
    Value<int>? capacity,
    Value<int>? openHoursBefore,
    Value<int>? fixedPriorityHours,
    Value<int>? rowid,
  }) {
    return TurmasCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      local: local ?? this.local,
      weekday: weekday ?? this.weekday,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      capacity: capacity ?? this.capacity,
      openHoursBefore: openHoursBefore ?? this.openHoursBefore,
      fixedPriorityHours: fixedPriorityHours ?? this.fixedPriorityHours,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (local.present) {
      map['local'] = Variable<String>(local.value);
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (hour.present) {
      map['hour'] = Variable<int>(hour.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (capacity.present) {
      map['capacity'] = Variable<int>(capacity.value);
    }
    if (openHoursBefore.present) {
      map['open_hours_before'] = Variable<int>(openHoursBefore.value);
    }
    if (fixedPriorityHours.present) {
      map['fixed_priority_hours'] = Variable<int>(fixedPriorityHours.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TurmasCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('local: $local, ')
          ..write('weekday: $weekday, ')
          ..write('hour: $hour, ')
          ..write('minute: $minute, ')
          ..write('capacity: $capacity, ')
          ..write('openHoursBefore: $openHoursBefore, ')
          ..write('fixedPriorityHours: $fixedPriorityHours, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OccurrencesTable extends Occurrences
    with TableInfo<$OccurrencesTable, OccurrenceEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OccurrencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _turmaIdMeta = const VerificationMeta(
    'turmaId',
  );
  @override
  late final GeneratedColumn<String> turmaId = GeneratedColumn<String>(
    'turma_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<DateTime> data = GeneratedColumn<DateTime>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _canceladaMeta = const VerificationMeta(
    'cancelada',
  );
  @override
  late final GeneratedColumn<bool> cancelada = GeneratedColumn<bool>(
    'cancelada',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("cancelada" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, turmaId, data, cancelada];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'occurrences';
  @override
  VerificationContext validateIntegrity(
    Insertable<OccurrenceEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('turma_id')) {
      context.handle(
        _turmaIdMeta,
        turmaId.isAcceptableOrUnknown(data['turma_id']!, _turmaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_turmaIdMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('cancelada')) {
      context.handle(
        _canceladaMeta,
        cancelada.isAcceptableOrUnknown(data['cancelada']!, _canceladaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OccurrenceEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OccurrenceEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      turmaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}turma_id'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data'],
      )!,
      cancelada: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}cancelada'],
      )!,
    );
  }

  @override
  $OccurrencesTable createAlias(String alias) {
    return $OccurrencesTable(attachedDatabase, alias);
  }
}

class OccurrenceEntry extends DataClass implements Insertable<OccurrenceEntry> {
  final String id;
  final String turmaId;
  final DateTime data;
  final bool cancelada;
  const OccurrenceEntry({
    required this.id,
    required this.turmaId,
    required this.data,
    required this.cancelada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['turma_id'] = Variable<String>(turmaId);
    map['data'] = Variable<DateTime>(data);
    map['cancelada'] = Variable<bool>(cancelada);
    return map;
  }

  OccurrencesCompanion toCompanion(bool nullToAbsent) {
    return OccurrencesCompanion(
      id: Value(id),
      turmaId: Value(turmaId),
      data: Value(data),
      cancelada: Value(cancelada),
    );
  }

  factory OccurrenceEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OccurrenceEntry(
      id: serializer.fromJson<String>(json['id']),
      turmaId: serializer.fromJson<String>(json['turmaId']),
      data: serializer.fromJson<DateTime>(json['data']),
      cancelada: serializer.fromJson<bool>(json['cancelada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'turmaId': serializer.toJson<String>(turmaId),
      'data': serializer.toJson<DateTime>(data),
      'cancelada': serializer.toJson<bool>(cancelada),
    };
  }

  OccurrenceEntry copyWith({
    String? id,
    String? turmaId,
    DateTime? data,
    bool? cancelada,
  }) => OccurrenceEntry(
    id: id ?? this.id,
    turmaId: turmaId ?? this.turmaId,
    data: data ?? this.data,
    cancelada: cancelada ?? this.cancelada,
  );
  OccurrenceEntry copyWithCompanion(OccurrencesCompanion data) {
    return OccurrenceEntry(
      id: data.id.present ? data.id.value : this.id,
      turmaId: data.turmaId.present ? data.turmaId.value : this.turmaId,
      data: data.data.present ? data.data.value : this.data,
      cancelada: data.cancelada.present ? data.cancelada.value : this.cancelada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OccurrenceEntry(')
          ..write('id: $id, ')
          ..write('turmaId: $turmaId, ')
          ..write('data: $data, ')
          ..write('cancelada: $cancelada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, turmaId, data, cancelada);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OccurrenceEntry &&
          other.id == this.id &&
          other.turmaId == this.turmaId &&
          other.data == this.data &&
          other.cancelada == this.cancelada);
}

class OccurrencesCompanion extends UpdateCompanion<OccurrenceEntry> {
  final Value<String> id;
  final Value<String> turmaId;
  final Value<DateTime> data;
  final Value<bool> cancelada;
  final Value<int> rowid;
  const OccurrencesCompanion({
    this.id = const Value.absent(),
    this.turmaId = const Value.absent(),
    this.data = const Value.absent(),
    this.cancelada = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OccurrencesCompanion.insert({
    required String id,
    required String turmaId,
    required DateTime data,
    this.cancelada = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       turmaId = Value(turmaId),
       data = Value(data);
  static Insertable<OccurrenceEntry> custom({
    Expression<String>? id,
    Expression<String>? turmaId,
    Expression<DateTime>? data,
    Expression<bool>? cancelada,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (turmaId != null) 'turma_id': turmaId,
      if (data != null) 'data': data,
      if (cancelada != null) 'cancelada': cancelada,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OccurrencesCompanion copyWith({
    Value<String>? id,
    Value<String>? turmaId,
    Value<DateTime>? data,
    Value<bool>? cancelada,
    Value<int>? rowid,
  }) {
    return OccurrencesCompanion(
      id: id ?? this.id,
      turmaId: turmaId ?? this.turmaId,
      data: data ?? this.data,
      cancelada: cancelada ?? this.cancelada,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (turmaId.present) {
      map['turma_id'] = Variable<String>(turmaId.value);
    }
    if (data.present) {
      map['data'] = Variable<DateTime>(data.value);
    }
    if (cancelada.present) {
      map['cancelada'] = Variable<bool>(cancelada.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OccurrencesCompanion(')
          ..write('id: $id, ')
          ..write('turmaId: $turmaId, ')
          ..write('data: $data, ')
          ..write('cancelada: $cancelada, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendanceTable extends Attendance
    with TableInfo<$AttendanceTable, AttendanceEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurrenceIdMeta = const VerificationMeta(
    'occurrenceId',
  );
  @override
  late final GeneratedColumn<String> occurrenceId = GeneratedColumn<String>(
    'occurrence_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<String> playerId = GeneratedColumn<String>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ordemMeta = const VerificationMeta('ordem');
  @override
  late final GeneratedColumn<int> ordem = GeneratedColumn<int>(
    'ordem',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    occurrenceId,
    playerId,
    status,
    ordem,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttendanceEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurrence_id')) {
      context.handle(
        _occurrenceIdMeta,
        occurrenceId.isAcceptableOrUnknown(
          data['occurrence_id']!,
          _occurrenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurrenceIdMeta);
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('ordem')) {
      context.handle(
        _ordemMeta,
        ordem.isAcceptableOrUnknown(data['ordem']!, _ordemMeta),
      );
    } else if (isInserting) {
      context.missing(_ordemMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {occurrenceId, playerId},
  ];
  @override
  AttendanceEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_id'],
      )!,
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}player_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      ordem: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordem'],
      )!,
    );
  }

  @override
  $AttendanceTable createAlias(String alias) {
    return $AttendanceTable(attachedDatabase, alias);
  }
}

class AttendanceEntry extends DataClass implements Insertable<AttendanceEntry> {
  final String id;
  final String occurrenceId;
  final String playerId;
  final String status;
  final int ordem;
  const AttendanceEntry({
    required this.id,
    required this.occurrenceId,
    required this.playerId,
    required this.status,
    required this.ordem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['occurrence_id'] = Variable<String>(occurrenceId);
    map['player_id'] = Variable<String>(playerId);
    map['status'] = Variable<String>(status);
    map['ordem'] = Variable<int>(ordem);
    return map;
  }

  AttendanceCompanion toCompanion(bool nullToAbsent) {
    return AttendanceCompanion(
      id: Value(id),
      occurrenceId: Value(occurrenceId),
      playerId: Value(playerId),
      status: Value(status),
      ordem: Value(ordem),
    );
  }

  factory AttendanceEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceEntry(
      id: serializer.fromJson<String>(json['id']),
      occurrenceId: serializer.fromJson<String>(json['occurrenceId']),
      playerId: serializer.fromJson<String>(json['playerId']),
      status: serializer.fromJson<String>(json['status']),
      ordem: serializer.fromJson<int>(json['ordem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurrenceId': serializer.toJson<String>(occurrenceId),
      'playerId': serializer.toJson<String>(playerId),
      'status': serializer.toJson<String>(status),
      'ordem': serializer.toJson<int>(ordem),
    };
  }

  AttendanceEntry copyWith({
    String? id,
    String? occurrenceId,
    String? playerId,
    String? status,
    int? ordem,
  }) => AttendanceEntry(
    id: id ?? this.id,
    occurrenceId: occurrenceId ?? this.occurrenceId,
    playerId: playerId ?? this.playerId,
    status: status ?? this.status,
    ordem: ordem ?? this.ordem,
  );
  AttendanceEntry copyWithCompanion(AttendanceCompanion data) {
    return AttendanceEntry(
      id: data.id.present ? data.id.value : this.id,
      occurrenceId: data.occurrenceId.present
          ? data.occurrenceId.value
          : this.occurrenceId,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      status: data.status.present ? data.status.value : this.status,
      ordem: data.ordem.present ? data.ordem.value : this.ordem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceEntry(')
          ..write('id: $id, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('playerId: $playerId, ')
          ..write('status: $status, ')
          ..write('ordem: $ordem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, occurrenceId, playerId, status, ordem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceEntry &&
          other.id == this.id &&
          other.occurrenceId == this.occurrenceId &&
          other.playerId == this.playerId &&
          other.status == this.status &&
          other.ordem == this.ordem);
}

class AttendanceCompanion extends UpdateCompanion<AttendanceEntry> {
  final Value<String> id;
  final Value<String> occurrenceId;
  final Value<String> playerId;
  final Value<String> status;
  final Value<int> ordem;
  final Value<int> rowid;
  const AttendanceCompanion({
    this.id = const Value.absent(),
    this.occurrenceId = const Value.absent(),
    this.playerId = const Value.absent(),
    this.status = const Value.absent(),
    this.ordem = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendanceCompanion.insert({
    required String id,
    required String occurrenceId,
    required String playerId,
    required String status,
    required int ordem,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurrenceId = Value(occurrenceId),
       playerId = Value(playerId),
       status = Value(status),
       ordem = Value(ordem);
  static Insertable<AttendanceEntry> custom({
    Expression<String>? id,
    Expression<String>? occurrenceId,
    Expression<String>? playerId,
    Expression<String>? status,
    Expression<int>? ordem,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurrenceId != null) 'occurrence_id': occurrenceId,
      if (playerId != null) 'player_id': playerId,
      if (status != null) 'status': status,
      if (ordem != null) 'ordem': ordem,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendanceCompanion copyWith({
    Value<String>? id,
    Value<String>? occurrenceId,
    Value<String>? playerId,
    Value<String>? status,
    Value<int>? ordem,
    Value<int>? rowid,
  }) {
    return AttendanceCompanion(
      id: id ?? this.id,
      occurrenceId: occurrenceId ?? this.occurrenceId,
      playerId: playerId ?? this.playerId,
      status: status ?? this.status,
      ordem: ordem ?? this.ordem,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurrenceId.present) {
      map['occurrence_id'] = Variable<String>(occurrenceId.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<String>(playerId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (ordem.present) {
      map['ordem'] = Variable<int>(ordem.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceCompanion(')
          ..write('id: $id, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('playerId: $playerId, ')
          ..write('status: $status, ')
          ..write('ordem: $ordem, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MatchesTable extends Matches with TableInfo<$MatchesTable, MatchEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regrasMeta = const VerificationMeta('regras');
  @override
  late final GeneratedColumn<String> regras = GeneratedColumn<String>(
    'regras',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timesMeta = const VerificationMeta('times');
  @override
  late final GeneratedColumn<String> times = GeneratedColumn<String>(
    'times',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    regras,
    times,
    status,
    sessionId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'matches';
  @override
  VerificationContext validateIntegrity(
    Insertable<MatchEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('regras')) {
      context.handle(
        _regrasMeta,
        regras.isAcceptableOrUnknown(data['regras']!, _regrasMeta),
      );
    } else if (isInserting) {
      context.missing(_regrasMeta);
    }
    if (data.containsKey('times')) {
      context.handle(
        _timesMeta,
        times.isAcceptableOrUnknown(data['times']!, _timesMeta),
      );
    } else if (isInserting) {
      context.missing(_timesMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MatchEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MatchEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      regras: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}regras'],
      )!,
      times: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}times'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
    );
  }

  @override
  $MatchesTable createAlias(String alias) {
    return $MatchesTable(attachedDatabase, alias);
  }
}

class MatchEntry extends DataClass implements Insertable<MatchEntry> {
  final String id;
  final String regras;
  final String times;
  final String status;
  final String? sessionId;
  final DateTime? createdAt;
  const MatchEntry({
    required this.id,
    required this.regras,
    required this.times,
    required this.status,
    this.sessionId,
    this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['regras'] = Variable<String>(regras);
    map['times'] = Variable<String>(times);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    return map;
  }

  MatchesCompanion toCompanion(bool nullToAbsent) {
    return MatchesCompanion(
      id: Value(id),
      regras: Value(regras),
      times: Value(times),
      status: Value(status),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
    );
  }

  factory MatchEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MatchEntry(
      id: serializer.fromJson<String>(json['id']),
      regras: serializer.fromJson<String>(json['regras']),
      times: serializer.fromJson<String>(json['times']),
      status: serializer.fromJson<String>(json['status']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'regras': serializer.toJson<String>(regras),
      'times': serializer.toJson<String>(times),
      'status': serializer.toJson<String>(status),
      'sessionId': serializer.toJson<String?>(sessionId),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
    };
  }

  MatchEntry copyWith({
    String? id,
    String? regras,
    String? times,
    String? status,
    Value<String?> sessionId = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
  }) => MatchEntry(
    id: id ?? this.id,
    regras: regras ?? this.regras,
    times: times ?? this.times,
    status: status ?? this.status,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
  );
  MatchEntry copyWithCompanion(MatchesCompanion data) {
    return MatchEntry(
      id: data.id.present ? data.id.value : this.id,
      regras: data.regras.present ? data.regras.value : this.regras,
      times: data.times.present ? data.times.value : this.times,
      status: data.status.present ? data.status.value : this.status,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MatchEntry(')
          ..write('id: $id, ')
          ..write('regras: $regras, ')
          ..write('times: $times, ')
          ..write('status: $status, ')
          ..write('sessionId: $sessionId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, regras, times, status, sessionId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MatchEntry &&
          other.id == this.id &&
          other.regras == this.regras &&
          other.times == this.times &&
          other.status == this.status &&
          other.sessionId == this.sessionId &&
          other.createdAt == this.createdAt);
}

class MatchesCompanion extends UpdateCompanion<MatchEntry> {
  final Value<String> id;
  final Value<String> regras;
  final Value<String> times;
  final Value<String> status;
  final Value<String?> sessionId;
  final Value<DateTime?> createdAt;
  final Value<int> rowid;
  const MatchesCompanion({
    this.id = const Value.absent(),
    this.regras = const Value.absent(),
    this.times = const Value.absent(),
    this.status = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MatchesCompanion.insert({
    required String id,
    required String regras,
    required String times,
    required String status,
    this.sessionId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       regras = Value(regras),
       times = Value(times),
       status = Value(status);
  static Insertable<MatchEntry> custom({
    Expression<String>? id,
    Expression<String>? regras,
    Expression<String>? times,
    Expression<String>? status,
    Expression<String>? sessionId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (regras != null) 'regras': regras,
      if (times != null) 'times': times,
      if (status != null) 'status': status,
      if (sessionId != null) 'session_id': sessionId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MatchesCompanion copyWith({
    Value<String>? id,
    Value<String>? regras,
    Value<String>? times,
    Value<String>? status,
    Value<String?>? sessionId,
    Value<DateTime?>? createdAt,
    Value<int>? rowid,
  }) {
    return MatchesCompanion(
      id: id ?? this.id,
      regras: regras ?? this.regras,
      times: times ?? this.times,
      status: status ?? this.status,
      sessionId: sessionId ?? this.sessionId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (regras.present) {
      map['regras'] = Variable<String>(regras.value);
    }
    if (times.present) {
      map['times'] = Variable<String>(times.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchesCompanion(')
          ..write('id: $id, ')
          ..write('regras: $regras, ')
          ..write('times: $times, ')
          ..write('status: $status, ')
          ..write('sessionId: $sessionId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MatchEventsTable extends MatchEvents
    with TableInfo<$MatchEventsTable, MatchEventEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatchEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<String> matchId = GeneratedColumn<String>(
    'match_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    matchId,
    seq,
    tipo,
    payload,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'match_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<MatchEventEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_matchIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {matchId, seq};
  @override
  MatchEventEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MatchEventEntry(
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
    );
  }

  @override
  $MatchEventsTable createAlias(String alias) {
    return $MatchEventsTable(attachedDatabase, alias);
  }
}

class MatchEventEntry extends DataClass implements Insertable<MatchEventEntry> {
  final String matchId;
  final int seq;
  final String tipo;
  final String payload;
  final DateTime? createdAt;
  const MatchEventEntry({
    required this.matchId,
    required this.seq,
    required this.tipo,
    required this.payload,
    this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['match_id'] = Variable<String>(matchId);
    map['seq'] = Variable<int>(seq);
    map['tipo'] = Variable<String>(tipo);
    map['payload'] = Variable<String>(payload);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    return map;
  }

  MatchEventsCompanion toCompanion(bool nullToAbsent) {
    return MatchEventsCompanion(
      matchId: Value(matchId),
      seq: Value(seq),
      tipo: Value(tipo),
      payload: Value(payload),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
    );
  }

  factory MatchEventEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MatchEventEntry(
      matchId: serializer.fromJson<String>(json['matchId']),
      seq: serializer.fromJson<int>(json['seq']),
      tipo: serializer.fromJson<String>(json['tipo']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'matchId': serializer.toJson<String>(matchId),
      'seq': serializer.toJson<int>(seq),
      'tipo': serializer.toJson<String>(tipo),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
    };
  }

  MatchEventEntry copyWith({
    String? matchId,
    int? seq,
    String? tipo,
    String? payload,
    Value<DateTime?> createdAt = const Value.absent(),
  }) => MatchEventEntry(
    matchId: matchId ?? this.matchId,
    seq: seq ?? this.seq,
    tipo: tipo ?? this.tipo,
    payload: payload ?? this.payload,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
  );
  MatchEventEntry copyWithCompanion(MatchEventsCompanion data) {
    return MatchEventEntry(
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      seq: data.seq.present ? data.seq.value : this.seq,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MatchEventEntry(')
          ..write('matchId: $matchId, ')
          ..write('seq: $seq, ')
          ..write('tipo: $tipo, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(matchId, seq, tipo, payload, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MatchEventEntry &&
          other.matchId == this.matchId &&
          other.seq == this.seq &&
          other.tipo == this.tipo &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt);
}

class MatchEventsCompanion extends UpdateCompanion<MatchEventEntry> {
  final Value<String> matchId;
  final Value<int> seq;
  final Value<String> tipo;
  final Value<String> payload;
  final Value<DateTime?> createdAt;
  final Value<int> rowid;
  const MatchEventsCompanion({
    this.matchId = const Value.absent(),
    this.seq = const Value.absent(),
    this.tipo = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MatchEventsCompanion.insert({
    required String matchId,
    required int seq,
    required String tipo,
    required String payload,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : matchId = Value(matchId),
       seq = Value(seq),
       tipo = Value(tipo),
       payload = Value(payload);
  static Insertable<MatchEventEntry> custom({
    Expression<String>? matchId,
    Expression<int>? seq,
    Expression<String>? tipo,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (matchId != null) 'match_id': matchId,
      if (seq != null) 'seq': seq,
      if (tipo != null) 'tipo': tipo,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MatchEventsCompanion copyWith({
    Value<String>? matchId,
    Value<int>? seq,
    Value<String>? tipo,
    Value<String>? payload,
    Value<DateTime?>? createdAt,
    Value<int>? rowid,
  }) {
    return MatchEventsCompanion(
      matchId: matchId ?? this.matchId,
      seq: seq ?? this.seq,
      tipo: tipo ?? this.tipo,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (matchId.present) {
      map['match_id'] = Variable<String>(matchId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatchEventsCompanion(')
          ..write('matchId: $matchId, ')
          ..write('seq: $seq, ')
          ..write('tipo: $tipo, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DrillsTable extends Drills with TableInfo<$DrillsTable, DrillEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DrillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, data, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drills';
  @override
  VerificationContext validateIntegrity(
    Insertable<DrillEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DrillEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DrillEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $DrillsTable createAlias(String alias) {
    return $DrillsTable(attachedDatabase, alias);
  }
}

class DrillEntry extends DataClass implements Insertable<DrillEntry> {
  final String id;
  final String title;
  final String data;
  final DateTime? updatedAt;
  const DrillEntry({
    required this.id,
    required this.title,
    required this.data,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['data'] = Variable<String>(data);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  DrillsCompanion toCompanion(bool nullToAbsent) {
    return DrillsCompanion(
      id: Value(id),
      title: Value(title),
      data: Value(data),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory DrillEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DrillEntry(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      data: serializer.fromJson<String>(json['data']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'data': serializer.toJson<String>(data),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  DrillEntry copyWith({
    String? id,
    String? title,
    String? data,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => DrillEntry(
    id: id ?? this.id,
    title: title ?? this.title,
    data: data ?? this.data,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  DrillEntry copyWithCompanion(DrillsCompanion data) {
    return DrillEntry(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      data: data.data.present ? data.data.value : this.data,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DrillEntry(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('data: $data, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, data, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DrillEntry &&
          other.id == this.id &&
          other.title == this.title &&
          other.data == this.data &&
          other.updatedAt == this.updatedAt);
}

class DrillsCompanion extends UpdateCompanion<DrillEntry> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> data;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const DrillsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.data = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DrillsCompanion.insert({
    required String id,
    this.title = const Value.absent(),
    required String data,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       data = Value(data);
  static Insertable<DrillEntry> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? data,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (data != null) 'data': data,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DrillsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? data,
    Value<DateTime?>? updatedAt,
    Value<int>? rowid,
  }) {
    return DrillsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      data: data ?? this.data,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DrillsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('data: $data, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FeedbacksTable extends Feedbacks
    with TableInfo<$FeedbacksTable, FeedbackEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FeedbacksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textoMeta = const VerificationMeta('texto');
  @override
  late final GeneratedColumn<String> texto = GeneratedColumn<String>(
    'texto',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anexosMeta = const VerificationMeta('anexos');
  @override
  late final GeneratedColumn<String> anexos = GeneratedColumn<String>(
    'anexos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tipo,
    texto,
    anexos,
    status,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'feedback';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeedbackEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('texto')) {
      context.handle(
        _textoMeta,
        texto.isAcceptableOrUnknown(data['texto']!, _textoMeta),
      );
    } else if (isInserting) {
      context.missing(_textoMeta);
    }
    if (data.containsKey('anexos')) {
      context.handle(
        _anexosMeta,
        anexos.isAcceptableOrUnknown(data['anexos']!, _anexosMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FeedbackEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeedbackEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      texto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}texto'],
      )!,
      anexos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anexos'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
    );
  }

  @override
  $FeedbacksTable createAlias(String alias) {
    return $FeedbacksTable(attachedDatabase, alias);
  }
}

class FeedbackEntry extends DataClass implements Insertable<FeedbackEntry> {
  final String id;
  final String tipo;
  final String texto;
  final String anexos;
  final String status;
  final DateTime? createdAt;
  const FeedbackEntry({
    required this.id,
    required this.tipo,
    required this.texto,
    required this.anexos,
    required this.status,
    this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tipo'] = Variable<String>(tipo);
    map['texto'] = Variable<String>(texto);
    map['anexos'] = Variable<String>(anexos);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    return map;
  }

  FeedbacksCompanion toCompanion(bool nullToAbsent) {
    return FeedbacksCompanion(
      id: Value(id),
      tipo: Value(tipo),
      texto: Value(texto),
      anexos: Value(anexos),
      status: Value(status),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
    );
  }

  factory FeedbackEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeedbackEntry(
      id: serializer.fromJson<String>(json['id']),
      tipo: serializer.fromJson<String>(json['tipo']),
      texto: serializer.fromJson<String>(json['texto']),
      anexos: serializer.fromJson<String>(json['anexos']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tipo': serializer.toJson<String>(tipo),
      'texto': serializer.toJson<String>(texto),
      'anexos': serializer.toJson<String>(anexos),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
    };
  }

  FeedbackEntry copyWith({
    String? id,
    String? tipo,
    String? texto,
    String? anexos,
    String? status,
    Value<DateTime?> createdAt = const Value.absent(),
  }) => FeedbackEntry(
    id: id ?? this.id,
    tipo: tipo ?? this.tipo,
    texto: texto ?? this.texto,
    anexos: anexos ?? this.anexos,
    status: status ?? this.status,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
  );
  FeedbackEntry copyWithCompanion(FeedbacksCompanion data) {
    return FeedbackEntry(
      id: data.id.present ? data.id.value : this.id,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      texto: data.texto.present ? data.texto.value : this.texto,
      anexos: data.anexos.present ? data.anexos.value : this.anexos,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeedbackEntry(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('texto: $texto, ')
          ..write('anexos: $anexos, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, tipo, texto, anexos, status, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeedbackEntry &&
          other.id == this.id &&
          other.tipo == this.tipo &&
          other.texto == this.texto &&
          other.anexos == this.anexos &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class FeedbacksCompanion extends UpdateCompanion<FeedbackEntry> {
  final Value<String> id;
  final Value<String> tipo;
  final Value<String> texto;
  final Value<String> anexos;
  final Value<String> status;
  final Value<DateTime?> createdAt;
  final Value<int> rowid;
  const FeedbacksCompanion({
    this.id = const Value.absent(),
    this.tipo = const Value.absent(),
    this.texto = const Value.absent(),
    this.anexos = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FeedbacksCompanion.insert({
    required String id,
    required String tipo,
    required String texto,
    this.anexos = const Value.absent(),
    required String status,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tipo = Value(tipo),
       texto = Value(texto),
       status = Value(status);
  static Insertable<FeedbackEntry> custom({
    Expression<String>? id,
    Expression<String>? tipo,
    Expression<String>? texto,
    Expression<String>? anexos,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tipo != null) 'tipo': tipo,
      if (texto != null) 'texto': texto,
      if (anexos != null) 'anexos': anexos,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FeedbacksCompanion copyWith({
    Value<String>? id,
    Value<String>? tipo,
    Value<String>? texto,
    Value<String>? anexos,
    Value<String>? status,
    Value<DateTime?>? createdAt,
    Value<int>? rowid,
  }) {
    return FeedbacksCompanion(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      texto: texto ?? this.texto,
      anexos: anexos ?? this.anexos,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (texto.present) {
      map['texto'] = Variable<String>(texto.value);
    }
    if (anexos.present) {
      map['anexos'] = Variable<String>(anexos.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FeedbacksCompanion(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('texto: $texto, ')
          ..write('anexos: $anexos, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PeladaSessionsTable extends PeladaSessions
    with TableInfo<$PeladaSessionsTable, PeladaSessionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeladaSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurrenceIdMeta = const VerificationMeta(
    'occurrenceId',
  );
  @override
  late final GeneratedColumn<String> occurrenceId = GeneratedColumn<String>(
    'occurrence_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _teamsMeta = const VerificationMeta('teams');
  @override
  late final GeneratedColumn<String> teams = GeneratedColumn<String>(
    'teams',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _benchMeta = const VerificationMeta('bench');
  @override
  late final GeneratedColumn<String> bench = GeneratedColumn<String>(
    'bench',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _queueMeta = const VerificationMeta('queue');
  @override
  late final GeneratedColumn<String> queue = GeneratedColumn<String>(
    'queue',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gameNumberMeta = const VerificationMeta(
    'gameNumber',
  );
  @override
  late final GeneratedColumn<int> gameNumber = GeneratedColumn<int>(
    'game_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regrasMeta = const VerificationMeta('regras');
  @override
  late final GeneratedColumn<String> regras = GeneratedColumn<String>(
    'regras',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    occurrenceId,
    teams,
    bench,
    queue,
    gameNumber,
    status,
    regras,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pelada_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PeladaSessionEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurrence_id')) {
      context.handle(
        _occurrenceIdMeta,
        occurrenceId.isAcceptableOrUnknown(
          data['occurrence_id']!,
          _occurrenceIdMeta,
        ),
      );
    }
    if (data.containsKey('teams')) {
      context.handle(
        _teamsMeta,
        teams.isAcceptableOrUnknown(data['teams']!, _teamsMeta),
      );
    } else if (isInserting) {
      context.missing(_teamsMeta);
    }
    if (data.containsKey('bench')) {
      context.handle(
        _benchMeta,
        bench.isAcceptableOrUnknown(data['bench']!, _benchMeta),
      );
    }
    if (data.containsKey('queue')) {
      context.handle(
        _queueMeta,
        queue.isAcceptableOrUnknown(data['queue']!, _queueMeta),
      );
    } else if (isInserting) {
      context.missing(_queueMeta);
    }
    if (data.containsKey('game_number')) {
      context.handle(
        _gameNumberMeta,
        gameNumber.isAcceptableOrUnknown(data['game_number']!, _gameNumberMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('regras')) {
      context.handle(
        _regrasMeta,
        regras.isAcceptableOrUnknown(data['regras']!, _regrasMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PeladaSessionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PeladaSessionEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_id'],
      ),
      teams: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}teams'],
      )!,
      bench: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bench'],
      )!,
      queue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}queue'],
      )!,
      gameNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}game_number'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      regras: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}regras'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PeladaSessionsTable createAlias(String alias) {
    return $PeladaSessionsTable(attachedDatabase, alias);
  }
}

class PeladaSessionEntry extends DataClass
    implements Insertable<PeladaSessionEntry> {
  final String id;
  final String? occurrenceId;
  final String teams;
  final String bench;
  final String queue;
  final int gameNumber;
  final String status;
  final String regras;
  final DateTime createdAt;
  const PeladaSessionEntry({
    required this.id,
    this.occurrenceId,
    required this.teams,
    required this.bench,
    required this.queue,
    required this.gameNumber,
    required this.status,
    required this.regras,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || occurrenceId != null) {
      map['occurrence_id'] = Variable<String>(occurrenceId);
    }
    map['teams'] = Variable<String>(teams);
    map['bench'] = Variable<String>(bench);
    map['queue'] = Variable<String>(queue);
    map['game_number'] = Variable<int>(gameNumber);
    map['status'] = Variable<String>(status);
    map['regras'] = Variable<String>(regras);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PeladaSessionsCompanion toCompanion(bool nullToAbsent) {
    return PeladaSessionsCompanion(
      id: Value(id),
      occurrenceId: occurrenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(occurrenceId),
      teams: Value(teams),
      bench: Value(bench),
      queue: Value(queue),
      gameNumber: Value(gameNumber),
      status: Value(status),
      regras: Value(regras),
      createdAt: Value(createdAt),
    );
  }

  factory PeladaSessionEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PeladaSessionEntry(
      id: serializer.fromJson<String>(json['id']),
      occurrenceId: serializer.fromJson<String?>(json['occurrenceId']),
      teams: serializer.fromJson<String>(json['teams']),
      bench: serializer.fromJson<String>(json['bench']),
      queue: serializer.fromJson<String>(json['queue']),
      gameNumber: serializer.fromJson<int>(json['gameNumber']),
      status: serializer.fromJson<String>(json['status']),
      regras: serializer.fromJson<String>(json['regras']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurrenceId': serializer.toJson<String?>(occurrenceId),
      'teams': serializer.toJson<String>(teams),
      'bench': serializer.toJson<String>(bench),
      'queue': serializer.toJson<String>(queue),
      'gameNumber': serializer.toJson<int>(gameNumber),
      'status': serializer.toJson<String>(status),
      'regras': serializer.toJson<String>(regras),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PeladaSessionEntry copyWith({
    String? id,
    Value<String?> occurrenceId = const Value.absent(),
    String? teams,
    String? bench,
    String? queue,
    int? gameNumber,
    String? status,
    String? regras,
    DateTime? createdAt,
  }) => PeladaSessionEntry(
    id: id ?? this.id,
    occurrenceId: occurrenceId.present ? occurrenceId.value : this.occurrenceId,
    teams: teams ?? this.teams,
    bench: bench ?? this.bench,
    queue: queue ?? this.queue,
    gameNumber: gameNumber ?? this.gameNumber,
    status: status ?? this.status,
    regras: regras ?? this.regras,
    createdAt: createdAt ?? this.createdAt,
  );
  PeladaSessionEntry copyWithCompanion(PeladaSessionsCompanion data) {
    return PeladaSessionEntry(
      id: data.id.present ? data.id.value : this.id,
      occurrenceId: data.occurrenceId.present
          ? data.occurrenceId.value
          : this.occurrenceId,
      teams: data.teams.present ? data.teams.value : this.teams,
      bench: data.bench.present ? data.bench.value : this.bench,
      queue: data.queue.present ? data.queue.value : this.queue,
      gameNumber: data.gameNumber.present
          ? data.gameNumber.value
          : this.gameNumber,
      status: data.status.present ? data.status.value : this.status,
      regras: data.regras.present ? data.regras.value : this.regras,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PeladaSessionEntry(')
          ..write('id: $id, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('teams: $teams, ')
          ..write('bench: $bench, ')
          ..write('queue: $queue, ')
          ..write('gameNumber: $gameNumber, ')
          ..write('status: $status, ')
          ..write('regras: $regras, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    occurrenceId,
    teams,
    bench,
    queue,
    gameNumber,
    status,
    regras,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PeladaSessionEntry &&
          other.id == this.id &&
          other.occurrenceId == this.occurrenceId &&
          other.teams == this.teams &&
          other.bench == this.bench &&
          other.queue == this.queue &&
          other.gameNumber == this.gameNumber &&
          other.status == this.status &&
          other.regras == this.regras &&
          other.createdAt == this.createdAt);
}

class PeladaSessionsCompanion extends UpdateCompanion<PeladaSessionEntry> {
  final Value<String> id;
  final Value<String?> occurrenceId;
  final Value<String> teams;
  final Value<String> bench;
  final Value<String> queue;
  final Value<int> gameNumber;
  final Value<String> status;
  final Value<String> regras;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PeladaSessionsCompanion({
    this.id = const Value.absent(),
    this.occurrenceId = const Value.absent(),
    this.teams = const Value.absent(),
    this.bench = const Value.absent(),
    this.queue = const Value.absent(),
    this.gameNumber = const Value.absent(),
    this.status = const Value.absent(),
    this.regras = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PeladaSessionsCompanion.insert({
    required String id,
    this.occurrenceId = const Value.absent(),
    required String teams,
    this.bench = const Value.absent(),
    required String queue,
    this.gameNumber = const Value.absent(),
    required String status,
    this.regras = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       teams = Value(teams),
       queue = Value(queue),
       status = Value(status);
  static Insertable<PeladaSessionEntry> custom({
    Expression<String>? id,
    Expression<String>? occurrenceId,
    Expression<String>? teams,
    Expression<String>? bench,
    Expression<String>? queue,
    Expression<int>? gameNumber,
    Expression<String>? status,
    Expression<String>? regras,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurrenceId != null) 'occurrence_id': occurrenceId,
      if (teams != null) 'teams': teams,
      if (bench != null) 'bench': bench,
      if (queue != null) 'queue': queue,
      if (gameNumber != null) 'game_number': gameNumber,
      if (status != null) 'status': status,
      if (regras != null) 'regras': regras,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PeladaSessionsCompanion copyWith({
    Value<String>? id,
    Value<String?>? occurrenceId,
    Value<String>? teams,
    Value<String>? bench,
    Value<String>? queue,
    Value<int>? gameNumber,
    Value<String>? status,
    Value<String>? regras,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PeladaSessionsCompanion(
      id: id ?? this.id,
      occurrenceId: occurrenceId ?? this.occurrenceId,
      teams: teams ?? this.teams,
      bench: bench ?? this.bench,
      queue: queue ?? this.queue,
      gameNumber: gameNumber ?? this.gameNumber,
      status: status ?? this.status,
      regras: regras ?? this.regras,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurrenceId.present) {
      map['occurrence_id'] = Variable<String>(occurrenceId.value);
    }
    if (teams.present) {
      map['teams'] = Variable<String>(teams.value);
    }
    if (bench.present) {
      map['bench'] = Variable<String>(bench.value);
    }
    if (queue.present) {
      map['queue'] = Variable<String>(queue.value);
    }
    if (gameNumber.present) {
      map['game_number'] = Variable<int>(gameNumber.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (regras.present) {
      map['regras'] = Variable<String>(regras.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeladaSessionsCompanion(')
          ..write('id: $id, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('teams: $teams, ')
          ..write('bench: $bench, ')
          ..write('queue: $queue, ')
          ..write('gameNumber: $gameNumber, ')
          ..write('status: $status, ')
          ..write('regras: $regras, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppNotificationsTable extends AppNotifications
    with TableInfo<$AppNotificationsTable, AppNotificationEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppNotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readMeta = const VerificationMeta('read');
  @override
  late final GeneratedColumn<bool> read = GeneratedColumn<bool>(
    'read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _actionDoneMeta = const VerificationMeta(
    'actionDone',
  );
  @override
  late final GeneratedColumn<bool> actionDone = GeneratedColumn<bool>(
    'action_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("action_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    payload,
    createdAt,
    read,
    actionDone,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_notifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppNotificationEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('read')) {
      context.handle(
        _readMeta,
        read.isAcceptableOrUnknown(data['read']!, _readMeta),
      );
    }
    if (data.containsKey('action_done')) {
      context.handle(
        _actionDoneMeta,
        actionDone.isAcceptableOrUnknown(data['action_done']!, _actionDoneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppNotificationEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppNotificationEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      read: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}read'],
      )!,
      actionDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}action_done'],
      )!,
    );
  }

  @override
  $AppNotificationsTable createAlias(String alias) {
    return $AppNotificationsTable(attachedDatabase, alias);
  }
}

class AppNotificationEntry extends DataClass
    implements Insertable<AppNotificationEntry> {
  final String id;
  final String kind;
  final String payload;
  final DateTime createdAt;
  final bool read;
  final bool actionDone;
  const AppNotificationEntry({
    required this.id,
    required this.kind,
    required this.payload,
    required this.createdAt,
    required this.read,
    required this.actionDone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['read'] = Variable<bool>(read);
    map['action_done'] = Variable<bool>(actionDone);
    return map;
  }

  AppNotificationsCompanion toCompanion(bool nullToAbsent) {
    return AppNotificationsCompanion(
      id: Value(id),
      kind: Value(kind),
      payload: Value(payload),
      createdAt: Value(createdAt),
      read: Value(read),
      actionDone: Value(actionDone),
    );
  }

  factory AppNotificationEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppNotificationEntry(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      read: serializer.fromJson<bool>(json['read']),
      actionDone: serializer.fromJson<bool>(json['actionDone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'read': serializer.toJson<bool>(read),
      'actionDone': serializer.toJson<bool>(actionDone),
    };
  }

  AppNotificationEntry copyWith({
    String? id,
    String? kind,
    String? payload,
    DateTime? createdAt,
    bool? read,
    bool? actionDone,
  }) => AppNotificationEntry(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
    read: read ?? this.read,
    actionDone: actionDone ?? this.actionDone,
  );
  AppNotificationEntry copyWithCompanion(AppNotificationsCompanion data) {
    return AppNotificationEntry(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      read: data.read.present ? data.read.value : this.read,
      actionDone: data.actionDone.present
          ? data.actionDone.value
          : this.actionDone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppNotificationEntry(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('read: $read, ')
          ..write('actionDone: $actionDone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, kind, payload, createdAt, read, actionDone);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppNotificationEntry &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt &&
          other.read == this.read &&
          other.actionDone == this.actionDone);
}

class AppNotificationsCompanion extends UpdateCompanion<AppNotificationEntry> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> payload;
  final Value<DateTime> createdAt;
  final Value<bool> read;
  final Value<bool> actionDone;
  final Value<int> rowid;
  const AppNotificationsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.read = const Value.absent(),
    this.actionDone = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppNotificationsCompanion.insert({
    required String id,
    required String kind,
    this.payload = const Value.absent(),
    required DateTime createdAt,
    this.read = const Value.absent(),
    this.actionDone = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<AppNotificationEntry> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
    Expression<bool>? read,
    Expression<bool>? actionDone,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (read != null) 'read': read,
      if (actionDone != null) 'action_done': actionDone,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppNotificationsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? payload,
    Value<DateTime>? createdAt,
    Value<bool>? read,
    Value<bool>? actionDone,
    Value<int>? rowid,
  }) {
    return AppNotificationsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      read: read ?? this.read,
      actionDone: actionDone ?? this.actionDone,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (read.present) {
      map['read'] = Variable<bool>(read.value);
    }
    if (actionDone.present) {
      map['action_done'] = Variable<bool>(actionDone.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppNotificationsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('read: $read, ')
          ..write('actionDone: $actionDone, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppPreferencesTable extends AppPreferences
    with TableInfo<$AppPreferencesTable, AppPreferenceEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppPreferenceEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppPreferenceEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppPreferenceEntry(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppPreferencesTable createAlias(String alias) {
    return $AppPreferencesTable(attachedDatabase, alias);
  }
}

class AppPreferenceEntry extends DataClass
    implements Insertable<AppPreferenceEntry> {
  final String key;
  final String value;
  const AppPreferenceEntry({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppPreferencesCompanion toCompanion(bool nullToAbsent) {
    return AppPreferencesCompanion(key: Value(key), value: Value(value));
  }

  factory AppPreferenceEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppPreferenceEntry(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppPreferenceEntry copyWith({String? key, String? value}) =>
      AppPreferenceEntry(key: key ?? this.key, value: value ?? this.value);
  AppPreferenceEntry copyWithCompanion(AppPreferencesCompanion data) {
    return AppPreferenceEntry(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferenceEntry(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppPreferenceEntry &&
          other.key == this.key &&
          other.value == this.value);
}

class AppPreferencesCompanion extends UpdateCompanion<AppPreferenceEntry> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppPreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppPreferencesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppPreferenceEntry> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppPreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppPreferencesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PlayersTable players = $PlayersTable(this);
  late final $TurmasTable turmas = $TurmasTable(this);
  late final $OccurrencesTable occurrences = $OccurrencesTable(this);
  late final $AttendanceTable attendance = $AttendanceTable(this);
  late final $MatchesTable matches = $MatchesTable(this);
  late final $MatchEventsTable matchEvents = $MatchEventsTable(this);
  late final $DrillsTable drills = $DrillsTable(this);
  late final $FeedbacksTable feedbacks = $FeedbacksTable(this);
  late final $PeladaSessionsTable peladaSessions = $PeladaSessionsTable(this);
  late final $AppNotificationsTable appNotifications = $AppNotificationsTable(
    this,
  );
  late final $AppPreferencesTable appPreferences = $AppPreferencesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    players,
    turmas,
    occurrences,
    attendance,
    matches,
    matchEvents,
    drills,
    feedbacks,
    peladaSessions,
    appNotifications,
    appPreferences,
  ];
}

typedef $$PlayersTableCreateCompanionBuilder = PlayersCompanion Function({
  required String id,
  required String nome,
  Value<String> apelido,
  required String posicao,
  required String mao,
  Value<bool> convidado,
  Value<String> notas,
  Value<double> elo,
  Value<int> jogos,
  Value<int> rowid,
});
typedef $$PlayersTableUpdateCompanionBuilder = PlayersCompanion Function({
  Value<String> id,
  Value<String> nome,
  Value<String> apelido,
  Value<String> posicao,
  Value<String> mao,
  Value<bool> convidado,
  Value<String> notas,
  Value<double> elo,
  Value<int> jogos,
  Value<int> rowid,
});

class $$PlayersTableFilterComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apelido => $composableBuilder(
    column: $table.apelido,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posicao => $composableBuilder(
    column: $table.posicao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mao => $composableBuilder(
    column: $table.mao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get convidado => $composableBuilder(
    column: $table.convidado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get elo => $composableBuilder(
    column: $table.elo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jogos => $composableBuilder(
    column: $table.jogos,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apelido => $composableBuilder(
    column: $table.apelido,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posicao => $composableBuilder(
    column: $table.posicao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mao => $composableBuilder(
    column: $table.mao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get convidado => $composableBuilder(
    column: $table.convidado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get elo => $composableBuilder(
    column: $table.elo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jogos => $composableBuilder(
    column: $table.jogos,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get apelido =>
      $composableBuilder(column: $table.apelido, builder: (column) => column);

  GeneratedColumn<String> get posicao =>
      $composableBuilder(column: $table.posicao, builder: (column) => column);

  GeneratedColumn<String> get mao =>
      $composableBuilder(column: $table.mao, builder: (column) => column);

  GeneratedColumn<bool> get convidado =>
      $composableBuilder(column: $table.convidado, builder: (column) => column);

  GeneratedColumn<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => column);

  GeneratedColumn<double> get elo =>
      $composableBuilder(column: $table.elo, builder: (column) => column);

  GeneratedColumn<int> get jogos =>
      $composableBuilder(column: $table.jogos, builder: (column) => column);
}

class $$PlayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayersTable,
          PlayerEntry,
          $$PlayersTableFilterComposer,
          $$PlayersTableOrderingComposer,
          $$PlayersTableAnnotationComposer,
          $$PlayersTableCreateCompanionBuilder,
          $$PlayersTableUpdateCompanionBuilder,
          (
            PlayerEntry,
            BaseReferences<_$AppDatabase, $PlayersTable, PlayerEntry>,
          ),
          PlayerEntry,
          PrefetchHooks Function()
        > {
  $$PlayersTableTableManager(_$AppDatabase db, $PlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> apelido = const Value.absent(),
                Value<String> posicao = const Value.absent(),
                Value<String> mao = const Value.absent(),
                Value<bool> convidado = const Value.absent(),
                Value<String> notas = const Value.absent(),
                Value<double> elo = const Value.absent(),
                Value<int> jogos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlayersCompanion(
                id: id,
                nome: nome,
                apelido: apelido,
                posicao: posicao,
                mao: mao,
                convidado: convidado,
                notas: notas,
                elo: elo,
                jogos: jogos,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nome,
                Value<String> apelido = const Value.absent(),
                required String posicao,
                required String mao,
                Value<bool> convidado = const Value.absent(),
                Value<String> notas = const Value.absent(),
                Value<double> elo = const Value.absent(),
                Value<int> jogos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlayersCompanion.insert(
                id: id,
                nome: nome,
                apelido: apelido,
                posicao: posicao,
                mao: mao,
                convidado: convidado,
                notas: notas,
                elo: elo,
                jogos: jogos,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayersTable,
      PlayerEntry,
      $$PlayersTableFilterComposer,
      $$PlayersTableOrderingComposer,
      $$PlayersTableAnnotationComposer,
      $$PlayersTableCreateCompanionBuilder,
      $$PlayersTableUpdateCompanionBuilder,
      (PlayerEntry, BaseReferences<_$AppDatabase, $PlayersTable, PlayerEntry>),
      PlayerEntry,
      PrefetchHooks Function()
    >;
typedef $$TurmasTableCreateCompanionBuilder = TurmasCompanion Function({
  required String id,
  required String nome,
  Value<String?> local,
  required int weekday,
  required int hour,
  Value<int> minute,
  Value<int> capacity,
  Value<int> openHoursBefore,
  Value<int> fixedPriorityHours,
  Value<int> rowid,
});
typedef $$TurmasTableUpdateCompanionBuilder = TurmasCompanion Function({
  Value<String> id,
  Value<String> nome,
  Value<String?> local,
  Value<int> weekday,
  Value<int> hour,
  Value<int> minute,
  Value<int> capacity,
  Value<int> openHoursBefore,
  Value<int> fixedPriorityHours,
  Value<int> rowid,
});

class $$TurmasTableFilterComposer
    extends Composer<_$AppDatabase, $TurmasTable> {
  $$TurmasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get local => $composableBuilder(
    column: $table.local,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capacity => $composableBuilder(
    column: $table.capacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openHoursBefore => $composableBuilder(
    column: $table.openHoursBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fixedPriorityHours => $composableBuilder(
    column: $table.fixedPriorityHours,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TurmasTableOrderingComposer
    extends Composer<_$AppDatabase, $TurmasTable> {
  $$TurmasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get local => $composableBuilder(
    column: $table.local,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capacity => $composableBuilder(
    column: $table.capacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openHoursBefore => $composableBuilder(
    column: $table.openHoursBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fixedPriorityHours => $composableBuilder(
    column: $table.fixedPriorityHours,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TurmasTableAnnotationComposer
    extends Composer<_$AppDatabase, $TurmasTable> {
  $$TurmasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get local =>
      $composableBuilder(column: $table.local, builder: (column) => column);

  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  GeneratedColumn<int> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumn<int> get capacity =>
      $composableBuilder(column: $table.capacity, builder: (column) => column);

  GeneratedColumn<int> get openHoursBefore => $composableBuilder(
    column: $table.openHoursBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fixedPriorityHours => $composableBuilder(
    column: $table.fixedPriorityHours,
    builder: (column) => column,
  );
}

class $$TurmasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TurmasTable,
          TurmaEntry,
          $$TurmasTableFilterComposer,
          $$TurmasTableOrderingComposer,
          $$TurmasTableAnnotationComposer,
          $$TurmasTableCreateCompanionBuilder,
          $$TurmasTableUpdateCompanionBuilder,
          (TurmaEntry, BaseReferences<_$AppDatabase, $TurmasTable, TurmaEntry>),
          TurmaEntry,
          PrefetchHooks Function()
        > {
  $$TurmasTableTableManager(_$AppDatabase db, $TurmasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TurmasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TurmasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TurmasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String?> local = const Value.absent(),
                Value<int> weekday = const Value.absent(),
                Value<int> hour = const Value.absent(),
                Value<int> minute = const Value.absent(),
                Value<int> capacity = const Value.absent(),
                Value<int> openHoursBefore = const Value.absent(),
                Value<int> fixedPriorityHours = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TurmasCompanion(
                id: id,
                nome: nome,
                local: local,
                weekday: weekday,
                hour: hour,
                minute: minute,
                capacity: capacity,
                openHoursBefore: openHoursBefore,
                fixedPriorityHours: fixedPriorityHours,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nome,
                Value<String?> local = const Value.absent(),
                required int weekday,
                required int hour,
                Value<int> minute = const Value.absent(),
                Value<int> capacity = const Value.absent(),
                Value<int> openHoursBefore = const Value.absent(),
                Value<int> fixedPriorityHours = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TurmasCompanion.insert(
                id: id,
                nome: nome,
                local: local,
                weekday: weekday,
                hour: hour,
                minute: minute,
                capacity: capacity,
                openHoursBefore: openHoursBefore,
                fixedPriorityHours: fixedPriorityHours,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TurmasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TurmasTable,
      TurmaEntry,
      $$TurmasTableFilterComposer,
      $$TurmasTableOrderingComposer,
      $$TurmasTableAnnotationComposer,
      $$TurmasTableCreateCompanionBuilder,
      $$TurmasTableUpdateCompanionBuilder,
      (TurmaEntry, BaseReferences<_$AppDatabase, $TurmasTable, TurmaEntry>),
      TurmaEntry,
      PrefetchHooks Function()
    >;
typedef $$OccurrencesTableCreateCompanionBuilder =
    OccurrencesCompanion Function({
      required String id,
      required String turmaId,
      required DateTime data,
      Value<bool> cancelada,
      Value<int> rowid,
    });
typedef $$OccurrencesTableUpdateCompanionBuilder =
    OccurrencesCompanion Function({
      Value<String> id,
      Value<String> turmaId,
      Value<DateTime> data,
      Value<bool> cancelada,
      Value<int> rowid,
    });

class $$OccurrencesTableFilterComposer
    extends Composer<_$AppDatabase, $OccurrencesTable> {
  $$OccurrencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get turmaId => $composableBuilder(
    column: $table.turmaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get cancelada => $composableBuilder(
    column: $table.cancelada,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OccurrencesTableOrderingComposer
    extends Composer<_$AppDatabase, $OccurrencesTable> {
  $$OccurrencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get turmaId => $composableBuilder(
    column: $table.turmaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get cancelada => $composableBuilder(
    column: $table.cancelada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OccurrencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OccurrencesTable> {
  $$OccurrencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get turmaId =>
      $composableBuilder(column: $table.turmaId, builder: (column) => column);

  GeneratedColumn<DateTime> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<bool> get cancelada =>
      $composableBuilder(column: $table.cancelada, builder: (column) => column);
}

class $$OccurrencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OccurrencesTable,
          OccurrenceEntry,
          $$OccurrencesTableFilterComposer,
          $$OccurrencesTableOrderingComposer,
          $$OccurrencesTableAnnotationComposer,
          $$OccurrencesTableCreateCompanionBuilder,
          $$OccurrencesTableUpdateCompanionBuilder,
          (
            OccurrenceEntry,
            BaseReferences<_$AppDatabase, $OccurrencesTable, OccurrenceEntry>,
          ),
          OccurrenceEntry,
          PrefetchHooks Function()
        > {
  $$OccurrencesTableTableManager(_$AppDatabase db, $OccurrencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OccurrencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OccurrencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OccurrencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> turmaId = const Value.absent(),
                Value<DateTime> data = const Value.absent(),
                Value<bool> cancelada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OccurrencesCompanion(
                id: id,
                turmaId: turmaId,
                data: data,
                cancelada: cancelada,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String turmaId,
                required DateTime data,
                Value<bool> cancelada = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OccurrencesCompanion.insert(
                id: id,
                turmaId: turmaId,
                data: data,
                cancelada: cancelada,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OccurrencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OccurrencesTable,
      OccurrenceEntry,
      $$OccurrencesTableFilterComposer,
      $$OccurrencesTableOrderingComposer,
      $$OccurrencesTableAnnotationComposer,
      $$OccurrencesTableCreateCompanionBuilder,
      $$OccurrencesTableUpdateCompanionBuilder,
      (
        OccurrenceEntry,
        BaseReferences<_$AppDatabase, $OccurrencesTable, OccurrenceEntry>,
      ),
      OccurrenceEntry,
      PrefetchHooks Function()
    >;
typedef $$AttendanceTableCreateCompanionBuilder = AttendanceCompanion Function({
  required String id,
  required String occurrenceId,
  required String playerId,
  required String status,
  required int ordem,
  Value<int> rowid,
});
typedef $$AttendanceTableUpdateCompanionBuilder = AttendanceCompanion Function({
  Value<String> id,
  Value<String> occurrenceId,
  Value<String> playerId,
  Value<String> status,
  Value<int> ordem,
  Value<int> rowid,
});

class $$AttendanceTableFilterComposer
    extends Composer<_$AppDatabase, $AttendanceTable> {
  $$AttendanceTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurrenceId => $composableBuilder(
    column: $table.occurrenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get playerId => $composableBuilder(
    column: $table.playerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttendanceTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendanceTable> {
  $$AttendanceTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurrenceId => $composableBuilder(
    column: $table.occurrenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get playerId => $composableBuilder(
    column: $table.playerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttendanceTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendanceTable> {
  $$AttendanceTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get occurrenceId => $composableBuilder(
    column: $table.occurrenceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get playerId =>
      $composableBuilder(column: $table.playerId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get ordem =>
      $composableBuilder(column: $table.ordem, builder: (column) => column);
}

class $$AttendanceTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttendanceTable,
          AttendanceEntry,
          $$AttendanceTableFilterComposer,
          $$AttendanceTableOrderingComposer,
          $$AttendanceTableAnnotationComposer,
          $$AttendanceTableCreateCompanionBuilder,
          $$AttendanceTableUpdateCompanionBuilder,
          (
            AttendanceEntry,
            BaseReferences<_$AppDatabase, $AttendanceTable, AttendanceEntry>,
          ),
          AttendanceEntry,
          PrefetchHooks Function()
        > {
  $$AttendanceTableTableManager(_$AppDatabase db, $AttendanceTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendanceTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> occurrenceId = const Value.absent(),
                Value<String> playerId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> ordem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttendanceCompanion(
                id: id,
                occurrenceId: occurrenceId,
                playerId: playerId,
                status: status,
                ordem: ordem,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String occurrenceId,
                required String playerId,
                required String status,
                required int ordem,
                Value<int> rowid = const Value.absent(),
              }) => AttendanceCompanion.insert(
                id: id,
                occurrenceId: occurrenceId,
                playerId: playerId,
                status: status,
                ordem: ordem,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AttendanceTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttendanceTable,
      AttendanceEntry,
      $$AttendanceTableFilterComposer,
      $$AttendanceTableOrderingComposer,
      $$AttendanceTableAnnotationComposer,
      $$AttendanceTableCreateCompanionBuilder,
      $$AttendanceTableUpdateCompanionBuilder,
      (
        AttendanceEntry,
        BaseReferences<_$AppDatabase, $AttendanceTable, AttendanceEntry>,
      ),
      AttendanceEntry,
      PrefetchHooks Function()
    >;
typedef $$MatchesTableCreateCompanionBuilder = MatchesCompanion Function({
  required String id,
  required String regras,
  required String times,
  required String status,
  Value<String?> sessionId,
  Value<DateTime?> createdAt,
  Value<int> rowid,
});
typedef $$MatchesTableUpdateCompanionBuilder = MatchesCompanion Function({
  Value<String> id,
  Value<String> regras,
  Value<String> times,
  Value<String> status,
  Value<String?> sessionId,
  Value<DateTime?> createdAt,
  Value<int> rowid,
});

class $$MatchesTableFilterComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get regras => $composableBuilder(
    column: $table.regras,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get times => $composableBuilder(
    column: $table.times,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get regras => $composableBuilder(
    column: $table.regras,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get times => $composableBuilder(
    column: $table.times,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchesTable> {
  $$MatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get regras =>
      $composableBuilder(column: $table.regras, builder: (column) => column);

  GeneratedColumn<String> get times =>
      $composableBuilder(column: $table.times, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchesTable,
          MatchEntry,
          $$MatchesTableFilterComposer,
          $$MatchesTableOrderingComposer,
          $$MatchesTableAnnotationComposer,
          $$MatchesTableCreateCompanionBuilder,
          $$MatchesTableUpdateCompanionBuilder,
          (
            MatchEntry,
            BaseReferences<_$AppDatabase, $MatchesTable, MatchEntry>,
          ),
          MatchEntry,
          PrefetchHooks Function()
        > {
  $$MatchesTableTableManager(_$AppDatabase db, $MatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> regras = const Value.absent(),
                Value<String> times = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchesCompanion(
                id: id,
                regras: regras,
                times: times,
                status: status,
                sessionId: sessionId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String regras,
                required String times,
                required String status,
                Value<String?> sessionId = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchesCompanion.insert(
                id: id,
                regras: regras,
                times: times,
                status: status,
                sessionId: sessionId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchesTable,
      MatchEntry,
      $$MatchesTableFilterComposer,
      $$MatchesTableOrderingComposer,
      $$MatchesTableAnnotationComposer,
      $$MatchesTableCreateCompanionBuilder,
      $$MatchesTableUpdateCompanionBuilder,
      (MatchEntry, BaseReferences<_$AppDatabase, $MatchesTable, MatchEntry>),
      MatchEntry,
      PrefetchHooks Function()
    >;
typedef $$MatchEventsTableCreateCompanionBuilder =
    MatchEventsCompanion Function({
      required String matchId,
      required int seq,
      required String tipo,
      required String payload,
      Value<DateTime?> createdAt,
      Value<int> rowid,
    });
typedef $$MatchEventsTableUpdateCompanionBuilder =
    MatchEventsCompanion Function({
      Value<String> matchId,
      Value<int> seq,
      Value<String> tipo,
      Value<String> payload,
      Value<DateTime?> createdAt,
      Value<int> rowid,
    });

class $$MatchEventsTableFilterComposer
    extends Composer<_$AppDatabase, $MatchEventsTable> {
  $$MatchEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MatchEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $MatchEventsTable> {
  $$MatchEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MatchEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MatchEventsTable> {
  $$MatchEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get matchId =>
      $composableBuilder(column: $table.matchId, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MatchEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MatchEventsTable,
          MatchEventEntry,
          $$MatchEventsTableFilterComposer,
          $$MatchEventsTableOrderingComposer,
          $$MatchEventsTableAnnotationComposer,
          $$MatchEventsTableCreateCompanionBuilder,
          $$MatchEventsTableUpdateCompanionBuilder,
          (
            MatchEventEntry,
            BaseReferences<_$AppDatabase, $MatchEventsTable, MatchEventEntry>,
          ),
          MatchEventEntry,
          PrefetchHooks Function()
        > {
  $$MatchEventsTableTableManager(_$AppDatabase db, $MatchEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatchEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatchEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatchEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> matchId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchEventsCompanion(
                matchId: matchId,
                seq: seq,
                tipo: tipo,
                payload: payload,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String matchId,
                required int seq,
                required String tipo,
                required String payload,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MatchEventsCompanion.insert(
                matchId: matchId,
                seq: seq,
                tipo: tipo,
                payload: payload,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MatchEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MatchEventsTable,
      MatchEventEntry,
      $$MatchEventsTableFilterComposer,
      $$MatchEventsTableOrderingComposer,
      $$MatchEventsTableAnnotationComposer,
      $$MatchEventsTableCreateCompanionBuilder,
      $$MatchEventsTableUpdateCompanionBuilder,
      (
        MatchEventEntry,
        BaseReferences<_$AppDatabase, $MatchEventsTable, MatchEventEntry>,
      ),
      MatchEventEntry,
      PrefetchHooks Function()
    >;
typedef $$DrillsTableCreateCompanionBuilder = DrillsCompanion Function({
  required String id,
  Value<String> title,
  required String data,
  Value<DateTime?> updatedAt,
  Value<int> rowid,
});
typedef $$DrillsTableUpdateCompanionBuilder = DrillsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> data,
  Value<DateTime?> updatedAt,
  Value<int> rowid,
});

class $$DrillsTableFilterComposer
    extends Composer<_$AppDatabase, $DrillsTable> {
  $$DrillsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DrillsTableOrderingComposer
    extends Composer<_$AppDatabase, $DrillsTable> {
  $$DrillsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DrillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DrillsTable> {
  $$DrillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DrillsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DrillsTable,
          DrillEntry,
          $$DrillsTableFilterComposer,
          $$DrillsTableOrderingComposer,
          $$DrillsTableAnnotationComposer,
          $$DrillsTableCreateCompanionBuilder,
          $$DrillsTableUpdateCompanionBuilder,
          (DrillEntry, BaseReferences<_$AppDatabase, $DrillsTable, DrillEntry>),
          DrillEntry,
          PrefetchHooks Function()
        > {
  $$DrillsTableTableManager(_$AppDatabase db, $DrillsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DrillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DrillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DrillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DrillsCompanion(
                id: id,
                title: title,
                data: data,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> title = const Value.absent(),
                required String data,
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DrillsCompanion.insert(
                id: id,
                title: title,
                data: data,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DrillsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DrillsTable,
      DrillEntry,
      $$DrillsTableFilterComposer,
      $$DrillsTableOrderingComposer,
      $$DrillsTableAnnotationComposer,
      $$DrillsTableCreateCompanionBuilder,
      $$DrillsTableUpdateCompanionBuilder,
      (DrillEntry, BaseReferences<_$AppDatabase, $DrillsTable, DrillEntry>),
      DrillEntry,
      PrefetchHooks Function()
    >;
typedef $$FeedbacksTableCreateCompanionBuilder = FeedbacksCompanion Function({
  required String id,
  required String tipo,
  required String texto,
  Value<String> anexos,
  required String status,
  Value<DateTime?> createdAt,
  Value<int> rowid,
});
typedef $$FeedbacksTableUpdateCompanionBuilder = FeedbacksCompanion Function({
  Value<String> id,
  Value<String> tipo,
  Value<String> texto,
  Value<String> anexos,
  Value<String> status,
  Value<DateTime?> createdAt,
  Value<int> rowid,
});

class $$FeedbacksTableFilterComposer
    extends Composer<_$AppDatabase, $FeedbacksTable> {
  $$FeedbacksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anexos => $composableBuilder(
    column: $table.anexos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FeedbacksTableOrderingComposer
    extends Composer<_$AppDatabase, $FeedbacksTable> {
  $$FeedbacksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anexos => $composableBuilder(
    column: $table.anexos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FeedbacksTableAnnotationComposer
    extends Composer<_$AppDatabase, $FeedbacksTable> {
  $$FeedbacksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get texto =>
      $composableBuilder(column: $table.texto, builder: (column) => column);

  GeneratedColumn<String> get anexos =>
      $composableBuilder(column: $table.anexos, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FeedbacksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FeedbacksTable,
          FeedbackEntry,
          $$FeedbacksTableFilterComposer,
          $$FeedbacksTableOrderingComposer,
          $$FeedbacksTableAnnotationComposer,
          $$FeedbacksTableCreateCompanionBuilder,
          $$FeedbacksTableUpdateCompanionBuilder,
          (
            FeedbackEntry,
            BaseReferences<_$AppDatabase, $FeedbacksTable, FeedbackEntry>,
          ),
          FeedbackEntry,
          PrefetchHooks Function()
        > {
  $$FeedbacksTableTableManager(_$AppDatabase db, $FeedbacksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FeedbacksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FeedbacksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FeedbacksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> texto = const Value.absent(),
                Value<String> anexos = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeedbacksCompanion(
                id: id,
                tipo: tipo,
                texto: texto,
                anexos: anexos,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tipo,
                required String texto,
                Value<String> anexos = const Value.absent(),
                required String status,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FeedbacksCompanion.insert(
                id: id,
                tipo: tipo,
                texto: texto,
                anexos: anexos,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FeedbacksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FeedbacksTable,
      FeedbackEntry,
      $$FeedbacksTableFilterComposer,
      $$FeedbacksTableOrderingComposer,
      $$FeedbacksTableAnnotationComposer,
      $$FeedbacksTableCreateCompanionBuilder,
      $$FeedbacksTableUpdateCompanionBuilder,
      (
        FeedbackEntry,
        BaseReferences<_$AppDatabase, $FeedbacksTable, FeedbackEntry>,
      ),
      FeedbackEntry,
      PrefetchHooks Function()
    >;
typedef $$PeladaSessionsTableCreateCompanionBuilder =
    PeladaSessionsCompanion Function({
      required String id,
      Value<String?> occurrenceId,
      required String teams,
      Value<String> bench,
      required String queue,
      Value<int> gameNumber,
      required String status,
      Value<String> regras,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$PeladaSessionsTableUpdateCompanionBuilder =
    PeladaSessionsCompanion Function({
      Value<String> id,
      Value<String?> occurrenceId,
      Value<String> teams,
      Value<String> bench,
      Value<String> queue,
      Value<int> gameNumber,
      Value<String> status,
      Value<String> regras,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$PeladaSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $PeladaSessionsTable> {
  $$PeladaSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurrenceId => $composableBuilder(
    column: $table.occurrenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get teams => $composableBuilder(
    column: $table.teams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bench => $composableBuilder(
    column: $table.bench,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get queue => $composableBuilder(
    column: $table.queue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gameNumber => $composableBuilder(
    column: $table.gameNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get regras => $composableBuilder(
    column: $table.regras,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PeladaSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PeladaSessionsTable> {
  $$PeladaSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurrenceId => $composableBuilder(
    column: $table.occurrenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get teams => $composableBuilder(
    column: $table.teams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bench => $composableBuilder(
    column: $table.bench,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get queue => $composableBuilder(
    column: $table.queue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gameNumber => $composableBuilder(
    column: $table.gameNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get regras => $composableBuilder(
    column: $table.regras,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PeladaSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PeladaSessionsTable> {
  $$PeladaSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get occurrenceId => $composableBuilder(
    column: $table.occurrenceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get teams =>
      $composableBuilder(column: $table.teams, builder: (column) => column);

  GeneratedColumn<String> get bench =>
      $composableBuilder(column: $table.bench, builder: (column) => column);

  GeneratedColumn<String> get queue =>
      $composableBuilder(column: $table.queue, builder: (column) => column);

  GeneratedColumn<int> get gameNumber => $composableBuilder(
    column: $table.gameNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get regras =>
      $composableBuilder(column: $table.regras, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PeladaSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PeladaSessionsTable,
          PeladaSessionEntry,
          $$PeladaSessionsTableFilterComposer,
          $$PeladaSessionsTableOrderingComposer,
          $$PeladaSessionsTableAnnotationComposer,
          $$PeladaSessionsTableCreateCompanionBuilder,
          $$PeladaSessionsTableUpdateCompanionBuilder,
          (
            PeladaSessionEntry,
            BaseReferences<
              _$AppDatabase,
              $PeladaSessionsTable,
              PeladaSessionEntry
            >,
          ),
          PeladaSessionEntry,
          PrefetchHooks Function()
        > {
  $$PeladaSessionsTableTableManager(
    _$AppDatabase db,
    $PeladaSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeladaSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PeladaSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeladaSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> occurrenceId = const Value.absent(),
                Value<String> teams = const Value.absent(),
                Value<String> bench = const Value.absent(),
                Value<String> queue = const Value.absent(),
                Value<int> gameNumber = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> regras = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeladaSessionsCompanion(
                id: id,
                occurrenceId: occurrenceId,
                teams: teams,
                bench: bench,
                queue: queue,
                gameNumber: gameNumber,
                status: status,
                regras: regras,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> occurrenceId = const Value.absent(),
                required String teams,
                Value<String> bench = const Value.absent(),
                required String queue,
                Value<int> gameNumber = const Value.absent(),
                required String status,
                Value<String> regras = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeladaSessionsCompanion.insert(
                id: id,
                occurrenceId: occurrenceId,
                teams: teams,
                bench: bench,
                queue: queue,
                gameNumber: gameNumber,
                status: status,
                regras: regras,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PeladaSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PeladaSessionsTable,
      PeladaSessionEntry,
      $$PeladaSessionsTableFilterComposer,
      $$PeladaSessionsTableOrderingComposer,
      $$PeladaSessionsTableAnnotationComposer,
      $$PeladaSessionsTableCreateCompanionBuilder,
      $$PeladaSessionsTableUpdateCompanionBuilder,
      (
        PeladaSessionEntry,
        BaseReferences<_$AppDatabase, $PeladaSessionsTable, PeladaSessionEntry>,
      ),
      PeladaSessionEntry,
      PrefetchHooks Function()
    >;
typedef $$AppNotificationsTableCreateCompanionBuilder =
    AppNotificationsCompanion Function({
      required String id,
      required String kind,
      Value<String> payload,
      required DateTime createdAt,
      Value<bool> read,
      Value<bool> actionDone,
      Value<int> rowid,
    });
typedef $$AppNotificationsTableUpdateCompanionBuilder =
    AppNotificationsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> payload,
      Value<DateTime> createdAt,
      Value<bool> read,
      Value<bool> actionDone,
      Value<int> rowid,
    });

class $$AppNotificationsTableFilterComposer
    extends Composer<_$AppDatabase, $AppNotificationsTable> {
  $$AppNotificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get read => $composableBuilder(
    column: $table.read,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get actionDone => $composableBuilder(
    column: $table.actionDone,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppNotificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppNotificationsTable> {
  $$AppNotificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get read => $composableBuilder(
    column: $table.read,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get actionDone => $composableBuilder(
    column: $table.actionDone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppNotificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppNotificationsTable> {
  $$AppNotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get read =>
      $composableBuilder(column: $table.read, builder: (column) => column);

  GeneratedColumn<bool> get actionDone => $composableBuilder(
    column: $table.actionDone,
    builder: (column) => column,
  );
}

class $$AppNotificationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppNotificationsTable,
          AppNotificationEntry,
          $$AppNotificationsTableFilterComposer,
          $$AppNotificationsTableOrderingComposer,
          $$AppNotificationsTableAnnotationComposer,
          $$AppNotificationsTableCreateCompanionBuilder,
          $$AppNotificationsTableUpdateCompanionBuilder,
          (
            AppNotificationEntry,
            BaseReferences<
              _$AppDatabase,
              $AppNotificationsTable,
              AppNotificationEntry
            >,
          ),
          AppNotificationEntry,
          PrefetchHooks Function()
        > {
  $$AppNotificationsTableTableManager(
    _$AppDatabase db,
    $AppNotificationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppNotificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppNotificationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppNotificationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> read = const Value.absent(),
                Value<bool> actionDone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppNotificationsCompanion(
                id: id,
                kind: kind,
                payload: payload,
                createdAt: createdAt,
                read: read,
                actionDone: actionDone,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                Value<String> payload = const Value.absent(),
                required DateTime createdAt,
                Value<bool> read = const Value.absent(),
                Value<bool> actionDone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppNotificationsCompanion.insert(
                id: id,
                kind: kind,
                payload: payload,
                createdAt: createdAt,
                read: read,
                actionDone: actionDone,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppNotificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppNotificationsTable,
      AppNotificationEntry,
      $$AppNotificationsTableFilterComposer,
      $$AppNotificationsTableOrderingComposer,
      $$AppNotificationsTableAnnotationComposer,
      $$AppNotificationsTableCreateCompanionBuilder,
      $$AppNotificationsTableUpdateCompanionBuilder,
      (
        AppNotificationEntry,
        BaseReferences<
          _$AppDatabase,
          $AppNotificationsTable,
          AppNotificationEntry
        >,
      ),
      AppNotificationEntry,
      PrefetchHooks Function()
    >;
typedef $$AppPreferencesTableCreateCompanionBuilder =
    AppPreferencesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppPreferencesTableUpdateCompanionBuilder =
    AppPreferencesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppPreferencesTable,
          AppPreferenceEntry,
          $$AppPreferencesTableFilterComposer,
          $$AppPreferencesTableOrderingComposer,
          $$AppPreferencesTableAnnotationComposer,
          $$AppPreferencesTableCreateCompanionBuilder,
          $$AppPreferencesTableUpdateCompanionBuilder,
          (
            AppPreferenceEntry,
            BaseReferences<
              _$AppDatabase,
              $AppPreferencesTable,
              AppPreferenceEntry
            >,
          ),
          AppPreferenceEntry,
          PrefetchHooks Function()
        > {
  $$AppPreferencesTableTableManager(
    _$AppDatabase db,
    $AppPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppPreferencesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppPreferencesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppPreferencesTable,
      AppPreferenceEntry,
      $$AppPreferencesTableFilterComposer,
      $$AppPreferencesTableOrderingComposer,
      $$AppPreferencesTableAnnotationComposer,
      $$AppPreferencesTableCreateCompanionBuilder,
      $$AppPreferencesTableUpdateCompanionBuilder,
      (
        AppPreferenceEntry,
        BaseReferences<_$AppDatabase, $AppPreferencesTable, AppPreferenceEntry>,
      ),
      AppPreferenceEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PlayersTableTableManager get players =>
      $$PlayersTableTableManager(_db, _db.players);
  $$TurmasTableTableManager get turmas =>
      $$TurmasTableTableManager(_db, _db.turmas);
  $$OccurrencesTableTableManager get occurrences =>
      $$OccurrencesTableTableManager(_db, _db.occurrences);
  $$AttendanceTableTableManager get attendance =>
      $$AttendanceTableTableManager(_db, _db.attendance);
  $$MatchesTableTableManager get matches =>
      $$MatchesTableTableManager(_db, _db.matches);
  $$MatchEventsTableTableManager get matchEvents =>
      $$MatchEventsTableTableManager(_db, _db.matchEvents);
  $$DrillsTableTableManager get drills =>
      $$DrillsTableTableManager(_db, _db.drills);
  $$FeedbacksTableTableManager get feedbacks =>
      $$FeedbacksTableTableManager(_db, _db.feedbacks);
  $$PeladaSessionsTableTableManager get peladaSessions =>
      $$PeladaSessionsTableTableManager(_db, _db.peladaSessions);
  $$AppNotificationsTableTableManager get appNotifications =>
      $$AppNotificationsTableTableManager(_db, _db.appNotifications);
  $$AppPreferencesTableTableManager get appPreferences =>
      $$AppPreferencesTableTableManager(_db, _db.appPreferences);
}
