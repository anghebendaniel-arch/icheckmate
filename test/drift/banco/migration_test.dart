// Migrações do banco (gerado pelo drift_dev make-migrations na R02a e
// completado à mão): cada passo de versão chega ao esquema salvo em
// drift_schemas/, e os repertórios da v1 sobem para a v2 sem mudar nada.
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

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
      // Datas em segundos desde 1970, como o drift grava DateTime.
      const antigos = [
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
      final esperados = [
        for (final a in antigos)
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
          batch.insertAll(oldDb.repertorios, antigos);
        },
        validateItems: (newDb) async {
          expect(await newDb.select(newDb.repertorios).get(), esperados);
          expect(await newDb.select(newDb.posicoes).get(), isEmpty);
          expect(await newDb.select(newDb.lances).get(), isEmpty);
        },
      );
    },
  );

  test(
    'o banco migrado da v1 abre com as chaves estrangeiras ligadas',
    () async {
      final schema = await verifier.schemaAt(1);
      final db = BancoDoApp(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 2);
      final ligadas = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(ligadas.data.values.single, 1);
    },
  );

  test('v1 com as tabelas e o índice da v2 já criados (migração interrompida) '
      'abre, fica na v2 e os repertórios continuam iguais', () async {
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
    await verifier.migrateAndValidate(db, 2);
    final versao = await db.customSelect('PRAGMA user_version').getSingle();
    expect(versao.data.values.single, 2);
    final depois = await db
        .customSelect('SELECT * FROM repertorios ORDER BY id')
        .get();
    expect([for (final l in depois) l.data], [for (final l in antes) l]);
  });
}
