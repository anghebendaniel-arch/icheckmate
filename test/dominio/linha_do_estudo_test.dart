// Linha atual do estudo (R02b, R03), numeração dos lances, nome da abertura
// em 2 linhas (A01) e o R − 1 da confirmação do 🗑. Sem banco: o Montador
// da árvore grava na memória.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';

import 'arvore_test.dart' show Montador, chaveDe;

/// A linha que segue os lances em SAN pela árvore, a partir da inicial.
LinhaDoEstudo linhaPor(ArvoreDoRepertorio arvore, String sans) {
  var linha = LinhaDoEstudo.inicial;
  for (final san in sans.split(' ')) {
    linha = linha.com(
      linha.lancesDaPosicao(arvore).singleWhere((l) => l.san == san),
    );
  }
  return linha;
}

List<String> sansDe(LinhaDoEstudo linha) =>
    linha.lances.map((l) => l.san).toList();

void main() {
  late Montador m;
  setUp(() {
    m = Montador()
      ..linha('e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d4')
      ..linha('e4 e5 Nf3 Nc6 Bc4 Bc5 d3');
  });

  group('navegação', () {
    test('na inicial: posição raiz, sem fichas; voltar fica nela', () {
      const linha = LinhaDoEstudo.inicial;
      expect(linha.naInicial, isTrue);
      expect(linha.posicaoAtual(m.arvore)!.chave, chaveInicial);
      expect(linha.voltar().lances, isEmpty);
    });

    test('árvore vazia: chave inicial e nenhum lance da posição', () {
      final vazia = ArvoreDoRepertorio.vazia;
      expect(LinhaDoEstudo.inicial.posicaoAtual(vazia), isNull);
      expect(LinhaDoEstudo.inicial.chaveAtual(vazia), chaveInicial);
      expect(LinhaDoEstudo.inicial.lancesDaPosicao(vazia), isEmpty);
      expect(LinhaDoEstudo.inicial.avancar(vazia).lances, isEmpty);
      expect(LinhaDoEstudo.inicial.ateOFim(vazia).lances, isEmpty);
    });

    test('voltar tira o último lance', () {
      final linha = linhaPor(m.arvore, 'e4 e5 Nf3').voltar();
      expect(sansDe(linha), ['e4', 'e5']);
      expect(linha.chaveAtual(m.arvore), chaveDe('e4 e5'));
    });

    test('ir até a ficha i: a posição depois do lance i', () {
      final linha = linhaPor(m.arvore, 'e4 e5 Nf3 Nc6 Bc4');
      expect(sansDe(linha.ateAFicha(1)), ['e4', 'e5']);
      expect(sansDe(linha.ateAFicha(4)), sansDe(linha));
      expect(linha.ateAFicha(-1).naInicial, isTrue);
    });

    test('▶ segue o 1º lance gravado; sem lances, fica', () {
      final bc5 = linhaPor(m.arvore, 'e4 e5 Nf3 Nc6 Bc4 Bc5');
      expect(sansDe(bc5.avancar(m.arvore)).last, 'c3');
      final fim = linhaPor(m.arvore, 'e4 e5 Nf3 Nc6 Bc4 Bc5 d3');
      expect(fim.avancar(m.arvore).lances, fim.lances);
    });

    test('⏭ vai até a posição sem lances pelo 1º lance de cada uma', () {
      final linha = LinhaDoEstudo.inicial.ateOFim(m.arvore);
      expect(sansDe(linha), 'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d4'.split(' '));
      expect(linha.lancesDaPosicao(m.arvore), isEmpty);
    });

    test('⏭ não passa duas vezes pela mesma posição', () {
      // Um círculo que o gravarLance nunca grava: Nf3 Nf6 Ng1 Ng8.
      final p = [
        for (final (i, s) in ['', 'Nf3', 'Nf3 Nf6', 'Nf3 Nf6 Ng1'].indexed)
          PosicaoDaArvore(
            id: i + 1,
            chave: s.isEmpty ? chaveInicial : chaveDe(s),
          ),
      ];
      LanceDaArvore l(int id, int de, int para, String san) => LanceDaArvore(
        id: id,
        dePosicaoId: de,
        paraPosicaoId: para,
        uci: 'a1a1',
        san: san,
        ordem: 1,
      );
      final arvore = ArvoreDoRepertorio(p, [
        l(10, 1, 2, 'Nf3'),
        l(11, 2, 3, 'Nf6'),
        l(12, 3, 4, 'Ng1'),
        l(13, 4, 1, 'Ng8'),
      ]);
      expect(sansDe(LinhaDoEstudo.inicial.ateOFim(arvore)), [
        'Nf3',
        'Nf6',
        'Ng1',
      ]);
    });
  });

  group('bifurcações (R07)', () {
    test('sem bifurcação: « e » nulos', () {
      final so = Montador()..linha('e4 e5 Nf3');
      final meio = linhaPor(so.arvore, 'e4 e5');
      expect(meio.bifurcacaoAnterior(so.arvore), isNull);
      expect(meio.proximaBifurcacao(so.arvore), isNull);
      expect(LinhaDoEstudo.inicial.bifurcacaoAnterior(so.arvore), isNull);
    });

    test('« uma e duas seguidas para trás', () {
      m.linha('e4 e5 Nf3 Nc6 Bb5');
      final d4 = linhaPor(m.arvore, 'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d4');
      final primeira = d4.bifurcacaoAnterior(m.arvore)!;
      expect(sansDe(primeira), 'e4 e5 Nf3 Nc6 Bc4 Bc5'.split(' '));
      final segunda = primeira.bifurcacaoAnterior(m.arvore)!;
      expect(sansDe(segunda), 'e4 e5 Nf3 Nc6'.split(' '));
      expect(segunda.bifurcacaoAnterior(m.arvore), isNull);
    });

    test('» a partir do início e a partir de uma bifurcação', () {
      m.linha('e4 e5 Nf3 Nc6 Bb5');
      final primeira = LinhaDoEstudo.inicial.proximaBifurcacao(m.arvore)!;
      expect(sansDe(primeira), 'e4 e5 Nf3 Nc6'.split(' '));
      final segunda = primeira.proximaBifurcacao(m.arvore)!;
      expect(sansDe(segunda), 'e4 e5 Nf3 Nc6 Bc4 Bc5'.split(' '));
      expect(segunda.proximaBifurcacao(m.arvore), isNull);
    });

    test('a posição mostrada com 2 lances não conta', () {
      final bc5 = linhaPor(m.arvore, 'e4 e5 Nf3 Nc6 Bc4 Bc5');
      expect(bc5.lancesDaPosicao(m.arvore), hasLength(2));
      expect(bc5.bifurcacaoAnterior(m.arvore), isNull);
      expect(bc5.proximaBifurcacao(m.arvore), isNull);
    });

    test('caminho em frente que acaba sem bifurcação: nulo', () {
      final c3 = linhaPor(m.arvore, 'e4 e5 Nf3 Nc6 Bc4 Bc5 c3');
      expect(c3.proximaBifurcacao(m.arvore), isNull);
      expect(sansDe(c3.bifurcacaoAnterior(m.arvore)!).last, 'Bc5');
    });

    test('bifurcação na posição inicial', () {
      m.linha('d4 d5');
      final e5 = linhaPor(m.arvore, 'e4 e5');
      expect(e5.bifurcacaoAnterior(m.arvore)!.naInicial, isTrue);
      final d5 = linhaPor(m.arvore, 'd4 d5');
      expect(d5.bifurcacaoAnterior(m.arvore)!.naInicial, isTrue);
      expect(LinhaDoEstudo.inicial.bifurcacaoAnterior(m.arvore), isNull);
      expect(
        sansDe(LinhaDoEstudo.inicial.proximaBifurcacao(m.arvore)!),
        'e4 e5 Nf3 Nc6 Bc4 Bc5'.split(' '),
      );
    });
  });

  group('outro caminho (R03)', () {
    late Montador caro;
    setUp(() {
      caro = Montador()
        ..linha('e4 c6 d4 d5 Nc3 dxe4')
        ..linha('e4 c6 Nc3 d5 d4');
    });

    test('onde chegam 2 lances: o caminho que termina pelo outro', () {
      final linha = linhaPor(caro.arvore, 'e4 c6 d4 d5 Nc3');
      final outro = linha.outroCaminho(caro.arvore)!;
      expect(textoDoCaminho(outro), '1. e4 c6 2. Nc3 d5 3. d4');
      final trocada = LinhaDoEstudo(outro);
      expect(trocada.chaveAtual(caro.arvore), linha.chaveAtual(caro.arvore));
      expect(
        textoDoCaminho(trocada.outroCaminho(caro.arvore)!),
        '1. e4 c6 2. d4 d5 3. Nc3',
      );
    });

    test('só um lance chega, ou na inicial: nenhum', () {
      expect(
        linhaPor(caro.arvore, 'e4 c6 d4').outroCaminho(caro.arvore),
        isNull,
      );
      expect(LinhaDoEstudo.inicial.outroCaminho(caro.arvore), isNull);
    });
  });

  group('corte depois de uma mudança na árvore', () {
    test('sem mudança: a mesma linha', () {
      final linha = linhaPor(m.arvore, 'e4 e5 Nf3 Nc6 Bc4 Bc5 c3');
      expect(sansDe(linha.cortada(m.arvore)), sansDe(linha));
    });

    test('lance que saiu: a linha para antes dele', () {
      final linha = linhaPor(m.arvore, 'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d4');
      final c3 = linha.lances[6];
      final plano = m.arvore.planoDeApagar(c3);
      final depois = ArvoreDoRepertorio(
        m.posicoes.where((p) => !plano.posicaoIds.contains(p.id)),
        m.lances.where((l) => !plano.lanceIds.contains(l.id)),
      );
      expect(sansDe(linha.cortada(depois)), 'e4 e5 Nf3 Nc6 Bc4 Bc5'.split(' '));
    });

    test('árvore vazia: volta à inicial', () {
      final linha = linhaPor(m.arvore, 'e4 e5');
      expect(linha.cortada(ArvoreDoRepertorio.vazia).naInicial, isTrue);
    });

    test(
      'desfazer o lance novo: volta à origem só se a linha passa por ele',
      () {
        final linha = linhaPor(m.arvore, 'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6');
        final c3 = linha.lances[6].id;
        expect(sansDe(linha.semOLanceDesfeito(c3)).last, 'Bc5');
        final outra = linhaPor(m.arvore, 'e4 e5 Nf3');
        expect(sansDe(outra.semOLanceDesfeito(c3)), ['e4', 'e5', 'Nf3']);
      },
    );
  });

  group('numeração', () {
    test('lance numerado pela posição na linha', () {
      expect(lanceNumerado(6, 'c3'), '4. c3');
      expect(lanceNumerado(9, 'exf6'), '5… exf6');
      expect(lanceNumerado(0, 'e4'), '1. e4');
      expect(lanceNumerado(1, 'e5'), '1… e5');
    });

    test('fichas: número só na vez das brancas', () {
      expect(textoDaFicha(0, 'e4'), '1. e4');
      expect(textoDaFicha(1, 'e5'), 'e5');
      expect(textoDaFicha(2, 'Nf3'), '2. Nf3');
    });

    test('texto do caminho', () {
      final linha = linhaPor(m.arvore, 'e4 e5 Nf3 Nc6 Bc4');
      expect(textoDoCaminho(linha.lances), '1. e4 e5 2. Nf3 Nc6 3. Bc4');
      expect(textoDoCaminho(const []), '');
    });
  });

  group('nome em 2 linhas', () {
    test('com ":": antes e depois do 1º, sem espaços nas pontas', () {
      const a = Abertura('B15', 'Caro-Kann Defense: Tartakower Variation');
      expect(a.familia, 'Caro-Kann Defense');
      expect(a.ramificacao, 'Tartakower Variation');
    });

    test('sem ":": a 2ª linha vazia', () {
      const a = Abertura('C50', 'Italian Game');
      expect(a.familia, 'Italian Game');
      expect(a.ramificacao, '');
    });

    test('":" repetido: só o 1º divide', () {
      const a = Abertura('X00', 'Abc: Def: Ghi');
      expect(a.familia, 'Abc');
      expect(a.ramificacao, 'Def: Ghi');
    });
  });

  test('R − 1 da confirmação: 0 só o lance; senão R − 1', () {
    expect(posicoesDepoisDoLanceApagado(0), isNull);
    expect(posicoesDepoisDoLanceApagado(1), 0);
    expect(posicoesDepoisDoLanceApagado(2), 1);
    expect(posicoesDepoisDoLanceApagado(3), 2);
    expect(posicoesDepoisDoLanceApagado(18), 17);
  });
}
