// O leitor da tabela por rating e a regra do nível (C02b1).
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/medidas_da_partida.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/regua_da_perda.dart';
import 'package:icheckmate/dominio/tabela_de_niveis.dart';

import '../apoio/tabela_de_niveis_de_teste.dart';

const _blitz = RitmoDaTabela.blitz;
const _rapida = RitmoDaTabela.rapida;

/// No blitz, 2 pontos por faixa (1 a cada 100 de rating), subindo de 0,30 ou
/// descendo de 0,30; na rápida, tudo 0,10 abaixo.
final _tabela = TabelaDeNiveis.ler(
  tabelaDeTeste(
    (medida, ritmo, faixa) =>
        (ritmo == _blitz ? 0.30 : 0.20) +
        (medida.sobeComORating ? 0.02 : -0.02) * faixa,
  ),
);

/// Uma contagem com [x] em [n] e a [margem] pedida (Σ(x − taxa × n)² posto em
/// Σx²).
ContagemDaMedida _casos(int x, int n, {double margem = 0}) {
  // Com Σxn = Σn² = 0, a margem é 2 × √Σx² ÷ Σn.
  final raiz = margem * n / 2;
  return ContagemDaMedida(
    partidas: n,
    somaX: x,
    somaN: n,
    somaXX: (raiz * raiz).round(),
    somaXN: 0,
    somaNN: 0,
  );
}

Matcher _faixa(num de, num ate) => isA<FaixaDoNivel>()
    .having((f) => f.de, 'de', closeTo(de, 0.01))
    .having((f) => f.ate, 'ate', closeTo(ate, 0.01));

void main() {
  test('as faixas e os ritmos', () {
    expect([799, 800, 999, 1000, 2399, 2400].map(faixaDoRating), [
      null,
      0,
      0,
      1,
      7,
      null,
    ]);
    expect(textoDaFaixa(0), '800–999');
    expect(textoDaFaixa(7), '2200–2399');
    expect([179, 180, 479, 480, 1499, 1500].map(RitmoDaTabela.dosSegundos), [
      null,
      _blitz,
      _blitz,
      _rapida,
      _rapida,
      null,
    ]);
    expect(RitmoDaPartida.values.map(RitmoDaTabela.da), [
      _blitz,
      _rapida,
      _rapida,
    ]);
  });

  group('leitor', () {
    double taxa(MedidaDaPartida m, RitmoDaTabela r, int f) => 0.1;
    final boa = tabelaDeTeste(taxa);

    test('lê o cabeçalho e as células', () {
      expect(_tabela.mes, '2026-11');
      expect(_tabela.rede, 'nn-000000000000.nnue');
      expect(_tabela.partidasPorCelula, 1000);
      expect(_tabela.data, '2026-12-28');
      expect(_tabela.linha(MedidaDaPartida.punir, _rapida, 2), (
        partidas: 2000,
        somaX: 100,
        somaN: 1000,
        margem: 0.01,
        alisada: 0.24,
      ));
      final semCaso = boa.replaceFirst('0.010000', '-');
      expect(
        TabelaDeNiveis.ler(semCaso)
            .linha(MedidaDaPartida.abertura, _blitz, 0)
            .margem,
        null,
      );
    });

    test('cortada em qualquer ponto, lança', () {
      // Os cortes da última linha, um a um, e os das outras, de 97 em 97.
      for (var fim = 0; fim < boa.length; fim++) {
        if (fim % 97 != 0 && fim < boa.length - 60) continue;
        expect(
          () => TabelaDeNiveis.ler(boa.substring(0, fim)),
          throwsFormatException,
          reason: 'corte em $fim',
        );
      }
    });

    test('de outra versão, com outros nós ou com linha a menos, lança', () {
      Matcher diz(String texto) => throwsA(
        isA<FormatException>().having((e) => e.message, 'mensagem', texto),
      );
      expect(
        () =>
            TabelaDeNiveis.ler(tabelaDeTeste(taxa, versao: versaoDaTabela + 1)),
        diz('Tabela na versão ${versaoDaTabela + 1}'),
      );
      expect(
        () => TabelaDeNiveis.ler(tabelaDeTeste(taxa, nos: 50000)),
        diz(
          'Tabela feita com 50000 nós por posição; o app usa $nosPorPosicao: '
          'gere de novo',
        ),
      );
      final linhas = boa.split('\n');
      expect(
        () => TabelaDeNiveis.ler(([...linhas]..removeAt(40)).join('\n')),
        throwsFormatException,
      );
      // Trocada por outra: continua com 128 linhas.
      expect(
        () => TabelaDeNiveis.ler(([...linhas]..[40] = linhas[41]).join('\n')),
        throwsFormatException,
      );
      expect(
        () => TabelaDeNiveis.ler(boa.replaceFirst('0.100000', '0.x')),
        throwsFormatException,
      );
    });
  });

  group('nível', () {
    test('no meio da escala, os ratings a até uma margem da taxa', () {
      // Punir no blitz: 0,30 em 900 e mais 0,01 a cada 100. 0,36 é 1500; com
      // 0,02 de margem, de 1300 a 1700.
      expect(
        _tabela.nivel(MedidaDaPartida.punir, {
          _blitz: _casos(360, 1000, margem: 0.02),
        }),
        _faixa(1300, 1700),
      );
      // Entre dois centros: 0,365 é 1550.
      expect(
        _tabela.nivel(MedidaDaPartida.punir, {
          _blitz: _casos(365, 1000, margem: 0.01),
        }),
        _faixa(1450, 1650),
      );
      // Abertura desce: 0,24 é 1500.
      expect(
        _tabela.nivel(MedidaDaPartida.abertura, {
          _blitz: _casos(240, 1000, margem: 0.02),
        }),
        _faixa(1300, 1700),
      );
    });

    test('perto da ponta, corta nela; fora da escala, encosta', () {
      // Punir: 0,31 é 1000 e 0,43 é 2200.
      NivelPorRating punir(int x) => _tabela.nivel(MedidaDaPartida.punir, {
        _blitz: _casos(x, 1000, margem: 0.02),
      });
      expect(punir(320), _faixa(1000, 1300));
      expect(punir(420), _faixa(1900, 2200));
      expect(punir(100), _faixa(1000, 1000));
      expect(punir(900), _faixa(2200, 2200));
      // Abertura, ao contrário: errar muito é a ponta de baixo.
      NivelPorRating abertura(int x) => _tabela.nivel(
        MedidaDaPartida.abertura,
        {_blitz: _casos(x, 1000, margem: 0.02)},
      );
      expect(abertura(900), _faixa(1000, 1000));
      expect(abertura(10), _faixa(2200, 2200));
    });

    test('600 pontos ainda é nível; mais, é largo demais', () {
      NivelPorRating com(double margem) => _tabela.nivel(
        MedidaDaPartida.punir,
        {_blitz: _casos(3600, 10000, margem: margem)},
      );
      expect(com(0.0299), _faixa(1201, 1799));
      expect(com(0.0301), isA<NivelLargoDemais>());
    });

    test('numa linha reta: dentro da margem, largo; fora, a ponta', () {
      final reta = TabelaDeNiveis.ler(tabelaDeTeste((_, _, _) => 0.1));
      NivelPorRating com(int x) => reta.nivel(MedidaDaPartida.finalDaPartida, {
        _blitz: _casos(x, 1000, margem: 0.01),
      });
      expect(com(100), isA<NivelLargoDemais>());
      expect(com(50), _faixa(2200, 2200));
      expect(com(200), _faixa(1000, 1000));
    });

    test('dois ritmos: a escala é a média deles, pelos casos da pessoa', () {
      // Punir: blitz 0,36 e rápida 0,26 em 1500. Com 600 e 400 casos, 0,32.
      final casos = {
        _blitz: _casos(200, 600, margem: 0),
        _rapida: _casos(120, 400, margem: 0),
      };
      expect(
        _tabela.taxaEsperada(
          MedidaDaPartida.punir,
          1500,
          pesos: {_blitz: 600, _rapida: 400},
        ),
        closeTo(0.32, 1e-9),
      );
      expect(_tabela.nivel(MedidaDaPartida.punir, casos), _faixa(1500, 1500));
    });

    test('poucos casos não têm nível: 300 lances, ou 50 partidas', () {
      NivelPorRating com(MedidaDaPartida medida, int n) =>
          _tabela.nivel(medida, {_blitz: _casos(n ~/ 3, n)});
      expect(com(MedidaDaPartida.punir, 299), isA<PoucasParaONivel>());
      expect(com(MedidaDaPartida.punir, 300), isA<FaixaDoNivel>());
      expect(com(MedidaDaPartida.converter, 49), isA<PoucasParaONivel>());
      expect(com(MedidaDaPartida.converter, 50), isA<FaixaDoNivel>());
      expect(_tabela.nivel(MedidaDaPartida.punir, {}), isA<PoucasParaONivel>());
    });

    test('salvar nunca tem nível', () {
      expect(MedidaDaPartida.values.where((m) => !m.temNivel), [
        MedidaDaPartida.salvar,
      ]);
      expect(
        _tabela.nivel(MedidaDaPartida.salvar, {_blitz: _casos(300, 1000)}),
        isA<MedidaSemNivel>(),
      );
    });
  });

  group('normal do rating', () {
    ComparacaoComORating comparar(MedidaDaPartida medida, int x, int n) =>
        _tabela.normal(medida, {
          _blitz: _casos(x, n, margem: 0.02),
        }, rating: 1500).comparacao;

    test('melhor, igual e pior, para o lado bom de cada medida', () {
      // Em 1500: punir 0,36, abertura 0,24 e salvar 0,24.
      const punir = MedidaDaPartida.punir;
      expect(comparar(punir, 390, 1000), ComparacaoComORating.melhor);
      expect(comparar(punir, 380, 1000), ComparacaoComORating.igual);
      expect(comparar(punir, 340, 1000), ComparacaoComORating.igual);
      expect(comparar(punir, 330, 1000), ComparacaoComORating.pior);
      const abertura = MedidaDaPartida.abertura;
      expect(comparar(abertura, 210, 1000), ComparacaoComORating.melhor);
      expect(comparar(abertura, 270, 1000), ComparacaoComORating.pior);
      // A taxa de salvar desce com o rating, mas salvar mais é melhor.
      const salvar = MedidaDaPartida.salvar;
      expect(comparar(salvar, 270, 1000), ComparacaoComORating.melhor);
      expect(comparar(salvar, 210, 1000), ComparacaoComORating.pior);
    });

    test('poucas, e sem nenhum caso', () {
      expect(
        comparar(MedidaDaPartida.punir, 200, 299),
        ComparacaoComORating.poucas,
      );
      expect(
        comparar(MedidaDaPartida.salvar, 40, 49),
        ComparacaoComORating.poucas,
      );
      expect(_tabela.normal(MedidaDaPartida.relogio, {}, rating: 1500), (
        normal: null,
        comparacao: ComparacaoComORating.poucas,
      ));
    });

    test('rating fora da tabela usa a ponta', () {
      double? normal(int rating) => _tabela.normal(MedidaDaPartida.punir, {
        _blitz: _casos(300, 1000),
      }, rating: rating).normal;
      expect(normal(600), closeTo(0.30, 1e-9));
      expect(normal(900), closeTo(0.30, 1e-9));
      expect(normal(1000), closeTo(0.31, 1e-9));
      expect(normal(2300), closeTo(0.44, 1e-9));
      expect(normal(2900), closeTo(0.44, 1e-9));
    });
  });
}
