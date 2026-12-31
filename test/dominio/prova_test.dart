// A prova de um nível (R12b), sem tela: o que ela pergunta e em que ordem, a nota
// mínima e o que vale como certo.
import 'dart:math';

import 'package:dartchess/dartchess.dart' show Move;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/andamento_da_abertura.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/dominio/prova.dart';
import 'package:icheckmate/dominio/treino.dart';

import '../apoio/lances_de_teste.dart';
import '../apoio/niveis_de_teste.dart';

const _bronze = NivelDaAbertura.bronze;
const _prata = NivelDaAbertura.prata;

void main() {
  final base = baseDeLancesDeVerdade();
  final nomes = baseDeAberturasDeVerdade();
  AndamentoDaAbertura caroKann(NivelDaAbertura ate) =>
      andamentoCompleto(base, nomes, partida: 'e4 c6', ate: ate);

  /// Quantas perguntas são do [nivel] e quantas dos de antes.
  (int, int) lados(
    AndamentoDaAbertura a,
    NivelDaAbertura nivel,
    List<PosicaoDaVariante> prova,
  ) {
    final daqui = {
      for (final v in a.mapa.variantes[nivel]!)
        for (final p in v.posicoes) p.posicao.chave,
    };
    final n = prova.where((p) => daqui.contains(p.posicao.chave)).length;
    return (n, prova.length - n);
  }

  test('a nota mínima, de 1 a 12 perguntas', () {
    expect(
      [for (var n = 1; n <= 12; n++) minimoDaProva(n)],
      [1, 2, 3, 4, 4, 5, 6, 7, 8, 8, 9, 10],
    );
    for (var n = 1; n <= 12; n++) {
      final minimo = minimoDaProva(n);
      expect(passaNaProva(certos: minimo, total: n), isTrue);
      expect(passaNaProva(certos: minimo - 1, total: n), isFalse);
    }
    expect(passaNaProva(certos: 0, total: 0), isFalse);
  });

  test('com sobra dos dois lados: 8 do nível e 4 dos anteriores, em rodízio; o '
      'Bronze, sem nível antes, completa com o dele', () {
    final a = caroKann(_prata);
    expect((a.completo(_bronze), a.completo(_prata)), (true, true));
    expect(quantasNaProva(a, _bronze), 12);
    for (var i = 0; i < 40; i++) {
      final acaso = Random(i);
      expect(lados(a, _bronze, sortearProva(a, _bronze, sorteio: acaso)), (
        12,
        0,
      ));
      final prata = sortearProva(a, _prata, sorteio: acaso);
      expect(lados(a, _prata, prata), (8, 4));
      expect(prata.map((p) => p.posicao.chave).toSet(), hasLength(12));
      // Cinco variantes, oito perguntas: pelo menos uma de cada, e ninguém passa
      // de duas (a "Advance" só tem uma).
      final chaves = {for (final p in prata) p.posicao.chave};
      final porVariante = [
        for (final v in a.mapa.variantes[_prata]!)
          v.posicoes.where((p) => chaves.contains(p.posicao.chave)).length,
      ];
      expect(porVariante.reduce(min), greaterThanOrEqualTo(1));
      expect(porVariante.reduce(max), 2);
    }
  });

  test('nenhuma pergunta vem depois de outra mais funda do mesmo caminho, em '
      'muitos sorteios, e a ordem muda de um para outro', () {
    final a = caroKann(NivelDaAbertura.ouro);
    final ordens = <String>{};
    for (final nivel in [_bronze, _prata, NivelDaAbertura.ouro]) {
      for (var i = 0; i < 300; i++) {
        final prova = sortearProva(a, nivel, sorteio: Random(i));
        for (final (j, funda) in prova.indexed) {
          for (final rasa in prova.skip(j + 1)) {
            expect(
              funda.posicao.passouPor(rasa.posicao.chave),
              isFalse,
              reason: '$nivel, sorteio $i',
            );
          }
        }
        ordens.add(prova.map((p) => p.posicao.chave).join('|'));
      }
    }
    expect(ordens.length, greaterThan(890));
  });

  group('na base pequena:', () {
    // Bronze: d4 (4 respostas), Nf3 (1); Ouro: a4 (1).
    final pequena = baseDeLancesPequena(const {
      'e4 c6': {'d4': 700, 'Nf3': 280, 'a4': 20},
      'e4 c6 d4': {'d5': 700},
      'e4 c6 d4 d5': {'e5': 500, 'exd5': 200},
      'e4 c6 d4 d5 e5': {'Bf5': 500},
      'e4 c6 d4 d5 exd5': {'cxd5': 200},
      'e4 c6 Nf3': {'d5': 280},
      'e4 c6 a4': {'d5': 20},
    });
    final semNomes = BaseDeAberturas.deTsv(const []);
    final a = andamentoCompleto(
      pequena,
      semNomes,
      partida: 'e4 c6',
      ate: NivelDaAbertura.diamante,
    );

    test('com falta dos dois lados, entram todas', () {
      final daOuro = a.mapa.variantes[NivelDaAbertura.ouro]!
          .expand((v) => v.posicoes)
          .length;
      final doBronze = a.mapa.variantes[_bronze]!
          .expand((v) => v.posicoes)
          .length;
      expect(daOuro, greaterThan(0));
      expect(doBronze + daOuro, lessThan(12));
      final prova = sortearProva(a, NivelDaAbertura.ouro, sorteio: Random(1));
      expect(lados(a, NivelDaAbertura.ouro, prova), (daOuro, doBronze));
      expect(quantasNaProva(a, NivelDaAbertura.ouro), prova.length);
    });

    test('de antes, só o que já foi treinado', () {
      final d5 = idDe(a.mapa.arvore, 'e4 c6 Nf3 d5');
      final semUma = AndamentoDaAbertura(a.mapa, a.treinados.difference({d5}));
      expect(
        quantasNaProva(semUma, NivelDaAbertura.ouro),
        quantasNaProva(a, NivelDaAbertura.ouro) - 1,
      );
    });

    test('vale o primeiro lance: qualquer guardado é certo; o errado guarda o '
        'que ela jogou, e "Não sei" conta como errado', () {
      final arvore = arvoreCom([
        'e4 c6 d4 d5 e5 Bf5',
        'e4 c6 d4 d5 e5 c5',
        'e4 c6 d4 d5 exd5 cxd5',
        'e4 c6 Nf3 d5',
      ]);
      final mapa = mapaDe(pequena, semNomes, partida: 'e4 c6', arvore: arvore);
      PosicaoDaVariante em(String sans) => mapa.todas
          .expand((v) => v.posicoes)
          .singleWhere((p) => p.posicao.chave == linhaDe(sans).last.destino);
      final prova = Prova(_bronze, [
        em('e4 c6 d4 d5 e5'),
        em('e4 c6 d4 d5 exd5'),
        em('e4 c6 Nf3'),
      ]);
      expect(prova.minimo, 3);
      expect(prova.responder(Move.parse('c8c1')!), isNull);
      expect(prova.respostas, isEmpty);

      final certa = prova.responder(Move.parse('c6c5')!)!;
      expect(certa.resultado, ResultadoDoLance.certo);
      expect(certa.lance.san, 'c5');

      final errada = prova.responder(Move.parse('d8d5')!)!;
      expect(errada.resultado, ResultadoDoLance.errado);
      expect((errada.lance.san, errada.jogadoNoLugar), ('cxd5', 'Qxd5'));

      final naoSei = prova.naoSei();
      expect(naoSei.resultado, ResultadoDoLance.resposta);
      expect((naoSei.lance.san, naoSei.jogadoNoLugar), ('d5', null));

      expect((prova.acabou, prova.certos, prova.passou), (true, 1, false));
      expect(prova.errados, {
        idDe(arvore, 'e4 c6 d4 d5 exd5 cxd5'),
        idDe(arvore, 'e4 c6 Nf3 d5'),
      });
    });
  });

  test(
    'a vez: a 1ª por fazer do nível atual, a prova dele, e o seguinte só com '
    'a medalha',
    () {
      final a = caroKann(_bronze);
      expect(a.atual, _bronze);
      expect(
        a.aVez,
        isA<ProvaEscolhida>().having((p) => p.nivel, 'nivel', _bronze),
      );
      final com = a.comMedalha(_bronze);
      expect(com.atual, _prata);
      final vez = com.aVez! as VarianteEscolhida;
      expect(vez.variante, same(a.mapa.variantes[_prata]!.first));
      expect(com.lancesNovos(_bronze), 0);
      expect(com.lancesNovos(_prata), 20);
      expect(com.ultimoLance(_prata), 7);

      // Todas as medalhas: a 1ª por fazer de qualquer nível ou, sem nenhuma, a
      // última. A medalha fica com o nível reaberto.
      final todas = AndamentoDaAbertura(
        a.mapa,
        a.treinados,
        medalhas: NivelDaAbertura.values.toSet(),
      );
      expect(todas.atual, isNull);
      expect((todas.aVez! as VarianteEscolhida).nivel, _prata);
      final reaberta = AndamentoDaAbertura(
        a.mapa,
        const {},
        medalhas: const {_bronze},
      );
      expect(reaberta.completo(_bronze), isFalse);
      expect(reaberta.temMedalha(_bronze), isTrue);
      expect(reaberta.atual, _prata);
      final semFalta = AndamentoDaAbertura(a.mapa, {
        for (final l in a.mapa.arvore.lances) l.id,
      }, medalhas: NivelDaAbertura.values.toSet());
      expect(semFalta.aVez, isA<VarianteEscolhida>());
    },
  );
}
