// O Livro (R17): a base vista só pela teoria, com a parte dos mestres; o que entra
// na conta, os nomes, a duração e o que sai da teoria. Com a base do app e com uma
// pequena.
import 'dart:math' show max;

import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/lente_do_livro.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas_para_montar.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/livro_da_abertura.dart';
import 'package:icheckmate/dominio/plano.dart' show vezDaCor;
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/sugestoes_da_montagem.dart';

import '../apoio/arvore_de_teste.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/livro_de_teste.dart';
import '../apoio/montagem_de_teste.dart';
import '../apoio/niveis_de_teste.dart';

/// 2. d4 e 2. Nf3 entre mestres; 2. Nc3 só na lista do Scid; 2. a4 fora da teoria.
BaseDeLances _pequena({Map<String, int>? mestres}) => baseDeLancesPequena(
  const {
    'e4 c6': {'a4': 900, 'd4': 50, 'Nf3': 30, 'Nc3': 20},
    'e4 c6 d4': {'g6': 90, 'd5': 10},
    'e4 c6 Nf3': {'d5': 5},
  },
  teoria: const [
    'e4 c6 d4 d5 e5 Bf5',
    'e4 c6 d4 d5 e5 c5',
    'e4 c6 Nf3 d5',
    'e4 c6 Nc3 d5',
  ],
  mestres:
      mestres ??
      const {
        'e4 c6 d4': 300,
        'e4 c6 Nf3': 100,
        'e4 c6 d4 d5': 300,
        'e4 c6 Nf3 d5': 100,
        'e4 c6 d4 d5 e5': 200,
        'e4 c6 d4 d5 e5 Bf5': 150,
        'e4 c6 d4 d5 e5 c5': 50,
      },
);

void main() {
  final aberturas = baseDeAberturasDeVerdade();

  LivroDaAbertura caroKann(BaseDeLances base, [List<String>? linhas]) =>
      livroDe(
        lenteDe(base),
        aberturas,
        linha: linhaDe('e4 c6'),
        cor: CorDoRepertorio.pretas,
        arvore: arvoreCom(linhas ?? ['e4 c6']),
      );
  List<String> resumo(LivroDaAbertura livro) => [
    for (final v in livro.variantes)
      '${v.nomeNaTela} ${v.posicoes.length} ${(v.chance * 100).round()}% '
          '${v.ultimoLance}',
  ];

  group('a lente', () {
    test('só teoria, com a parte dos mestres entre ela; sem mestres, 0', () {
      final lugar = lenteDe(_pequena()).lugar(chaveDepoisDe('e4 c6'));
      expect(
        {for (final r in lugar.respostas) r.uci: r.parte},
        {'d2d4': 0.75, 'g1f3': 0.25, 'b1c3': 0},
      );
      expect(lugar.respostas.first.uci, 'd2d4');
      expect({for (final l in lugar.legais) l.san}, {'d4', 'Nf3', 'Nc3'});
      // Um lance fora da teoria ainda existe, mas não está entre as respostas.
      expect(lugar.lance('a2a4')!.san, 'a4');
    });

    test('a posição fora da teoria não segue', () {
      final lente = lenteDe(_pequena());
      expect(lente.segue(chaveDepoisDe('e4 c6 d4')), isTrue);
      expect(lente.segue(chaveDepoisDe('e4 c6 d4 d5 e5 Bf5')), isFalse);
      expect(lente.segue(chaveDepoisDe('e4 c6 a4')), isFalse);
      expect(lente.lugar(chaveDepoisDe('e4 c6 a4')).ehTeoria, isFalse);
    });

    test('nenhum mestre em lance nenhum: 0, e não uma divisão por 0', () {
      final livro = caroKann(_pequena(mestres: const {}));
      expect(
        livro.variantes.expand((v) => v.posicoes).map((p) => p.posicao.chance),
        everyElement(0),
      );
      expect(livro.total, 4);
    });

    test('o roque entra uma vez, na forma do app', () {
      final lente = lenteDe(baseDeLancesDeVerdade());
      final lugar = lente.lugar(chaveDepoisDe('e4 e5 Nf3 Nc6 Bb5 a6 Ba4 Nf6'));
      expect(lugar.legais.where((l) => l.san == 'O-O').map((l) => l.uci), [
        'e1g1',
      ]);
      expect(lugar.respostas.first.uci, 'e1g1');
    });
  });

  group('na Caro-Kann pequena', () {
    test(
      'toda resposta de teoria, também a que só está na lista do Scid; a mais '
      'comum da faixa, fora da teoria, não entra',
      () {
        final livro = caroKann(_pequena());
        expect(livro.total, 4);
        expect(resumo(livro), [
          'Advance Variation 2 75% 3',
          '2. Nf3 1 25% 2',
          '2. Nc3 1 0% 2',
        ]);
      },
    );

    test('guardado de teoria: segue por ele, e não pela que dura mais', () {
      final livro = caroKann(_pequena(), ['e4 c6 d4 d5 e5 c5']);
      final advance = livro.variantes.first;
      expect(advance.posicoes.map((p) => p.guardados.single.san), ['d5', 'c5']);
      expect(livro.saem, isEmpty);
    });

    test('o único guardado sai da teoria: a posição não conta, e o resto '
        'dali também não', () {
      final livro = caroKann(_pequena(), ['e4 c6 d4 g6', 'e4 c6 Nf3 a6']);
      expect(livro.saem, ['2… g6', '2… a6']);
      expect(resumo(livro), ['2. Nc3 1 0% 2']);
    });

    test('com outro de teoria na mesma posição, ela conta só por ele', () {
      final livro = caroKann(_pequena(), ['e4 c6 d4 d5', 'e4 c6 d4 a6']);
      expect(livro.saem, isEmpty);
      expect(livro.variantes.first.posicoes.first.guardados.map((l) => l.san), [
        'd5',
      ]);
    });

    test('guardado onde a teoria já acabou não sai do livro', () {
      final livro = caroKann(_pequena(), ['e4 c6 d4 d5 e5 Bf5 Nf3 e6']);
      expect(livro.saem, isEmpty);
      expect(livro.total, 4);
    });

    test('a duração: com tudo e só com os treinados, até o primeiro que não '
        'é', () {
      final antes = caroKann(_pequena());
      // 1… c6 e, com 75% de 2. d4, 2… d5 e 3… Bf5; com 25% de 2. Nf3, um.
      expect(antes.comTudo, closeTo(1 + 0.75 * 2 + 0.25, 1e-9));
      expect(antes.deAgora(const {}), 0);

      final arvore = arvoreCom(['e4 c6 d4 d5 e5 Bf5']);
      final livro = caroKann(_pequena(), ['e4 c6 d4 d5 e5 Bf5']);
      final c6 = idDe(arvore, 'e4 c6');
      final d5 = idDe(arvore, 'e4 c6 d4 d5');
      final bf5 = idDe(arvore, 'e4 c6 d4 d5 e5 Bf5');
      expect(livro.deAgora({d5, bf5}), 0);
      expect(livro.deAgora({c6}), 1);
      expect(livro.deAgora({c6, bf5}), 1);
      expect(livro.deAgora({c6, d5}), closeTo(1.75, 1e-9));
      expect(livro.deAgora({c6, d5, bf5}), closeTo(2.5, 1e-9));
      expect(livro.treinadas({c6, d5}), 1);
      expect(livro.completas({c6, d5}), 0);
      expect(livro.completas({c6, d5, bf5}), 1);
      expect(livro.aVez({c6, d5, bf5})!.nome.curto, '2. Nf3');
      expect(livro.porCento({c6, d5, bf5}), 50);
    });

    test('"uns N" nunca diz 0 quando há algum', () {
      expect([0.0, 0.2, 1.4, 1.5].map(unsLances), [0, 1, 1, 2]);
    });
  });

  test('a partida fora da teoria, ou no fim dela, não tem Livro', () {
    final lente = lenteDe(_pequena());
    for (final partida in ['e4 c6 a4', 'e4 c6 d4 d5 e5 Bf5', 'a4 a5 b4']) {
      final livro = livroDe(
        lente,
        aberturas,
        linha: linhaDe(partida),
        cor: CorDoRepertorio.pretas,
      );
      expect((livro.total, livro.variantes.length), (0, 0), reason: partida);
    }
  });

  group('na base do app', () {
    final base = baseDeLancesDeVerdade();
    LivroDaAbertura da(String nome, [FaixaDeRating? faixa]) {
      final a = aberturaDeNome(nome);
      return livroDe(
        lenteDe(base, faixa ?? FaixaDeRating.de1400a1599),
        aberturas,
        linha: a.lances,
        cor: a.cor,
      );
    }

    String texto(VarianteDoLivro v) =>
        '${v.nomeDoApp?.tipo.name ?? v.nomeNaTela} ${v.posicoes.length} '
        '${(v.chance * 100).round()}% ${v.ultimoLance}';

    test('a Danish Gambit, a London e a Caro-Kann', () {
      final danish = da('Danish Gambit');
      expect(danish.variantes.map(texto), [
        'Sörensen Defense 1 61% 4',
        'Danish Gambit Accepted 2 39% 5',
      ]);
      final london = da('London System');
      expect((london.total, london.variantes.length), (227, 9));
      expect(london.variantes.take(3).map(texto), [
        'linhaPrincipal 101 72% 14',
        'Steinitz Countergambit 19 20% 9',
        'peao 4 6% 5',
      ]);
      expect(unsLances(london.comTudo), 11);
      final caro = da('Caro-Kann Defense');
      expect((caro.total, caro.variantes.length), (395, 21));
      expect(texto(caro.variantes.first), 'Advance Variation 134 41% 17');
      expect(unsLances(caro.comTudo), 11);
    });

    test('a faixa de rating não muda nada', () {
      final numaFaixa = da('London System', FaixaDeRating.ate1199);
      final noutra = da('London System', FaixaDeRating.de2200);
      expect(numaFaixa.variantes.map(texto), noutra.variantes.map(texto));
    });

    test('o lance de quem não tem nenhum é a 1ª das sugestões da tela, e toda '
        'posição aparece uma vez', () {
      final a = aberturaDeNome('London System');
      final lente = lenteDe(base);
      final livro = livroDe(lente, aberturas, linha: a.lances, cor: a.cor);
      final chaves = <String>{};
      for (final p in livro.variantes.expand((v) => v.posicoes)) {
        expect(chaves.add(p.posicao.chave), isTrue);
        final naTela = sugestoesDaBase(
          lente,
          p.posicao,
          livro.arvore.comLances(p.posicao.caminho),
          duracao: lente.duracao.doLance,
        );
        expect(p.sugerido!.uci, naTela.aVista.first.lance.uci);
      }
    });

    test('completo: todas as variantes, 100% e a duração de tudo', () {
      final a = aberturaDeNome('London System');
      final lente = lenteDe(base);
      final antes = livroDe(lente, aberturas, linha: a.lances, cor: a.cor);
      final arvore = aprendendo(antes);
      final livro = livroDe(
        lente,
        aberturas,
        linha: a.lances,
        cor: a.cor,
        arvore: arvore,
      );
      final todos = todosDe(arvore, a.cor);
      expect(livro.completas(todos), livro.variantes.length);
      expect(livro.porCento(todos), 100);
      expect(livro.deAgora(todos), closeTo(livro.comTudo, 1e-9));
    });

    test(
      'a etiqueta "Mais jogado" é a da faixa de agora; a ordem e quem fica à '
      'vista, dos mestres',
      () {
        final a = aberturaDeNome('Caro-Kann Defense');
        final lente = lenteDe(base);
        final livro = livroDe(lente, aberturas, linha: a.lances, cor: a.cor);
        var comEtiqueta = 0;
        for (final p in livro.variantes.expand((v) => v.posicoes)) {
          final arvore = livro.arvore.comLances(p.posicao.caminho);
          List<Sugestao> linhas() {
            final s = sugestoesDaBase(lente, p.posicao, arvore);
            return [...s.aVista, ...s.mais];
          }

          final daFaixa = lente.daEtiqueta.lugar(p.posicao.chave);
          final antes = linhas();
          comEtiqueta += antes.where((s) => s.ehMaisJogado).length;
          for (final s in antes.where((s) => s.ehMaisJogado)) {
            expect(daFaixa.partidas, greaterThanOrEqualTo(partidasParaSeguir));
            expect(s.lance.uci, daFaixa.respostas.first.uci);
          }
          // O mais jogado por mestres está sempre entre as 3.
          final mestres = lente.lugar(p.posicao.chave).respostas.first.uci;
          expect(
            antes.take(linhasDaBase).map((s) => s.lance.uci),
            contains(mestres),
          );
          lente.daEtiqueta = ConsultaDaBase(base, FaixaDeRating.de2200);
          expect(
            linhas().map((s) => s.lance.uci),
            antes.map((s) => s.lance.uci),
          );
          lente.daEtiqueta = ConsultaDaBase(base, FaixaDeRating.de1400a1599);
        }
        expect(comEtiqueta, greaterThan(50));
      },
      timeout: const Timeout(Duration(minutes: 2)),
    );
  });

  test('a lista inteira: a posição é sempre da vez da pessoa, com teoria a '
      'jogar', () {
    final lente = lenteDe(baseDeLancesDeVerdade());
    for (final a in aberturasParaMontar.where(
      (a) => const {'Danish Gambit', 'Budapest Gambit'}.contains(a.nome),
    )) {
      final livro = livroDe(lente, aberturas, linha: a.lances, cor: a.cor);
      expect(livro.total, greaterThan(0));
      for (final p in livro.variantes.expand((v) => v.posicoes)) {
        expect(vezDaCor(p.posicao.chave, a.cor), isTrue);
        expect(lente.segue(p.posicao.chave), isTrue);
      }
    }
  });

  test('nenhum passo lê muitas posições: a tela para entre eles', () {
    final london = aberturaDeNome('London System');
    final lente = _LenteQueConta(
      ConsultaDaBase(baseDeLancesDeVerdade(), FaixaDeRating.de1400a1599),
    );
    final conta = ContaDoLivro(
      MontagemDoRepertorio(
        consulta: lente,
        linha: london.lances,
        cor: london.cor,
      ),
      ArvoreDoRepertorio.vazia.comLances(london.lances),
      aberturas: baseDeAberturasDeVerdade(),
    );
    var maior = 0;
    var total = 0;
    while (conta.passo()) {
      maior = max(maior, lente.lidas);
      total += lente.lidas;
      lente.lidas = 0;
    }
    expect(total, greaterThan(400));
    expect(maior, lessThanOrEqualTo(40));
  });
}

/// Conta as posições lidas da base.
class _LenteQueConta extends LenteDoLivro {
  _LenteQueConta(super.daEtiqueta);

  int lidas = 0;

  @override
  LugarNaBase lerLugar(String chave) {
    lidas++;
    return super.lerLugar(chave);
  }
}
