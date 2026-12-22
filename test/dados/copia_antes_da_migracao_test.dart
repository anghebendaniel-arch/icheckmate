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
    await banco.select(banco.repertorios).get(); // migra para a v2
    await banco.close();
    expect(copiarAntesDeMigrar(caminho, 2), isA<NadaACopiar>());
    expect(File(copia).existsSync(), isFalse);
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
