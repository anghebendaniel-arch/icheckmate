// Migrações do banco (gerado pelo drift_dev make-migrations na R02a e
// completado à mão): cada passo de versão chega ao esquema salvo em
// drift_schemas/, e os dados sobem sem mudar nada: os repertórios da v1, a
// árvore da v2 (P03) e os comentários da v3 (T06). Os passos 2 para 3 e 3 para
// 4 também rodam como no aparelho, pelo BancoDoApp, com as chaves estrangeiras
// ligadas.
import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';

import '../../apoio/treinos_de_teste.dart';
import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;

/// Os repertórios da v1: datas em segundos desde 1970, como o drift grava
/// DateTime.
const _repertoriosDaV1 = [
  v1.RepertoriosData(
    id: 1,
    nome: 'Siciliana',
    descricao: 'Najdorf e Dragão',
    cor: 'pretas',
    capaFen: 'rnbqkbnr/pp1ppppp/8/2p5/4P3/8/PPPP1PPP/RNBQKBNR w KQkq -',
    criadoEm: 1766100000,
    atualizadoEm: 1766200000,
  ),
  v1.RepertoriosData(
    id: 2,
    nome: 'Italiana ♟️',
    descricao: 'Giuoco Piano 🔥 e Evans 👍🏽',
    cor: 'brancas',
    criadoEm: 1766110000,
    atualizadoEm: 1766110000,
  ),
  v1.RepertoriosData(
    id: 5,
    nome: 'Na lixeira',
    descricao: '',
    cor: 'brancas',
    criadoEm: 1766120000,
    atualizadoEm: 1766130000,
    apagadoEm: 1766140000,
  ),
];

typedef _DadosDaV2 = ({
  List<v2.RepertoriosData> repertorios,
  List<v2.PosicoesData> posicoes,
  List<v2.LancesData> lances,
});

/// Um banco da v2 como o app o gravava: dois repertórios ativos (um com capa
/// escolhida e transposição, um com emoji no nome) e um na lixeira. As listas
/// vêm na ordem dos ids; os `ordem` têm buracos e não seguem os ids.
_DadosDaV2 _dadosDaV2() {
  final posicoes = <v2.PosicoesData>[];
  final lances = <v2.LancesData>[];
  void gravar(int repertorioId, List<String> linhas) {
    final ids = <String, int>{};
    int idDe(String chave) => ids[chave] ??= () {
      final id = posicoes.length * 3 + 1;
      posicoes.add(
        v2.PosicoesData(
          id: id,
          repertorioId: repertorioId,
          chave: chave,
          criadoEm: 1766300000 + id,
        ),
      );
      return id;
    }();
    for (final linha in linhas) {
      var chave = chaveInicial;
      for (final san in linha.split(' ')) {
        final posicao = posicaoDaChave(chave);
        final lance = posicao.parseSan(san)!;
        final destino = chaveDaPosicao(posicao.play(lance));
        final de = idDe(chave);
        if (!lances.any((l) => l.dePosicaoId == de && l.uci == lance.uci)) {
          final id = lances.length * 2 + 1;
          lances.add(
            v2.LancesData(
              id: id,
              repertorioId: repertorioId,
              dePosicaoId: de,
              paraPosicaoId: idDe(destino),
              uci: lance.uci,
              san: san,
              ordem: 100 - id,
              criadoEm: 1766300000 + id,
            ),
          );
        }
        chave = destino;
      }
    }
  }

  // 3. Nc3 e 3. d4 chegam à mesma posição.
  gravar(1, ['e4 c6 d4 d5 Nc3 dxe4', 'e4 c6 Nc3 d5 d4']);
  gravar(2, ['e4 e5 Nf3 Nc6 Bc4 Bc5 c3', 'e4 e5 Nf3 Nc6 Bc4 Bc5 d3']);
  gravar(5, ['d4 d5 c4']);
  return (
    repertorios: [
      for (final r in _repertoriosDaV1)
        v2.RepertoriosData.fromJson(r.toJson())
            .copyWith(capaFen: Value(r.id == 1 ? posicoes[3].chave : null)),
    ],
    posicoes: posicoes,
    lances: lances,
  );
}

void _inserirNaV2(Batch batch, v2.DatabaseAtV2 banco, _DadosDaV2 dados) {
  batch
    ..insertAll(banco.repertorios, dados.repertorios)
    ..insertAll(banco.posicoes, dados.posicoes)
    // De trás para a frente: a ordem de gravação não é a dos ids.
    ..insertAll(banco.lances, dados.lances.reversed);
}

/// Os mesmos dados na v3, com 2 comentários.
({
  List<v3.RepertoriosData> repertorios,
  List<v3.PosicoesData> posicoes,
  List<v3.LancesData> lances,
})
_dadosDaV3() {
  final dados = _dadosDaV2();
  return (
    repertorios: [
      for (final r in dados.repertorios)
        v3.RepertoriosData.fromJson(r.toJson()),
    ],
    posicoes: [
      for (final p in dados.posicoes) v3.PosicoesData.fromJson(p.toJson()),
    ],
    lances: [
      for (final (i, l) in dados.lances.indexed)
        v3.LancesData.fromJson(l.toJson()).copyWith(
          comentario: Value(switch (i) {
            1 => 'Caro-Kann 🔥\nou não',
            7 => 'Prepara c3 e d4',
            _ => null,
          }),
        ),
    ],
  );
}

/// As linhas da v3 lidas de um banco da v4: as 3 tabelas não mudaram.
Future<void> _conferirNaV4(
  v4.DatabaseAtV4 banco,
  List<v3.RepertoriosData> repertorios,
  List<v3.PosicoesData> posicoes,
  List<v3.LancesData> lances,
) async {
  expect(
    [for (final r in await banco.select(banco.repertorios).get()) r.toJson()],
    [for (final r in repertorios) r.toJson()],
  );
  expect(
    [for (final p in await banco.select(banco.posicoes).get()) p.toJson()],
    [for (final p in posicoes) p.toJson()],
  );
  expect(
    [for (final l in await banco.select(banco.lances).get()) l.toJson()],
    [for (final l in lances) l.toJson()],
  );
  expect(await banco.select(banco.treinos).get(), isEmpty);
  expect(await banco.select(banco.respostas).get(), isEmpty);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('migração sem dados', () {
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('da $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('para a $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = BancoDoApp(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test(
    'os repertórios da v1 sobem para a v2 iguais, e a árvore vazia',
    () async {
      final esperados = [
        for (final a in _repertoriosDaV1)
          v2.RepertoriosData(
            id: a.id,
            nome: a.nome,
            descricao: a.descricao,
            cor: a.cor,
            capaFen: a.capaFen,
            criadoEm: a.criadoEm,
            atualizadoEm: a.atualizadoEm,
            apagadoEm: a.apagadoEm,
          ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 1,
        newVersion: 2,
        createOld: v1.DatabaseAtV1.new,
        createNew: v2.DatabaseAtV2.new,
        openTestedDatabase: BancoDoApp.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.repertorios, _repertoriosDaV1);
        },
        validateItems: (newDb) async {
          expect(await newDb.select(newDb.repertorios).get(), esperados);
          expect(await newDb.select(newDb.posicoes).get(), isEmpty);
          expect(await newDb.select(newDb.lances).get(), isEmpty);
        },
      );
    },
  );

  test('repertórios, posições e lances da v2 sobem para a v3 iguais, sem '
      'comentário', () async {
    final dados = _dadosDaV2();
    // A amostra tem o que diz: transposição (2 lances para uma posição),
    // capa, emoji, lixeira e ordem diferente da dos ids.
    final destinos = [for (final l in dados.lances) l.paraPosicaoId];
    expect(destinos.toSet().length, destinos.length - 1);
    expect(dados.repertorios.where((r) => r.capaFen != null), hasLength(1));
    expect(dados.repertorios.where((r) => r.apagadoEm != null), hasLength(1));

    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 3,
      createOld: v2.DatabaseAtV2.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: BancoDoApp.new,
      createItems: (batch, oldDb) => _inserirNaV2(batch, oldDb, dados),
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.repertorios).get(), [
          for (final r in dados.repertorios)
            v3.RepertoriosData.fromJson(r.toJson()),
        ]);
        expect(await newDb.select(newDb.posicoes).get(), [
          for (final p in dados.posicoes) v3.PosicoesData.fromJson(p.toJson()),
        ]);
        final lances = await newDb.select(newDb.lances).get();
        expect(lances, [
          for (final l in dados.lances)
            v3.LancesData(
              id: l.id,
              repertorioId: l.repertorioId,
              dePosicaoId: l.dePosicaoId,
              paraPosicaoId: l.paraPosicaoId,
              uci: l.uci,
              san: l.san,
              ordem: l.ordem,
              criadoEm: l.criadoEm,
            ),
        ]);
        expect(lances.map((l) => l.comentario), everyElement(isNull));
      },
    );
  });

  test('os repertórios da v1 sobem direto para a v3 iguais, e a árvore '
      'vazia', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 3,
      createOld: v1.DatabaseAtV1.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: BancoDoApp.new,
      createItems: (batch, oldDb) =>
          batch.insertAll(oldDb.repertorios, _repertoriosDaV1),
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.repertorios).get(), [
          for (final r in _repertoriosDaV1)
            v3.RepertoriosData.fromJson(r.toJson()),
        ]);
        expect(await newDb.select(newDb.posicoes).get(), isEmpty);
        expect(await newDb.select(newDb.lances).get(), isEmpty);
      },
    );
  });

  test('banco v2 com dados aberto pelo BancoDoApp: migra, grava comentário e '
      'apagar um repertório apaga só a árvore dele', () async {
    // O testWithDataIntegrity lê com o banco gerado, sem o beforeOpen que
    // liga as chaves estrangeiras; aqui o banco abre como no aparelho.
    final dados = _dadosDaV2();
    final schema = await verifier.schemaAt(2);
    final antigo = v2.DatabaseAtV2(schema.newConnection());
    await antigo.batch((batch) => _inserirNaV2(batch, antigo, dados));
    await antigo.close();

    final db = BancoDoApp(schema.newConnection());
    addTearDown(db.close);
    expect(await db.select(db.lances).get(), hasLength(dados.lances.length));
    expect(schema.rawDatabase.userVersion, BancoDoApp.versaoDoEsquema);

    final arvores = RepositorioDaArvore(db);
    final bc5 = dados.lances.singleWhere((l) => l.san == 'Bc5').id;
    await arvores.gravarComentario(bc5, 'Prepara c3 e d4');
    final italiana = await arvores.observarArvore(2).first;
    expect(italiana.lancePorId(bc5)!.comentario, 'Prepara c3 e d4');

    await (db.delete(db.repertorios)..where((t) => t.id.equals(1))).go();
    final posicoes = await db.select(db.posicoes).get();
    final lances = await db.select(db.lances).get();
    expect(
      posicoes.map((p) => p.id),
      dados.posicoes.where((p) => p.repertorioId != 1).map((p) => p.id),
    );
    expect(
      lances.map((l) => l.id),
      dados.lances.where((l) => l.repertorioId != 1).map((l) => l.id),
    );
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('repertórios, posições, lances e comentários da v3 sobem para a v4 '
      'iguais, sem nenhum treino', () async {
    final dados = _dadosDaV3();
    expect(dados.repertorios.where((r) => r.apagadoEm == null), hasLength(2));
    expect(dados.repertorios.where((r) => r.apagadoEm != null), hasLength(1));
    expect(dados.lances.where((l) => l.comentario != null), hasLength(2));
    await verifier.testWithDataIntegrity(
      oldVersion: 3,
      newVersion: 4,
      createOld: v3.DatabaseAtV3.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: BancoDoApp.new,
      createItems: (batch, oldDb) => batch
        ..insertAll(oldDb.repertorios, dados.repertorios)
        ..insertAll(oldDb.posicoes, dados.posicoes)
        ..insertAll(oldDb.lances, dados.lances),
      validateItems: (newDb) =>
          _conferirNaV4(newDb, dados.repertorios, dados.posicoes, dados.lances),
    );
  });

  test('a v1 e a v2 com dados sobem direto para a v4 iguais', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 4,
      createOld: v1.DatabaseAtV1.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: BancoDoApp.new,
      createItems: (batch, oldDb) =>
          batch.insertAll(oldDb.repertorios, _repertoriosDaV1),
      validateItems: (newDb) => _conferirNaV4(
        newDb,
        [
          for (final r in _repertoriosDaV1)
            v3.RepertoriosData.fromJson(r.toJson()),
        ],
        const [],
        const [],
      ),
    );
    final daV2 = _dadosDaV2();
    final naV3 = _dadosDaV3();
    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 4,
      createOld: v2.DatabaseAtV2.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: BancoDoApp.new,
      createItems: (batch, oldDb) => _inserirNaV2(batch, oldDb, daV2),
      validateItems: (newDb) =>
          _conferirNaV4(newDb, naV3.repertorios, naV3.posicoes, [
            for (final l in naV3.lances)
              l.copyWith(comentario: const Value(null)),
          ]),
    );
  });

  test('banco v3 com dados aberto pelo BancoDoApp: migra, grava treinos e '
      'apagar um repertório leva só os treinos e as respostas dele', () async {
    final dados = _dadosDaV3();
    final schema = await verifier.schemaAt(3);
    final antigo = v3.DatabaseAtV3(schema.newConnection());
    await antigo.batch(
      (batch) => batch
        ..insertAll(antigo.repertorios, dados.repertorios)
        ..insertAll(antigo.posicoes, dados.posicoes)
        ..insertAll(antigo.lances, dados.lances),
    );
    await antigo.close();

    final db = BancoDoApp(schema.newConnection());
    addTearDown(db.close);
    final arvores = RepositorioDaArvore(db);
    final treinos = RepositorioDeTreinos(db);
    // A Siciliana é das pretas; a Italiana, das brancas.
    final uma = await arvores.observarArvore(1).first;
    final outra = await arvores.observarArvore(2).first;
    expect(schema.rawDatabase.userVersion, 4);
    await gravarTreino(treinos, 1, uma, 'c6 dxe4', errados: {'dxe4': 'e6'});
    final fica = await gravarTreino(treinos, 2, outra, 'e4 Nf3 Bc4');
    final resumos = await treinos.lerResumos();
    expect((resumos[1]!.certos, resumos[1]!.aRever), (1, 1));
    expect((resumos[2]!.certos, resumos[2]!.aRever), (3, 0));

    await (db.delete(db.repertorios)..where((t) => t.id.equals(1))).go();
    expect((await db.select(db.treinos).get()).single.id, fica.treinoId);
    final respostas = await db.select(db.respostas).get();
    expect(respostas.map((r) => r.treinoId), [
      for (var i = 0; i < 3; i++) fica.treinoId,
    ]);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('o banco migrado da v1 até a versão do app abre com as chaves '
      'estrangeiras ligadas', () async {
    final schema = await verifier.schemaAt(1);
    final db = BancoDoApp(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, BancoDoApp.versaoDoEsquema);
    final ligadas = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(ligadas.data.values.single, 1);
  });

  test('passo que falha no meio: tudo volta, e o banco continua na v1 '
      '(P03c)', () async {
    // `lances` já existe com a coluna da v3: o passo 1 para 2 cria
    // `posicoes`, e o 2 para 3 falha pela coluna repetida. Sem a transação
    // do onUpgrade, `posicoes` ficaria.
    final novo = await verifier.schemaAt(3);
    final create =
        novo.rawDatabase
                .select("SELECT sql FROM sqlite_master WHERE name = 'lances'")
                .single['sql']
            as String;
    novo.rawDatabase.close();
    expect(create, contains('comentario'));

    final schema = await verifier.schemaAt(1);
    final bruto = schema.rawDatabase;
    bruto
      ..execute(
        "INSERT INTO repertorios (id, nome, descricao, cor, criado_em, "
        "atualizado_em) VALUES (1, 'Siciliana', 'Najdorf', 'pretas', "
        "1766100000, 1766200000), (2, 'Italiana', '', 'brancas', "
        "1766110000, 1766110000)",
      )
      ..execute(create);
    List<Map<String, Object?>> repertorios() => [
      for (final l in bruto.select('SELECT * FROM repertorios ORDER BY id'))
        {...l},
    ];
    final antes = repertorios();

    final db = BancoDoApp(schema.newConnection());
    addTearDown(db.close);
    await expectLater(
      db.select(db.repertorios).get(),
      throwsA(
        predicate((e) => '$e'.contains('duplicate column name: comentario')),
      ),
    );

    expect(bruto.userVersion, 1);
    expect(
      bruto.select("SELECT 1 FROM sqlite_master WHERE name = 'posicoes'"),
      isEmpty,
    );
    expect(antes, hasLength(2));
    expect(repertorios(), antes);
  });

  test(
    'v1 com as tabelas e o índice da v2 já criados (migração interrompida) '
    'abre, chega à versão do app e os repertórios continuam iguais',
    () async {
      // Os 3 CREATE da v2, tirados de um banco v2 novo.
      final novo = await verifier.schemaAt(2);
      final creates = [
        for (final linha in novo.rawDatabase.select(
          "SELECT sql FROM sqlite_master WHERE name IN "
          "('posicoes', 'lances', 'lances_para_posicao') ORDER BY rowid",
        ))
          linha['sql'] as String,
      ];
      novo.rawDatabase.close();
      expect(creates, hasLength(3));

      final schema = await verifier.schemaAt(1);
      final bruto = schema.rawDatabase;
      bruto.execute(
        "INSERT INTO repertorios (id, nome, descricao, cor, criado_em, "
        "atualizado_em) VALUES (1, 'Siciliana', 'Najdorf', 'pretas', "
        "1766100000, 1766200000), (2, 'Italiana ♟️', '', 'brancas', "
        "1766110000, 1766110000)",
      );
      final antes = bruto.select('SELECT * FROM repertorios ORDER BY id');
      for (final create in creates) {
        bruto.execute(create);
      }
      expect(bruto.userVersion, 1);

      final db = BancoDoApp(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, BancoDoApp.versaoDoEsquema);
      final versao = await db.customSelect('PRAGMA user_version').getSingle();
      expect(versao.data.values.single, BancoDoApp.versaoDoEsquema);
      final depois = await db
          .customSelect('SELECT * FROM repertorios ORDER BY id')
          .get();
      expect([for (final l in depois) l.data], [for (final l in antes) l]);
    },
  );
}
