// Adicionar um repertório pronto (R05), com o banco em memória e os assets do
// disco: o que foi gravado é o que foi lido, e uma falha não grava nada.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/cursos_prontos.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/importacao_de_repertorio.dart';
import 'package:icheckmate/dados/mensagem_tecnica.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/curso_pronto.dart';
import 'package:icheckmate/dominio/esperas_do_rei.dart';

/// Os arquivos do disco, no meio de um buffer maior: quem usa o buffer sem os
/// limites lê lixo.
class _DoDisco extends AssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = File(key).readAsBytesSync();
    final maior = Uint8List(bytes.length + 16)
      ..fillRange(0, bytes.length + 16, 0xFF)
      ..setAll(8, bytes);
    return ByteData.sublistView(maior, 8, 8 + bytes.length);
  }

  @override
  Future<T> loadStructuredData<T>(
    String key,
    Future<T> Function(String value) parser,
  ) => throw UnimplementedError();
}

ArquivoLido _semPlanos(Uint8List bytes) =>
    lerPgnComPlanos(bytes, trocar: (_, _) => null);

ArquivoLido _comFalha(Uint8List bytes) =>
    lerPgnComPlanos(bytes, trocar: (_, _) => throw StateError('conversão'));

void main() {
  late BancoDoApp banco;
  late CursoPronto caro;
  setUp(() async {
    banco = BancoDoApp(NativeDatabase.memory());
    final cursos = await carregarCatalogo(_DoDisco());
    caro = cursos.singleWhere((c) => c.id == 'caro-kann');
  });
  tearDown(() => banco.close());

  Future<int> adicionar({
    ArquivoLido Function(Uint8List) ler = lerPgnComPlanos,
  }) => adicionarCurso(
    caro,
    origem: _DoDisco(),
    importacao: ImportacaoDeRepertorio(banco),
    descricao: 'Do OpenRep',
    ler: ler,
  );

  test('gravado = lido: posições, lances, esperas e comentários, com o nome e '
      'a cor do catálogo', () async {
    final id = await adicionar();
    final r = (await RepositorioDeRepertorios(
      banco,
    ).observarAtivos().first).single;
    expect((r.id, r.nome, r.cor), (id, 'Caro-Kann Defense', caro.cor));
    expect(r.descricao, 'Do OpenRep');
    expect(repertorioDoCurso(caro, [r]), same(r));

    final lido = lerPgnComPlanos(
      File('assets/repertorios/caro-kann.pgn').readAsBytesSync(),
    ).comPlanos[caro.cor]!.lido;
    final arvore = await RepositorioDaArvore(banco).observarArvore(id).first;
    expect(arvore.totalDePosicoes, caro.posicoes);
    String chave(int id) => arvore.posicaoPorId(id)!.chave;
    expect(
      {
        for (final l in arvore.lances)
          (chave(l.dePosicaoId), l.uci, l.san, chave(l.paraPosicaoId), l.ordem):
              l.comentario,
      },
      {
        for (final l in lido.lances)
          (l.chaveDeOrigem, l.uci, l.san, l.chaveDeDestino, l.ordem):
              l.comentario,
      },
    );
    expect(arvore.lances.where((l) => l.ehEspera), isNotEmpty);
  });

  test(
    'sem os planos, ou com a troca que falha, é erro e nada é gravado',
    () async {
      Object? erro;
      try {
        await adicionar(ler: _semPlanos);
      } on StateError catch (e) {
        erro = e;
      }
      expect(mensagemTecnica(erro!), 'StateError: curso caro-kann sem planos');
      await expectLater(
        adicionar(ler: _comFalha),
        throwsA(
          isA<StateError>().having((e) => e.message, 'message', 'conversão'),
        ),
      );
      expect(await banco.select(banco.repertorios).get(), isEmpty);
      expect(await banco.select(banco.posicoes).get(), isEmpty);
    },
  );
}
