// As gravações da montagem com ajuda (R09b): cada uma inteira ou nada, com a
// falha forçada no meio.
import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/gravacao_da_montagem.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import '../apoio/arvore_de_teste.dart';

/// Os lances da linha (SAN), da inicial, a partir do [desde].
List<LanceDaMontagem> _lances(String linha, {int desde = 0}) {
  final lances = <LanceDaMontagem>[];
  for (final san in linha.split(' ')) {
    final origem = lances.lastOrNull?.destino ?? chaveInicial;
    lances.add(lanceDaMontagem(origem, posicaoDaChave(origem).parseSan(san)!)!);
  }
  return lances.sublist(desde);
}

void main() {
  late BancoDoApp banco;
  late GravacaoDaMontagem gravacao;
  late RepositorioDaArvore arvores;

  setUp(() {
    banco = BancoDoApp(NativeDatabase.memory());
    gravacao = GravacaoDaMontagem(banco);
    arvores = RepositorioDaArvore(banco);
  });
  tearDown(() => banco.close());

  Future<List<Repertorio>> ativos() =>
      RepositorioDeRepertorios(banco).observarAtivos().first;
  Future<int> linhasEm(String tabela) async =>
      (await banco
              .customSelect('SELECT COUNT(*) AS n FROM $tabela')
              .getSingle())
          .read<int>('n');
  Future<RepertorioEmMontagem> comecar(String linha) => gravacao.comecar(
    nome: 'Caro-Kann Defense',
    cor: CorDoRepertorio.pretas,
    lances: _lances(linha),
  );

  /// O banco recusa este lance.
  Future<void> recusar(String san) => banco.customStatement(
    'CREATE TRIGGER recusa BEFORE INSERT ON lances '
    "WHEN NEW.san = '$san' BEGIN SELECT RAISE(ABORT, 'recusado'); END",
  );

  group('o 1º lance guardado', () {
    test(
      'cria o repertório com a cor, a linha da abertura e o lance',
      () async {
        final r = await comecar('e4 c6 d4 d5');
        final repertorio = (await ativos()).single;
        expect(repertorio.id, r.id);
        expect(repertorio.nome, 'Caro-Kann Defense');
        expect(repertorio.cor, CorDoRepertorio.pretas);
        expect(repertorio.descricao, '');
        expect(r.arvore.totalDePosicoes, 4);
        expect((await arvores.lerArvore(r.id)).igualA(r.arvore), isTrue);
      },
    );

    test('falha no último lance: nem o repertório fica', () async {
      await recusar('d5');
      await expectLater(comecar('e4 c6 d4 d5'), throwsA(anything));
      expect(await ativos(), isEmpty);
      for (final tabela in ['repertorios', 'posicoes', 'lances']) {
        expect(await linhasEm(tabela), 0, reason: tabela);
      }
    });

    test('nome repetido: cria outro', () async {
      final um = await comecar('e4 c6 d4 d5');
      final outro = await comecar('e4 c6 Nf3 d5');
      expect(outro.id, isNot(um.id));
      expect(await ativos(), hasLength(2));
    });
  });

  group('o caminho até a resposta', () {
    test('grava os que faltam; o que já existe só passa', () async {
      final r = await comecar('e4 c6 d4 d5');
      final depois = await gravacao.guardar(
        r.id,
        _lances('e4 c6 d4 d5 e5 Bf5', desde: 2),
      );
      expect(depois.id, r.id);
      expect(depois.arvore.totalDePosicoes, 6);
    });

    test('falha no meio: nada fica', () async {
      final r = await comecar('e4 c6 d4 d5');
      await recusar('Bf5');
      await expectLater(
        gravacao.guardar(r.id, _lances('e4 c6 d4 d5 e5 Bf5', desde: 4)),
        throwsA(anything),
      );
      expect((await arvores.lerArvore(r.id)).igualA(r.arvore), isTrue);
    });

    test('lance que repete ou ilegal lança, e os de antes dele não '
        'ficam', () async {
      final r = await comecar('e4 c6 Nf3 Nf6');
      final volta = _lances('e4 c6 Nf3 Nf6 Ng1 Ng8', desde: 4);
      await expectLater(gravacao.guardar(r.id, volta), throwsStateError);
      expect((await arvores.lerArvore(r.id)).igualA(r.arvore), isTrue);
      final ilegal = [
        volta.first,
        (
          origem: volta.first.destino,
          uci: 'a8a1',
          san: 'Ra1',
          destino: chaveInicial,
        ),
      ];
      await expectLater(gravacao.guardar(r.id, ilegal), throwsStateError);
      expect((await arvores.lerArvore(r.id)).igualA(r.arvore), isTrue);
    });
  });

  group('a troca', () {
    test('grava o novo e apaga o ramo do antigo', () async {
      final r = await comecar('e4 c6 d4 d5 e5 Bf5 Nf3 e6');
      final e5 = chaveDepoisDe('e4 c6 d4 d5 e5');
      final depois = await gravacao.trocar(
        r.id,
        _lances('e4 c6 d4 d5 e5 c5', desde: 5),
        antigo: r.arvore.lanceGuardado(e5, 'c8f5')!.id,
      );
      expect(depois.arvore.guardadosEm(e5).map((l) => l.san), ['c5']);
      expect(depois.arvore.totalDePosicoes, 6);
      expect((await arvores.lerArvore(r.id)).igualA(depois.arvore), isTrue);
    });

    test('a continuação que serve aos dois fica', () async {
      final r = await comecar('e4 c6 d4 d5 e5 Bf5 Nf3 h6 Be2 Nd7');
      final depois = await gravacao.trocar(
        r.id,
        // Os lances que a troca leva junto: a transposição do 4… Bf5.
        _lances('e4 c6 d4 d5 e5 h6 Nf3 Bf5', desde: 5),
        antigo: r.arvore
            .lanceGuardado(chaveDepoisDe('e4 c6 d4 d5 e5'), 'c8f5')!
            .id,
      );
      expect(
        depois.arvore
            .guardadosEm(chaveDepoisDe('e4 c6 d4 d5 e5 h6 Nf3 Bf5 Be2'))
            .map((l) => l.san),
        ['Nd7'],
      );
    });

    test('falha ao apagar: o novo também não fica', () async {
      final r = await comecar('e4 c6 d4 d5 e5 Bf5');
      final antigo = r.arvore
          .lanceGuardado(chaveDepoisDe('e4 c6 d4 d5 e5'), 'c8f5')!
          .id;
      await banco.customStatement(
        'CREATE TRIGGER recusa BEFORE DELETE ON lances '
        "BEGIN SELECT RAISE(ABORT, 'recusado'); END",
      );
      await expectLater(
        gravacao.trocar(
          r.id,
          _lances('e4 c6 d4 d5 e5 c5', desde: 5),
          antigo: antigo,
        ),
        throwsA(anything),
      );
      expect((await arvores.lerArvore(r.id)).igualA(r.arvore), isTrue);
    });

    test('falha ao gravar o novo: o antigo fica', () async {
      final r = await comecar('e4 c6 d4 d5 e5 Bf5');
      await recusar('c5');
      await expectLater(
        gravacao.trocar(
          r.id,
          _lances('e4 c6 d4 d5 e5 c5', desde: 5),
          antigo: r.arvore
              .lanceGuardado(chaveDepoisDe('e4 c6 d4 d5 e5'), 'c8f5')!
              .id,
        ),
        throwsA(anything),
      );
      expect((await arvores.lerArvore(r.id)).igualA(r.arvore), isTrue);
    });
  });

  test('na lixeira: lança e nada muda', () async {
    final r = await comecar('e4 c6 d4 d5');
    await RepositorioDeRepertorios(banco).moverParaALixeira(r.id);
    await expectLater(
      gravacao.guardar(r.id, _lances('e4 c6 Nf3 d5', desde: 2)),
      throwsStateError,
    );
    expect(
      await banco
          .customSelect(
            'SELECT COUNT(*) AS n FROM lances WHERE repertorio_id = ?',
            variables: [Variable.withInt(r.id)],
          )
          .getSingle()
          .then((l) => l.read<int>('n')),
      4,
    );
  });
}
