// O que a análise completa diz da pessoa (C02b2): o rating dela, as centenas, o
// que foge do normal, os números e o lugar de "você" nas barras.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/leitura_da_analise.dart';
import 'package:icheckmate/dominio/medidas_da_partida.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/tabela_de_niveis.dart';

import '../apoio/partidas_online_de_teste.dart';
import '../apoio/tabela_de_niveis_de_teste.dart';

const _lichess = SiteDePartidas.lichess;
const _chessCom = SiteDePartidas.chessCom;
const _blitz = RitmoDaPartida.blitz;
const _rapida = RitmoDaPartida.rapida;

/// [quantas] partidas, a 1ª com [rating] e as seguintes com 10 a menos cada.
List<PartidaOnline> _de(
  SiteDePartidas site,
  int quantas,
  int rating, [
  RitmoDaPartida ritmo = _blitz,
]) => [
  for (var i = 0; i < quantas; i++)
    partida(site: site, ritmo: ritmo, meuRating: rating - 10 * i),
];

/// Uma soma com [casos] (x, n) numa partida só de cada: a margem vem do
/// [espalhadas], quantas partidas de n iguais e x alternado.
SomaDaAnalise _soma(Map<MedidaDaPartida, ContagemDaMedida> casos) =>
    SomaDaAnalise()..somar(partida(), {...nenhumaMedida, ...casos});

/// [partidas] pares de partidas com [n] casos e x igual a [x] ± [desvio].
ContagemDaMedida _casos({
  required int partidas,
  required int x,
  required int n,
  required int desvio,
}) {
  var soma = ContagemDaMedida.vazia;
  for (var i = 0; i < partidas; i++) {
    soma =
        soma +
        ContagemDaMedida.daPartida(x + desvio, n) +
        ContagemDaMedida.daPartida(x - desvio, n);
  }
  return soma;
}

/// 1000 lances, com a taxa pedida (de 100) e a margem de 2 × desvio ÷ 10 ÷ √10.
ContagemDaMedida _mil(int emCem, {int desvio = 5}) =>
    _casos(partidas: 5, x: emCem, n: 100, desvio: desvio);

LeituraDaAnalise _ler(
  Map<MedidaDaPartida, ContagemDaMedida> casos, {
  TabelaDeNiveis? tabela,
  int rating = 1500,
}) => LeituraDaAnalise(_soma(casos), (
  valor: rating,
  estimado: false,
), tabela ?? _tudoIgual);

/// 30 em 100 até o rating de 900, e 1 a menos a cada 100 pontos, até 16.
final _desce = TabelaDeNiveis.ler(tabelaDeTeste((_, _, f) => 0.3 - 0.02 * f));

/// Todas as medidas com 20 em 100 em qualquer rating.
final _tudoIgual = TabelaDeNiveis.ler(tabelaDeTeste((_, _, _) => 0.2));

void main() {
  group('o rating da pessoa', () {
    test(
      '10 do Lichess bastam: o da mais nova, no ritmo com mais partidas',
      () {
        expect(
          ratingDaPessoa([
            ..._de(_chessCom, 50, 900),
            ..._de(_lichess, 4, 1700, _rapida),
            ..._de(_lichess, 6, 1510),
          ]),
          (valor: 1510, estimado: false),
        );
        expect(
          ratingDaPessoa([
            ..._de(_lichess, 4, 1510),
            ..._de(_lichess, 6, 1700, _rapida),
          ]),
          (valor: 1700, estimado: false),
        );
        // Empate: blitz. A clássica conta com a rápida.
        expect(
          ratingDaPessoa([
            ..._de(_lichess, 3, 1800, RitmoDaPartida.classica),
            ..._de(_lichess, 2, 1700, _rapida),
            ..._de(_lichess, 5, 1510),
          ])!.valor,
          1510,
        );
      },
    );

    test('menos de 10: estimado pelas do Chess.com, na dezena', () {
      expect(
        ratingDaPessoa([..._de(_lichess, 9, 2000), ..._de(_chessCom, 2, 1210)]),
        // 760 + 0,66 × 1210 = 1558,6.
        (valor: 1560, estimado: true),
      );
      expect(
        ratingDaPessoa(_de(_chessCom, 2, 1210, _rapida)),
        // 670 + 0,76 × 1210 = 1589,6.
        (valor: 1590, estimado: true),
      );
      expect(
        ratingDaPessoa([
          ..._de(_chessCom, 1, 1000, RitmoDaPartida.classica),
          ..._de(_chessCom, 1, 1000, _rapida),
          ..._de(_chessCom, 1, 1500),
        ]),
        (valor: 1430, estimado: true),
      );
    });

    test('poucas do Lichess e nenhuma do Chess.com: o de lá; sem nenhuma, '
        'nulo', () {
      expect(ratingDaPessoa(_de(_lichess, 1, 1333)), (
        valor: 1333,
        estimado: false,
      ));
      expect(ratingDaPessoa(const []), isNull);
    });
  });

  group('a faixa da pessoa em "Rating dos adversários"', () {
    test('na escala do site dela, com as bordas, sem converter', () {
      for (final (rating, chessCom, lichess) in [
        (699, FaixaDeRating.ate1199, FaixaDeRating.ate1199),
        (700, FaixaDeRating.de1200a1399, FaixaDeRating.ate1199),
        (999, FaixaDeRating.de1200a1399, FaixaDeRating.ate1199),
        (1000, FaixaDeRating.de1400a1599, FaixaDeRating.ate1199),
        (1199, FaixaDeRating.de1400a1599, FaixaDeRating.ate1199),
        (1200, FaixaDeRating.de1400a1599, FaixaDeRating.de1200a1399),
        (1300, FaixaDeRating.de1600a1799, FaixaDeRating.de1200a1399),
        (1400, FaixaDeRating.de1600a1799, FaixaDeRating.de1400a1599),
        (1600, FaixaDeRating.de1800a1999, FaixaDeRating.de1600a1799),
        (1899, FaixaDeRating.de1800a1999, FaixaDeRating.de1800a1999),
        (1900, FaixaDeRating.de2000a2199, FaixaDeRating.de1800a1999),
        (2199, FaixaDeRating.de2000a2199, FaixaDeRating.de2000a2199),
        (2200, FaixaDeRating.de2200, FaixaDeRating.de2200),
      ]) {
        expect(faixaDaPessoa(_de(_chessCom, 1, rating)), chessCom);
        expect(faixaDaPessoa(_de(_lichess, 1, rating)), lichess);
      }
      // Convertido, 1250 nas rápidas viraria 1620: a faixa seguinte.
      final rapidas = _de(_chessCom, 2, 1250, _rapida);
      expect(ratingDaPessoa(rapidas)!.valor, 1620);
      expect(faixaDaPessoa(rapidas), FaixaDeRating.de1400a1599);
    });

    test('com os dois sites, a mesma escolha do rating; sem partidas, '
        'nula', () {
      expect(
        faixaDaPessoa([..._de(_chessCom, 50, 900), ..._de(_lichess, 10, 1810)]),
        FaixaDeRating.de1800a1999,
      );
      expect(
        faixaDaPessoa([..._de(_chessCom, 2, 900), ..._de(_lichess, 9, 1810)]),
        FaixaDeRating.de1200a1399,
      );
      expect(
        faixaDaPessoa([
          ..._de(_chessCom, 2, 900),
          ..._de(_chessCom, 3, 1350, _rapida),
        ]),
        FaixaDeRating.de1600a1799,
        reason: 'o ritmo mais jogado',
      );
      expect(faixaDaPessoa(const []), isNull);
    });
  });

  group('as centenas', () {
    FaixaEmCentenas faixa(double de, double ate, int rating) =>
        emCentenas(FaixaDoNivel(de, ate), rating);

    test('cada ponta vai para a mais próxima', () {
      expect(faixa(1782, 2030, 1500), (de: 1800, ate: 2000));
      expect(faixa(1249, 1750, 1500), (de: 1200, ate: 1800));
    });

    test('sem passar para o outro lado do rating', () {
      // 1530 iria a 1500, abaixo de 1520: usa a seguinte.
      expect(faixa(1530, 1790, 1520), (de: 1600, ate: 1800));
      expect(faixa(1210, 1470, 1490), (de: 1200, ate: 1400));
      // Do lado de cada ponta quando o rating está dentro.
      expect(faixa(1470, 1530, 1490), (de: 1400, ate: 1500));
    });

    test('as duas na mesma: 100 para cada lado, menos para o do rating', () {
      expect(faixa(1770, 1820, 1500), (de: 1700, ate: 1900));
      expect(faixa(1770, 1820, 1750), (de: 1800, ate: 1900));
      expect(faixa(1770, 1820, 1840), (de: 1700, ate: 1800));
      expect(faixa(1000, 1030, 1000), (de: 1000, ate: 1100));
      expect(faixa(2160, 2200, 2170), (de: 2100, ate: 2200));
    });

    test('encosta na ponta quem chega a ela sem arredondar', () {
      expect(faixa(1000, 1000, 1500), (de: null, ate: 1000));
      expect(faixa(1000, 1390, 1500), (de: null, ate: 1400));
      expect(faixa(2200, 2200, 1500), (de: 2200, ate: null));
      expect(faixa(1910, 2200, 1500), (de: 1900, ate: null));
      expect(faixa(1910, 2188, 1500), (de: 1900, ate: 2200));
      expect(faixa(1012, 1390, 1500), (de: 1000, ate: 1400));
    });

    test('nas duas pontas, a aberta não pode incluir o rating da pessoa', () {
      expect(faixa(1910, 2200, 2300), (de: 1900, ate: 2200));
      expect(faixa(1000, 1400, 950), (de: 1000, ate: 1400));
      expect(faixa(1000, 1400, 1200), (de: 1000, ate: 1400));
    });
  });

  group('o que foge do normal', () {
    Iterable<MedidaDaPartida> medidas(LeituraDaAnalise l) =>
        l.asQueFogem.map((m) => m.medida);

    test('no máximo 3, da que mais foge para a que menos foge', () {
      final leitura = _ler({
        MedidaDaPartida.meioJogo: _mil(26), // 6 a mais
        MedidaDaPartida.finalDaPartida: _mil(10), // 10 a menos
        MedidaDaPartida.punir: _mil(28), // 8 a mais
        MedidaDaPartida.converter: _mil(21), // dentro da margem
        MedidaDaPartida.relogio: _mil(25), // 5 a mais
      });
      expect(medidas(leitura), [
        MedidaDaPartida.finalDaPartida,
        MedidaDaPartida.punir,
        MedidaDaPartida.meioJogo,
      ]);
      expect(
        [for (final m in leitura.asQueFogem) m.comparacao],
        [
          ComparacaoComORating.melhor,
          ComparacaoComORating.melhor,
          ComparacaoComORating.pior,
        ],
      );
      // Conta a margem, não a diferença.
      final larga = _ler({
        MedidaDaPartida.meioJogo: _mil(26),
        MedidaDaPartida.punir: _mil(28, desvio: 20),
      });
      expect(medidas(larga).first, MedidaDaPartida.meioJogo);
    });

    test('empate: a ordem do enum', () {
      final leitura = _ler({
        MedidaDaPartida.relogio: _mil(10),
        MedidaDaPartida.punir: _mil(10),
        MedidaDaPartida.meioJogo: _mil(10),
      });
      expect(medidas(leitura), [
        MedidaDaPartida.meioJogo,
        MedidaDaPartida.punir,
        MedidaDaPartida.relogio,
      ]);
    });

    test('poucos casos ou sem a tabela: nada a dizer', () {
      final poucas = _ler({
        MedidaDaPartida.meioJogo: const ContagemDaMedida.daPartida(90, 100),
        MedidaDaPartida.abertura: const ContagemDaMedida.daPartida(90, 100),
      });
      expect(poucas.medidas[MedidaDaPartida.meioJogo]!.poucas, isTrue);
      expect(poucas.medidas[MedidaDaPartida.abertura]!.poucas, isTrue);
      expect(poucas.medidas[MedidaDaPartida.punir]!.poucas, isTrue);
      expect(poucas.asQueFogem, isEmpty);
      expect(poucas.soPoucas, isTrue);
      expect(_ler({MedidaDaPartida.relogio: _mil(20)}).soPoucas, isFalse);

      final semTabela = LeituraDaAnalise(
        _soma({MedidaDaPartida.meioJogo: _mil(30)}),
        (valor: 1500, estimado: false),
        null,
      );
      final lida = semTabela.medidas[MedidaDaPartida.meioJogo]!;
      expect((lida.normal, lida.comparacao, lida.foge), (null, null, false));
      expect(lida.total.taxa, 0.3);
      expect(semTabela.asQueFogem, isEmpty);
    });

    test(
      'os casos somam os sites e se separam por cor; cada ritmo pesa pelo que '
      'tem',
      () {
        ContagemDasMedidas com(int x) => {
          ...nenhumaMedida,
          MedidaDaPartida.abertura: ContagemDaMedida.daPartida(x, 10),
        };
        final soma = SomaDaAnalise()
          ..somar(partida(), com(1))
          ..somar(partida(site: _lichess, ritmo: _rapida), com(2))
          ..somar(
            partida(
              cor: CorDoRepertorio.pretas,
              ritmo: RitmoDaPartida.classica,
            ),
            com(4),
          );
        final leitura = LeituraDaAnalise(
          soma,
          (valor: 1500, estimado: false),
          TabelaDeNiveis.ler(
            tabelaDeTeste((_, r, _) => r == RitmoDaTabela.blitz ? 0.1 : 0.4),
          ),
        );
        final lida = leitura.medidas[MedidaDaPartida.abertura]!;
        expect((soma.partidas, lida.total.somaX, lida.total.somaN), (3, 7, 30));
        expect(lida.porCor[CorDoRepertorio.brancas]!.taxa, 0.15);
        expect(lida.porCor[CorDoRepertorio.pretas]!.taxa, 0.4);
        expect(lida.normal, closeTo(0.3, 1e-9));
        expect(leitura.taxaDeQuemTem(lida, 1100), closeTo(0.3, 1e-9));
      },
    );
  });

  group('o nível ao lado da comparação', () {
    // Com a margem de 0,6, uns 60 pontos de cada lado.
    MedidaLida abertura(int emCem, int rating) => _ler(
      {MedidaDaPartida.abertura: _mil(emCem, desvio: 1)},
      rating: rating,
      tabela: _desce,
    ).medidas[MedidaDaPartida.abertura]!;

    test('faixa larga demais: sem nível, e a comparação continua', () {
      // 22 em 100 é a taxa de 1700; a margem de 3,2 dá uns 630 pontos.
      for (final medida in [
        MedidaDaPartida.abertura,
        MedidaDaPartida.errosGraves,
      ]) {
        for (final (rating, comparacao) in [
          (1300, ComparacaoComORating.melhor),
          (1700, ComparacaoComORating.igual),
          (2100, ComparacaoComORating.pior),
        ]) {
          final leitura = _ler(
            {medida: _mil(22)},
            rating: rating,
            tabela: _desce,
          );
          final lida = leitura.medidas[medida]!;
          expect(lida.comparacao, comparacao, reason: '$medida, $rating');
          expect(lida.faixa, isNull);
          expect(lida.lugarNaRegua, isNotNull);
          expect(leitura.asQueFogem, hasLength(lida.foge ? 1 : 0));
        }
      }
    });

    test('fora da escala, só aparece o nível que concorda', () {
      for (final (emCem, rating, comparacao, comNivel) in [
        (35, 850, ComparacaoComORating.pior, false),
        (25, 850, ComparacaoComORating.melhor, true),
        (30, 850, ComparacaoComORating.igual, false),
        (10, 2450, ComparacaoComORating.melhor, false),
        (20, 2450, ComparacaoComORating.pior, true),
        (16, 2450, ComparacaoComORating.igual, false),
        // Nas pontas da escala, o normal ainda tem nível.
        (29, 1000, ComparacaoComORating.igual, true),
        (17, 2200, ComparacaoComORating.igual, true),
      ]) {
        final lida = abertura(emCem, rating);
        expect(lida.comparacao, comparacao, reason: '$emCem, $rating');
        expect(lida.faixa != null, comNivel, reason: '$emCem, $rating');
        expect(lida.lugarNaRegua, isNotNull);
      }
    });
  });

  group('o lugar na régua', () {
    double? lugar(MedidaDaPartida medida, ContagemDaMedida casos) =>
        _ler({medida: casos}).medidas[medida]!.lugarNaRegua;
    // Margem de 3,16 em volta de 20.
    const margem = 3.1622776601683795;

    test('à direita é melhor, também quando menos é melhor', () {
      expect(
        lugar(MedidaDaPartida.punir, _mil(25)),
        closeTo((3 + 5 / margem) / 6, 1e-6),
      );
      expect(
        lugar(MedidaDaPartida.punir, _mil(15)),
        closeTo((3 - 5 / margem) / 6, 1e-6),
      );
      expect(
        lugar(MedidaDaPartida.meioJogo, _mil(15)),
        closeTo((3 + 5 / margem) / 6, 1e-6),
      );
      expect(
        lugar(MedidaDaPartida.meioJogo, _mil(25)),
        closeTo((3 - 5 / margem) / 6, 1e-6),
      );
      // No normal, dentro da parte do meio.
      expect(
        lugar(MedidaDaPartida.punir, _mil(22)),
        closeTo((3 + 2 / margem) / 6, 1e-6),
      );
      expect(lugar(MedidaDaPartida.punir, _mil(20)), closeTo(0.5, 1e-6));
    });

    test('com 3 margens ou mais, encosta na ponta', () {
      expect(lugar(MedidaDaPartida.punir, _mil(60)), 1);
      expect(lugar(MedidaDaPartida.punir, _mil(2, desvio: 1)), 0);
      expect(lugar(MedidaDaPartida.relogio, _mil(60)), 0);
      expect(lugar(MedidaDaPartida.relogio, _mil(2, desvio: 1)), 1);
    });

    test('na folga da margem, a bolinha fica na parte da cor dela', () {
      // 16 partidas de 200 casos, com 10 a mais ou a menos: margem de 2,5.
      for (var x = 20; x < 180; x++) {
        final casos = _casos(partidas: 8, x: x, n: 200, desvio: 10);
        MedidaLida contra(double normal) => _ler(
          {MedidaDaPartida.punir: casos},
          tabela: TabelaDeNiveis.ler(tabelaDeTeste((_, _, _) => normal)),
        ).medidas[MedidaDaPartida.punir]!;
        final naMargem = contra(x / 200 - 0.025);
        expect(naMargem.comparacao, ComparacaoComORating.igual);
        expect(naMargem.lugarNaRegua, lessThanOrEqualTo(4 / 6));
        expect(naMargem.lugarNaRegua, closeTo(4 / 6, 1e-6));
        final umFio = contra(x / 200 - 0.025001);
        expect(umFio.comparacao, ComparacaoComORating.melhor);
        expect(umFio.lugarNaRegua, greaterThanOrEqualTo(4 / 6));
      }
    });

    test('margem 0: no normal, o meio; fugindo, a ponta', () {
      expect(lugar(MedidaDaPartida.punir, _mil(20, desvio: 0)), 0.5);
      expect(lugar(MedidaDaPartida.punir, _mil(21, desvio: 0)), 1);
      expect(lugar(MedidaDaPartida.meioJogo, _mil(21, desvio: 0)), 0);
    });

    test('com poucas ou sem a tabela, nenhum', () {
      expect(
        lugar(
          MedidaDaPartida.meioJogo,
          const ContagemDaMedida.daPartida(90, 100),
        ),
        isNull,
      );
      expect(lugar(MedidaDaPartida.meioJogo, ContagemDaMedida.vazia), isNull);
      expect(
        LeituraDaAnalise(_soma({MedidaDaPartida.meioJogo: _mil(30)}), (
          valor: 1500,
          estimado: false,
        ), null).medidas[MedidaDaPartida.meioJogo]!.lugarNaRegua,
        isNull,
      );
    });
  });

  test('os números: uma casa abaixo de 10; inteiros em punir, converter e '
      'salvar', () {
    const abertura = MedidaDaPartida.abertura;
    expect(numeroEm100(abertura, 0.0391), '3,9');
    expect(numeroEm100(abertura, 0.0994), '9,9');
    expect(numeroEm100(abertura, 0.0996), '10');
    expect(numeroEm100(abertura, 0.154), '15');
    expect(numeroEm100(abertura, 0), '0,0');
    expect(numeroEm100(MedidaDaPartida.relogio, 0.036), '3,6');
    for (final medida in [
      MedidaDaPartida.punir,
      MedidaDaPartida.converter,
      MedidaDaPartida.salvar,
    ]) {
      expect(numeroEm100(medida, 0.036), '4', reason: medida.name);
      expect(numeroEm100(medida, 0.66), '66', reason: medida.name);
    }
  });

  test('a margem e a diferença seguem a casa da medida; o 0 vira "menor '
      'que"', () {
    DiferencaNaTela diferenca(MedidaDaPartida medida, ContagemDaMedida casos) =>
        diferencaNaTela(
          LeituraDaAnalise(_soma({medida: casos}), (
            valor: 1500,
            estimado: false,
          ), _tudoIgual).medidas[medida]!,
        );
    expect(diferenca(MedidaDaPartida.converter, _mil(22)), (
      margem: '3',
      diferenca: '2',
      menorQue: '1',
      podeSerSorte: true,
    ));
    expect(diferenca(MedidaDaPartida.meioJogo, _mil(32)), (
      margem: '3,2',
      diferenca: '12',
      menorQue: '0,1',
      podeSerSorte: false,
    ));
    expect(diferenca(MedidaDaPartida.converter, _mil(20)).diferenca, isNull);
    expect(diferenca(MedidaDaPartida.meioJogo, _mil(20)), (
      margem: '3,2',
      diferenca: null,
      menorQue: '0,1',
      podeSerSorte: true,
    ));
  });

  test('"você" entra antes da 1ª de quem erra menos ou o mesmo', () {
    const taxas = [0.09, 0.08, 0.07, 0.06, 0.05, 0.04];
    expect(lugarDeVoce(taxas, 0.1), 0);
    expect(lugarDeVoce(taxas, 0.075), 2);
    expect(lugarDeVoce(taxas, 0.07), 2);
    expect(lugarDeVoce(taxas, 0.01), 6);
  });

  test('o tempo: 3 s por partida, e a média aos poucos', () {
    expect(tempoDaAnalise(faltam: 300), const Duration(minutes: 15));
    // 10 partidas a 6 s pesam o mesmo que as 10 a 3 s.
    expect(
      tempoDaAnalise(
        faltam: 100,
        vistas: 10,
        gasto: const Duration(minutes: 1),
      ),
      const Duration(seconds: 450),
    );
    expect(tempoDaAnalise(faltam: 0), Duration.zero);
  });
}
