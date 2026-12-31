// A mensagem técnica do Diagnóstico (TEC-03) nunca leva dados da pessoa: o
// toString() do SqliteException traz o comando e os parâmetros (o nome do
// repertório), e o drift embrulha o erro do isolate uma ou mais vezes.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
// ignore: experimental_member_use, só para conferir o tipo do embrulho
import 'package:drift/remote.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/erros_do_banco.dart';
import 'package:icheckmate/dados/mensagem_tecnica.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/erro_da_rede.dart';
import 'package:icheckmate/dominio/erro_da_tela_acesa.dart';
import 'package:icheckmate/dominio/erro_de_arquivo.dart';
import 'package:icheckmate/dominio/erro_de_pagina.dart';
import 'package:icheckmate/dominio/erro_do_medidor.dart';
import 'package:icheckmate/dominio/erro_do_motor.dart';
import 'package:icheckmate/dominio/erro_do_segundo_plano.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:sqlite3/sqlite3.dart';

const _segredo = 'Nome Secreto';

/// Um SqliteException real, de um comando com o parâmetro "Nome Secreto".
SqliteException _sqliteComSegredo() {
  final db = sqlite3.openInMemory();
  addTearDown(db.close);
  db.execute('CREATE TABLE r (nome TEXT NOT NULL UNIQUE)');
  db.execute('INSERT INTO r (nome) VALUES (?)', [_segredo]);
  try {
    db.execute('INSERT INTO r (nome) VALUES (?)', [_segredo]);
  } on SqliteException catch (erro) {
    return erro;
  }
  fail('o 2º INSERT devia falhar');
}

void main() {
  test('arquivo da pessoa: sem o endereço do seletor nem o caminho (P01b)', () {
    const endereco =
        'content://com.android.externalstorage.documents/document/'
        'primary%3AMeu%20segredo.pgn';
    expect(
      mensagemTecnica(PlatformException(code: 'x', message: endereco)),
      'PlatformException',
    );
    expect(
      mensagemTecnica(StateError('não abriu $endereco')),
      'StateError: não abriu <endereço>',
    );
    expect(
      mensagemTecnica(
        const PathNotFoundException(
          '/cache/1/Meu segredo.pgn',
          OSError('No such file or directory', 2),
          'Cannot delete file',
        ),
      ),
      'PathNotFoundException: Cannot delete file '
      '(No such file or directory, 2)',
    );
  });

  test('SqliteException: só o código e a message, sem SQL nem parâmetros', () {
    final erro = _sqliteComSegredo();
    // O toString() traz o segredo: é por isso que ele não é usado.
    expect('$erro', contains(_segredo));

    final mensagem = mensagemTecnica(erro);

    expect(mensagem, isNot(contains(_segredo)));
    expect(mensagem, isNot(contains('INSERT')));
    expect(
      mensagem,
      'SqliteException(${erro.extendedResultCode}): ${erro.message}',
    );
  });

  test(
    'SqliteException dentro da DriftRemoteException (banco no isolate)',
    () async {
      final pasta = Directory.systemTemp.createTempSync('mensagem_tecnica');
      addTearDown(() => pasta.deleteSync(recursive: true));
      final banco = _BancoCru(
        NativeDatabase.createInBackground(File('${pasta.path}/b.sqlite')),
      );
      addTearDown(banco.close);
      await banco.customStatement('CREATE TABLE r (nome TEXT NOT NULL UNIQUE)');
      await banco.customStatement('INSERT INTO r (nome) VALUES (?)', [
        _segredo,
      ]);

      Object? erro;
      try {
        await banco.customStatement('INSERT INTO r (nome) VALUES (?)', [
          _segredo,
        ]);
      } catch (e) {
        erro = e;
      }

      expect(erro, isA<DriftRemoteException>());
      expect('$erro', contains(_segredo));
      expect(erroOriginal(erro!), isA<SqliteException>());
      final mensagem = mensagemTecnica(erro);
      expect(mensagem, startsWith('SqliteException('));
      expect(mensagem, isNot(contains(_segredo)));
    },
  );

  test('falha ao gravar um comentário: o erro do banco traz o texto, a '
      'mensagem não (P03)', () async {
    final banco = BancoDoApp(NativeDatabase.memory());
    addTearDown(banco.close);
    final id = await RepositorioDeRepertorios(banco)
        .criar(nome: 'Italiana', descricao: '', cor: CorDoRepertorio.brancas);
    final arvores = RepositorioDaArvore(banco);
    final e4 = await arvores.gravarLance(id, chaveInicial, 'e2e4');
    await banco.customStatement(
      'CREATE TRIGGER recusa BEFORE UPDATE ON lances '
      "BEGIN SELECT RAISE(ABORT, 'recusado'); END",
    );

    Object? erro;
    try {
      await arvores.gravarComentario(e4.lanceId!, _segredo);
    } catch (e) {
      erro = e;
    }

    expect('$erro', contains(_segredo));
    final mensagem = mensagemTecnica(erro!);
    expect(mensagem, startsWith('SqliteException('));
    expect(mensagem, endsWith('recusado'));
    expect(mensagem, isNot(contains(_segredo)));
  });

  test('DriftWrappedException: desembrulha pela cause', () {
    final erro = DriftWrappedException(
      message: 'uso errado da API',
      cause: _sqliteComSegredo(),
    );
    expect('$erro', contains(_segredo));
    final mensagem = mensagemTecnica(erro);
    expect(mensagem, startsWith('SqliteException('));
    expect(mensagem, isNot(contains(_segredo)));
  });

  test('DriftWrappedException sem cause: a explicação do drift', () {
    expect(
      mensagemTecnica(DriftWrappedException(message: 'uso errado da API')),
      'DriftWrappedException: uso errado da API',
    );
  });

  test(
    'CouldNotRollBackException: desembrulha pela cause (o erro original)',
    () {
      final erro = CouldNotRollBackException(
        _sqliteComSegredo(),
        StackTrace.current,
        StateError('rollback falhou'),
      );
      final mensagem = mensagemTecnica(erro);
      expect(mensagem, startsWith('SqliteException('));
      expect(mensagem, isNot(contains(_segredo)));
      expect(mensagem, isNot(contains('rollback')));
    },
  );

  test('ArgumentError: o campo e o motivo, sem o valor recusado', () {
    final erro = ArgumentError.value(_segredo, 'nome', 'vazio ou maior');
    expect('$erro', contains(_segredo));
    expect(mensagemTecnica(erro), 'ArgumentError(nome): vazio ou maior');
  });

  test('FormatException: só a message, sem o texto lido', () {
    const erro = FormatException('linha inválida', _segredo, 3);
    expect('$erro', contains(_segredo));
    expect(mensagemTecnica(erro), 'FormatException: linha inválida');
  });

  test('StateError do gravarLance: sem a posição', () {
    const chave = 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq -';
    final mensagem = mensagemTecnica(
      StateError('a posição $chave não está na árvore'),
    );
    expect(mensagem, 'StateError: a posição <posição> não está na árvore');
  });

  test(
    'outros tipos: só o tipo, sem a mensagem; textos até 300 caracteres',
    () {
      final erro = PlatformException(code: 'x', message: _segredo);
      expect('$erro', contains(_segredo));
      expect(mensagemTecnica(erro), 'PlatformException');
      expect(mensagemTecnica(const _ErroProprio()), '_ErroProprio');
      final longa = mensagemTecnica(StateError('x' * 500));
      expect(longa.length, limiteDaMensagemTecnica);
      expect(mensagemTecnica(StateError('1ª\n2ª linha')), endsWith('1ª'));
    },
  );

  test('ErroDoMotor (Stockfish): só o código e o tipo da causa (E01)', () {
    expect(mensagemTecnica(const ErroDoMotor.semLinhas()), 'motor_sem_linhas');
    expect(mensagemTecnica(const ErroDoMotor.naoFechou()), 'motor_nao_fechou');
    expect(
      mensagemTecnica(const ErroDoMotor.naoAbriu(StateError)),
      'motor_nao_abriu (StateError)',
    );
  });

  test('ErroDeArquivo (canal de arquivos): só o código (P01c)', () {
    expect(mensagemTecnica(const ErroDeArquivo('nao_gravou')), 'nao_gravou');
  });

  test('ErroDePagina (navegador): só o código (POL-04)', () {
    expect(
      mensagemTecnica(const ErroDePagina('sem_navegador')),
      'sem_navegador',
    );
  });

  test('ErroDaRede: só o código (C02a)', () {
    expect(mensagemTecnica(const ErroDaRede.status(500)), 'status_500');
    expect(mensagemTecnica(const ErroDaRede('sem_internet')), 'sem_internet');
    // Os do dart:io trazem o endereço, com o nome de usuário.
    for (final erro in <Object>[
      HttpException(_segredo, uri: Uri.parse('https://lichess.org/$_segredo')),
      const SocketException(_segredo),
    ]) {
      expect(mensagemTecnica(erro), isNot(contains('Secreto')));
    }
  });

  test('ErroDaTelaAcesa: só o código (E06)', () {
    expect(mensagemTecnica(const ErroDaTelaAcesa('nao_mudou')), 'nao_mudou');
  });

  test('ErroDoMedidor: só o código (TEC-10)', () {
    expect(mensagemTecnica(const ErroDoMedidor('nao_mediu')), 'nao_mediu');
  });

  test('ErroDoSegundoPlano: só o código (C02b3)', () {
    expect(mensagemTecnica(const ErroDoSegundoPlano('nao_ligou')), 'nao_ligou');
  });
}

/// Um tipo que a mensagemTecnica não conhece, com dados da pessoa no texto.
class _ErroProprio implements Exception {
  const _ErroProprio();

  @override
  String toString() => '_ErroProprio: $_segredo';
}

/// Um banco do drift sem tabelas, só para comandos soltos.
class _BancoCru extends GeneratedDatabase {
  _BancoCru(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];
}
