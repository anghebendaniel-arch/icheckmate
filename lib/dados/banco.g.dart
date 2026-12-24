// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banco.dart';

// ignore_for_file: type=lint
class $RepertoriosTable extends Repertorios
    with TableInfo<$RepertoriosTable, LinhaDeRepertorio> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RepertoriosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descricaoMeta = const VerificationMeta(
    'descricao',
  );
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
    'descricao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<CorDoRepertorio, String> cor =
      GeneratedColumn<String>(
        'cor',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CorDoRepertorio>($RepertoriosTable.$convertercor);
  static const VerificationMeta _capaFenMeta = const VerificationMeta(
    'capaFen',
  );
  @override
  late final GeneratedColumn<String> capaFen = GeneratedColumn<String>(
    'capa_fen',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _criadoEmMeta = const VerificationMeta(
    'criadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> criadoEm = GeneratedColumn<DateTime>(
    'criado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _apagadoEmMeta = const VerificationMeta(
    'apagadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> apagadoEm = GeneratedColumn<DateTime>(
    'apagado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    descricao,
    cor,
    capaFen,
    criadoEm,
    atualizadoEm,
    apagadoEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'repertorios';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaDeRepertorio> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('descricao')) {
      context.handle(
        _descricaoMeta,
        descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta),
      );
    }
    if (data.containsKey('capa_fen')) {
      context.handle(
        _capaFenMeta,
        capaFen.isAcceptableOrUnknown(data['capa_fen']!, _capaFenMeta),
      );
    }
    if (data.containsKey('criado_em')) {
      context.handle(
        _criadoEmMeta,
        criadoEm.isAcceptableOrUnknown(data['criado_em']!, _criadoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_criadoEmMeta);
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_atualizadoEmMeta);
    }
    if (data.containsKey('apagado_em')) {
      context.handle(
        _apagadoEmMeta,
        apagadoEm.isAcceptableOrUnknown(data['apagado_em']!, _apagadoEmMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LinhaDeRepertorio map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaDeRepertorio(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      descricao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descricao'],
      )!,
      cor: $RepertoriosTable.$convertercor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}cor'],
        )!,
      ),
      capaFen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}capa_fen'],
      ),
      criadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}criado_em'],
      )!,
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      )!,
      apagadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}apagado_em'],
      ),
    );
  }

  @override
  $RepertoriosTable createAlias(String alias) {
    return $RepertoriosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CorDoRepertorio, String, String> $convertercor =
      const EnumNameConverter<CorDoRepertorio>(CorDoRepertorio.values);
}

class LinhaDeRepertorio extends DataClass
    implements Insertable<LinhaDeRepertorio> {
  final int id;
  final String nome;
  final String descricao;

  /// Gravada pelo nome do enum: valor novo só no fim.
  final CorDoRepertorio cor;

  /// Chave da posição escolhida como capa do cartão (chaveDaPosicao, a
  /// partir da R02a); nula = capa automática (ArvoreDoRepertorio.capa). O
  /// nome da coluna ficou da v1.
  final String? capaFen;
  final DateTime criadoEm;
  final DateTime atualizadoEm;
  final DateTime? apagadoEm;
  const LinhaDeRepertorio({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.cor,
    this.capaFen,
    required this.criadoEm,
    required this.atualizadoEm,
    this.apagadoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    map['descricao'] = Variable<String>(descricao);
    {
      map['cor'] = Variable<String>($RepertoriosTable.$convertercor.toSql(cor));
    }
    if (!nullToAbsent || capaFen != null) {
      map['capa_fen'] = Variable<String>(capaFen);
    }
    map['criado_em'] = Variable<DateTime>(criadoEm);
    map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    if (!nullToAbsent || apagadoEm != null) {
      map['apagado_em'] = Variable<DateTime>(apagadoEm);
    }
    return map;
  }

  RepertoriosCompanion toCompanion(bool nullToAbsent) {
    return RepertoriosCompanion(
      id: Value(id),
      nome: Value(nome),
      descricao: Value(descricao),
      cor: Value(cor),
      capaFen: capaFen == null && nullToAbsent
          ? const Value.absent()
          : Value(capaFen),
      criadoEm: Value(criadoEm),
      atualizadoEm: Value(atualizadoEm),
      apagadoEm: apagadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(apagadoEm),
    );
  }

  factory LinhaDeRepertorio.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaDeRepertorio(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      descricao: serializer.fromJson<String>(json['descricao']),
      cor: $RepertoriosTable.$convertercor.fromJson(
        serializer.fromJson<String>(json['cor']),
      ),
      capaFen: serializer.fromJson<String?>(json['capaFen']),
      criadoEm: serializer.fromJson<DateTime>(json['criadoEm']),
      atualizadoEm: serializer.fromJson<DateTime>(json['atualizadoEm']),
      apagadoEm: serializer.fromJson<DateTime?>(json['apagadoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'descricao': serializer.toJson<String>(descricao),
      'cor': serializer.toJson<String>(
        $RepertoriosTable.$convertercor.toJson(cor),
      ),
      'capaFen': serializer.toJson<String?>(capaFen),
      'criadoEm': serializer.toJson<DateTime>(criadoEm),
      'atualizadoEm': serializer.toJson<DateTime>(atualizadoEm),
      'apagadoEm': serializer.toJson<DateTime?>(apagadoEm),
    };
  }

  LinhaDeRepertorio copyWith({
    int? id,
    String? nome,
    String? descricao,
    CorDoRepertorio? cor,
    Value<String?> capaFen = const Value.absent(),
    DateTime? criadoEm,
    DateTime? atualizadoEm,
    Value<DateTime?> apagadoEm = const Value.absent(),
  }) => LinhaDeRepertorio(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    descricao: descricao ?? this.descricao,
    cor: cor ?? this.cor,
    capaFen: capaFen.present ? capaFen.value : this.capaFen,
    criadoEm: criadoEm ?? this.criadoEm,
    atualizadoEm: atualizadoEm ?? this.atualizadoEm,
    apagadoEm: apagadoEm.present ? apagadoEm.value : this.apagadoEm,
  );
  LinhaDeRepertorio copyWithCompanion(RepertoriosCompanion data) {
    return LinhaDeRepertorio(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      cor: data.cor.present ? data.cor.value : this.cor,
      capaFen: data.capaFen.present ? data.capaFen.value : this.capaFen,
      criadoEm: data.criadoEm.present ? data.criadoEm.value : this.criadoEm,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      apagadoEm: data.apagadoEm.present ? data.apagadoEm.value : this.apagadoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaDeRepertorio(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('descricao: $descricao, ')
          ..write('cor: $cor, ')
          ..write('capaFen: $capaFen, ')
          ..write('criadoEm: $criadoEm, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('apagadoEm: $apagadoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nome,
    descricao,
    cor,
    capaFen,
    criadoEm,
    atualizadoEm,
    apagadoEm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaDeRepertorio &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.descricao == this.descricao &&
          other.cor == this.cor &&
          other.capaFen == this.capaFen &&
          other.criadoEm == this.criadoEm &&
          other.atualizadoEm == this.atualizadoEm &&
          other.apagadoEm == this.apagadoEm);
}

class RepertoriosCompanion extends UpdateCompanion<LinhaDeRepertorio> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String> descricao;
  final Value<CorDoRepertorio> cor;
  final Value<String?> capaFen;
  final Value<DateTime> criadoEm;
  final Value<DateTime> atualizadoEm;
  final Value<DateTime?> apagadoEm;
  const RepertoriosCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.descricao = const Value.absent(),
    this.cor = const Value.absent(),
    this.capaFen = const Value.absent(),
    this.criadoEm = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.apagadoEm = const Value.absent(),
  });
  RepertoriosCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    this.descricao = const Value.absent(),
    required CorDoRepertorio cor,
    this.capaFen = const Value.absent(),
    required DateTime criadoEm,
    required DateTime atualizadoEm,
    this.apagadoEm = const Value.absent(),
  }) : nome = Value(nome),
       cor = Value(cor),
       criadoEm = Value(criadoEm),
       atualizadoEm = Value(atualizadoEm);
  static Insertable<LinhaDeRepertorio> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? descricao,
    Expression<String>? cor,
    Expression<String>? capaFen,
    Expression<DateTime>? criadoEm,
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? apagadoEm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (descricao != null) 'descricao': descricao,
      if (cor != null) 'cor': cor,
      if (capaFen != null) 'capa_fen': capaFen,
      if (criadoEm != null) 'criado_em': criadoEm,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (apagadoEm != null) 'apagado_em': apagadoEm,
    });
  }

  RepertoriosCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<String>? descricao,
    Value<CorDoRepertorio>? cor,
    Value<String?>? capaFen,
    Value<DateTime>? criadoEm,
    Value<DateTime>? atualizadoEm,
    Value<DateTime?>? apagadoEm,
  }) {
    return RepertoriosCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      descricao: descricao ?? this.descricao,
      cor: cor ?? this.cor,
      capaFen: capaFen ?? this.capaFen,
      criadoEm: criadoEm ?? this.criadoEm,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      apagadoEm: apagadoEm ?? this.apagadoEm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (cor.present) {
      map['cor'] = Variable<String>(
        $RepertoriosTable.$convertercor.toSql(cor.value),
      );
    }
    if (capaFen.present) {
      map['capa_fen'] = Variable<String>(capaFen.value);
    }
    if (criadoEm.present) {
      map['criado_em'] = Variable<DateTime>(criadoEm.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (apagadoEm.present) {
      map['apagado_em'] = Variable<DateTime>(apagadoEm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RepertoriosCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('descricao: $descricao, ')
          ..write('cor: $cor, ')
          ..write('capaFen: $capaFen, ')
          ..write('criadoEm: $criadoEm, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('apagadoEm: $apagadoEm')
          ..write(')'))
        .toString();
  }
}

class $PosicoesTable extends Posicoes
    with TableInfo<$PosicoesTable, LinhaDePosicao> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PosicoesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _repertorioIdMeta = const VerificationMeta(
    'repertorioId',
  );
  @override
  late final GeneratedColumn<int> repertorioId = GeneratedColumn<int>(
    'repertorio_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES repertorios (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _chaveMeta = const VerificationMeta('chave');
  @override
  late final GeneratedColumn<String> chave = GeneratedColumn<String>(
    'chave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _criadoEmMeta = const VerificationMeta(
    'criadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> criadoEm = GeneratedColumn<DateTime>(
    'criado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, repertorioId, chave, criadoEm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'posicoes';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaDePosicao> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('repertorio_id')) {
      context.handle(
        _repertorioIdMeta,
        repertorioId.isAcceptableOrUnknown(
          data['repertorio_id']!,
          _repertorioIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_repertorioIdMeta);
    }
    if (data.containsKey('chave')) {
      context.handle(
        _chaveMeta,
        chave.isAcceptableOrUnknown(data['chave']!, _chaveMeta),
      );
    } else if (isInserting) {
      context.missing(_chaveMeta);
    }
    if (data.containsKey('criado_em')) {
      context.handle(
        _criadoEmMeta,
        criadoEm.isAcceptableOrUnknown(data['criado_em']!, _criadoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_criadoEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {repertorioId, chave},
  ];
  @override
  LinhaDePosicao map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaDePosicao(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      repertorioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repertorio_id'],
      )!,
      chave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chave'],
      )!,
      criadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}criado_em'],
      )!,
    );
  }

  @override
  $PosicoesTable createAlias(String alias) {
    return $PosicoesTable(attachedDatabase, alias);
  }
}

class LinhaDePosicao extends DataClass implements Insertable<LinhaDePosicao> {
  final int id;
  final int repertorioId;

  /// Os 4 primeiros campos do FEN, sempre por chaveDaPosicao
  /// (lib/dominio/aberturas.dart), a mesma chave da base do Lichess.
  final String chave;
  final DateTime criadoEm;
  const LinhaDePosicao({
    required this.id,
    required this.repertorioId,
    required this.chave,
    required this.criadoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['repertorio_id'] = Variable<int>(repertorioId);
    map['chave'] = Variable<String>(chave);
    map['criado_em'] = Variable<DateTime>(criadoEm);
    return map;
  }

  PosicoesCompanion toCompanion(bool nullToAbsent) {
    return PosicoesCompanion(
      id: Value(id),
      repertorioId: Value(repertorioId),
      chave: Value(chave),
      criadoEm: Value(criadoEm),
    );
  }

  factory LinhaDePosicao.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaDePosicao(
      id: serializer.fromJson<int>(json['id']),
      repertorioId: serializer.fromJson<int>(json['repertorioId']),
      chave: serializer.fromJson<String>(json['chave']),
      criadoEm: serializer.fromJson<DateTime>(json['criadoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'repertorioId': serializer.toJson<int>(repertorioId),
      'chave': serializer.toJson<String>(chave),
      'criadoEm': serializer.toJson<DateTime>(criadoEm),
    };
  }

  LinhaDePosicao copyWith({
    int? id,
    int? repertorioId,
    String? chave,
    DateTime? criadoEm,
  }) => LinhaDePosicao(
    id: id ?? this.id,
    repertorioId: repertorioId ?? this.repertorioId,
    chave: chave ?? this.chave,
    criadoEm: criadoEm ?? this.criadoEm,
  );
  LinhaDePosicao copyWithCompanion(PosicoesCompanion data) {
    return LinhaDePosicao(
      id: data.id.present ? data.id.value : this.id,
      repertorioId: data.repertorioId.present
          ? data.repertorioId.value
          : this.repertorioId,
      chave: data.chave.present ? data.chave.value : this.chave,
      criadoEm: data.criadoEm.present ? data.criadoEm.value : this.criadoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaDePosicao(')
          ..write('id: $id, ')
          ..write('repertorioId: $repertorioId, ')
          ..write('chave: $chave, ')
          ..write('criadoEm: $criadoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, repertorioId, chave, criadoEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaDePosicao &&
          other.id == this.id &&
          other.repertorioId == this.repertorioId &&
          other.chave == this.chave &&
          other.criadoEm == this.criadoEm);
}

class PosicoesCompanion extends UpdateCompanion<LinhaDePosicao> {
  final Value<int> id;
  final Value<int> repertorioId;
  final Value<String> chave;
  final Value<DateTime> criadoEm;
  const PosicoesCompanion({
    this.id = const Value.absent(),
    this.repertorioId = const Value.absent(),
    this.chave = const Value.absent(),
    this.criadoEm = const Value.absent(),
  });
  PosicoesCompanion.insert({
    this.id = const Value.absent(),
    required int repertorioId,
    required String chave,
    required DateTime criadoEm,
  }) : repertorioId = Value(repertorioId),
       chave = Value(chave),
       criadoEm = Value(criadoEm);
  static Insertable<LinhaDePosicao> custom({
    Expression<int>? id,
    Expression<int>? repertorioId,
    Expression<String>? chave,
    Expression<DateTime>? criadoEm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (repertorioId != null) 'repertorio_id': repertorioId,
      if (chave != null) 'chave': chave,
      if (criadoEm != null) 'criado_em': criadoEm,
    });
  }

  PosicoesCompanion copyWith({
    Value<int>? id,
    Value<int>? repertorioId,
    Value<String>? chave,
    Value<DateTime>? criadoEm,
  }) {
    return PosicoesCompanion(
      id: id ?? this.id,
      repertorioId: repertorioId ?? this.repertorioId,
      chave: chave ?? this.chave,
      criadoEm: criadoEm ?? this.criadoEm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (repertorioId.present) {
      map['repertorio_id'] = Variable<int>(repertorioId.value);
    }
    if (chave.present) {
      map['chave'] = Variable<String>(chave.value);
    }
    if (criadoEm.present) {
      map['criado_em'] = Variable<DateTime>(criadoEm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PosicoesCompanion(')
          ..write('id: $id, ')
          ..write('repertorioId: $repertorioId, ')
          ..write('chave: $chave, ')
          ..write('criadoEm: $criadoEm')
          ..write(')'))
        .toString();
  }
}

class $LancesTable extends Lances with TableInfo<$LancesTable, LinhaDeLance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LancesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _repertorioIdMeta = const VerificationMeta(
    'repertorioId',
  );
  @override
  late final GeneratedColumn<int> repertorioId = GeneratedColumn<int>(
    'repertorio_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES repertorios (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dePosicaoIdMeta = const VerificationMeta(
    'dePosicaoId',
  );
  @override
  late final GeneratedColumn<int> dePosicaoId = GeneratedColumn<int>(
    'de_posicao_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES posicoes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _paraPosicaoIdMeta = const VerificationMeta(
    'paraPosicaoId',
  );
  @override
  late final GeneratedColumn<int> paraPosicaoId = GeneratedColumn<int>(
    'para_posicao_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES posicoes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _uciMeta = const VerificationMeta('uci');
  @override
  late final GeneratedColumn<String> uci = GeneratedColumn<String>(
    'uci',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sanMeta = const VerificationMeta('san');
  @override
  late final GeneratedColumn<String> san = GeneratedColumn<String>(
    'san',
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
  static const VerificationMeta _criadoEmMeta = const VerificationMeta(
    'criadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> criadoEm = GeneratedColumn<DateTime>(
    'criado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _comentarioMeta = const VerificationMeta(
    'comentario',
  );
  @override
  late final GeneratedColumn<String> comentario = GeneratedColumn<String>(
    'comentario',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    repertorioId,
    dePosicaoId,
    paraPosicaoId,
    uci,
    san,
    ordem,
    criadoEm,
    comentario,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lances';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaDeLance> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('repertorio_id')) {
      context.handle(
        _repertorioIdMeta,
        repertorioId.isAcceptableOrUnknown(
          data['repertorio_id']!,
          _repertorioIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_repertorioIdMeta);
    }
    if (data.containsKey('de_posicao_id')) {
      context.handle(
        _dePosicaoIdMeta,
        dePosicaoId.isAcceptableOrUnknown(
          data['de_posicao_id']!,
          _dePosicaoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dePosicaoIdMeta);
    }
    if (data.containsKey('para_posicao_id')) {
      context.handle(
        _paraPosicaoIdMeta,
        paraPosicaoId.isAcceptableOrUnknown(
          data['para_posicao_id']!,
          _paraPosicaoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_paraPosicaoIdMeta);
    }
    if (data.containsKey('uci')) {
      context.handle(
        _uciMeta,
        uci.isAcceptableOrUnknown(data['uci']!, _uciMeta),
      );
    } else if (isInserting) {
      context.missing(_uciMeta);
    }
    if (data.containsKey('san')) {
      context.handle(
        _sanMeta,
        san.isAcceptableOrUnknown(data['san']!, _sanMeta),
      );
    } else if (isInserting) {
      context.missing(_sanMeta);
    }
    if (data.containsKey('ordem')) {
      context.handle(
        _ordemMeta,
        ordem.isAcceptableOrUnknown(data['ordem']!, _ordemMeta),
      );
    } else if (isInserting) {
      context.missing(_ordemMeta);
    }
    if (data.containsKey('criado_em')) {
      context.handle(
        _criadoEmMeta,
        criadoEm.isAcceptableOrUnknown(data['criado_em']!, _criadoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_criadoEmMeta);
    }
    if (data.containsKey('comentario')) {
      context.handle(
        _comentarioMeta,
        comentario.isAcceptableOrUnknown(data['comentario']!, _comentarioMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {dePosicaoId, uci},
  ];
  @override
  LinhaDeLance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaDeLance(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      repertorioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repertorio_id'],
      )!,
      dePosicaoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}de_posicao_id'],
      )!,
      paraPosicaoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}para_posicao_id'],
      )!,
      uci: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uci'],
      )!,
      san: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}san'],
      )!,
      ordem: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordem'],
      )!,
      criadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}criado_em'],
      )!,
      comentario: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comentario'],
      ),
    );
  }

  @override
  $LancesTable createAlias(String alias) {
    return $LancesTable(attachedDatabase, alias);
  }
}

class LinhaDeLance extends DataClass implements Insertable<LinhaDeLance> {
  final int id;
  final int repertorioId;
  final int dePosicaoId;
  final int paraPosicaoId;

  /// Forma padrão: e2e4, e1g1 (roque com o rei na casa final), e7e8q.
  final String uci;

  /// Sem número de lance: e4, Nxf6+, O-O, e8=Q.
  final String san;

  /// Ordem de gravação entre os lances da mesma posição de origem: começa
  /// em 1, a próxima é a maior + 1 (buracos depois de apagar são normais).
  final int ordem;
  final DateTime criadoEm;

  /// Comentário do lance (P03), já limpo por limparComentario
  /// (lib/dominio/comentario.dart); nulo = sem comentário, nunca vazio.
  final String? comentario;
  const LinhaDeLance({
    required this.id,
    required this.repertorioId,
    required this.dePosicaoId,
    required this.paraPosicaoId,
    required this.uci,
    required this.san,
    required this.ordem,
    required this.criadoEm,
    this.comentario,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['repertorio_id'] = Variable<int>(repertorioId);
    map['de_posicao_id'] = Variable<int>(dePosicaoId);
    map['para_posicao_id'] = Variable<int>(paraPosicaoId);
    map['uci'] = Variable<String>(uci);
    map['san'] = Variable<String>(san);
    map['ordem'] = Variable<int>(ordem);
    map['criado_em'] = Variable<DateTime>(criadoEm);
    if (!nullToAbsent || comentario != null) {
      map['comentario'] = Variable<String>(comentario);
    }
    return map;
  }

  LancesCompanion toCompanion(bool nullToAbsent) {
    return LancesCompanion(
      id: Value(id),
      repertorioId: Value(repertorioId),
      dePosicaoId: Value(dePosicaoId),
      paraPosicaoId: Value(paraPosicaoId),
      uci: Value(uci),
      san: Value(san),
      ordem: Value(ordem),
      criadoEm: Value(criadoEm),
      comentario: comentario == null && nullToAbsent
          ? const Value.absent()
          : Value(comentario),
    );
  }

  factory LinhaDeLance.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaDeLance(
      id: serializer.fromJson<int>(json['id']),
      repertorioId: serializer.fromJson<int>(json['repertorioId']),
      dePosicaoId: serializer.fromJson<int>(json['dePosicaoId']),
      paraPosicaoId: serializer.fromJson<int>(json['paraPosicaoId']),
      uci: serializer.fromJson<String>(json['uci']),
      san: serializer.fromJson<String>(json['san']),
      ordem: serializer.fromJson<int>(json['ordem']),
      criadoEm: serializer.fromJson<DateTime>(json['criadoEm']),
      comentario: serializer.fromJson<String?>(json['comentario']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'repertorioId': serializer.toJson<int>(repertorioId),
      'dePosicaoId': serializer.toJson<int>(dePosicaoId),
      'paraPosicaoId': serializer.toJson<int>(paraPosicaoId),
      'uci': serializer.toJson<String>(uci),
      'san': serializer.toJson<String>(san),
      'ordem': serializer.toJson<int>(ordem),
      'criadoEm': serializer.toJson<DateTime>(criadoEm),
      'comentario': serializer.toJson<String?>(comentario),
    };
  }

  LinhaDeLance copyWith({
    int? id,
    int? repertorioId,
    int? dePosicaoId,
    int? paraPosicaoId,
    String? uci,
    String? san,
    int? ordem,
    DateTime? criadoEm,
    Value<String?> comentario = const Value.absent(),
  }) => LinhaDeLance(
    id: id ?? this.id,
    repertorioId: repertorioId ?? this.repertorioId,
    dePosicaoId: dePosicaoId ?? this.dePosicaoId,
    paraPosicaoId: paraPosicaoId ?? this.paraPosicaoId,
    uci: uci ?? this.uci,
    san: san ?? this.san,
    ordem: ordem ?? this.ordem,
    criadoEm: criadoEm ?? this.criadoEm,
    comentario: comentario.present ? comentario.value : this.comentario,
  );
  LinhaDeLance copyWithCompanion(LancesCompanion data) {
    return LinhaDeLance(
      id: data.id.present ? data.id.value : this.id,
      repertorioId: data.repertorioId.present
          ? data.repertorioId.value
          : this.repertorioId,
      dePosicaoId: data.dePosicaoId.present
          ? data.dePosicaoId.value
          : this.dePosicaoId,
      paraPosicaoId: data.paraPosicaoId.present
          ? data.paraPosicaoId.value
          : this.paraPosicaoId,
      uci: data.uci.present ? data.uci.value : this.uci,
      san: data.san.present ? data.san.value : this.san,
      ordem: data.ordem.present ? data.ordem.value : this.ordem,
      criadoEm: data.criadoEm.present ? data.criadoEm.value : this.criadoEm,
      comentario: data.comentario.present
          ? data.comentario.value
          : this.comentario,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaDeLance(')
          ..write('id: $id, ')
          ..write('repertorioId: $repertorioId, ')
          ..write('dePosicaoId: $dePosicaoId, ')
          ..write('paraPosicaoId: $paraPosicaoId, ')
          ..write('uci: $uci, ')
          ..write('san: $san, ')
          ..write('ordem: $ordem, ')
          ..write('criadoEm: $criadoEm, ')
          ..write('comentario: $comentario')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    repertorioId,
    dePosicaoId,
    paraPosicaoId,
    uci,
    san,
    ordem,
    criadoEm,
    comentario,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaDeLance &&
          other.id == this.id &&
          other.repertorioId == this.repertorioId &&
          other.dePosicaoId == this.dePosicaoId &&
          other.paraPosicaoId == this.paraPosicaoId &&
          other.uci == this.uci &&
          other.san == this.san &&
          other.ordem == this.ordem &&
          other.criadoEm == this.criadoEm &&
          other.comentario == this.comentario);
}

class LancesCompanion extends UpdateCompanion<LinhaDeLance> {
  final Value<int> id;
  final Value<int> repertorioId;
  final Value<int> dePosicaoId;
  final Value<int> paraPosicaoId;
  final Value<String> uci;
  final Value<String> san;
  final Value<int> ordem;
  final Value<DateTime> criadoEm;
  final Value<String?> comentario;
  const LancesCompanion({
    this.id = const Value.absent(),
    this.repertorioId = const Value.absent(),
    this.dePosicaoId = const Value.absent(),
    this.paraPosicaoId = const Value.absent(),
    this.uci = const Value.absent(),
    this.san = const Value.absent(),
    this.ordem = const Value.absent(),
    this.criadoEm = const Value.absent(),
    this.comentario = const Value.absent(),
  });
  LancesCompanion.insert({
    this.id = const Value.absent(),
    required int repertorioId,
    required int dePosicaoId,
    required int paraPosicaoId,
    required String uci,
    required String san,
    required int ordem,
    required DateTime criadoEm,
    this.comentario = const Value.absent(),
  }) : repertorioId = Value(repertorioId),
       dePosicaoId = Value(dePosicaoId),
       paraPosicaoId = Value(paraPosicaoId),
       uci = Value(uci),
       san = Value(san),
       ordem = Value(ordem),
       criadoEm = Value(criadoEm);
  static Insertable<LinhaDeLance> custom({
    Expression<int>? id,
    Expression<int>? repertorioId,
    Expression<int>? dePosicaoId,
    Expression<int>? paraPosicaoId,
    Expression<String>? uci,
    Expression<String>? san,
    Expression<int>? ordem,
    Expression<DateTime>? criadoEm,
    Expression<String>? comentario,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (repertorioId != null) 'repertorio_id': repertorioId,
      if (dePosicaoId != null) 'de_posicao_id': dePosicaoId,
      if (paraPosicaoId != null) 'para_posicao_id': paraPosicaoId,
      if (uci != null) 'uci': uci,
      if (san != null) 'san': san,
      if (ordem != null) 'ordem': ordem,
      if (criadoEm != null) 'criado_em': criadoEm,
      if (comentario != null) 'comentario': comentario,
    });
  }

  LancesCompanion copyWith({
    Value<int>? id,
    Value<int>? repertorioId,
    Value<int>? dePosicaoId,
    Value<int>? paraPosicaoId,
    Value<String>? uci,
    Value<String>? san,
    Value<int>? ordem,
    Value<DateTime>? criadoEm,
    Value<String?>? comentario,
  }) {
    return LancesCompanion(
      id: id ?? this.id,
      repertorioId: repertorioId ?? this.repertorioId,
      dePosicaoId: dePosicaoId ?? this.dePosicaoId,
      paraPosicaoId: paraPosicaoId ?? this.paraPosicaoId,
      uci: uci ?? this.uci,
      san: san ?? this.san,
      ordem: ordem ?? this.ordem,
      criadoEm: criadoEm ?? this.criadoEm,
      comentario: comentario ?? this.comentario,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (repertorioId.present) {
      map['repertorio_id'] = Variable<int>(repertorioId.value);
    }
    if (dePosicaoId.present) {
      map['de_posicao_id'] = Variable<int>(dePosicaoId.value);
    }
    if (paraPosicaoId.present) {
      map['para_posicao_id'] = Variable<int>(paraPosicaoId.value);
    }
    if (uci.present) {
      map['uci'] = Variable<String>(uci.value);
    }
    if (san.present) {
      map['san'] = Variable<String>(san.value);
    }
    if (ordem.present) {
      map['ordem'] = Variable<int>(ordem.value);
    }
    if (criadoEm.present) {
      map['criado_em'] = Variable<DateTime>(criadoEm.value);
    }
    if (comentario.present) {
      map['comentario'] = Variable<String>(comentario.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LancesCompanion(')
          ..write('id: $id, ')
          ..write('repertorioId: $repertorioId, ')
          ..write('dePosicaoId: $dePosicaoId, ')
          ..write('paraPosicaoId: $paraPosicaoId, ')
          ..write('uci: $uci, ')
          ..write('san: $san, ')
          ..write('ordem: $ordem, ')
          ..write('criadoEm: $criadoEm, ')
          ..write('comentario: $comentario')
          ..write(')'))
        .toString();
  }
}

class $TreinosTable extends Treinos
    with TableInfo<$TreinosTable, LinhaDeTreino> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TreinosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _repertorioIdMeta = const VerificationMeta(
    'repertorioId',
  );
  @override
  late final GeneratedColumn<int> repertorioId = GeneratedColumn<int>(
    'repertorio_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES repertorios (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoDeTreino, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoDeTreino>($TreinosTable.$convertertipo);
  static const VerificationMeta _comecoMeta = const VerificationMeta('comeco');
  @override
  late final GeneratedColumn<String> comeco = GeneratedColumn<String>(
    'comeco',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _desdeMeta = const VerificationMeta('desde');
  @override
  late final GeneratedColumn<String> desde = GeneratedColumn<String>(
    'desde',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _primeiraRespostaEmMeta =
      const VerificationMeta('primeiraRespostaEm');
  @override
  late final GeneratedColumn<DateTime> primeiraRespostaEm =
      GeneratedColumn<DateTime>(
        'primeira_resposta_em',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _ultimaRespostaEmMeta = const VerificationMeta(
    'ultimaRespostaEm',
  );
  @override
  late final GeneratedColumn<DateTime> ultimaRespostaEm =
      GeneratedColumn<DateTime>(
        'ultima_resposta_em',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _pedidosMeta = const VerificationMeta(
    'pedidos',
  );
  @override
  late final GeneratedColumn<int> pedidos = GeneratedColumn<int>(
    'pedidos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linhasMeta = const VerificationMeta('linhas');
  @override
  late final GeneratedColumn<int> linhas = GeneratedColumn<int>(
    'linhas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _certosMeta = const VerificationMeta('certos');
  @override
  late final GeneratedColumn<int> certos = GeneratedColumn<int>(
    'certos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _erradosMeta = const VerificationMeta(
    'errados',
  );
  @override
  late final GeneratedColumn<int> errados = GeneratedColumn<int>(
    'errados',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _comDicaMeta = const VerificationMeta(
    'comDica',
  );
  @override
  late final GeneratedColumn<int> comDica = GeneratedColumn<int>(
    'com_dica',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _viuARespostaMeta = const VerificationMeta(
    'viuAResposta',
  );
  @override
  late final GeneratedColumn<int> viuAResposta = GeneratedColumn<int>(
    'viu_a_resposta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    repertorioId,
    tipo,
    comeco,
    desde,
    primeiraRespostaEm,
    ultimaRespostaEm,
    pedidos,
    linhas,
    certos,
    errados,
    comDica,
    viuAResposta,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'treinos';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaDeTreino> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('repertorio_id')) {
      context.handle(
        _repertorioIdMeta,
        repertorioId.isAcceptableOrUnknown(
          data['repertorio_id']!,
          _repertorioIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_repertorioIdMeta);
    }
    if (data.containsKey('comeco')) {
      context.handle(
        _comecoMeta,
        comeco.isAcceptableOrUnknown(data['comeco']!, _comecoMeta),
      );
    } else if (isInserting) {
      context.missing(_comecoMeta);
    }
    if (data.containsKey('desde')) {
      context.handle(
        _desdeMeta,
        desde.isAcceptableOrUnknown(data['desde']!, _desdeMeta),
      );
    }
    if (data.containsKey('primeira_resposta_em')) {
      context.handle(
        _primeiraRespostaEmMeta,
        primeiraRespostaEm.isAcceptableOrUnknown(
          data['primeira_resposta_em']!,
          _primeiraRespostaEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_primeiraRespostaEmMeta);
    }
    if (data.containsKey('ultima_resposta_em')) {
      context.handle(
        _ultimaRespostaEmMeta,
        ultimaRespostaEm.isAcceptableOrUnknown(
          data['ultima_resposta_em']!,
          _ultimaRespostaEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ultimaRespostaEmMeta);
    }
    if (data.containsKey('pedidos')) {
      context.handle(
        _pedidosMeta,
        pedidos.isAcceptableOrUnknown(data['pedidos']!, _pedidosMeta),
      );
    } else if (isInserting) {
      context.missing(_pedidosMeta);
    }
    if (data.containsKey('linhas')) {
      context.handle(
        _linhasMeta,
        linhas.isAcceptableOrUnknown(data['linhas']!, _linhasMeta),
      );
    } else if (isInserting) {
      context.missing(_linhasMeta);
    }
    if (data.containsKey('certos')) {
      context.handle(
        _certosMeta,
        certos.isAcceptableOrUnknown(data['certos']!, _certosMeta),
      );
    } else if (isInserting) {
      context.missing(_certosMeta);
    }
    if (data.containsKey('errados')) {
      context.handle(
        _erradosMeta,
        errados.isAcceptableOrUnknown(data['errados']!, _erradosMeta),
      );
    } else if (isInserting) {
      context.missing(_erradosMeta);
    }
    if (data.containsKey('com_dica')) {
      context.handle(
        _comDicaMeta,
        comDica.isAcceptableOrUnknown(data['com_dica']!, _comDicaMeta),
      );
    } else if (isInserting) {
      context.missing(_comDicaMeta);
    }
    if (data.containsKey('viu_a_resposta')) {
      context.handle(
        _viuARespostaMeta,
        viuAResposta.isAcceptableOrUnknown(
          data['viu_a_resposta']!,
          _viuARespostaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_viuARespostaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LinhaDeTreino map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaDeTreino(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      repertorioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repertorio_id'],
      )!,
      tipo: $TreinosTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      comeco: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comeco'],
      )!,
      desde: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}desde'],
      ),
      primeiraRespostaEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}primeira_resposta_em'],
      )!,
      ultimaRespostaEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ultima_resposta_em'],
      )!,
      pedidos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pedidos'],
      )!,
      linhas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}linhas'],
      )!,
      certos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}certos'],
      )!,
      errados: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}errados'],
      )!,
      comDica: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}com_dica'],
      )!,
      viuAResposta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}viu_a_resposta'],
      )!,
    );
  }

  @override
  $TreinosTable createAlias(String alias) {
    return $TreinosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoDeTreino, String, String> $convertertipo =
      const EnumNameConverter<TipoDeTreino>(TipoDeTreino.values);
}

class LinhaDeTreino extends DataClass implements Insertable<LinhaDeTreino> {
  final int id;
  final int repertorioId;

  /// Gravado pelo nome do enum: valor novo só no fim.
  final TipoDeTreino tipo;

  /// Os ids dos lances da posição inicial até o começo, separados por espaço;
  /// '' = posição inicial.
  final String comeco;

  /// O rótulo do treino: o último lance do começo, já numerado ("5. Nxf6+"),
  /// que não muda se o lance sair do repertório; no ramo mais fraco (T19), o
  /// nome dele. Nulo nos outros que partem da inicial.
  final String? desde;
  final DateTime primeiraRespostaEm;
  final DateTime ultimaRespostaEm;

  /// Quantos lances e quantas linhas a sessão pede, atualizados a cada
  /// resposta: com tamanho (T16), mudam quando a pessoa escolhe outro lance.
  final int pedidos;
  final int linhas;
  final int certos;
  final int errados;
  final int comDica;
  final int viuAResposta;
  const LinhaDeTreino({
    required this.id,
    required this.repertorioId,
    required this.tipo,
    required this.comeco,
    this.desde,
    required this.primeiraRespostaEm,
    required this.ultimaRespostaEm,
    required this.pedidos,
    required this.linhas,
    required this.certos,
    required this.errados,
    required this.comDica,
    required this.viuAResposta,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['repertorio_id'] = Variable<int>(repertorioId);
    {
      map['tipo'] = Variable<String>($TreinosTable.$convertertipo.toSql(tipo));
    }
    map['comeco'] = Variable<String>(comeco);
    if (!nullToAbsent || desde != null) {
      map['desde'] = Variable<String>(desde);
    }
    map['primeira_resposta_em'] = Variable<DateTime>(primeiraRespostaEm);
    map['ultima_resposta_em'] = Variable<DateTime>(ultimaRespostaEm);
    map['pedidos'] = Variable<int>(pedidos);
    map['linhas'] = Variable<int>(linhas);
    map['certos'] = Variable<int>(certos);
    map['errados'] = Variable<int>(errados);
    map['com_dica'] = Variable<int>(comDica);
    map['viu_a_resposta'] = Variable<int>(viuAResposta);
    return map;
  }

  TreinosCompanion toCompanion(bool nullToAbsent) {
    return TreinosCompanion(
      id: Value(id),
      repertorioId: Value(repertorioId),
      tipo: Value(tipo),
      comeco: Value(comeco),
      desde: desde == null && nullToAbsent
          ? const Value.absent()
          : Value(desde),
      primeiraRespostaEm: Value(primeiraRespostaEm),
      ultimaRespostaEm: Value(ultimaRespostaEm),
      pedidos: Value(pedidos),
      linhas: Value(linhas),
      certos: Value(certos),
      errados: Value(errados),
      comDica: Value(comDica),
      viuAResposta: Value(viuAResposta),
    );
  }

  factory LinhaDeTreino.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaDeTreino(
      id: serializer.fromJson<int>(json['id']),
      repertorioId: serializer.fromJson<int>(json['repertorioId']),
      tipo: $TreinosTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      comeco: serializer.fromJson<String>(json['comeco']),
      desde: serializer.fromJson<String?>(json['desde']),
      primeiraRespostaEm: serializer.fromJson<DateTime>(
        json['primeiraRespostaEm'],
      ),
      ultimaRespostaEm: serializer.fromJson<DateTime>(json['ultimaRespostaEm']),
      pedidos: serializer.fromJson<int>(json['pedidos']),
      linhas: serializer.fromJson<int>(json['linhas']),
      certos: serializer.fromJson<int>(json['certos']),
      errados: serializer.fromJson<int>(json['errados']),
      comDica: serializer.fromJson<int>(json['comDica']),
      viuAResposta: serializer.fromJson<int>(json['viuAResposta']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'repertorioId': serializer.toJson<int>(repertorioId),
      'tipo': serializer.toJson<String>(
        $TreinosTable.$convertertipo.toJson(tipo),
      ),
      'comeco': serializer.toJson<String>(comeco),
      'desde': serializer.toJson<String?>(desde),
      'primeiraRespostaEm': serializer.toJson<DateTime>(primeiraRespostaEm),
      'ultimaRespostaEm': serializer.toJson<DateTime>(ultimaRespostaEm),
      'pedidos': serializer.toJson<int>(pedidos),
      'linhas': serializer.toJson<int>(linhas),
      'certos': serializer.toJson<int>(certos),
      'errados': serializer.toJson<int>(errados),
      'comDica': serializer.toJson<int>(comDica),
      'viuAResposta': serializer.toJson<int>(viuAResposta),
    };
  }

  LinhaDeTreino copyWith({
    int? id,
    int? repertorioId,
    TipoDeTreino? tipo,
    String? comeco,
    Value<String?> desde = const Value.absent(),
    DateTime? primeiraRespostaEm,
    DateTime? ultimaRespostaEm,
    int? pedidos,
    int? linhas,
    int? certos,
    int? errados,
    int? comDica,
    int? viuAResposta,
  }) => LinhaDeTreino(
    id: id ?? this.id,
    repertorioId: repertorioId ?? this.repertorioId,
    tipo: tipo ?? this.tipo,
    comeco: comeco ?? this.comeco,
    desde: desde.present ? desde.value : this.desde,
    primeiraRespostaEm: primeiraRespostaEm ?? this.primeiraRespostaEm,
    ultimaRespostaEm: ultimaRespostaEm ?? this.ultimaRespostaEm,
    pedidos: pedidos ?? this.pedidos,
    linhas: linhas ?? this.linhas,
    certos: certos ?? this.certos,
    errados: errados ?? this.errados,
    comDica: comDica ?? this.comDica,
    viuAResposta: viuAResposta ?? this.viuAResposta,
  );
  LinhaDeTreino copyWithCompanion(TreinosCompanion data) {
    return LinhaDeTreino(
      id: data.id.present ? data.id.value : this.id,
      repertorioId: data.repertorioId.present
          ? data.repertorioId.value
          : this.repertorioId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      comeco: data.comeco.present ? data.comeco.value : this.comeco,
      desde: data.desde.present ? data.desde.value : this.desde,
      primeiraRespostaEm: data.primeiraRespostaEm.present
          ? data.primeiraRespostaEm.value
          : this.primeiraRespostaEm,
      ultimaRespostaEm: data.ultimaRespostaEm.present
          ? data.ultimaRespostaEm.value
          : this.ultimaRespostaEm,
      pedidos: data.pedidos.present ? data.pedidos.value : this.pedidos,
      linhas: data.linhas.present ? data.linhas.value : this.linhas,
      certos: data.certos.present ? data.certos.value : this.certos,
      errados: data.errados.present ? data.errados.value : this.errados,
      comDica: data.comDica.present ? data.comDica.value : this.comDica,
      viuAResposta: data.viuAResposta.present
          ? data.viuAResposta.value
          : this.viuAResposta,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaDeTreino(')
          ..write('id: $id, ')
          ..write('repertorioId: $repertorioId, ')
          ..write('tipo: $tipo, ')
          ..write('comeco: $comeco, ')
          ..write('desde: $desde, ')
          ..write('primeiraRespostaEm: $primeiraRespostaEm, ')
          ..write('ultimaRespostaEm: $ultimaRespostaEm, ')
          ..write('pedidos: $pedidos, ')
          ..write('linhas: $linhas, ')
          ..write('certos: $certos, ')
          ..write('errados: $errados, ')
          ..write('comDica: $comDica, ')
          ..write('viuAResposta: $viuAResposta')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    repertorioId,
    tipo,
    comeco,
    desde,
    primeiraRespostaEm,
    ultimaRespostaEm,
    pedidos,
    linhas,
    certos,
    errados,
    comDica,
    viuAResposta,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaDeTreino &&
          other.id == this.id &&
          other.repertorioId == this.repertorioId &&
          other.tipo == this.tipo &&
          other.comeco == this.comeco &&
          other.desde == this.desde &&
          other.primeiraRespostaEm == this.primeiraRespostaEm &&
          other.ultimaRespostaEm == this.ultimaRespostaEm &&
          other.pedidos == this.pedidos &&
          other.linhas == this.linhas &&
          other.certos == this.certos &&
          other.errados == this.errados &&
          other.comDica == this.comDica &&
          other.viuAResposta == this.viuAResposta);
}

class TreinosCompanion extends UpdateCompanion<LinhaDeTreino> {
  final Value<int> id;
  final Value<int> repertorioId;
  final Value<TipoDeTreino> tipo;
  final Value<String> comeco;
  final Value<String?> desde;
  final Value<DateTime> primeiraRespostaEm;
  final Value<DateTime> ultimaRespostaEm;
  final Value<int> pedidos;
  final Value<int> linhas;
  final Value<int> certos;
  final Value<int> errados;
  final Value<int> comDica;
  final Value<int> viuAResposta;
  const TreinosCompanion({
    this.id = const Value.absent(),
    this.repertorioId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.comeco = const Value.absent(),
    this.desde = const Value.absent(),
    this.primeiraRespostaEm = const Value.absent(),
    this.ultimaRespostaEm = const Value.absent(),
    this.pedidos = const Value.absent(),
    this.linhas = const Value.absent(),
    this.certos = const Value.absent(),
    this.errados = const Value.absent(),
    this.comDica = const Value.absent(),
    this.viuAResposta = const Value.absent(),
  });
  TreinosCompanion.insert({
    this.id = const Value.absent(),
    required int repertorioId,
    required TipoDeTreino tipo,
    required String comeco,
    this.desde = const Value.absent(),
    required DateTime primeiraRespostaEm,
    required DateTime ultimaRespostaEm,
    required int pedidos,
    required int linhas,
    required int certos,
    required int errados,
    required int comDica,
    required int viuAResposta,
  }) : repertorioId = Value(repertorioId),
       tipo = Value(tipo),
       comeco = Value(comeco),
       primeiraRespostaEm = Value(primeiraRespostaEm),
       ultimaRespostaEm = Value(ultimaRespostaEm),
       pedidos = Value(pedidos),
       linhas = Value(linhas),
       certos = Value(certos),
       errados = Value(errados),
       comDica = Value(comDica),
       viuAResposta = Value(viuAResposta);
  static Insertable<LinhaDeTreino> custom({
    Expression<int>? id,
    Expression<int>? repertorioId,
    Expression<String>? tipo,
    Expression<String>? comeco,
    Expression<String>? desde,
    Expression<DateTime>? primeiraRespostaEm,
    Expression<DateTime>? ultimaRespostaEm,
    Expression<int>? pedidos,
    Expression<int>? linhas,
    Expression<int>? certos,
    Expression<int>? errados,
    Expression<int>? comDica,
    Expression<int>? viuAResposta,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (repertorioId != null) 'repertorio_id': repertorioId,
      if (tipo != null) 'tipo': tipo,
      if (comeco != null) 'comeco': comeco,
      if (desde != null) 'desde': desde,
      if (primeiraRespostaEm != null)
        'primeira_resposta_em': primeiraRespostaEm,
      if (ultimaRespostaEm != null) 'ultima_resposta_em': ultimaRespostaEm,
      if (pedidos != null) 'pedidos': pedidos,
      if (linhas != null) 'linhas': linhas,
      if (certos != null) 'certos': certos,
      if (errados != null) 'errados': errados,
      if (comDica != null) 'com_dica': comDica,
      if (viuAResposta != null) 'viu_a_resposta': viuAResposta,
    });
  }

  TreinosCompanion copyWith({
    Value<int>? id,
    Value<int>? repertorioId,
    Value<TipoDeTreino>? tipo,
    Value<String>? comeco,
    Value<String?>? desde,
    Value<DateTime>? primeiraRespostaEm,
    Value<DateTime>? ultimaRespostaEm,
    Value<int>? pedidos,
    Value<int>? linhas,
    Value<int>? certos,
    Value<int>? errados,
    Value<int>? comDica,
    Value<int>? viuAResposta,
  }) {
    return TreinosCompanion(
      id: id ?? this.id,
      repertorioId: repertorioId ?? this.repertorioId,
      tipo: tipo ?? this.tipo,
      comeco: comeco ?? this.comeco,
      desde: desde ?? this.desde,
      primeiraRespostaEm: primeiraRespostaEm ?? this.primeiraRespostaEm,
      ultimaRespostaEm: ultimaRespostaEm ?? this.ultimaRespostaEm,
      pedidos: pedidos ?? this.pedidos,
      linhas: linhas ?? this.linhas,
      certos: certos ?? this.certos,
      errados: errados ?? this.errados,
      comDica: comDica ?? this.comDica,
      viuAResposta: viuAResposta ?? this.viuAResposta,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (repertorioId.present) {
      map['repertorio_id'] = Variable<int>(repertorioId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $TreinosTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (comeco.present) {
      map['comeco'] = Variable<String>(comeco.value);
    }
    if (desde.present) {
      map['desde'] = Variable<String>(desde.value);
    }
    if (primeiraRespostaEm.present) {
      map['primeira_resposta_em'] = Variable<DateTime>(
        primeiraRespostaEm.value,
      );
    }
    if (ultimaRespostaEm.present) {
      map['ultima_resposta_em'] = Variable<DateTime>(ultimaRespostaEm.value);
    }
    if (pedidos.present) {
      map['pedidos'] = Variable<int>(pedidos.value);
    }
    if (linhas.present) {
      map['linhas'] = Variable<int>(linhas.value);
    }
    if (certos.present) {
      map['certos'] = Variable<int>(certos.value);
    }
    if (errados.present) {
      map['errados'] = Variable<int>(errados.value);
    }
    if (comDica.present) {
      map['com_dica'] = Variable<int>(comDica.value);
    }
    if (viuAResposta.present) {
      map['viu_a_resposta'] = Variable<int>(viuAResposta.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TreinosCompanion(')
          ..write('id: $id, ')
          ..write('repertorioId: $repertorioId, ')
          ..write('tipo: $tipo, ')
          ..write('comeco: $comeco, ')
          ..write('desde: $desde, ')
          ..write('primeiraRespostaEm: $primeiraRespostaEm, ')
          ..write('ultimaRespostaEm: $ultimaRespostaEm, ')
          ..write('pedidos: $pedidos, ')
          ..write('linhas: $linhas, ')
          ..write('certos: $certos, ')
          ..write('errados: $errados, ')
          ..write('comDica: $comDica, ')
          ..write('viuAResposta: $viuAResposta')
          ..write(')'))
        .toString();
  }
}

class $RespostasTable extends Respostas
    with TableInfo<$RespostasTable, LinhaDeResposta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RespostasTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _treinoIdMeta = const VerificationMeta(
    'treinoId',
  );
  @override
  late final GeneratedColumn<int> treinoId = GeneratedColumn<int>(
    'treino_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES treinos (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _lanceIdMeta = const VerificationMeta(
    'lanceId',
  );
  @override
  late final GeneratedColumn<int> lanceId = GeneratedColumn<int>(
    'lance_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ResultadoDoLance, String>
  resultado = GeneratedColumn<String>(
    'resultado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ResultadoDoLance>($RespostasTable.$converterresultado);
  static const VerificationMeta _jogadoNoLugarMeta = const VerificationMeta(
    'jogadoNoLugar',
  );
  @override
  late final GeneratedColumn<String> jogadoNoLugar = GeneratedColumn<String>(
    'jogado_no_lugar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    treinoId,
    lanceId,
    resultado,
    jogadoNoLugar,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'respostas';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinhaDeResposta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('treino_id')) {
      context.handle(
        _treinoIdMeta,
        treinoId.isAcceptableOrUnknown(data['treino_id']!, _treinoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_treinoIdMeta);
    }
    if (data.containsKey('lance_id')) {
      context.handle(
        _lanceIdMeta,
        lanceId.isAcceptableOrUnknown(data['lance_id']!, _lanceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lanceIdMeta);
    }
    if (data.containsKey('jogado_no_lugar')) {
      context.handle(
        _jogadoNoLugarMeta,
        jogadoNoLugar.isAcceptableOrUnknown(
          data['jogado_no_lugar']!,
          _jogadoNoLugarMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {treinoId, lanceId},
  ];
  @override
  LinhaDeResposta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinhaDeResposta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      treinoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}treino_id'],
      )!,
      lanceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lance_id'],
      )!,
      resultado: $RespostasTable.$converterresultado.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}resultado'],
        )!,
      ),
      jogadoNoLugar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jogado_no_lugar'],
      ),
    );
  }

  @override
  $RespostasTable createAlias(String alias) {
    return $RespostasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ResultadoDoLance, String, String>
  $converterresultado = const EnumNameConverter<ResultadoDoLance>(
    ResultadoDoLance.values,
  );
}

class LinhaDeResposta extends DataClass implements Insertable<LinhaDeResposta> {
  final int id;
  final int treinoId;

  /// O id do lance, de propósito SEM referência a [Lances]: com ela, apagar
  /// um ramo apagaria as respostas, e o DESFAZER (restaurarRamo) devolve os
  /// lances com os mesmos ids, mas não as respostas. Sem ela, as respostas
  /// voltam a valer sozinhas. Id de lance nunca é reusado (autoIncrement).
  final int lanceId;

  /// Gravado pelo nome do enum: valor novo só no fim.
  final ResultadoDoLance resultado;

  /// O SAN do 1º lance fora do repertório jogado na pergunta; nulo se não
  /// houve.
  final String? jogadoNoLugar;
  const LinhaDeResposta({
    required this.id,
    required this.treinoId,
    required this.lanceId,
    required this.resultado,
    this.jogadoNoLugar,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['treino_id'] = Variable<int>(treinoId);
    map['lance_id'] = Variable<int>(lanceId);
    {
      map['resultado'] = Variable<String>(
        $RespostasTable.$converterresultado.toSql(resultado),
      );
    }
    if (!nullToAbsent || jogadoNoLugar != null) {
      map['jogado_no_lugar'] = Variable<String>(jogadoNoLugar);
    }
    return map;
  }

  RespostasCompanion toCompanion(bool nullToAbsent) {
    return RespostasCompanion(
      id: Value(id),
      treinoId: Value(treinoId),
      lanceId: Value(lanceId),
      resultado: Value(resultado),
      jogadoNoLugar: jogadoNoLugar == null && nullToAbsent
          ? const Value.absent()
          : Value(jogadoNoLugar),
    );
  }

  factory LinhaDeResposta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinhaDeResposta(
      id: serializer.fromJson<int>(json['id']),
      treinoId: serializer.fromJson<int>(json['treinoId']),
      lanceId: serializer.fromJson<int>(json['lanceId']),
      resultado: $RespostasTable.$converterresultado.fromJson(
        serializer.fromJson<String>(json['resultado']),
      ),
      jogadoNoLugar: serializer.fromJson<String?>(json['jogadoNoLugar']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'treinoId': serializer.toJson<int>(treinoId),
      'lanceId': serializer.toJson<int>(lanceId),
      'resultado': serializer.toJson<String>(
        $RespostasTable.$converterresultado.toJson(resultado),
      ),
      'jogadoNoLugar': serializer.toJson<String?>(jogadoNoLugar),
    };
  }

  LinhaDeResposta copyWith({
    int? id,
    int? treinoId,
    int? lanceId,
    ResultadoDoLance? resultado,
    Value<String?> jogadoNoLugar = const Value.absent(),
  }) => LinhaDeResposta(
    id: id ?? this.id,
    treinoId: treinoId ?? this.treinoId,
    lanceId: lanceId ?? this.lanceId,
    resultado: resultado ?? this.resultado,
    jogadoNoLugar: jogadoNoLugar.present
        ? jogadoNoLugar.value
        : this.jogadoNoLugar,
  );
  LinhaDeResposta copyWithCompanion(RespostasCompanion data) {
    return LinhaDeResposta(
      id: data.id.present ? data.id.value : this.id,
      treinoId: data.treinoId.present ? data.treinoId.value : this.treinoId,
      lanceId: data.lanceId.present ? data.lanceId.value : this.lanceId,
      resultado: data.resultado.present ? data.resultado.value : this.resultado,
      jogadoNoLugar: data.jogadoNoLugar.present
          ? data.jogadoNoLugar.value
          : this.jogadoNoLugar,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinhaDeResposta(')
          ..write('id: $id, ')
          ..write('treinoId: $treinoId, ')
          ..write('lanceId: $lanceId, ')
          ..write('resultado: $resultado, ')
          ..write('jogadoNoLugar: $jogadoNoLugar')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, treinoId, lanceId, resultado, jogadoNoLugar);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinhaDeResposta &&
          other.id == this.id &&
          other.treinoId == this.treinoId &&
          other.lanceId == this.lanceId &&
          other.resultado == this.resultado &&
          other.jogadoNoLugar == this.jogadoNoLugar);
}

class RespostasCompanion extends UpdateCompanion<LinhaDeResposta> {
  final Value<int> id;
  final Value<int> treinoId;
  final Value<int> lanceId;
  final Value<ResultadoDoLance> resultado;
  final Value<String?> jogadoNoLugar;
  const RespostasCompanion({
    this.id = const Value.absent(),
    this.treinoId = const Value.absent(),
    this.lanceId = const Value.absent(),
    this.resultado = const Value.absent(),
    this.jogadoNoLugar = const Value.absent(),
  });
  RespostasCompanion.insert({
    this.id = const Value.absent(),
    required int treinoId,
    required int lanceId,
    required ResultadoDoLance resultado,
    this.jogadoNoLugar = const Value.absent(),
  }) : treinoId = Value(treinoId),
       lanceId = Value(lanceId),
       resultado = Value(resultado);
  static Insertable<LinhaDeResposta> custom({
    Expression<int>? id,
    Expression<int>? treinoId,
    Expression<int>? lanceId,
    Expression<String>? resultado,
    Expression<String>? jogadoNoLugar,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (treinoId != null) 'treino_id': treinoId,
      if (lanceId != null) 'lance_id': lanceId,
      if (resultado != null) 'resultado': resultado,
      if (jogadoNoLugar != null) 'jogado_no_lugar': jogadoNoLugar,
    });
  }

  RespostasCompanion copyWith({
    Value<int>? id,
    Value<int>? treinoId,
    Value<int>? lanceId,
    Value<ResultadoDoLance>? resultado,
    Value<String?>? jogadoNoLugar,
  }) {
    return RespostasCompanion(
      id: id ?? this.id,
      treinoId: treinoId ?? this.treinoId,
      lanceId: lanceId ?? this.lanceId,
      resultado: resultado ?? this.resultado,
      jogadoNoLugar: jogadoNoLugar ?? this.jogadoNoLugar,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (treinoId.present) {
      map['treino_id'] = Variable<int>(treinoId.value);
    }
    if (lanceId.present) {
      map['lance_id'] = Variable<int>(lanceId.value);
    }
    if (resultado.present) {
      map['resultado'] = Variable<String>(
        $RespostasTable.$converterresultado.toSql(resultado.value),
      );
    }
    if (jogadoNoLugar.present) {
      map['jogado_no_lugar'] = Variable<String>(jogadoNoLugar.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RespostasCompanion(')
          ..write('id: $id, ')
          ..write('treinoId: $treinoId, ')
          ..write('lanceId: $lanceId, ')
          ..write('resultado: $resultado, ')
          ..write('jogadoNoLugar: $jogadoNoLugar')
          ..write(')'))
        .toString();
  }
}

abstract class _$BancoDoApp extends GeneratedDatabase {
  _$BancoDoApp(QueryExecutor e) : super(e);
  $BancoDoAppManager get managers => $BancoDoAppManager(this);
  late final $RepertoriosTable repertorios = $RepertoriosTable(this);
  late final $PosicoesTable posicoes = $PosicoesTable(this);
  late final $LancesTable lances = $LancesTable(this);
  late final $TreinosTable treinos = $TreinosTable(this);
  late final $RespostasTable respostas = $RespostasTable(this);
  late final Index lancesParaPosicao = Index(
    'lances_para_posicao',
    'CREATE INDEX lances_para_posicao ON lances (para_posicao_id)',
  );
  late final Index respostasDoLance = Index(
    'respostas_do_lance',
    'CREATE INDEX respostas_do_lance ON respostas (lance_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    repertorios,
    posicoes,
    lances,
    treinos,
    respostas,
    lancesParaPosicao,
    respostasDoLance,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'repertorios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('posicoes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'repertorios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lances', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'posicoes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lances', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'posicoes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lances', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'repertorios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('treinos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'treinos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('respostas', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$RepertoriosTableCreateCompanionBuilder =
    RepertoriosCompanion Function({
      Value<int> id,
      required String nome,
      Value<String> descricao,
      required CorDoRepertorio cor,
      Value<String?> capaFen,
      required DateTime criadoEm,
      required DateTime atualizadoEm,
      Value<DateTime?> apagadoEm,
    });
typedef $$RepertoriosTableUpdateCompanionBuilder =
    RepertoriosCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<String> descricao,
      Value<CorDoRepertorio> cor,
      Value<String?> capaFen,
      Value<DateTime> criadoEm,
      Value<DateTime> atualizadoEm,
      Value<DateTime?> apagadoEm,
    });

final class $$RepertoriosTableReferences
    extends BaseReferences<_$BancoDoApp, $RepertoriosTable, LinhaDeRepertorio> {
  $$RepertoriosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PosicoesTable, List<LinhaDePosicao>>
  _posicoesRefsTable(_$BancoDoApp db) => MultiTypedResultKey.fromTable(
    db.posicoes,
    aliasName: 'repertorios__id__posicoes__repertorio_id',
  );

  $$PosicoesTableProcessedTableManager get posicoesRefs {
    final manager = $$PosicoesTableTableManager(
      $_db,
      $_db.posicoes,
    ).filter((f) => f.repertorioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_posicoesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LancesTable, List<LinhaDeLance>> _lancesRefsTable(
    _$BancoDoApp db,
  ) => MultiTypedResultKey.fromTable(
    db.lances,
    aliasName: 'repertorios__id__lances__repertorio_id',
  );

  $$LancesTableProcessedTableManager get lancesRefs {
    final manager = $$LancesTableTableManager(
      $_db,
      $_db.lances,
    ).filter((f) => f.repertorioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_lancesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TreinosTable, List<LinhaDeTreino>>
  _treinosRefsTable(_$BancoDoApp db) => MultiTypedResultKey.fromTable(
    db.treinos,
    aliasName: 'repertorios__id__treinos__repertorio_id',
  );

  $$TreinosTableProcessedTableManager get treinosRefs {
    final manager = $$TreinosTableTableManager(
      $_db,
      $_db.treinos,
    ).filter((f) => f.repertorioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_treinosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RepertoriosTableFilterComposer
    extends Composer<_$BancoDoApp, $RepertoriosTable> {
  $$RepertoriosTableFilterComposer({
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

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CorDoRepertorio, CorDoRepertorio, String>
  get cor => $composableBuilder(
    column: $table.cor,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get capaFen => $composableBuilder(
    column: $table.capaFen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get apagadoEm => $composableBuilder(
    column: $table.apagadoEm,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> posicoesRefs(
    Expression<bool> Function($$PosicoesTableFilterComposer f) f,
  ) {
    final $$PosicoesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.posicoes,
      getReferencedColumn: (t) => t.repertorioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PosicoesTableFilterComposer(
            $db: $db,
            $table: $db.posicoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lancesRefs(
    Expression<bool> Function($$LancesTableFilterComposer f) f,
  ) {
    final $$LancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lances,
      getReferencedColumn: (t) => t.repertorioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LancesTableFilterComposer(
            $db: $db,
            $table: $db.lances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> treinosRefs(
    Expression<bool> Function($$TreinosTableFilterComposer f) f,
  ) {
    final $$TreinosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.treinos,
      getReferencedColumn: (t) => t.repertorioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TreinosTableFilterComposer(
            $db: $db,
            $table: $db.treinos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RepertoriosTableOrderingComposer
    extends Composer<_$BancoDoApp, $RepertoriosTable> {
  $$RepertoriosTableOrderingComposer({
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

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cor => $composableBuilder(
    column: $table.cor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get capaFen => $composableBuilder(
    column: $table.capaFen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get apagadoEm => $composableBuilder(
    column: $table.apagadoEm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RepertoriosTableAnnotationComposer
    extends Composer<_$BancoDoApp, $RepertoriosTable> {
  $$RepertoriosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CorDoRepertorio, String> get cor =>
      $composableBuilder(column: $table.cor, builder: (column) => column);

  GeneratedColumn<String> get capaFen =>
      $composableBuilder(column: $table.capaFen, builder: (column) => column);

  GeneratedColumn<DateTime> get criadoEm =>
      $composableBuilder(column: $table.criadoEm, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get apagadoEm =>
      $composableBuilder(column: $table.apagadoEm, builder: (column) => column);

  Expression<T> posicoesRefs<T extends Object>(
    Expression<T> Function($$PosicoesTableAnnotationComposer a) f,
  ) {
    final $$PosicoesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.posicoes,
      getReferencedColumn: (t) => t.repertorioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PosicoesTableAnnotationComposer(
            $db: $db,
            $table: $db.posicoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> lancesRefs<T extends Object>(
    Expression<T> Function($$LancesTableAnnotationComposer a) f,
  ) {
    final $$LancesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lances,
      getReferencedColumn: (t) => t.repertorioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LancesTableAnnotationComposer(
            $db: $db,
            $table: $db.lances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> treinosRefs<T extends Object>(
    Expression<T> Function($$TreinosTableAnnotationComposer a) f,
  ) {
    final $$TreinosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.treinos,
      getReferencedColumn: (t) => t.repertorioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TreinosTableAnnotationComposer(
            $db: $db,
            $table: $db.treinos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RepertoriosTableTableManager
    extends
        RootTableManager<
          _$BancoDoApp,
          $RepertoriosTable,
          LinhaDeRepertorio,
          $$RepertoriosTableFilterComposer,
          $$RepertoriosTableOrderingComposer,
          $$RepertoriosTableAnnotationComposer,
          $$RepertoriosTableCreateCompanionBuilder,
          $$RepertoriosTableUpdateCompanionBuilder,
          (LinhaDeRepertorio, $$RepertoriosTableReferences),
          LinhaDeRepertorio,
          PrefetchHooks Function({
            bool posicoesRefs,
            bool lancesRefs,
            bool treinosRefs,
          })
        > {
  $$RepertoriosTableTableManager(_$BancoDoApp db, $RepertoriosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RepertoriosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RepertoriosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RepertoriosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> descricao = const Value.absent(),
                Value<CorDoRepertorio> cor = const Value.absent(),
                Value<String?> capaFen = const Value.absent(),
                Value<DateTime> criadoEm = const Value.absent(),
                Value<DateTime> atualizadoEm = const Value.absent(),
                Value<DateTime?> apagadoEm = const Value.absent(),
              }) => RepertoriosCompanion(
                id: id,
                nome: nome,
                descricao: descricao,
                cor: cor,
                capaFen: capaFen,
                criadoEm: criadoEm,
                atualizadoEm: atualizadoEm,
                apagadoEm: apagadoEm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                Value<String> descricao = const Value.absent(),
                required CorDoRepertorio cor,
                Value<String?> capaFen = const Value.absent(),
                required DateTime criadoEm,
                required DateTime atualizadoEm,
                Value<DateTime?> apagadoEm = const Value.absent(),
              }) => RepertoriosCompanion.insert(
                id: id,
                nome: nome,
                descricao: descricao,
                cor: cor,
                capaFen: capaFen,
                criadoEm: criadoEm,
                atualizadoEm: atualizadoEm,
                apagadoEm: apagadoEm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RepertoriosTable, LinhaDeRepertorio>(table),
                  $$RepertoriosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                posicoesRefs = false,
                lancesRefs = false,
                treinosRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (posicoesRefs) db.posicoes,
                    if (lancesRefs) db.lances,
                    if (treinosRefs) db.treinos,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (posicoesRefs)
                        await $_getPrefetchedDataByColumns<
                          LinhaDeRepertorio,
                          $RepertoriosTable,
                          LinhaDePosicao,
                          $PosicoesTable
                        >(
                          currentTable: table,
                          referencedTable: $$RepertoriosTableReferences
                              ._posicoesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RepertoriosTableReferences(
                                db,
                                table,
                                p0,
                              ).posicoesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'repertorio_id',
                          typedResults: items,
                        ),
                      if (lancesRefs)
                        await $_getPrefetchedDataByColumns<
                          LinhaDeRepertorio,
                          $RepertoriosTable,
                          LinhaDeLance,
                          $LancesTable
                        >(
                          currentTable: table,
                          referencedTable: $$RepertoriosTableReferences
                              ._lancesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RepertoriosTableReferences(
                                db,
                                table,
                                p0,
                              ).lancesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'repertorio_id',
                          typedResults: items,
                        ),
                      if (treinosRefs)
                        await $_getPrefetchedDataByColumns<
                          LinhaDeRepertorio,
                          $RepertoriosTable,
                          LinhaDeTreino,
                          $TreinosTable
                        >(
                          currentTable: table,
                          referencedTable: $$RepertoriosTableReferences
                              ._treinosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RepertoriosTableReferences(
                                db,
                                table,
                                p0,
                              ).treinosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'repertorio_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RepertoriosTableProcessedTableManager =
    ProcessedTableManager<
      _$BancoDoApp,
      $RepertoriosTable,
      LinhaDeRepertorio,
      $$RepertoriosTableFilterComposer,
      $$RepertoriosTableOrderingComposer,
      $$RepertoriosTableAnnotationComposer,
      $$RepertoriosTableCreateCompanionBuilder,
      $$RepertoriosTableUpdateCompanionBuilder,
      (LinhaDeRepertorio, $$RepertoriosTableReferences),
      LinhaDeRepertorio,
      PrefetchHooks Function({
        bool posicoesRefs,
        bool lancesRefs,
        bool treinosRefs,
      })
    >;
typedef $$PosicoesTableCreateCompanionBuilder = PosicoesCompanion Function({
  Value<int> id,
  required int repertorioId,
  required String chave,
  required DateTime criadoEm,
});
typedef $$PosicoesTableUpdateCompanionBuilder = PosicoesCompanion Function({
  Value<int> id,
  Value<int> repertorioId,
  Value<String> chave,
  Value<DateTime> criadoEm,
});

final class $$PosicoesTableReferences
    extends BaseReferences<_$BancoDoApp, $PosicoesTable, LinhaDePosicao> {
  $$PosicoesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RepertoriosTable _repertorioIdTable(_$BancoDoApp db) =>
      db.repertorios.createAlias('posicoes__repertorio_id__repertorios__id');

  $$RepertoriosTableProcessedTableManager get repertorioId {
    final $_column = $_itemColumn<int>('repertorio_id')!;

    final manager = $$RepertoriosTableTableManager(
      $_db,
      $_db.repertorios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_repertorioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LancesTable, List<LinhaDeLance>>
  _lancesQueSaemTable(_$BancoDoApp db) => MultiTypedResultKey.fromTable(
    db.lances,
    aliasName: 'posicoes__id__lances__de_posicao_id',
  );

  $$LancesTableProcessedTableManager get lancesQueSaem {
    final manager = $$LancesTableTableManager(
      $_db,
      $_db.lances,
    ).filter((f) => f.dePosicaoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_lancesQueSaemTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LancesTable, List<LinhaDeLance>>
  _lancesQueChegamTable(_$BancoDoApp db) => MultiTypedResultKey.fromTable(
    db.lances,
    aliasName: 'posicoes__id__lances__para_posicao_id',
  );

  $$LancesTableProcessedTableManager get lancesQueChegam {
    final manager = $$LancesTableTableManager(
      $_db,
      $_db.lances,
    ).filter((f) => f.paraPosicaoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_lancesQueChegamTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PosicoesTableFilterComposer
    extends Composer<_$BancoDoApp, $PosicoesTable> {
  $$PosicoesTableFilterComposer({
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

  ColumnFilters<String> get chave => $composableBuilder(
    column: $table.chave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnFilters(column),
  );

  $$RepertoriosTableFilterComposer get repertorioId {
    final $$RepertoriosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repertorioId,
      referencedTable: $db.repertorios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepertoriosTableFilterComposer(
            $db: $db,
            $table: $db.repertorios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> lancesQueSaem(
    Expression<bool> Function($$LancesTableFilterComposer f) f,
  ) {
    final $$LancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lances,
      getReferencedColumn: (t) => t.dePosicaoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LancesTableFilterComposer(
            $db: $db,
            $table: $db.lances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lancesQueChegam(
    Expression<bool> Function($$LancesTableFilterComposer f) f,
  ) {
    final $$LancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lances,
      getReferencedColumn: (t) => t.paraPosicaoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LancesTableFilterComposer(
            $db: $db,
            $table: $db.lances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PosicoesTableOrderingComposer
    extends Composer<_$BancoDoApp, $PosicoesTable> {
  $$PosicoesTableOrderingComposer({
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

  ColumnOrderings<String> get chave => $composableBuilder(
    column: $table.chave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  $$RepertoriosTableOrderingComposer get repertorioId {
    final $$RepertoriosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repertorioId,
      referencedTable: $db.repertorios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepertoriosTableOrderingComposer(
            $db: $db,
            $table: $db.repertorios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PosicoesTableAnnotationComposer
    extends Composer<_$BancoDoApp, $PosicoesTable> {
  $$PosicoesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chave =>
      $composableBuilder(column: $table.chave, builder: (column) => column);

  GeneratedColumn<DateTime> get criadoEm =>
      $composableBuilder(column: $table.criadoEm, builder: (column) => column);

  $$RepertoriosTableAnnotationComposer get repertorioId {
    final $$RepertoriosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repertorioId,
      referencedTable: $db.repertorios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepertoriosTableAnnotationComposer(
            $db: $db,
            $table: $db.repertorios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> lancesQueSaem<T extends Object>(
    Expression<T> Function($$LancesTableAnnotationComposer a) f,
  ) {
    final $$LancesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lances,
      getReferencedColumn: (t) => t.dePosicaoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LancesTableAnnotationComposer(
            $db: $db,
            $table: $db.lances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> lancesQueChegam<T extends Object>(
    Expression<T> Function($$LancesTableAnnotationComposer a) f,
  ) {
    final $$LancesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lances,
      getReferencedColumn: (t) => t.paraPosicaoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LancesTableAnnotationComposer(
            $db: $db,
            $table: $db.lances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PosicoesTableTableManager
    extends
        RootTableManager<
          _$BancoDoApp,
          $PosicoesTable,
          LinhaDePosicao,
          $$PosicoesTableFilterComposer,
          $$PosicoesTableOrderingComposer,
          $$PosicoesTableAnnotationComposer,
          $$PosicoesTableCreateCompanionBuilder,
          $$PosicoesTableUpdateCompanionBuilder,
          (LinhaDePosicao, $$PosicoesTableReferences),
          LinhaDePosicao,
          PrefetchHooks Function({
            bool repertorioId,
            bool lancesQueSaem,
            bool lancesQueChegam,
          })
        > {
  $$PosicoesTableTableManager(_$BancoDoApp db, $PosicoesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PosicoesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PosicoesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PosicoesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> repertorioId = const Value.absent(),
                Value<String> chave = const Value.absent(),
                Value<DateTime> criadoEm = const Value.absent(),
              }) => PosicoesCompanion(
                id: id,
                repertorioId: repertorioId,
                chave: chave,
                criadoEm: criadoEm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int repertorioId,
                required String chave,
                required DateTime criadoEm,
              }) => PosicoesCompanion.insert(
                id: id,
                repertorioId: repertorioId,
                chave: chave,
                criadoEm: criadoEm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PosicoesTable, LinhaDePosicao>(table),
                  $$PosicoesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                repertorioId = false,
                lancesQueSaem = false,
                lancesQueChegam = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (lancesQueSaem) db.lances,
                    if (lancesQueChegam) db.lances,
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
                        if (repertorioId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.repertorioId,
                            referencedTable: $$PosicoesTableReferences
                                ._repertorioIdTable(db),
                            referencedColumn: $$PosicoesTableReferences
                                ._repertorioIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (lancesQueSaem)
                        await $_getPrefetchedDataByColumns<
                          LinhaDePosicao,
                          $PosicoesTable,
                          LinhaDeLance,
                          $LancesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PosicoesTableReferences
                              ._lancesQueSaemTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PosicoesTableReferences(
                                db,
                                table,
                                p0,
                              ).lancesQueSaem,
                          currentColumn: 'id',
                          referencedColumn: 'de_posicao_id',
                          typedResults: items,
                        ),
                      if (lancesQueChegam)
                        await $_getPrefetchedDataByColumns<
                          LinhaDePosicao,
                          $PosicoesTable,
                          LinhaDeLance,
                          $LancesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PosicoesTableReferences
                              ._lancesQueChegamTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PosicoesTableReferences(
                                db,
                                table,
                                p0,
                              ).lancesQueChegam,
                          currentColumn: 'id',
                          referencedColumn: 'para_posicao_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PosicoesTableProcessedTableManager =
    ProcessedTableManager<
      _$BancoDoApp,
      $PosicoesTable,
      LinhaDePosicao,
      $$PosicoesTableFilterComposer,
      $$PosicoesTableOrderingComposer,
      $$PosicoesTableAnnotationComposer,
      $$PosicoesTableCreateCompanionBuilder,
      $$PosicoesTableUpdateCompanionBuilder,
      (LinhaDePosicao, $$PosicoesTableReferences),
      LinhaDePosicao,
      PrefetchHooks Function({
        bool repertorioId,
        bool lancesQueSaem,
        bool lancesQueChegam,
      })
    >;
typedef $$LancesTableCreateCompanionBuilder = LancesCompanion Function({
  Value<int> id,
  required int repertorioId,
  required int dePosicaoId,
  required int paraPosicaoId,
  required String uci,
  required String san,
  required int ordem,
  required DateTime criadoEm,
  Value<String?> comentario,
});
typedef $$LancesTableUpdateCompanionBuilder = LancesCompanion Function({
  Value<int> id,
  Value<int> repertorioId,
  Value<int> dePosicaoId,
  Value<int> paraPosicaoId,
  Value<String> uci,
  Value<String> san,
  Value<int> ordem,
  Value<DateTime> criadoEm,
  Value<String?> comentario,
});

final class $$LancesTableReferences
    extends BaseReferences<_$BancoDoApp, $LancesTable, LinhaDeLance> {
  $$LancesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RepertoriosTable _repertorioIdTable(_$BancoDoApp db) =>
      db.repertorios.createAlias('lances__repertorio_id__repertorios__id');

  $$RepertoriosTableProcessedTableManager get repertorioId {
    final $_column = $_itemColumn<int>('repertorio_id')!;

    final manager = $$RepertoriosTableTableManager(
      $_db,
      $_db.repertorios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_repertorioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PosicoesTable _dePosicaoIdTable(_$BancoDoApp db) =>
      db.posicoes.createAlias('lances__de_posicao_id__posicoes__id');

  $$PosicoesTableProcessedTableManager get dePosicaoId {
    final $_column = $_itemColumn<int>('de_posicao_id')!;

    final manager = $$PosicoesTableTableManager(
      $_db,
      $_db.posicoes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dePosicaoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PosicoesTable _paraPosicaoIdTable(_$BancoDoApp db) =>
      db.posicoes.createAlias('lances__para_posicao_id__posicoes__id');

  $$PosicoesTableProcessedTableManager get paraPosicaoId {
    final $_column = $_itemColumn<int>('para_posicao_id')!;

    final manager = $$PosicoesTableTableManager(
      $_db,
      $_db.posicoes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_paraPosicaoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LancesTableFilterComposer extends Composer<_$BancoDoApp, $LancesTable> {
  $$LancesTableFilterComposer({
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

  ColumnFilters<String> get uci => $composableBuilder(
    column: $table.uci,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get san => $composableBuilder(
    column: $table.san,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comentario => $composableBuilder(
    column: $table.comentario,
    builder: (column) => ColumnFilters(column),
  );

  $$RepertoriosTableFilterComposer get repertorioId {
    final $$RepertoriosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repertorioId,
      referencedTable: $db.repertorios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepertoriosTableFilterComposer(
            $db: $db,
            $table: $db.repertorios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PosicoesTableFilterComposer get dePosicaoId {
    final $$PosicoesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dePosicaoId,
      referencedTable: $db.posicoes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PosicoesTableFilterComposer(
            $db: $db,
            $table: $db.posicoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PosicoesTableFilterComposer get paraPosicaoId {
    final $$PosicoesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paraPosicaoId,
      referencedTable: $db.posicoes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PosicoesTableFilterComposer(
            $db: $db,
            $table: $db.posicoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LancesTableOrderingComposer
    extends Composer<_$BancoDoApp, $LancesTable> {
  $$LancesTableOrderingComposer({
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

  ColumnOrderings<String> get uci => $composableBuilder(
    column: $table.uci,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get san => $composableBuilder(
    column: $table.san,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comentario => $composableBuilder(
    column: $table.comentario,
    builder: (column) => ColumnOrderings(column),
  );

  $$RepertoriosTableOrderingComposer get repertorioId {
    final $$RepertoriosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repertorioId,
      referencedTable: $db.repertorios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepertoriosTableOrderingComposer(
            $db: $db,
            $table: $db.repertorios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PosicoesTableOrderingComposer get dePosicaoId {
    final $$PosicoesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dePosicaoId,
      referencedTable: $db.posicoes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PosicoesTableOrderingComposer(
            $db: $db,
            $table: $db.posicoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PosicoesTableOrderingComposer get paraPosicaoId {
    final $$PosicoesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paraPosicaoId,
      referencedTable: $db.posicoes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PosicoesTableOrderingComposer(
            $db: $db,
            $table: $db.posicoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LancesTableAnnotationComposer
    extends Composer<_$BancoDoApp, $LancesTable> {
  $$LancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uci =>
      $composableBuilder(column: $table.uci, builder: (column) => column);

  GeneratedColumn<String> get san =>
      $composableBuilder(column: $table.san, builder: (column) => column);

  GeneratedColumn<int> get ordem =>
      $composableBuilder(column: $table.ordem, builder: (column) => column);

  GeneratedColumn<DateTime> get criadoEm =>
      $composableBuilder(column: $table.criadoEm, builder: (column) => column);

  GeneratedColumn<String> get comentario => $composableBuilder(
    column: $table.comentario,
    builder: (column) => column,
  );

  $$RepertoriosTableAnnotationComposer get repertorioId {
    final $$RepertoriosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repertorioId,
      referencedTable: $db.repertorios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepertoriosTableAnnotationComposer(
            $db: $db,
            $table: $db.repertorios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PosicoesTableAnnotationComposer get dePosicaoId {
    final $$PosicoesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dePosicaoId,
      referencedTable: $db.posicoes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PosicoesTableAnnotationComposer(
            $db: $db,
            $table: $db.posicoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PosicoesTableAnnotationComposer get paraPosicaoId {
    final $$PosicoesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paraPosicaoId,
      referencedTable: $db.posicoes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PosicoesTableAnnotationComposer(
            $db: $db,
            $table: $db.posicoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LancesTableTableManager
    extends
        RootTableManager<
          _$BancoDoApp,
          $LancesTable,
          LinhaDeLance,
          $$LancesTableFilterComposer,
          $$LancesTableOrderingComposer,
          $$LancesTableAnnotationComposer,
          $$LancesTableCreateCompanionBuilder,
          $$LancesTableUpdateCompanionBuilder,
          (LinhaDeLance, $$LancesTableReferences),
          LinhaDeLance,
          PrefetchHooks Function({
            bool repertorioId,
            bool dePosicaoId,
            bool paraPosicaoId,
          })
        > {
  $$LancesTableTableManager(_$BancoDoApp db, $LancesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> repertorioId = const Value.absent(),
                Value<int> dePosicaoId = const Value.absent(),
                Value<int> paraPosicaoId = const Value.absent(),
                Value<String> uci = const Value.absent(),
                Value<String> san = const Value.absent(),
                Value<int> ordem = const Value.absent(),
                Value<DateTime> criadoEm = const Value.absent(),
                Value<String?> comentario = const Value.absent(),
              }) => LancesCompanion(
                id: id,
                repertorioId: repertorioId,
                dePosicaoId: dePosicaoId,
                paraPosicaoId: paraPosicaoId,
                uci: uci,
                san: san,
                ordem: ordem,
                criadoEm: criadoEm,
                comentario: comentario,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int repertorioId,
                required int dePosicaoId,
                required int paraPosicaoId,
                required String uci,
                required String san,
                required int ordem,
                required DateTime criadoEm,
                Value<String?> comentario = const Value.absent(),
              }) => LancesCompanion.insert(
                id: id,
                repertorioId: repertorioId,
                dePosicaoId: dePosicaoId,
                paraPosicaoId: paraPosicaoId,
                uci: uci,
                san: san,
                ordem: ordem,
                criadoEm: criadoEm,
                comentario: comentario,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LancesTable, LinhaDeLance>(table),
                  $$LancesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                repertorioId = false,
                dePosicaoId = false,
                paraPosicaoId = false,
              }) {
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
                        if (repertorioId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.repertorioId,
                            referencedTable: $$LancesTableReferences
                                ._repertorioIdTable(db),
                            referencedColumn: $$LancesTableReferences
                                ._repertorioIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (dePosicaoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.dePosicaoId,
                            referencedTable: $$LancesTableReferences
                                ._dePosicaoIdTable(db),
                            referencedColumn: $$LancesTableReferences
                                ._dePosicaoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (paraPosicaoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.paraPosicaoId,
                            referencedTable: $$LancesTableReferences
                                ._paraPosicaoIdTable(db),
                            referencedColumn: $$LancesTableReferences
                                ._paraPosicaoIdTable(db)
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

typedef $$LancesTableProcessedTableManager =
    ProcessedTableManager<
      _$BancoDoApp,
      $LancesTable,
      LinhaDeLance,
      $$LancesTableFilterComposer,
      $$LancesTableOrderingComposer,
      $$LancesTableAnnotationComposer,
      $$LancesTableCreateCompanionBuilder,
      $$LancesTableUpdateCompanionBuilder,
      (LinhaDeLance, $$LancesTableReferences),
      LinhaDeLance,
      PrefetchHooks Function({
        bool repertorioId,
        bool dePosicaoId,
        bool paraPosicaoId,
      })
    >;
typedef $$TreinosTableCreateCompanionBuilder = TreinosCompanion Function({
  Value<int> id,
  required int repertorioId,
  required TipoDeTreino tipo,
  required String comeco,
  Value<String?> desde,
  required DateTime primeiraRespostaEm,
  required DateTime ultimaRespostaEm,
  required int pedidos,
  required int linhas,
  required int certos,
  required int errados,
  required int comDica,
  required int viuAResposta,
});
typedef $$TreinosTableUpdateCompanionBuilder = TreinosCompanion Function({
  Value<int> id,
  Value<int> repertorioId,
  Value<TipoDeTreino> tipo,
  Value<String> comeco,
  Value<String?> desde,
  Value<DateTime> primeiraRespostaEm,
  Value<DateTime> ultimaRespostaEm,
  Value<int> pedidos,
  Value<int> linhas,
  Value<int> certos,
  Value<int> errados,
  Value<int> comDica,
  Value<int> viuAResposta,
});

final class $$TreinosTableReferences
    extends BaseReferences<_$BancoDoApp, $TreinosTable, LinhaDeTreino> {
  $$TreinosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RepertoriosTable _repertorioIdTable(_$BancoDoApp db) =>
      db.repertorios.createAlias('treinos__repertorio_id__repertorios__id');

  $$RepertoriosTableProcessedTableManager get repertorioId {
    final $_column = $_itemColumn<int>('repertorio_id')!;

    final manager = $$RepertoriosTableTableManager(
      $_db,
      $_db.repertorios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_repertorioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RespostasTable, List<LinhaDeResposta>>
  _respostasRefsTable(_$BancoDoApp db) => MultiTypedResultKey.fromTable(
    db.respostas,
    aliasName: 'treinos__id__respostas__treino_id',
  );

  $$RespostasTableProcessedTableManager get respostasRefs {
    final manager = $$RespostasTableTableManager(
      $_db,
      $_db.respostas,
    ).filter((f) => f.treinoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_respostasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TreinosTableFilterComposer
    extends Composer<_$BancoDoApp, $TreinosTable> {
  $$TreinosTableFilterComposer({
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

  ColumnWithTypeConverterFilters<TipoDeTreino, TipoDeTreino, String> get tipo =>
      $composableBuilder(
        column: $table.tipo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get comeco => $composableBuilder(
    column: $table.comeco,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get desde => $composableBuilder(
    column: $table.desde,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get primeiraRespostaEm => $composableBuilder(
    column: $table.primeiraRespostaEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ultimaRespostaEm => $composableBuilder(
    column: $table.ultimaRespostaEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pedidos => $composableBuilder(
    column: $table.pedidos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get linhas => $composableBuilder(
    column: $table.linhas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get certos => $composableBuilder(
    column: $table.certos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get errados => $composableBuilder(
    column: $table.errados,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get comDica => $composableBuilder(
    column: $table.comDica,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get viuAResposta => $composableBuilder(
    column: $table.viuAResposta,
    builder: (column) => ColumnFilters(column),
  );

  $$RepertoriosTableFilterComposer get repertorioId {
    final $$RepertoriosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repertorioId,
      referencedTable: $db.repertorios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepertoriosTableFilterComposer(
            $db: $db,
            $table: $db.repertorios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> respostasRefs(
    Expression<bool> Function($$RespostasTableFilterComposer f) f,
  ) {
    final $$RespostasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.respostas,
      getReferencedColumn: (t) => t.treinoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RespostasTableFilterComposer(
            $db: $db,
            $table: $db.respostas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TreinosTableOrderingComposer
    extends Composer<_$BancoDoApp, $TreinosTable> {
  $$TreinosTableOrderingComposer({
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

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comeco => $composableBuilder(
    column: $table.comeco,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get desde => $composableBuilder(
    column: $table.desde,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get primeiraRespostaEm => $composableBuilder(
    column: $table.primeiraRespostaEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ultimaRespostaEm => $composableBuilder(
    column: $table.ultimaRespostaEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pedidos => $composableBuilder(
    column: $table.pedidos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get linhas => $composableBuilder(
    column: $table.linhas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get certos => $composableBuilder(
    column: $table.certos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get errados => $composableBuilder(
    column: $table.errados,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get comDica => $composableBuilder(
    column: $table.comDica,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get viuAResposta => $composableBuilder(
    column: $table.viuAResposta,
    builder: (column) => ColumnOrderings(column),
  );

  $$RepertoriosTableOrderingComposer get repertorioId {
    final $$RepertoriosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repertorioId,
      referencedTable: $db.repertorios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepertoriosTableOrderingComposer(
            $db: $db,
            $table: $db.repertorios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TreinosTableAnnotationComposer
    extends Composer<_$BancoDoApp, $TreinosTable> {
  $$TreinosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoDeTreino, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get comeco =>
      $composableBuilder(column: $table.comeco, builder: (column) => column);

  GeneratedColumn<String> get desde =>
      $composableBuilder(column: $table.desde, builder: (column) => column);

  GeneratedColumn<DateTime> get primeiraRespostaEm => $composableBuilder(
    column: $table.primeiraRespostaEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get ultimaRespostaEm => $composableBuilder(
    column: $table.ultimaRespostaEm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pedidos =>
      $composableBuilder(column: $table.pedidos, builder: (column) => column);

  GeneratedColumn<int> get linhas =>
      $composableBuilder(column: $table.linhas, builder: (column) => column);

  GeneratedColumn<int> get certos =>
      $composableBuilder(column: $table.certos, builder: (column) => column);

  GeneratedColumn<int> get errados =>
      $composableBuilder(column: $table.errados, builder: (column) => column);

  GeneratedColumn<int> get comDica =>
      $composableBuilder(column: $table.comDica, builder: (column) => column);

  GeneratedColumn<int> get viuAResposta => $composableBuilder(
    column: $table.viuAResposta,
    builder: (column) => column,
  );

  $$RepertoriosTableAnnotationComposer get repertorioId {
    final $$RepertoriosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repertorioId,
      referencedTable: $db.repertorios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepertoriosTableAnnotationComposer(
            $db: $db,
            $table: $db.repertorios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> respostasRefs<T extends Object>(
    Expression<T> Function($$RespostasTableAnnotationComposer a) f,
  ) {
    final $$RespostasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.respostas,
      getReferencedColumn: (t) => t.treinoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RespostasTableAnnotationComposer(
            $db: $db,
            $table: $db.respostas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TreinosTableTableManager
    extends
        RootTableManager<
          _$BancoDoApp,
          $TreinosTable,
          LinhaDeTreino,
          $$TreinosTableFilterComposer,
          $$TreinosTableOrderingComposer,
          $$TreinosTableAnnotationComposer,
          $$TreinosTableCreateCompanionBuilder,
          $$TreinosTableUpdateCompanionBuilder,
          (LinhaDeTreino, $$TreinosTableReferences),
          LinhaDeTreino,
          PrefetchHooks Function({bool repertorioId, bool respostasRefs})
        > {
  $$TreinosTableTableManager(_$BancoDoApp db, $TreinosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TreinosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TreinosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TreinosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> repertorioId = const Value.absent(),
                Value<TipoDeTreino> tipo = const Value.absent(),
                Value<String> comeco = const Value.absent(),
                Value<String?> desde = const Value.absent(),
                Value<DateTime> primeiraRespostaEm = const Value.absent(),
                Value<DateTime> ultimaRespostaEm = const Value.absent(),
                Value<int> pedidos = const Value.absent(),
                Value<int> linhas = const Value.absent(),
                Value<int> certos = const Value.absent(),
                Value<int> errados = const Value.absent(),
                Value<int> comDica = const Value.absent(),
                Value<int> viuAResposta = const Value.absent(),
              }) => TreinosCompanion(
                id: id,
                repertorioId: repertorioId,
                tipo: tipo,
                comeco: comeco,
                desde: desde,
                primeiraRespostaEm: primeiraRespostaEm,
                ultimaRespostaEm: ultimaRespostaEm,
                pedidos: pedidos,
                linhas: linhas,
                certos: certos,
                errados: errados,
                comDica: comDica,
                viuAResposta: viuAResposta,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int repertorioId,
                required TipoDeTreino tipo,
                required String comeco,
                Value<String?> desde = const Value.absent(),
                required DateTime primeiraRespostaEm,
                required DateTime ultimaRespostaEm,
                required int pedidos,
                required int linhas,
                required int certos,
                required int errados,
                required int comDica,
                required int viuAResposta,
              }) => TreinosCompanion.insert(
                id: id,
                repertorioId: repertorioId,
                tipo: tipo,
                comeco: comeco,
                desde: desde,
                primeiraRespostaEm: primeiraRespostaEm,
                ultimaRespostaEm: ultimaRespostaEm,
                pedidos: pedidos,
                linhas: linhas,
                certos: certos,
                errados: errados,
                comDica: comDica,
                viuAResposta: viuAResposta,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TreinosTable, LinhaDeTreino>(table),
                  $$TreinosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({repertorioId = false, respostasRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (respostasRefs) db.respostas],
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
                        if (repertorioId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.repertorioId,
                            referencedTable: $$TreinosTableReferences
                                ._repertorioIdTable(db),
                            referencedColumn: $$TreinosTableReferences
                                ._repertorioIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (respostasRefs)
                        await $_getPrefetchedDataByColumns<
                          LinhaDeTreino,
                          $TreinosTable,
                          LinhaDeResposta,
                          $RespostasTable
                        >(
                          currentTable: table,
                          referencedTable: $$TreinosTableReferences
                              ._respostasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TreinosTableReferences(
                                db,
                                table,
                                p0,
                              ).respostasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'treino_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TreinosTableProcessedTableManager =
    ProcessedTableManager<
      _$BancoDoApp,
      $TreinosTable,
      LinhaDeTreino,
      $$TreinosTableFilterComposer,
      $$TreinosTableOrderingComposer,
      $$TreinosTableAnnotationComposer,
      $$TreinosTableCreateCompanionBuilder,
      $$TreinosTableUpdateCompanionBuilder,
      (LinhaDeTreino, $$TreinosTableReferences),
      LinhaDeTreino,
      PrefetchHooks Function({bool repertorioId, bool respostasRefs})
    >;
typedef $$RespostasTableCreateCompanionBuilder = RespostasCompanion Function({
  Value<int> id,
  required int treinoId,
  required int lanceId,
  required ResultadoDoLance resultado,
  Value<String?> jogadoNoLugar,
});
typedef $$RespostasTableUpdateCompanionBuilder = RespostasCompanion Function({
  Value<int> id,
  Value<int> treinoId,
  Value<int> lanceId,
  Value<ResultadoDoLance> resultado,
  Value<String?> jogadoNoLugar,
});

final class $$RespostasTableReferences
    extends BaseReferences<_$BancoDoApp, $RespostasTable, LinhaDeResposta> {
  $$RespostasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TreinosTable _treinoIdTable(_$BancoDoApp db) =>
      db.treinos.createAlias('respostas__treino_id__treinos__id');

  $$TreinosTableProcessedTableManager get treinoId {
    final $_column = $_itemColumn<int>('treino_id')!;

    final manager = $$TreinosTableTableManager(
      $_db,
      $_db.treinos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_treinoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RespostasTableFilterComposer
    extends Composer<_$BancoDoApp, $RespostasTable> {
  $$RespostasTableFilterComposer({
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

  ColumnFilters<int> get lanceId => $composableBuilder(
    column: $table.lanceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ResultadoDoLance, ResultadoDoLance, String>
  get resultado => $composableBuilder(
    column: $table.resultado,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get jogadoNoLugar => $composableBuilder(
    column: $table.jogadoNoLugar,
    builder: (column) => ColumnFilters(column),
  );

  $$TreinosTableFilterComposer get treinoId {
    final $$TreinosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.treinoId,
      referencedTable: $db.treinos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TreinosTableFilterComposer(
            $db: $db,
            $table: $db.treinos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RespostasTableOrderingComposer
    extends Composer<_$BancoDoApp, $RespostasTable> {
  $$RespostasTableOrderingComposer({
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

  ColumnOrderings<int> get lanceId => $composableBuilder(
    column: $table.lanceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultado => $composableBuilder(
    column: $table.resultado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jogadoNoLugar => $composableBuilder(
    column: $table.jogadoNoLugar,
    builder: (column) => ColumnOrderings(column),
  );

  $$TreinosTableOrderingComposer get treinoId {
    final $$TreinosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.treinoId,
      referencedTable: $db.treinos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TreinosTableOrderingComposer(
            $db: $db,
            $table: $db.treinos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RespostasTableAnnotationComposer
    extends Composer<_$BancoDoApp, $RespostasTable> {
  $$RespostasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get lanceId =>
      $composableBuilder(column: $table.lanceId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ResultadoDoLance, String> get resultado =>
      $composableBuilder(column: $table.resultado, builder: (column) => column);

  GeneratedColumn<String> get jogadoNoLugar => $composableBuilder(
    column: $table.jogadoNoLugar,
    builder: (column) => column,
  );

  $$TreinosTableAnnotationComposer get treinoId {
    final $$TreinosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.treinoId,
      referencedTable: $db.treinos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TreinosTableAnnotationComposer(
            $db: $db,
            $table: $db.treinos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RespostasTableTableManager
    extends
        RootTableManager<
          _$BancoDoApp,
          $RespostasTable,
          LinhaDeResposta,
          $$RespostasTableFilterComposer,
          $$RespostasTableOrderingComposer,
          $$RespostasTableAnnotationComposer,
          $$RespostasTableCreateCompanionBuilder,
          $$RespostasTableUpdateCompanionBuilder,
          (LinhaDeResposta, $$RespostasTableReferences),
          LinhaDeResposta,
          PrefetchHooks Function({bool treinoId})
        > {
  $$RespostasTableTableManager(_$BancoDoApp db, $RespostasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RespostasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RespostasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RespostasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> treinoId = const Value.absent(),
                Value<int> lanceId = const Value.absent(),
                Value<ResultadoDoLance> resultado = const Value.absent(),
                Value<String?> jogadoNoLugar = const Value.absent(),
              }) => RespostasCompanion(
                id: id,
                treinoId: treinoId,
                lanceId: lanceId,
                resultado: resultado,
                jogadoNoLugar: jogadoNoLugar,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int treinoId,
                required int lanceId,
                required ResultadoDoLance resultado,
                Value<String?> jogadoNoLugar = const Value.absent(),
              }) => RespostasCompanion.insert(
                id: id,
                treinoId: treinoId,
                lanceId: lanceId,
                resultado: resultado,
                jogadoNoLugar: jogadoNoLugar,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RespostasTable, LinhaDeResposta>(table),
                  $$RespostasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({treinoId = false}) {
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
                    if (treinoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.treinoId,
                        referencedTable: $$RespostasTableReferences
                            ._treinoIdTable(db),
                        referencedColumn: $$RespostasTableReferences
                            ._treinoIdTable(db)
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

typedef $$RespostasTableProcessedTableManager =
    ProcessedTableManager<
      _$BancoDoApp,
      $RespostasTable,
      LinhaDeResposta,
      $$RespostasTableFilterComposer,
      $$RespostasTableOrderingComposer,
      $$RespostasTableAnnotationComposer,
      $$RespostasTableCreateCompanionBuilder,
      $$RespostasTableUpdateCompanionBuilder,
      (LinhaDeResposta, $$RespostasTableReferences),
      LinhaDeResposta,
      PrefetchHooks Function({bool treinoId})
    >;

class $BancoDoAppManager {
  final _$BancoDoApp _db;
  $BancoDoAppManager(this._db);
  $$RepertoriosTableTableManager get repertorios =>
      $$RepertoriosTableTableManager(_db, _db.repertorios);
  $$PosicoesTableTableManager get posicoes =>
      $$PosicoesTableTableManager(_db, _db.posicoes);
  $$LancesTableTableManager get lances =>
      $$LancesTableTableManager(_db, _db.lances);
  $$TreinosTableTableManager get treinos =>
      $$TreinosTableTableManager(_db, _db.treinos);
  $$RespostasTableTableManager get respostas =>
      $$RespostasTableTableManager(_db, _db.respostas);
}
