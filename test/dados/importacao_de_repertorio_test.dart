// A gravação da importação (P01b): uma transação só, 4 comandos ao banco,
// lida de volta igual ao PgnLido; uma falha no meio não deixa nada.
import 'dart:io' as io;

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/importacao_de_repertorio.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';
import 'package:icheckmate/dominio/repertorio.dart';

PgnLido _amostra(String nome) =>
    lerPgnDosBytes(io.File('test/amostras/chess_prep/$nome').readAsBytesSync());

/// Conta as chamadas ao banco (um lote conta uma).
class _Contador extends QueryInterceptor {
  int comandos = 0;
  int transacoes = 0;

  @override
  TransactionExecutor beginTransaction(QueryExecutor parent) {
    transacoes++;
    return super.beginTransaction(parent);
  }

  @override
  Future<int> runInsert(QueryExecutor e, String sql, List<Object?> args) {
    comandos++;
    return super.runInsert(e, sql, args);
  }

  @override
  Future<void> runBatched(QueryExecutor e, BatchedStatements lote) {
    comandos++;
    return super.runBatched(e, lote);
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor e,
    String sql,
    List<Object?> args,
  ) {
    comandos++;
    return super.runSelect(e, sql, args);
  }
}

void main() {
  late BancoDoApp banco;
  late _Contador contador;
  setUp(() async {
    contador = _Contador();
    banco = BancoDoApp(NativeDatabase.memory().interceptWith(contador));
    // Abre o banco antes, para contar só a importação.
    await banco.customSelect('SELECT 1').get();
    contador
      ..comandos = 0
      ..transacoes = 0;
  });
  tearDown(() => banco.close());

  Future<int> importar(PgnLido lido, {String nome = ' Italiana '}) =>
      ImportacaoDeRepertorio(banco).importar(
        lido,
        nome: nome,
        descricao: ' Do Chess Prep\n',
        cor: CorDoRepertorio.brancas,
      );

  test('a Italiana com comentários volta igual ao arquivo, numa transação e '
      '4 comandos', () async {
    final lido = _amostra('amostra-italiana-brancas-comentarios.pgn');
    final id = await importar(lido);
    expect((contador.transacoes, contador.comandos), (1, 4));

    final r = (await RepositorioDeRepertorios(
      banco,
    ).observarAtivos().first).single;
    expect(
      (r.id, r.nome, r.descricao, r.cor),
      (id, 'Italiana', 'Do Chess Prep', CorDoRepertorio.brancas),
    );
    final arvore = await RepositorioDaArvore(banco).observarArvore(id).first;
    expect(arvore.totalDePosicoes, 88);
    expect(arvore.lances.where((l) => l.comentario != null), hasLength(3));
    expect(
      [
        for (final l in arvore.lances)
          (
            arvore.posicaoPorId(l.dePosicaoId)!.chave,
            arvore.posicaoPorId(l.paraPosicaoId)!.chave,
            l.uci,
            l.san,
            l.ordem,
            l.comentario,
          ),
      ],
      [
        for (final l in lido.lances)
          (
            l.chaveDeOrigem,
            l.chaveDeDestino,
            l.uci,
            l.san,
            l.ordem,
            l.comentario,
          ),
      ],
    );
    final resumo = (await RepositorioDaArvore(banco)
        .observarResumos()
        .first)[id]!;
    expect(resumo.totalDePosicoes, 88);
  });

  test('o mesmo arquivo duas vezes: dois repertórios, com transposição e '
      'tudo', () async {
    final lido = _amostra('amostra-albin-pretas.pgn');
    final ids = [
      await importar(lido, nome: 'Albin'),
      await importar(lido, nome: 'Albin'),
    ];
    final resumos = await RepositorioDaArvore(banco).observarResumos().first;
    expect(resumos.keys, unorderedEquals(ids));
    expect([for (final r in resumos.values) r.totalDePosicoes], [49, 49]);
  });

  test('o comentário passa pela mesma limpeza do digitado', () async {
    final id = await importar(lerPgn('1. e4 {a { b\r\n} *'));
    final arvore = await RepositorioDaArvore(banco).observarArvore(id).first;
    expect(arvore.lances.single.comentario, 'a ( b');
  });

  test('falha no meio dos lances: nem repertório, nem posição, nem lance; '
      'depois, a importação funciona', () async {
    await banco.customStatement(
      'CREATE TRIGGER recusa BEFORE INSERT ON lances '
      'WHEN (SELECT count(*) FROM lances) = 40 '
      "BEGIN SELECT RAISE(ABORT, 'recusado'); END",
    );
    final lido = _amostra('amostra-italiana-brancas.pgn');
    await expectLater(importar(lido), throwsA(anything));
    expect(await banco.select(banco.repertorios).get(), isEmpty);
    expect(await banco.select(banco.posicoes).get(), isEmpty);
    expect(await banco.select(banco.lances).get(), isEmpty);

    await banco.customStatement('DROP TRIGGER recusa');
    await importar(lido);
    expect(await banco.select(banco.lances).get(), hasLength(88));
  });
}
