// Os lances que o Stockfish confere (E06): quais, em que ordem e em quanto
// tempo.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/lances_a_conferir.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import '../apoio/arvore_com_planos.dart';
import '../apoio/caro_kann_do_treino.dart';

const _pretas = CorDoRepertorio.pretas;
const _brancas = CorDoRepertorio.brancas;

List<String> _numerados(ArvoreDoRepertorio arvore, CorDoRepertorio cor) => [
  for (final l in lancesAConferir(arvore, cor)) l.numerado,
];

void main() {
  test('só os da cor do repertório; o 1º das brancas conta', () {
    final arvore = arvoreDasLinhas(['e4 c6 d4 d5']);
    expect(_numerados(arvore, _brancas), ['1. e4', '2. d4']);
    expect(_numerados(arvore, _pretas), ['1… c6', '2… d5']);
    expect(_numerados(ArvoreDoRepertorio.vazia, _brancas), isEmpty);
    expect(_numerados(arvoreDasLinhas(['e4']), _pretas), isEmpty);
  });

  test('o caminho mais curto primeiro e, no empate, a ordem de gravação', () {
    final lances = _numerados(defesasDoTreino(), _pretas);
    expect(lances, hasLength(26));
    expect(lances.take(8), [
      '1… e5', '1… c5', '1… c6', '1… e6', //
      '2… Nc6', '2… d6', '2… d5', '2… d5', //
    ]);
    // O que a captura 93 mostra: 5… Nd7 e 5… Nfd7 antes do 6… O-O, o 21º.
    expect(lances.sublist(18, 21), ['5… Nd7', '5… Nfd7', '6… O-O']);
  });

  test('transposição: cada lance uma vez, pelo caminho mais curto', () {
    // As duas ordens chegam à posição de onde sai o 3. Nc3.
    final arvore = arvoreDasLinhas(['d4 d5 c4 e6 Nc3', 'c4 e6 d4 d5 Nc3']);
    final nc3 = [
      for (final l in lancesAConferir(arvore, _brancas))
        if (l.lance.san == 'Nc3') l,
    ];
    expect(nc3, hasLength(1));
    expect(nc3.single.antes.lances.map((l) => l.san).join(' '), 'd4 d5 c4 e6');
  });

  test('a espera e os passos de plano ficam de fora; a resposta de verdade '
      'depois de um passo entra', () {
    final arvore = arvoreComPlanos(['e4 e5 Nf3 — Bc4 — O-O']);
    expect(_numerados(arvore, _brancas), ['1. e4', '2. Nf3']);
    final comResposta = arvoreComPlanos(['e4 e5 Nf3 — Bc4 Nf6 d3']);
    expect(_numerados(comResposta, _brancas), ['1. e4', '2. Nf3', '4. d3']);
  });

  test('posição aonde chegam uma espera e um lance de verdade: o lance que '
      'sai dela é conferido', () {
    // Com 1. e3 e6 2. e4 e a espera, a posição é a de 1. e4 e6.
    final soPelaEspera = arvoreComPlanos(['e3 e6 e4 — Nf3']);
    expect(_numerados(soPelaEspera, _brancas), ['1. e3', '2. e4']);
    final pelosDois = arvoreComPlanos(['e3 e6 e4 — Nf3', 'e4 e6']);
    expect(_numerados(pelosDois, _brancas), [
      '1. e3',
      '1. e4',
      '2. e4',
      '2. Nf3',
    ]);
  });

  test('o tempo que falta: 0,9 s por lance, ajustado com os desta rodada', () {
    int? minutos(int faltam, {int conferidos = 0, int gasto = 0}) =>
        minutosNaTela(
          tempoQueFalta(
            faltam: faltam,
            conferidos: conferidos,
            gasto: Duration(seconds: gasto),
          ),
        );
    expect(minutos(399), 6);
    expect(minutos(26), isNull);
    // 66 lances, 59,4 s; 67, 60,3 s.
    expect(minutos(66), isNull);
    expect(minutos(67), 2);
    // (18 + 62) ÷ (20 + 20) = 2 s por lance.
    expect(minutos(90, conferidos: 20, gasto: 62), 3);
    expect(minutos(91, conferidos: 20, gasto: 62), 4);
  });

  test('os minutos nos cortes', () {
    expect(minutosNaTela(const Duration(milliseconds: 59999)), isNull);
    expect(minutosNaTela(const Duration(seconds: 60)), 2);
    expect(minutosNaTela(const Duration(seconds: 120)), 2);
    expect(minutosNaTela(const Duration(milliseconds: 120001)), 3);
  });
}
