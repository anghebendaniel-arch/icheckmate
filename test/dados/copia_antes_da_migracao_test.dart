// Cópia do banco antes de migrar (R02a): arquivos numa pasta temporária. O
// banco da v1 é criado pelo esquema salvo (test/drift/banco/generated), o
// mesmo que os aparelhos têm hoje.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/conexao.dart';
import 'package:icheckmate/dados/copia_antes_da_migracao.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:sqlite3/sqlite3.dart';

import '../drift/banco/generated/schema_v1.dart' as v1;
import '../drift/banco/generated/schema_v2.dart' as v2;
import '../drift/banco/generated/schema_v3.dart' as v3;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory pasta;
  late String caminho;
  late String copia;

  setUp(() {
    pasta = Directory.systemTemp.createTempSync('copia_antes_da_migracao');
    caminho = '${pasta.path}/icheckmate.sqlite';
    copia = '${pasta.path}/$nomeDaCopiaAntesDaMigracao';
  });
  tearDown(() => pasta.deleteSync(recursive: true));

  /// Cria um banco da v1 com [nomes] como repertórios.
  Future<void> criarBancoV1(List<String> nomes) async {
    final banco = v1.DatabaseAtV1(NativeDatabase(File(caminho)));
    for (final (i, nome) in nomes.indexed) {
      await banco
          .into(banco.repertorios)
          .insert(
            v1.RepertoriosData(
              id: i + 1,
              nome: nome,
              descricao: '',
              cor: 'brancas',
              criadoEm: 1766100000,
              atualizadoEm: 1766100000,
            ),
          );
    }
    await banco.close();
  }

  /// `user_version` e nomes dos repertórios de um arquivo.
  (int, List<String>) lerArquivo(String arquivo) {
    final banco = sqlite3.open(arquivo, mode: OpenMode.readOnly);
    try {
      final nomes = banco
          .select('SELECT nome FROM repertorios ORDER BY id')
          .map((l) => l['nome'] as String)
          .toList();
      return (banco.userVersion, nomes);
    } finally {
      banco.close();
    }
  }

  /// Confere o `user_version` e os nomes dos repertórios de um arquivo.
  void conferirArquivo(String arquivo, int versao, List<String> nomes) {
    final (lida, nomesLidos) = lerArquivo(arquivo);
    expect(lida, versao);
    expect(nomesLidos, nomes);
  }

  test('banco da v1 com dados: copia com os dados e user_version 1', () async {
    await criarBancoV1(['Siciliana', 'Italiana ♟️']);
    final antes = File(caminho).readAsBytesSync();

    final resultado = copiarAntesDeMigrar(caminho, 2);

    expect(resultado, isA<Copiou>());
    expect((resultado as Copiou).caminho, copia);
    expect(resultado.versaoCopiada, 1);
    conferirArquivo(copia, 1, ['Siciliana', 'Italiana ♟️']);
    expect(File(caminho).readAsBytesSync(), antes, reason: 'original intacto');
    expect(File('$copia.tmp').existsSync(), isFalse);
  });

  test(
    'a cópia anterior é trocada pela nova, e um .tmp que sobrou sai',
    () async {
      await criarBancoV1(['Antigo']);
      copiarAntesDeMigrar(caminho, 2);
      File(caminho).deleteSync();
      await criarBancoV1(['Novo']);
      File('$copia.tmp').writeAsStringSync('sobra de uma tentativa');

      expect(copiarAntesDeMigrar(caminho, 2), isA<Copiou>());
      conferirArquivo(copia, 1, ['Novo']);
      expect(File('$copia.tmp').existsSync(), isFalse);
    },
  );

  // A nova entra por cima da anterior com um rename só (R02c): não há momento
  // sem cópia. A falha ao renomear não é provocada aqui (pasta sem permissão
  // não segura quem roda como root); a do VACUUM INTO, sim.
  test(
    'a cópia anterior só é trocada pela nova pronta: falhou, ela fica',
    () async {
      await criarBancoV1(['Antigo']);
      copiarAntesDeMigrar(caminho, 2);
      final anterior = File(copia).readAsBytesSync();
      File(caminho).deleteSync();
      await criarBancoV1(['Novo']);
      // Uma pasta no lugar do .tmp: o VACUUM INTO não consegue gravar.
      Directory('$copia.tmp').createSync();

      final resultado = copiarAntesDeMigrar(caminho, 2);

      expect(resultado, isA<CopiaFalhou>());
      expect(File(copia).readAsBytesSync(), anterior);
      conferirArquivo(caminho, 1, ['Novo']);
    },
  );

  test('banco já na versão do app, ou de versão maior: não copia', () async {
    await criarBancoV1(['Siciliana']);
    expect(copiarAntesDeMigrar(caminho, 1), isA<NadaACopiar>());
    final banco = BancoDoApp(NativeDatabase(File(caminho)));
    await banco.select(banco.repertorios).get(); // migra até a do app
    await banco.close();
    expect(
      copiarAntesDeMigrar(caminho, BancoDoApp.versaoDoEsquema),
      isA<NadaACopiar>(),
    );
    expect(
      copiarAntesDeMigrar(caminho, BancoDoApp.versaoDoEsquema - 1),
      isA<NadaACopiar>(),
    );
    expect(File(copia).existsSync(), isFalse);
  });

  test('banco da v3 (sem treinos): ganha a cópia antes de o app migrar para a '
      'v4', () async {
    final banco = v3.DatabaseAtV3(NativeDatabase(File(caminho)));
    await banco
        .into(banco.repertorios)
        .insert(
          const v3.RepertoriosData(
            id: 1,
            nome: 'Índia do Rei',
            descricao: '',
            cor: 'pretas',
            criadoEm: 1766100000,
            atualizadoEm: 1766100000,
          ),
        );
    await banco.close();

    final resultado = copiarAntesDeMigrar(caminho, BancoDoApp.versaoDoEsquema);
    expect((resultado as Copiou).versaoCopiada, 3);
    final novo = BancoDoApp(NativeDatabase(File(caminho)));
    expect(await novo.select(novo.treinos).get(), isEmpty); // migra
    await novo.close();
    conferirArquivo(caminho, 4, ['Índia do Rei']);
    conferirArquivo(copia, 3, ['Índia do Rei']);
  });

  test('arquivo inexistente ou banco novo (user_version 0): não copia', () {
    expect(copiarAntesDeMigrar(caminho, 2), isA<NadaACopiar>());
    expect(File(caminho).existsSync(), isFalse, reason: 'não cria o banco');
    sqlite3.open(caminho).close();
    expect(copiarAntesDeMigrar(caminho, 2), isA<NadaACopiar>());
    expect(File(copia).existsSync(), isFalse);
  });

  test('arquivo que não é banco: não lança e devolve a falha com o erro', () {
    File(caminho).writeAsStringSync('isto não é um banco do SQLite ' * 100);

    final resultado = copiarAntesDeMigrar(caminho, 2);

    expect(resultado, isA<CopiaFalhou>());
    expect((resultado as CopiaFalhou).erro, isA<SqliteException>());
    expect(File(copia).existsSync(), isFalse);
  });

  group('copiarBancoAntesDeAbrir (o ponto que o main.dart chama)', () {
    final relatados = <(Object, AcaoDoApp)>[];
    void relatar(Object erro, StackTrace pilha, AcaoDoApp acao) =>
        relatados.add((erro, acao));
    setUp(relatados.clear);

    test('copia o icheckmate.sqlite da pasta de documentos', () async {
      await criarBancoV1(['Siciliana']);
      final resultado = await copiarBancoAntesDeAbrir(
        relatar: relatar,
        pasta: () async => pasta,
      );
      expect(resultado, isA<Copiou>());
      expect(relatados, isEmpty);
      conferirArquivo(copia, 1, ['Siciliana']);
    });

    test('banco da v2 com árvore: copia na versão 2, antes de subir '
        'para a do app (P03)', () async {
      final antigo = v2.DatabaseAtV2(NativeDatabase(File(caminho)));
      await antigo.customStatement(
        "INSERT INTO repertorios (id, nome, descricao, cor, criado_em, "
        "atualizado_em) VALUES (1, 'Siciliana', '', 'pretas', 0, 0)",
      );
      await antigo.customStatement(
        'INSERT INTO posicoes (id, repertorio_id, chave, criado_em) '
        "VALUES (1, 1, 'a', 0), (2, 1, 'b', 0)",
      );
      await antigo.customStatement(
        'INSERT INTO lances (repertorio_id, de_posicao_id, para_posicao_id, '
        "uci, san, ordem, criado_em) VALUES (1, 1, 2, 'e2e4', 'e4', 1, 0)",
      );
      await antigo.close();

      final resultado = await copiarBancoAntesDeAbrir(
        relatar: relatar,
        pasta: () async => pasta,
      );
      expect(resultado, isA<Copiou>());
      expect(relatados, isEmpty);
      final banco = BancoDoApp(NativeDatabase(File(caminho)));
      final lance = await banco.select(banco.lances).getSingle();
      await banco.close();
      expect((lance.san, lance.comentario), ('e4', null));
      conferirArquivo(caminho, 4, ['Siciliana']);
      // A cópia ficou como era: versão 2, com o lance e sem a coluna nova.
      conferirArquivo(copia, 2, ['Siciliana']);
      final copiado = sqlite3.open(copia, mode: OpenMode.readOnly);
      addTearDown(copiado.close);
      final lances = copiado.select('SELECT * FROM lances');
      expect(lances.single['san'], 'e4');
      expect(lances.columnNames, isNot(contains('comentario')));
    });

    test('a falha chega a relatarErro e a abertura segue', () async {
      await criarBancoV1(['Siciliana', 'Na lixeira']);
      Directory('$copia.tmp').createSync();

      final resultado = await copiarBancoAntesDeAbrir(
        relatar: relatar,
        pasta: () async => pasta,
      );

      expect(resultado, isA<CopiaFalhou>());
      expect(relatados, hasLength(1));
      expect(relatados.single.$1, isA<SqliteException>());
      expect(relatados.single.$2, AcaoDoApp.copiarBanco);
      expect(AcaoDoApp.copiarBanco.area, AreaDoDiagnostico.copia);
      // O banco abre e migra assim mesmo, com os repertórios.
      final banco = BancoDoApp(NativeDatabase(File(caminho)));
      addTearDown(banco.close);
      final nomes = banco.select(banco.repertorios).map((r) => r.nome);
      expect(await nomes.get(), ['Siciliana', 'Na lixeira']);
    });

    test(
      'a pasta de documentos que falha também chega a relatarErro',
      () async {
        final resultado = await copiarBancoAntesDeAbrir(
          relatar: relatar,
          pasta: () async => throw const FileSystemException('sem pasta'),
        );
        expect(resultado, isA<CopiaFalhou>());
        expect(relatados.single.$1, isA<FileSystemException>());
      },
    );
  });
}
