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

  /// Posição da capa do cartão (R02); nula = posição inicial.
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

abstract class _$BancoDoApp extends GeneratedDatabase {
  _$BancoDoApp(QueryExecutor e) : super(e);
  $BancoDoAppManager get managers => $BancoDoAppManager(this);
  late final $RepertoriosTable repertorios = $RepertoriosTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [repertorios];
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
          (
            LinhaDeRepertorio,
            BaseReferences<_$BancoDoApp, $RepertoriosTable, LinhaDeRepertorio>,
          ),
          LinhaDeRepertorio,
          PrefetchHooks Function()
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
                  BaseReferences<
                    _$BancoDoApp,
                    $RepertoriosTable,
                    LinhaDeRepertorio
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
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
      (
        LinhaDeRepertorio,
        BaseReferences<_$BancoDoApp, $RepertoriosTable, LinhaDeRepertorio>,
      ),
      LinhaDeRepertorio,
      PrefetchHooks Function()
    >;

class $BancoDoAppManager {
  final _$BancoDoApp _db;
  $BancoDoAppManager(this._db);
  $$RepertoriosTableTableManager get repertorios =>
      $$RepertoriosTableTableManager(_db, _db.repertorios);
}
