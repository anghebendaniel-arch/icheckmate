// Regras da árvore do repertório (R02a), sem banco: um montador grava os
// lances na memória como o repositório grava no banco.
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';

/// Grava na memória o que o repositório gravaria: raiz com o 1º lance,
/// destino novo só se ainda não existe, ordem = maior + 1.
class Montador {
  final posicoes = <PosicaoDaArvore>[];
  final lances = <LanceDaArvore>[];
  var _proximoId = 1;

  ArvoreDoRepertorio get arvore => ArvoreDoRepertorio(posicoes, lances);

  PosicaoDaArvore _posicao(String chave) {
    final guardada = arvore.posicaoDaChaveGuardada(chave);
    if (guardada != null) return guardada;
    final nova = PosicaoDaArvore(id: _proximoId++, chave: chave);
    posicoes.add(nova);
    return nova;
  }

  Jogada gravar(String deChave, Move lance) {
    final jogada = arvore.oQueAconteceAoJogar(deChave, lance);
    if (jogada.tipo != TipoDeJogada.novo) return jogada;
    final de = _posicao(deChave);
    final para = _posicao(jogada.chaveDeDestino!);
    final ordens = lances
        .where((l) => l.dePosicaoId == de.id)
        .map((l) => l.ordem);
    lances.add(
      LanceDaArvore(
        id: _proximoId++,
        dePosicaoId: de.id,
        paraPosicaoId: para.id,
        uci: jogada.uci!,
        san: jogada.san!,
        ordem: ordens.fold(0, (a, b) => a > b ? a : b) + 1,
      ),
    );
    return jogada;
  }

  /// Grava os lances em SAN a partir da inicial; devolve a chave final.
  String linha(String sans) {
    var chave = chaveInicial;
    for (final san in sans.split(' ')) {
      final lance = posicaoDaChave(chave).parseSan(san);
      expect(lance, isNotNull, reason: 'lance $san');
      final jogada = gravar(chave, lance!);
      expect(jogada.tipo, isIn([TipoDeJogada.novo, TipoDeJogada.jaExiste]));
      chave = jogada.chaveDeDestino!;
    }
    return chave;
  }

  PosicaoDaArvore no(String chave) => arvore.posicaoDaChaveGuardada(chave)!;

  LanceDaArvore lance(String san, {required String de}) =>
      arvore.lancesDe(no(de)).singleWhere((l) => l.san == san);
}

String chaveDe(String sans) {
  var posicao = posicaoDaChave(chaveInicial);
  for (final san in sans.split(' ')) {
    posicao = posicao.play(posicao.parseSan(san)!);
  }
  return posicao.fen.split(' ').take(4).join(' ');
}

List<String> sans(List<LanceDaArvore>? caminho) =>
    caminho!.map((l) => l.san).toList();

void main() {
  late Montador m;
  setUp(() => m = Montador());

  test('sem lances: sem raiz, 0 posições e capa na posição inicial', () {
    final arvore = m.arvore;
    expect(arvore.raiz, isNull);
    expect(arvore.totalDePosicoes, 0);
    expect(arvore.capa(null), (chave: chaveInicial, ultimoLance: null));
    expect(arvore.capa(chaveDe('e4')), (
      chave: chaveInicial,
      ultimoLance: null,
    ));
  });

  test('a raiz nasce com o 1º lance; lances na ordem de gravação', () {
    m.linha('e4 e5');
    m.linha('d4');
    m.linha('c4');
    final raiz = m.arvore.raiz!;
    expect(raiz.chave, chaveInicial);
    expect(m.arvore.lancesDe(raiz).map((l) => (l.san, l.ordem)), [
      ('e4', 1),
      ('d4', 2),
      ('c4', 3),
    ]);
    expect(m.arvore.totalDePosicoes, 4);
    expect(m.arvore.posicoesDepois(raiz), 4);
    expect(m.arvore.posicoesDepois(m.no(chaveDe('e4 e5'))), 0);
  });

  test('lancesDe ordena pela ordem e, no empate, pelo id', () {
    const a = PosicaoDaArvore(id: 1, chave: 'a');
    const b = PosicaoDaArvore(id: 2, chave: 'b');
    final arvore = ArvoreDoRepertorio(
      [a, b],
      const [
        LanceDaArvore(
          id: 9,
          dePosicaoId: 1,
          paraPosicaoId: 2,
          uci: 'x',
          san: 'x',
          ordem: 2,
        ),
        LanceDaArvore(
          id: 7,
          dePosicaoId: 1,
          paraPosicaoId: 2,
          uci: 'y',
          san: 'y',
          ordem: 1,
        ),
        LanceDaArvore(
          id: 3,
          dePosicaoId: 1,
          paraPosicaoId: 2,
          uci: 'z',
          san: 'z',
          ordem: 2,
        ),
      ],
    );
    expect(arvore.lancesDe(a).map((l) => l.id), [7, 3, 9]);
    expect(arvore.lancesQueChegam(b).map((l) => l.id), [7, 3, 9]);
  });

  test('transposição: 1.e4 e5 2.Nf3 Nc6 e 1.Nf3 Nc6 2.e4 e5 são um nó só', () {
    final porE4 = m.linha('e4 e5 Nf3 Nc6');
    final porNf3 = m.linha('Nf3 Nc6 e4 e5');
    expect(porNf3, porE4);
    final no = m.no(porE4);
    expect(m.arvore.lancesQueChegam(no).map((l) => l.san), ['Nc6', 'e5']);
    // 4 posições de cada lado, o nó comum contado uma vez.
    expect(m.arvore.totalDePosicoes, 7);
    expect(m.arvore.posicoes, hasLength(8));
  });

  test('en passant: 1.e4 e5 2.Nf3 e 1.Nf3 e5 2.e4 chegam ao mesmo nó', () {
    final porE4 = m.linha('e4 e5 Nf3');
    final porNf3 = m.linha('Nf3 e5 e4');
    expect(porNf3, porE4, reason: '2.e4 por último não põe casa de en passant');
    expect(porE4.split(' ').last, '-');
    expect(m.arvore.totalDePosicoes, 5);
    // Quando a captura é legal, a casa entra na chave.
    expect(chaveDe('e4 Nf6 e5 d5').split(' ').last, 'd6');
  });

  test('caminho mais curto, no empate: o de menor ordem, lance a lance', () {
    final t = m.linha('e4 e5 Nf3 Nc6');
    m.linha('Nf3 Nc6 e4 e5');
    expect(sans(m.arvore.caminhoMaisCurto(m.no(t))), [
      'e4',
      'e5',
      'Nf3',
      'Nc6',
    ]);
  });

  group('caminho mais curto e outro caminho', () {
    // X = depois de 1.Nf3 Nf6, também por 1.Nh3 Nh6 2.Ng5 Ng4 3.Nf3 Nf6.
    late String x;
    setUp(() {
      x = m.linha('Nh3 Nh6 Ng5 Ng4 Nf3 Nf6');
      expect(m.linha('Nf3 Nf6'), x);
    });

    test('pelo menor número de lances, mesmo gravado depois', () {
      expect(sans(m.arvore.caminhoMaisCurto(m.no(x))), ['Nf3', 'Nf6']);
      expect(m.arvore.caminhoMaisCurto(m.arvore.raiz!), isEmpty);
    });

    test('outro caminho termina por outro lance; nulo com 1 lance só', () {
      final no = m.no(x);
      final curto = m.lance('Nf6', de: chaveDe('Nf3'));
      final longo = m.arvore.lancesQueChegam(no).singleWhere((l) => l != curto);
      expect(sans(m.arvore.outroCaminho(no, curto)), [
        'Nh3', 'Nh6', 'Ng5', 'Ng4', 'Nf3', 'Nf6', //
      ]);
      expect(sans(m.arvore.outroCaminho(no, longo)), ['Nf3', 'Nf6']);
      final unico = m.no(chaveDe('Nf3'));
      expect(
        m.arvore.outroCaminho(unico, m.arvore.lancesQueChegam(unico).single),
        isNull,
      );
    });
  });

  group('capa', () {
    test('automática: onde o repertório se divide (depois de 3.Bc4)', () {
      m.linha('e4 e5 Nf3 Nc6 Bc4 Bc5');
      m.linha('e4 e5 Nf3 Nc6 Bc4 Nf6');
      final capa = m.arvore.capa(null);
      expect(capa.chave, chaveDe('e4 e5 Nf3 Nc6 Bc4'));
      expect(capa.ultimoLance!.san, 'Bc4');
    });

    test('automática numa linha só: o fim da linha', () {
      m.linha('d4 d5 c4');
      expect(m.arvore.capa(null).chave, chaveDe('d4 d5 c4'));
    });

    test('automática com a raiz já dividida: a posição inicial', () {
      m.linha('e4');
      m.linha('d4');
      expect(m.arvore.capa(null), (chave: chaveInicial, ultimoLance: null));
    });

    test('escolhida: ela; escolhida que sumiu volta à automática', () {
      m.linha('e4 e5 Nf3 Nc6 Bc4 Bc5');
      m.linha('e4 e5 Nf3 Nc6 Bc4 Nf6');
      final escolhida = m.arvore.capa(chaveDe('e4 e5'));
      expect(escolhida.chave, chaveDe('e4 e5'));
      expect(escolhida.ultimoLance!.san, 'e5');
      final sumiu = m.arvore.capa(chaveDe('d4 d5'));
      expect(sumiu.chave, chaveDe('e4 e5 Nf3 Nc6 Bc4'));
    });
  });

  group('o que acontece ao jogar', () {
    Move uci(String texto) => Move.parse(texto)!;

    test('novo, já existe e ilegal', () {
      expect(m.gravar(chaveInicial, uci('e2e4')).tipo, TipoDeJogada.novo);
      final ja = m.arvore.oQueAconteceAoJogar(chaveInicial, uci('e2e4'));
      expect(ja.tipo, TipoDeJogada.jaExiste);
      expect(ja.lanceExistente!.san, 'e4');
      expect(
        m.arvore.oQueAconteceAoJogar(chaveInicial, uci('e2e5')).tipo,
        TipoDeJogada.ilegal,
      );
      expect(
        m.arvore.oQueAconteceAoJogar('isto não é FEN', uci('e2e4')).tipo,
        TipoDeJogada.ilegal,
      );
    });

    test('transposição para uma posição que já existe é lance novo', () {
      m.linha('e4 e5 Nf3');
      final jogada = m.arvore.oQueAconteceAoJogar(
        chaveDe('Nf3 e5'),
        uci('e2e4'),
      );
      expect(jogada.tipo, TipoDeJogada.novo);
      expect(jogada.chaveDeDestino, chaveDe('e4 e5 Nf3'));
    });

    test('repete: 1.Nf3 Nf6 2.Ng1 Ng8 volta à inicial', () {
      final antes = m.linha('Nf3 Nf6 Ng1');
      final jogada = m.gravar(antes, uci('f6g8'));
      expect(jogada.tipo, TipoDeJogada.repete);
      expect(m.arvore.lances, hasLength(3), reason: 'não grava');
    });

    test('repete por outro caminho: o círculo passa por uma transposição', () {
      // T = depois de 1.Nf3 Nf6 2.Nc3 Nc6, também por 1.Nc3 Nc6 2.Nf3 Nf6.
      m.linha('Nf3 Nf6 Nc3 Nc6');
      m.linha('Nc3 Nc6 Nf3 Nf6 Nb1');
      // 3...Nb8 levaria a 1.Nf3 Nf6, de onde já se chega aqui.
      final jogada = m.gravar(chaveDe('Nc3 Nc6 Nf3 Nf6 Nb1'), uci('c6b8'));
      expect(jogada.tipo, TipoDeJogada.repete);
      expect(jogada.chaveDeDestino, chaveDe('Nf3 Nf6'));
    });

    test('roque: e1h1 e e1g1 são o mesmo lance, gravado como e1g1', () {
      final antes = m.linha('e4 e5 Nf3 Nc6 Bc4 Bc5');
      final pelaTorre = m.gravar(antes, uci('e1h1'));
      expect(pelaTorre.tipo, TipoDeJogada.novo);
      expect(pelaTorre.uci, 'e1g1');
      expect(pelaTorre.san, 'O-O');
      expect(m.gravar(antes, uci('e1g1')).tipo, TipoDeJogada.jaExiste);
      expect(m.gravar(antes, uci('e1h1')).tipo, TipoDeJogada.jaExiste);
    });

    test('roque grande das pretas: e8c8', () {
      const antes = 'r3k3/8/8/8/8/8/8/4K3 b q -';
      final jogada = m.arvore.oQueAconteceAoJogar(antes, uci('e8a8'));
      expect(
        (jogada.tipo, jogada.uci, jogada.san),
        (TipoDeJogada.novo, 'e8c8', 'O-O-O'),
      );
    });

    test('promoção: uci com a peça e san com =Q', () {
      const antes = '4k3/P7/8/8/8/8/8/4K3 w - -';
      final jogada = m.arvore.oQueAconteceAoJogar(antes, uci('a7a8q'));
      expect(
        (jogada.tipo, jogada.uci, jogada.san),
        (TipoDeJogada.novo, 'a7a8q', 'a8=Q+'),
      );
    });

    test('promoção sem a peça: ilegal; com a peça: novo (R02c)', () {
      const antes = '8/P7/8/8/8/8/7k/K7 w - -';
      expect(
        m.arvore.oQueAconteceAoJogar(antes, uci('a7a8')).tipo,
        TipoDeJogada.ilegal,
      );
      final jogada = m.arvore.oQueAconteceAoJogar(antes, uci('a7a8q'));
      expect(
        (jogada.tipo, jogada.uci, jogada.san),
        (TipoDeJogada.novo, 'a7a8q', 'a8=Q'),
      );
    });
  });

  group('plano de apagar', () {
    test('posição compartilhada fica, com o que vem depois', () {
      final t = m.linha('e4 e5 Nf3 Nc6 Bc4');
      m.linha('Nf3 Nc6 e4 e5');
      final e4 = m.lance('e4', de: chaveInicial);
      final plano = m.arvore.planoDeApagar(e4);
      expect(plano.quantidadeDePosicoes, 3); // depois de e4, e5 e Nf3
      expect(plano.posicaoIds, {
        for (final s in ['e4', 'e4 e5', 'e4 e5 Nf3']) m.no(chaveDe(s)).id,
      });
      expect(
        plano.lanceIds,
        hasLength(4),
      ); // e4, e5, Nf3 e o Nc6 que chega ao nó comum
      expect(
        plano.posicaoIds,
        isNot(contains(m.no(chaveDe('e4 e5 Nf3 Nc6')).id)),
      );
      expect(plano.posicaoIds, isNot(contains(m.no(t).id)));
    });

    test('lance que chega a uma transposição: só ele sai', () {
      final no = m.linha('e4 e5 Nf3 Nc6');
      m.linha('Nf3 Nc6 e4 e5');
      final ultimo = m.lance('e5', de: chaveDe('Nf3 Nc6 e4'));
      final plano = m.arvore.planoDeApagar(ultimo);
      expect(plano.lanceIds, {ultimo.id});
      expect(plano.posicaoIds, isEmpty);
      expect(plano.quantidadeDePosicoes, 0);
      expect(m.no(no), isNotNull);
    });

    test('lance no fim da linha: sai ele e o destino', () {
      m.linha('d4 d5');
      final d5 = m.lance('d5', de: chaveDe('d4'));
      final plano = m.arvore.planoDeApagar(d5);
      expect(plano.quantidadeDePosicoes, 1);
      expect(plano.posicaoIds, {d5.paraPosicaoId});
    });

    test('a raiz sem lances também sai (volta a "nenhum lance ainda")', () {
      m.linha('e4 e5');
      final plano = m.arvore.planoDeApagar(m.lance('e4', de: chaveInicial));
      expect(plano.posicaoIds, hasLength(3));
      expect(plano.posicaoIds, contains(m.arvore.raiz!.id));
      expect(plano.lanceIds, hasLength(2));
      expect(plano.quantidadeDePosicoes, 2, reason: 'a inicial não conta');
    });

    test('com outro lance na raiz, ela fica', () {
      m.linha('e4');
      m.linha('d4');
      final plano = m.arvore.planoDeApagar(m.lance('e4', de: chaveInicial));
      expect(plano.posicaoIds, isNot(contains(m.arvore.raiz!.id)));
      expect(plano.quantidadeDePosicoes, 1);
    });
  });

  test('dados em círculo (fora das regras) não travam as buscas', () {
    final inicial = PosicaoDaArvore(id: 1, chave: chaveInicial);
    const b = PosicaoDaArvore(id: 2, chave: 'b');
    final arvore = ArvoreDoRepertorio(
      [inicial, b],
      const [
        LanceDaArvore(
          id: 1,
          dePosicaoId: 1,
          paraPosicaoId: 2,
          uci: 'x',
          san: 'x',
          ordem: 1,
        ),
        LanceDaArvore(
          id: 2,
          dePosicaoId: 2,
          paraPosicaoId: 1,
          uci: 'y',
          san: 'y',
          ordem: 1,
        ),
      ],
    );
    expect(arvore.totalDePosicoes, 1);
    expect(arvore.capa(null).chave, 'b');
    expect(sans(arvore.caminhoMaisCurto(b)), ['x']);
  });
}
