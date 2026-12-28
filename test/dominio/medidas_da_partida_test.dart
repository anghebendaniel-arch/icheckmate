// As medidas de uma partida avaliada (C02b1), com partidas curtas e avaliações
// inventadas. A chance de ganhar é 1 ÷ (1 + e^(−0,00368208 × cp)); partindo de
// 0.00, perder 54 cp custa 4,96 pontos e 55, 5,05; 110 custa 9,99 e 111, 10,08;
// 168 custa 14,99 e 169, 15,07.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/medidas_da_partida.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/saida_do_motor.dart';

import '../apoio/partidas_online_de_teste.dart';

const _brancas = CorDoRepertorio.brancas;
const _pretas = CorDoRepertorio.pretas;

/// Cavalos que vão e voltam: nenhuma peça sai.
String _vaiEVolta(int meiosLances) => [
  for (var i = 0; i < meiosLances; i++) ['Nf3', 'Nf6', 'Ng1', 'Ng8'][i % 4],
].join(' ');

/// 6 peças já no 9º lance de brancas, e assim até o 12º.
const _finalNaAbertura =
    'e3 e6 Nh3 Qf6 Bb5 a6 Na3 axb5 b3 Rxa3 Bxa3 Qxa1 Bxf8 Qxd1+ Kxd1 Kxf8 Rf1 '
    'd5 e4 f5 Ng5 h6 exf5 hxg5';

/// Antes de cada lance, do 11º de brancas em diante: 8, 8, 7, 7, 6, 5, 5, 5
/// peças.
const _chegaAoFinal =
    'Nh3 b5 Ng5 a6 Nxh7 Rxh7 a3 e5 e3 Nc6 Bxb5 axb5 Qf3 Qe7 Qxc6 dxc6 d3 Qb4+ '
    'axb4 Rxa1 e4 Rxb1 Kd2 Rxc1 Rxc1 Bg4 Rf1 f5';

/// As avaliações, em centipeões das brancas: 0 até a posição de cada chave de
/// [mudancas], e dali em diante o valor dela. [melhores]: por posição.
List<PosicaoAvaliada> _avaliadas(
  String lances, {
  Map<int, int> mudancas = const {},
  Map<int, String> melhores = const {},
  Avaliacao? ultima,
}) {
  final quantas = lances.split(' ').length + 1;
  var agora = 0;
  return [
    for (var i = 0; i < quantas; i++)
      (
        avaliacao: i == quantas - 1 && ultima != null
            ? ultima
            : Avaliacao.centipeoes(agora = mudancas[i] ?? agora),
        melhorLance: melhores[i],
      ),
  ];
}

/// (x, n) de cada medida com algum caso.
Map<MedidaDaPartida, (int, int)> _medir(
  String lances,
  List<PosicaoAvaliada> avaliadas, {
  CorDoRepertorio cor = _brancas,
  ResultadoDaPartida resultado = ResultadoDaPartida.vitoria,
  List<int> relogios = const [],
  int segundosIniciais = 300,
}) => {
  for (final MapEntry(key: medida, value: c) in medidasDaPartida(
    partida(
      lances: lances,
      cor: cor,
      resultado: resultado,
      relogios: relogios,
      segundosIniciais: segundosIniciais,
    ),
    avaliadas,
  ).entries)
    if (c.somaN > 0) medida: (c.somaX, c.somaN),
};

void main() {
  group('partes do jogo', () {
    test('o 10º lance ainda é abertura, o 11º não, dos dois lados', () {
      final lances = _vaiEVolta(24); // 12 lances de cada lado
      // Brancas erram no 10º (índice 18: +0.00 → −1.11) e no 11º (índice 20:
      // −1.11 → −2.40, 39,9% → 29,2%, 10,7 pontos). Pretas não erram.
      final avaliadas = _avaliadas(lances, mudancas: {19: -111, 21: -240});
      expect(_medir(lances, avaliadas), {
        MedidaDaPartida.abertura: (1, 10),
        MedidaDaPartida.meioJogo: (1, 2),
        MedidaDaPartida.errosGraves: (0, 12),
      });
      expect(_medir(lances, avaliadas, cor: _pretas), {
        MedidaDaPartida.abertura: (0, 10),
        MedidaDaPartida.meioJogo: (0, 2),
        MedidaDaPartida.errosGraves: (0, 12),
      });
    });

    test('7 peças é meio-jogo, 6 é final, pela posição de antes do lance', () {
      // Brancas: 11º com 8 e 12º com 7 (meio-jogo); 13º com 6 e 14º com 5
      // (final). O 12º (índice 22) e o 13º (24) perdem mais de 10 pontos.
      final avaliadas = _avaliadas(
        _chegaAoFinal,
        mudancas: {23: -111, 25: -240},
      );
      expect(_medir(_chegaAoFinal, avaliadas), {
        MedidaDaPartida.abertura: (0, 10),
        MedidaDaPartida.meioJogo: (1, 2),
        MedidaDaPartida.finalDaPartida: (1, 2),
        MedidaDaPartida.errosGraves: (0, 14),
      });
      // Pretas: 11º com 8 e 12º com 7; 13º e 14º com 5.
      expect(_medir(_chegaAoFinal, avaliadas, cor: _pretas), {
        MedidaDaPartida.abertura: (0, 10),
        MedidaDaPartida.meioJogo: (0, 2),
        MedidaDaPartida.finalDaPartida: (0, 2),
        MedidaDaPartida.errosGraves: (0, 14),
      });
    });

    test('lance da abertura com 6 peças conta como abertura', () {
      // 12 lances de cada lado: 10 da abertura (os 2 últimos já com 6 peças) e
      // 2 do final.
      expect(_medir(_finalNaAbertura, _avaliadas(_finalNaAbertura)), {
        MedidaDaPartida.abertura: (0, 10),
        MedidaDaPartida.finalDaPartida: (0, 2),
        MedidaDaPartida.errosGraves: (0, 12),
      });
    });

    test('partida curta conta só na abertura e nos erros graves', () {
      const lances = 'e4 e5 Nf3 Nc6';
      expect(_medir(lances, _avaliadas(lances)), {
        MedidaDaPartida.abertura: (0, 2),
        MedidaDaPartida.errosGraves: (0, 2),
      });
    });
  });

  group('erros', () {
    const lances = 'e4 e5 Nf3 Nc6';

    test('10 pontos é erro e 15 é erro grave; logo abaixo, não', () {
      (int, int) erros(int cp) {
        // O 1º lance de brancas leva a −cp.
        final casos = _medir(lances, _avaliadas(lances, mudancas: {1: -cp}));
        return (
          casos[MedidaDaPartida.abertura]!.$1,
          casos[MedidaDaPartida.errosGraves]!.$1,
        );
      }

      expect(erros(110), (0, 0)); // 9,99
      expect(erros(111), (1, 0)); // 10,08
      expect(erros(168), (1, 0)); // 14,99
      expect(erros(169), (1, 1)); // 15,07
    });

    test('a perda é de quem jogou: das pretas quando a avaliação sobe', () {
      final avaliadas = _avaliadas(lances, mudancas: {2: 169});
      final pretas = _medir(lances, avaliadas, cor: _pretas);
      expect(pretas[MedidaDaPartida.errosGraves], (1, 2));
      final brancas = _medir(lances, avaliadas);
      expect(brancas[MedidaDaPartida.errosGraves], (0, 2));
    });

    test('o lance que o motor também escolheu não perde nada, nem o roque', () {
      const comRoque = 'e4 e5 Nf3 Nc6 Bc4 Bc5 O-O Nf6';
      for (final (uci, erros) in [
        ('e1g1', 0), // o roque como o Stockfish escreve
        ('e1h1', 0), // o rei na torre
        ('d2d3', 1),
      ]) {
        final avaliadas = _avaliadas(
          comRoque,
          mudancas: {7: -169},
          melhores: {6: uci},
        );
        expect(_medir(comRoque, avaliadas)[MedidaDaPartida.errosGraves], (
          erros,
          4,
        ), reason: uci);
      }
    });
  });

  group('punir erros', () {
    const lances = 'e4 e5 Nf3 Nc6 Bc4 Nf6';

    test('menos de 5 pontos de perda depois de um erro grave', () {
      (int, int)? punir(int erroDele, int depois) => _medir(
        lances,
        _avaliadas(lances, mudancas: {2: erroDele, 3: depois}),
      )[MedidaDaPartida.punir];

      expect(punir(169, 169), (1, 1));
      expect(punir(169, 112), (1, 1)); // 65,1% → 60,2%: 4,9
      expect(punir(169, 110), (0, 1)); // 65,1% → 60,0%: 5,1
      expect(punir(168, 168), null); // 14,99 não é erro grave
    });

    test('do lado das pretas também', () {
      final avaliadas = _avaliadas(lances, mudancas: {3: -169});
      expect(_medir(lances, avaliadas, cor: _pretas)[MedidaDaPartida.punir], (
        1,
        1,
      ));
      expect(_medir(lances, avaliadas)[MedidaDaPartida.punir], null);
    });

    test('erro no último lance do adversário não conta', () {
      final avaliadas = _avaliadas(lances, mudancas: {6: 169});
      expect(_medir(lances, avaliadas)[MedidaDaPartida.punir], null);
    });

    test('o erro que era o melhor lance do motor não conta', () {
      final avaliadas = _avaliadas(
        lances,
        mudancas: {2: 169},
        melhores: {1: 'e7e5'},
      );
      expect(_medir(lances, avaliadas)[MedidaDaPartida.punir], null);
    });
  });

  group('converter e salvar', () {
    const lances = 'e4 e5 Nf3 Nc6 Bc4 Nf6';

    test('+3.0 depois de um lance da pessoa, e só venceu converte', () {
      final com300 = _avaliadas(lances, mudancas: {3: 300, 4: 0});
      for (final (resultado, x) in [
        (ResultadoDaPartida.vitoria, 1),
        (ResultadoDaPartida.empate, 0),
        (ResultadoDaPartida.derrota, 0),
      ]) {
        final casos = _medir(lances, com300, resultado: resultado);
        expect(casos[MedidaDaPartida.converter], (x, 1));
        expect(casos[MedidaDaPartida.salvar], null);
      }
      final com299 = _avaliadas(lances, mudancas: {3: 299, 4: 0});
      expect(_medir(lances, com299)[MedidaDaPartida.converter], null);
      // +3.0 só depois do lance do adversário.
      final depoisDele = _avaliadas(lances, mudancas: {4: 300, 5: 0});
      expect(_medir(lances, depoisDele)[MedidaDaPartida.converter], null);
    });

    test('−3.0 depois de um lance do adversário; empate também salva', () {
      // As brancas chegam a +3.0: é a posição perdida das pretas.
      final com300 = _avaliadas(lances, mudancas: {3: 300, 4: 0});
      for (final (resultado, x) in [
        (ResultadoDaPartida.vitoria, 1),
        (ResultadoDaPartida.empate, 1),
        (ResultadoDaPartida.derrota, 0),
      ]) {
        final casos = _medir(
          lances,
          com300,
          cor: _pretas,
          resultado: resultado,
        );
        expect(casos[MedidaDaPartida.salvar], (x, 1));
        expect(casos[MedidaDaPartida.converter], null);
      }
      final com299 = _avaliadas(lances, mudancas: {3: 299, 4: 0});
      expect(
        _medir(lances, com299, cor: _pretas)[MedidaDaPartida.salvar],
        null,
      );
    });

    test('o mate dado conta dos dois lados', () {
      const doLouco = 'f3 e5 g4 Qh4#';
      final avaliadas = _avaliadas(doLouco, ultima: const Avaliacao.mate(-1));
      expect(
        _medir(doLouco, avaliadas, cor: _pretas)[MedidaDaPartida.converter],
        (1, 1),
      );
      expect(
        _medir(
          doLouco,
          avaliadas,
          resultado: ResultadoDaPartida.derrota,
        )[MedidaDaPartida.salvar],
        (0, 1),
      );
    });
  });

  group('relógio', () {
    const lances = 'e4 e5 Nf3 Nc6 Bc4 Nf6';
    // 300 s: 10% são 3.000 centésimos. Vale o que a pessoa tinha antes de
    // pensar, do 2º lance em diante.
    const relogios = [2999, 3000, 3000, 2999, 100, 100];

    test('menos de 10% do tempo inicial, antes de pensar', () {
      // Brancas: 2º lance com 2.999 (sim) e 3º com 3.000 (não).
      final avaliadas = _avaliadas(lances);
      expect(
        _medir(lances, avaliadas, relogios: relogios)[MedidaDaPartida.relogio],
        (1, 2),
      );
      // Pretas: 2º com 3.000 (não) e 3º com 2.999 (sim).
      expect(
        _medir(
          lances,
          avaliadas,
          relogios: relogios,
          cor: _pretas,
        )[MedidaDaPartida.relogio],
        (1, 2),
      );
    });

    test('sem relógio e sem tempo inicial, não conta', () {
      final avaliadas = _avaliadas(lances);
      expect(_medir(lances, avaliadas)[MedidaDaPartida.relogio], null);
      expect(
        _medir(
          lances,
          avaliadas,
          relogios: relogios,
          segundosIniciais: 0,
        )[MedidaDaPartida.relogio],
        null,
      );
    });
  });

  test('uma avaliação por posição, com a inicial', () {
    expect(
      () => medidasDaPartida(partida(), _avaliadas('e4 e5')),
      throwsArgumentError,
    );
  });

  group('contagem', () {
    test('a margem é a conta direta, partida por partida', () {
      // Três partidas: 1 de 10, 4 de 20 e 0 de 6. Taxa = 5/36.
      const partidas = [(1, 10), (4, 20), (0, 6)];
      final soma = partidas.fold(
        ContagemDaMedida.vazia,
        (s, p) => s + ContagemDaMedida.daPartida(p.$1, p.$2),
      );
      expect(soma.partidas, 3);
      expect(soma.taxa, 5 / 36);
      final direta =
          2 *
          math.sqrt(
            partidas.fold(0.0, (s, p) => s + math.pow(p.$1 - 5 / 36 * p.$2, 2)),
          ) /
          36;
      expect(soma.margem, closeTo(direta, 1e-12));
      expect(
        direta,
        closeTo(0.0850, 0.0001),
      ); // √(0,151 + 1,494 + 0,694) = 1,529
    });

    test('partida sem caso não conta; sem nenhum, taxa e margem nulas', () {
      const nada = ContagemDaMedida.daPartida(0, 0);
      final soma = nada + const ContagemDaMedida.daPartida(1, 1);
      expect((soma.partidas, soma.taxa, soma.margem), (1, 1, 0));
      expect((nada.partidas, nada.taxa, nada.margem), (0, null, null));
    });

    test('soma de duas partidas, medida por medida', () {
      const lances = 'e4 e5 Nf3 Nc6';
      ContagemDasMedidas de(int cp) => medidasDaPartida(
        partida(lances: lances),
        _avaliadas(lances, mudancas: {1: -cp}),
      );
      final soma = somarMedidas(somarMedidas(nenhumaMedida, de(169)), de(0));
      final graves = soma[MedidaDaPartida.errosGraves]!;
      expect((graves.partidas, graves.somaX, graves.somaN), (2, 1, 4));
      expect((graves.somaXX, graves.somaXN, graves.somaNN), (1, 2, 8));
      expect(soma[MedidaDaPartida.relogio]!.taxa, null);
    });
  });
}
