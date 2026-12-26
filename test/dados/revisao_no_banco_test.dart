// A Revisão do dia lida do banco (T07): os históricos dos cenários do emulador,
// o dia de cada resposta, a conta do cartão igual à da folha e o custo.
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/revisao_do_dia.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino.dart';

import '../apoio/arvore_de_teste.dart';
import '../apoio/caro_kann_do_treino.dart';
import '../apoio/treinos_de_teste.dart';

const _caroKann = [
  'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ exf6 c3 Bd6',
  'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ gxf6 Nf3 Bf5',
];

void main() {
  final hoje = DateTime(2026, 12, 26, 9);
  late BancoDoApp banco;
  late RepositorioDaArvore arvores;
  late RepositorioDeTreinos treinos;
  late DateTime relogio;

  setUp(() {
    banco = BancoDoApp(NativeDatabase.memory());
    arvores = RepositorioDaArvore(banco);
    relogio = hoje;
    treinos = RepositorioDeTreinos(banco, agora: () => relogio);
  });
  tearDown(() => banco.close());

  Future<(int, ArvoreDoRepertorio)> criar(
    CorDoRepertorio cor,
    List<String> linhas,
  ) async {
    final id = await RepositorioDeRepertorios(banco)
        .criar(nome: 'Teste', descricao: '', cor: cor);
    for (final linha in linhas) {
      await gravarLinha(arvores, id, linha);
    }
    return (id, await arvores.observarArvore(id).first);
  }

  /// Os SAN da revisão, na ordem de gravação.
  Future<String> revisao(int id) async {
    final arvore = await arvores.observarArvore(id).first;
    final ids = (await treinos.lerSituacao(id)).naRevisao(relogio);
    return [
      for (final l in arvore.lances)
        if (ids.contains(l.id)) l.san,
    ].join(' ');
  }

  /// Na revisão, os próximos e em quantos dias, pelo cartão; confere que a
  /// folha dá o mesmo.
  Future<(int, int, int)> cartao(int id) async {
    final doCartao = (await treinos.lerResumos())[id]!.prazos;
    final situacao = await treinos.lerSituacao(id);
    expect(doCartao, situacao.prazosJuntos);
    final arvore = await arvores.observarArvore(id).first;
    final repertorio = (await RepositorioDeRepertorios(
      banco,
    ).observarAtivos().first).singleWhere((r) => r.id == id);
    final sessao = SessaoDeTreino(
      arvore,
      repertorio.cor,
      alvos: situacao.naRevisao(relogio),
    );
    final r = RevisaoDoDia.de([doCartao], relogio);
    expect(sessao.total, r.lances);
    expect(sessao.idsPendentes, situacao.naRevisao(relogio));
    return (r.lances, r.voltam, r.emDias);
  }

  DateTime ha(int dias, [int hora = 21]) => DateTime(2026, 12, 26 - dias, hora);

  test('os históricos dos cenários: 8, 4 e 6 na revisão', () async {
    final (defesas, a) = await criar(CorDoRepertorio.pretas, defesasContraE4);
    await gravarHistoricoDasDefesas(banco, defesas, a, hoje);
    relogio = ha(1);
    final (ruy, b) = await criar(CorDoRepertorio.brancas, [
      'e4 e5 Nf3 Nc6 Bb5 a6 Ba4',
    ]);
    await jogarEGravar(treinos, ruy, b, CorDoRepertorio.brancas);
    final (caro, c) = await criar(CorDoRepertorio.pretas, _caroKann);
    relogio = ha(2, 22);
    await gravarTreino(
      treinos,
      caro,
      c,
      'c6 d5 dxe4 Nf6 exf6 Bd6 gxf6 Bf5',
      errados: {'Nf6': 'Bf5', 'Bd6': 'Be7'},
      comDica: {'exf6'},
    );
    relogio = ha(1);
    await gravarTreino(
      treinos,
      caro,
      c,
      'exf6 Bd6 gxf6 Bf5',
      errados: {'Bd6': 'Be7'},
      comeco: linhaAte(c, 'Nxf6+'),
    );

    relogio = hoje;
    expect(await cartao(defesas), (8, 13, 2));
    expect((await revisao(defesas)).split(' ').toSet(), {
      ...['cxd4', 'Bf5', 'Nd7', 'c6', 'd5', 'e6', 'Ne7', 'h6'],
    });
    final situacao = await treinos.lerSituacao(defesas);
    expect(situacao.aRever, hasLength(3));
    final novos = SessaoDeTreino(
      a,
      CorDoRepertorio.pretas,
      alvos: situacao.novos(a),
    );
    expect(novos.total, 5);
    expect(await cartao(ruy), (4, 0, 0));
    expect(await cartao(caro), (6, 2, 2));
    // Um dia depois, aos 13 ainda falta um.
    relogio = ha(-1);
    expect(await cartao(defesas), (8, 13, 1));
  });

  test('a repetição vale; o dia de um treino que passa da meia-noite é o da '
      'última resposta', () async {
    final (id, a) = await criar(CorDoRepertorio.pretas, _caroKann);
    relogio = DateTime(2026, 12, 25, 23, 50);
    final gravador = treinos.comecar(
      id,
      tipo: TipoDeTreino.repertorioInteiro,
      comeco: linhaAte(a, 'e4').voltar(),
      rotulo: null,
    );
    for (final (san, resultado) in [
      ('c6', ResultadoDoLance.certo),
      ('d5', ResultadoDoLance.errado),
      ('dxe4', ResultadoDoLance.comDica),
      ('Nf6', ResultadoDoLance.resposta),
    ]) {
      await gravador.responder(
        resposta(a, san, resultado),
        linhas: 1,
        pedidos: 4,
      );
      relogio = relogio.add(const Duration(minutes: 5));
    }
    relogio = hoje;
    expect(await revisao(id), 'd5 dxe4 Nf6', reason: 'o c6 volta em 27/12');
    expect(await cartao(id), (3, 1, 1));
    await gravarTreino(treinos, id, a, 'd5 dxe4', repeticao: true);
    expect(await revisao(id), 'Nf6');
    expect(await cartao(id), (1, 3, 1));
  });

  test('lance apagado sai da conta; o DESFAZER o devolve com o prazo, e '
      'gravado de novo à mão ele é novo', () async {
    final (id, a) = await criar(CorDoRepertorio.pretas, _caroKann);
    relogio = ha(1);
    await gravarTreino(treinos, id, a, 'c6 d5 dxe4 Nf6 exf6 Bd6 gxf6 Bf5');
    relogio = hoje;
    expect((await cartao(id)).$1, 8);
    final exf6 = resposta(a, 'exf6').lance.id;
    final ramo = await arvores.apagarRamo(exf6);
    expect((await cartao(id)).$1, 6);
    await arvores.restaurarRamo(ramo);
    expect((await cartao(id)).$1, 8);
    await arvores.apagarRamo(exf6);
    await gravarLinha(arvores, id, _caroKann.first);
    expect((await cartao(id)).$1, 6);
  });

  test('o mesmo resumo visto de hoje, de amanhã e com o relógio '
      'adiantado', () async {
    final (id, a) = await criar(CorDoRepertorio.pretas, _caroKann);
    await gravarTreino(treinos, id, a, 'c6 d5', errados: {'d5': 'e5'});
    relogio = DateTime(2027, 6);
    await gravarTreino(treinos, id, a, 'dxe4 Nf6 c6');
    final prazos = (await treinos.lerResumos())[id]!.prazos;
    (int, int, int) visto(DateTime agora) {
      final r = RevisaoDoDia.de([prazos], agora);
      return (r.lances, r.voltam, r.emDias);
    }

    expect(visto(hoje), (4, 0, 0), reason: 'os 3 de junho e o d5');
    expect(visto(DateTime(2027, 6)), (1, 2, 1), reason: 'o c6 subiu');
    expect(visto(DateTime(2027, 6, 2)), (3, 1, 2));
    // Acertado hoje, o lance sai da revisão até amanhã.
    relogio = hoje;
    await gravarTreino(treinos, id, a, 'dxe4');
    expect(await cartao(id), (3, 1, 1));
    relogio = ha(-1);
    expect(await cartao(id), (4, 0, 0));
  });

  test('20.000 respostas: as duas leituras em menos de 2 s', () async {
    final (id, a) = await criar(CorDoRepertorio.pretas, defesasContraE4);
    final ids = SessaoDeTreino(a, CorDoRepertorio.pretas).idsPendentes.toList();
    await banco.batch((b) {
      for (var t = 0; t < 1000; t++) {
        final quando = DateTime(2024, 1, 1 + t, 9);
        b.insert(
          banco.treinos,
          TreinosCompanion.insert(
            id: Value(t + 1),
            repertorioId: id,
            tipo: TipoDeTreino.repertorioInteiro,
            comeco: '',
            primeiraRespostaEm: quando,
            ultimaRespostaEm: quando,
            pedidos: 20,
            linhas: 1,
            certos: 20,
            errados: 0,
            comDica: 0,
            viuAResposta: 0,
          ),
        );
        for (var i = 0; i < 20; i++) {
          b.insert(
            banco.respostas,
            RespostasCompanion.insert(
              treinoId: t + 1,
              lanceId: ids[(t + i) % ids.length],
              resultado: ResultadoDoLance.certo,
            ),
          );
        }
      }
    });
    // Na sessão do Code, uns 60 ms: a folga é para a máquina do Actions. Uma
    // consulta por resposta, ou sem os índices, passaria dela.
    final relogioDoTeste = Stopwatch()..start();
    final situacao = await treinos.lerSituacao(id);
    final resumo = (await treinos.lerResumos())[id]!;
    expect(relogioDoTeste.elapsed, lessThan(const Duration(seconds: 2)));
    expect(situacao.prazos, hasLength(26));
    expect(resumo.prazos, situacao.prazosJuntos);
  });
}
