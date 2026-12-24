// O fim do treino (T01b, T15): porcentagem, título, números do treino em
// pausa, ordem da lista e "Repetir os N". A sessão em si: treino_test.dart.
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/rodada_do_treino.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino.dart';
import 'package:icheckmate/dominio/treino_feito.dart';

import '../apoio/arvore_do_pgn.dart';
import '../apoio/caro_kann_do_treino.dart';

NumerosDoFim _numeros(int certos, int errados, {int? total}) => NumerosDoFim(
  certos: certos,
  errados: errados,
  comDica: 0,
  viuAResposta: 0,
  total: total ?? certos + errados,
  linhas: 1,
);

/// Joga até a próxima pergunta.
void _ateAPergunta(RodadaDoTreino r) {
  while (true) {
    switch (r.sessao.vez) {
      case VezDoApp():
        r.sessao.jogarDoApp();
      case FimDaLinha():
        r.sessao.proximaLinha();
      case SuaVez() || FimDoTreino():
        return;
    }
  }
}

/// Responde [uci]; antes, a ajuda ou o erro pedidos.
void _responder(
  RodadaDoTreino r,
  String uci, {
  String? erro,
  bool dica = false,
  bool resposta = false,
}) {
  _ateAPergunta(r);
  if (dica) r.sessao.dica();
  if (resposta) r.sessao.verResposta();
  if (erro != null) {
    expect(r.responder(Move.parse(erro)!), isA<ForaDoRepertorio>());
  }
  expect(r.responder(Move.parse(uci)!), isA<LanceRespondido>());
}

RodadaDoTreino _rodada(
  ArvoreDoRepertorio arvore, [
  LinhaDoEstudo comeco = LinhaDoEstudo.inicial,
]) => RodadaDoTreino(
  SessaoDeTreino(arvore, CorDoRepertorio.pretas, comeco: comeco),
  tipo: comeco.naInicial
      ? TipoDeTreino.repertorioInteiro
      : TipoDeTreino.daquiParaAFrente,
);

void main() {
  final arvore = caroKannDoTreino();

  test('a porcentagem nunca arredonda para cima, e o título segue a faixa', () {
    (int, TituloDoFim) fim(int certos, int errados) {
      final n = _numeros(certos, errados);
      return (n.porcentagem, n.titulo);
    }

    expect(fim(5, 0), (100, TituloDoFim.perfeito));
    expect(fim(999, 1), (99, TituloDoFim.muitoBom));
    expect(fim(7, 1), (87, TituloDoFim.muitoBom));
    expect(fim(4, 1), (80, TituloDoFim.muitoBom));
    expect(fim(79, 21), (79, TituloDoFim.bomTreino));
    expect(fim(1, 1), (50, TituloDoFim.bomTreino));
    expect(fim(49, 51), (49, TituloDoFim.continueTreinando));
    expect(fim(0, 3), (0, TituloDoFim.continueTreinando));
  });

  test('em pausa: a pergunta aberta com erro não entra nos números', () {
    final r = _rodada(arvore);
    _responder(r, 'c7c6');
    _responder(r, 'd7d5', erro: 'e7e6');
    _ateAPergunta(r);
    r.responder(Move.parse('c8f5')!); // aberta, com erro
    expect(r.sessao.aRever, 2);
    final n = r.numeros;
    expect((n.certos, n.errados, n.respondidos), (1, 1, 2));
    expect((n.total, n.faltam, n.interrompido), (8, 6, true));
    expect((n.porcentagem, n.titulo), (50, TituloDoFim.emPausa));
    // Só certos, mas em pausa.
    expect(_numeros(3, 0, total: 9).titulo, TituloDoFim.emPausa);
  });

  /// Um de cada: Nf6 com a resposta, exf6 com dica, Bd6 e Bf5 errados.
  RodadaDoTreino treinado([LinhaDoEstudo comeco = LinhaDoEstudo.inicial]) {
    final r = _rodada(arvore, comeco);
    if (comeco.naInicial) {
      for (final uci in ['c7c6', 'd7d5', 'd5e4']) {
        _responder(r, uci);
      }
      _responder(r, 'g8f6', resposta: true);
    }
    _responder(r, 'e7f6', dica: true);
    _responder(r, 'f8d6', erro: 'f8e7');
    _responder(r, 'g7f6');
    _responder(r, 'c8f5', erro: 'c8g4');
    expect(r.sessao.vez, isA<FimDoTreino>());
    return r;
  }

  test('a lista: errados, com dica e resposta, cada grupo na ordem do treino; '
      'com o número, o lance errado e a linha da pergunta', () {
    final r = treinado();
    final itens = r.paraRever(arvore);
    expect(
      [for (final i in itens) (i.numerado, i.jogadoNoLugar)],
      [
        ('6… Bd6', '6… Be7'),
        ('6… Bf5', '6… Bg4'),
        ('5… exf6', null),
        ('4… Nf6', null),
      ],
    );
    expect(
      textoDoCaminho(itens[1].pergunta.lances),
      '1. e4 c6 2. d4 d5 3. Nc3 dxe4 4. Nxe4 Nf6 5. Nxf6+ gxf6 6. Nf3',
    );
    expect(itens[1].linha.lances.last.san, 'Bf5');
    final n = r.numeros;
    expect((n.certos, n.errados, n.comDica, n.viuAResposta), (4, 2, 1, 1));
    expect((n.linhas, n.total, n.interrompido), (2, 8, false));
  });

  test('lance que saiu da árvore sai da lista, e os números não mudam', () {
    final r = treinado();
    final menor = semOLance(arvore, 'Bf5');
    expect(
      [for (final i in r.paraRever(menor)) i.resposta.lance.san],
      ['Bd6', 'exf6', 'Nf6'],
    );
    expect(r.numeros.errados, 2);
    expect(r.repetir(menor)!.sessao.total, 3);
    expect(r.repetir(ArvoreDoRepertorio.vazia), isNull);
  });

  test('"Repetir os N": pede só os N, do mesmo começo, e lembra de onde '
      'saiu', () {
    final nxf6 = _rodada(arvore);
    for (final uci in ['c7c6', 'd7d5', 'd5e4', 'g8f6']) {
      _responder(nxf6, uci);
    }
    _ateAPergunta(nxf6);
    final comeco = nxf6.sessao.linha;
    expect(comeco.lances.last.san, 'Nxf6+');

    final r = treinado(comeco);
    final nova = r.repetir(arvore)!;
    expect(nova.anterior, r);
    expect(nova.comeco.lances, hasLength(9));
    expect(nova.sessao.total, 3);
    for (final uci in ['e7f6', 'f8d6', 'c8f5']) {
      _responder(nova, uci);
    }
    expect(nova.numeros.titulo, TituloDoFim.perfeito);
    expect(nova.paraRever(arvore), isEmpty);
    expect(nova.repetir(arvore), isNull);
  });

  test('do começo não se alcança mais nenhum: repete da posição inicial', () {
    final duasOrdens = arvoreDoPgn(
      lerPgn(
        '[Event "x"]\n\n1. e4 c6 2. Nc3 ( 2. d4 d5 3. Nc3 dxe4 ) 2... d5 '
        '3. d4 dxe4 *\n',
      ),
    );
    var comeco = LinhaDoEstudo.inicial;
    for (final san in ['e4', 'c6', 'Nc3', 'd5']) {
      comeco = comeco.com(
        comeco.lancesDaPosicao(duasOrdens).singleWhere((l) => l.san == san),
      );
    }
    final r = _rodada(duasOrdens, comeco);
    _responder(r, 'd5e4', erro: 'g8f6');
    expect(r.repetir(duasOrdens)!.comeco.lances, hasLength(4));

    // Sem o 3. d4 dessa ordem, só a outra chega ao 3… dxe4.
    final nova = r.repetir(
      ArvoreDoRepertorio(
        [...duasOrdens.posicoes],
        [
          for (final l in duasOrdens.lances)
            if (l.id != r.paraRever(duasOrdens).single.pergunta.lances.last.id)
              l,
        ],
      ),
    )!;
    expect(nova.comeco.naInicial, isTrue);
    _ateAPergunta(nova);
    expect(
      textoDoCaminho(nova.sessao.linha.lances),
      '1. e4 c6 2. d4 d5 3. Nc3',
    );
  });

  group('"Continuar" (T16)', () {
    final defesas = defesasDoTreino();

    /// Responde sempre o 1º que falta, até o fim ou até [lances] respostas;
    /// erra os de [erros] (o SAN).
    void responderTudo(
      RodadaDoTreino r, {
      int? lances,
      Set<String> erros = const {},
    }) {
      while (true) {
        _ateAPergunta(r);
        if (r.sessao.vez is FimDoTreino) return;
        if (r.sessao.respostas.length == lances) return;
        final lance = r.sessao.linha
            .lancesDaPosicao(r.sessao.arvore)
            .firstWhere(
              (l) => r.sessao.respostas.every((x) => x.lance.id != l.id),
            );
        if (erros.contains(lance.san)) {
          expect(r.responder(Move.parse('h7h6')!), isA<ForaDoRepertorio>());
        }
        expect(r.responder(Move.parse(lance.uci)!), isA<LanceRespondido>());
      }
    }

    RodadaDoTreino comTamanho(int? tamanho) => RodadaDoTreino(
      SessaoDeTreino(defesas, CorDoRepertorio.pretas, tamanho: tamanho),
      tipo: TipoDeTreino.repertorioInteiro,
    );

    test('depois do tamanho: outro treino do mesmo tipo, só com os que '
        'faltaram, que lembra de que fim saiu', () {
      final r = comTamanho(20);
      responderTudo(r);
      expect(r.numeros.titulo, TituloDoFim.perfeito, reason: 'não é pausa');
      final (:treino, :faltam, :outroTreino) = r.paraContinuar(defesas)!;
      expect((treino, faltam, outroTreino), (r, 5, true));
      final nova = r.outroTreino(defesas, saiuDe: r, tamanho: 20)!;
      expect(nova.tipo, TipoDeTreino.repertorioInteiro);
      expect(nova.anterior, r);
      expect(nova.sessao.total, 5);
      // Sem nada para depois, sem "Continuar".
      final inteiro = comTamanho(50);
      responderTudo(inteiro);
      expect(inteiro.paraContinuar(defesas), isNull);
      expect(inteiro.outroTreino(defesas, saiuDe: inteiro), isNull);
    });

    test('só contam os que ainda se alcançam na árvore de agora', () {
      final r = comTamanho(20);
      responderTudo(r);
      expect(r.paraContinuar(semOLance(defesas, 'Nfd7'))!.faltam, 4);
      // Sem o 1… e6, o resto da Francesa fica solto.
      final semFrancesa = ArvoreDoRepertorio(
        [...defesas.posicoes],
        [
          for (final l in defesas.lances)
            if (l.uci != 'e7e6' ||
                l.dePosicaoId != defesas.lances.first.paraPosicaoId)
              l,
        ],
      );
      expect(semFrancesa.lances, hasLength(defesas.lances.length - 1));
      expect(r.paraContinuar(semFrancesa), isNull);
      expect(r.outroTreino(semFrancesa, saiuDe: r), isNull);
    });

    test('no fim completo de uma repetição, também de outra repetição: o do '
        '1º treino que não é repetição', () {
      final r = comTamanho(20);
      responderTudo(r, erros: {'Nc6', 'Bc5'});
      final repeticao = r.repetir(defesas)!;
      _responder(repeticao, 'b8c6', erro: 'h7h6');
      expect(repeticao.paraContinuar(defesas)!.treino, repeticao);
      expect(repeticao.paraContinuar(defesas)!.outroTreino, isFalse);
      _responder(repeticao, 'f8c5');
      final segunda = repeticao.repetir(defesas)!;
      _responder(segunda, 'b8c6');
      for (final fim in [repeticao, segunda]) {
        final (:treino, :faltam, :outroTreino) = fim.paraContinuar(defesas)!;
        expect((treino, faltam, outroTreino), (r, 5, true));
      }
      final nova = r.outroTreino(defesas, saiuDe: segunda)!;
      expect(nova.anterior, segunda);
    });

    test('repetição de um treino em pausa: volta ao mesmo treino; aberta por '
        'um treino antigo, sem "Continuar"', () {
      final r = comTamanho(null);
      responderTudo(r, lances: 3, erros: {'Nc6'});
      final repeticao = r.repetir(defesas)!;
      _responder(repeticao, 'b8c6');
      final (:treino, :faltam, :outroTreino) = repeticao.paraContinuar(
        defesas,
      )!;
      expect((treino, faltam, outroTreino), (r, 23, false));
      final doAntigo = RodadaDoTreino(
        SessaoDeTreino(
          defesas,
          CorDoRepertorio.pretas,
          alvos: {
            defesas.lances.first.id,
            repeticao.sessao.respostas.first.lance.id,
          },
        ),
        tipo: TipoDeTreino.repeticao,
      );
      _responder(doAntigo, 'b8c6');
      expect(doAntigo.numeros.interrompido, isFalse);
      expect(doAntigo.paraContinuar(defesas), isNull);
    });

    test('do começo cortado não se alcançam todos: parte da inicial, com o '
        'tipo e o rótulo do treino original', () {
      // 5… exf6 6. c3 e 5… gxf6 6. Nf3, desde o 5. Nxf6+; com tamanho 1, o
      // 5… gxf6 e o 6… Bf5 ficam para depois.
      final arvoreCompleta = caroKannDoTreino();
      LinhaDoEstudo linha(ArvoreDoRepertorio arvore, String sans) {
        var l = LinhaDoEstudo.inicial;
        for (final san in sans.split(' ')) {
          l = l.com(l.lancesDaPosicao(arvore).singleWhere((x) => x.san == san));
        }
        return l;
      }

      final r = RodadaDoTreino(
        SessaoDeTreino(
          arvoreCompleta,
          CorDoRepertorio.pretas,
          comeco: linha(arvoreCompleta, 'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+'),
          tamanho: 1,
        ),
        tipo: TipoDeTreino.daquiParaAFrente,
      );
      expect(r.rotulo, '5. Nxf6+');
      _responder(r, 'e7f6');
      _responder(r, 'f8d6');
      expect(r.sessao.vez, isA<FimDoTreino>());
      final mesma = r.outroTreino(arvoreCompleta, saiuDe: r)!;
      expect(mesma.comeco.lances, hasLength(9));
      expect((mesma.sessao.total, mesma.rotulo), (2, '5. Nxf6+'));

      // A pessoa trocou a ordem: agora só 1. d4 c6 2. e4 leva até lá.
      final e4 = arvoreCompleta.lances.firstWhere((l) => l.san == 'e4');
      final c6 = arvoreCompleta.lances.firstWhere((l) => l.san == 'c6');
      final d4 = arvoreCompleta.lances.firstWhere((l) => l.san == 'd4');
      final outraOrdem = arvoreDasLinhas(['d4 c6 e4 d5']);
      PosicaoDaArvore da(int i) => PosicaoDaArvore(
        id: 1000 + i,
        chave: outraOrdem
            .posicaoPorId(outraOrdem.lances.elementAt(i).paraPosicaoId)!
            .chave,
      );
      final trocada = ArvoreDoRepertorio(
        [...arvoreCompleta.posicoes, da(0), da(1)],
        [
          for (final l in arvoreCompleta.lances)
            if (l.id != e4.id && l.id != c6.id && l.id != d4.id) l,
          for (final (i, (de, para)) in [
            (e4.dePosicaoId, 1000),
            (1000, 1001),
            (1001, d4.paraPosicaoId),
          ].indexed)
            LanceDaArvore(
              id: 1000 + i,
              dePosicaoId: de,
              paraPosicaoId: para,
              uci: outraOrdem.lances.elementAt(i).uci,
              san: outraOrdem.lances.elementAt(i).san,
              ordem: 1,
              comentario: null,
            ),
        ],
      );
      expect(r.paraContinuar(trocada)!.faltam, 2);
      final nova = r.outroTreino(trocada, saiuDe: r)!;
      expect(nova.comeco.naInicial, isTrue);
      expect(nova.sessao.total, 2);
      expect(nova.tipo, TipoDeTreino.daquiParaAFrente);
      expect(nova.rotulo, '5. Nxf6+');
    });
  });
}
