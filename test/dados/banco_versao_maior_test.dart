// Banco gravado por uma versão mais nova do app (TEC-03): abrir lança
// BancoDeVersaoMaior e nada muda no arquivo. No app, o banco abre num
// isolate (drift_flutter), e o erro chega embrulhado duas vezes.
import 'dart:io';

import 'package:drift/native.dart';
// ignore: experimental_member_use, só para conferir o tipo do embrulho
import 'package:drift/remote.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/erros_do_banco.dart';
import 'package:icheckmate/dados/mensagem_tecnica.dart';
import 'package:sqlite3/sqlite3.dart';

/// A versão do app mais 1: continua maior quando o esquema subir.
const _versaoMaior = BancoDoApp.versaoDoEsquema + 1;

void main() {
  late Directory pasta;
  late File arquivo;

  /// Um banco no esquema de hoje com um repertório, marcado como
  /// [_versaoMaior].
  Future<void> criarBancoMaior() async {
    final banco = BancoDoApp(NativeDatabase(arquivo));
    await banco.customStatement(
      "INSERT INTO repertorios (nome, descricao, cor, criado_em, "
      "atualizado_em) VALUES ('Siciliana', '', 'pretas', 0, 0)",
    );
    await banco.close();
    final db = sqlite3.open(arquivo.path);
    db.execute('PRAGMA user_version = $_versaoMaior');
    db.close();
  }

  void conferirArquivoIntacto() {
    final db = sqlite3.open(arquivo.path);
    addTearDown(db.close);
    expect(db.select('PRAGMA user_version').single.values.single, _versaoMaior);
    expect(db.select('SELECT nome FROM repertorios').map((l) => l['nome']), [
      'Siciliana',
    ]);
  }

  setUp(() async {
    pasta = Directory.systemTemp.createTempSync('banco_versao_maior');
    arquivo = File('${pasta.path}/icheckmate-teste.sqlite');
    await criarBancoMaior();
  });
  tearDown(() => pasta.deleteSync(recursive: true));

  test('abrir lança BancoDeVersaoMaior e o arquivo não muda', () async {
    final banco = BancoDoApp(NativeDatabase(arquivo));
    Object? erro;
    try {
      await banco.select(banco.repertorios).get();
    } catch (e) {
      erro = e;
    }
    await banco.close();

    expect(erro, isA<BancoDeVersaoMaior>());
    final maior = erro! as BancoDeVersaoMaior;
    expect(
      (maior.doArquivo, maior.doApp),
      (_versaoMaior, BancoDoApp.versaoDoEsquema),
    );
    expect(ehBancoDeVersaoMaior(erro), isTrue);
    conferirArquivoIntacto();
  });

  test('no isolate, como no app: DriftRemoteException dentro de outra, e '
      'ehBancoDeVersaoMaior a reconhece', () async {
    final banco = BancoDoApp(NativeDatabase.createInBackground(arquivo));
    Object? erro;
    try {
      await banco.select(banco.repertorios).get();
    } catch (e) {
      erro = e;
    }
    await banco.close();

    expect(erro, isA<DriftRemoteException>());
    expect(
      (erro! as DriftRemoteException).remoteCause,
      isA<DriftRemoteException>(),
    );
    expect(ehBancoDeVersaoMaior(erro), isTrue);
    expect(erroOriginal(erro), isA<BancoDeVersaoMaior>());
    expect(
      mensagemTecnica(erro),
      'BancoDeVersaoMaior: banco na versão $_versaoMaior, app na versão '
      '${BancoDoApp.versaoDoEsquema}',
    );
    conferirArquivoIntacto();
  });

  test('outro erro não é banco de versão maior', () {
    expect(ehBancoDeVersaoMaior(StateError('banco corrompido')), isFalse);
  });
}
