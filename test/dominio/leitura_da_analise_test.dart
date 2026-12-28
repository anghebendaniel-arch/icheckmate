// O que a análise completa diz da pessoa (C02b2): o rating dela, as centenas, o
// que foge do normal, os números e o lugar de "você" nas barras.
import 'package:flutter_test/flutter_test.dart';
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
    LeituraDaAnalise ler(
      Map<MedidaDaPartida, ContagemDaMedida> casos, {
      TabelaDeNiveis? tabela,
    }) => LeituraDaAnalise(_soma(casos), (
      valor: 1500,
      estimado: false,
    ), tabela ?? _tudoIgual);
    Iterable<MedidaDaPartida> medidas(LeituraDaAnalise l) =>
        l.asQueFogem.map((m) => m.medida);

    test('no máximo 3, da que mais foge para a que menos foge', () {
      final leitura = ler({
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
      final larga = ler({
        MedidaDaPartida.meioJogo: _mil(26),
        MedidaDaPartida.punir: _mil(28, desvio: 20),
      });
      expect(medidas(larga).first, MedidaDaPartida.meioJogo);
    });

    test('empate: a ordem do enum', () {
      final leitura = ler({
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

    test('poucos casos, faixa larga demais ou sem a tabela: nada a dizer', () {
      final poucas = ler({
        MedidaDaPartida.meioJogo: const ContagemDaMedida.daPartida(90, 100),
        // Longe do normal, mas a tabela é igual em todos os ratings: a faixa
        // seria a escala inteira.
        MedidaDaPartida.abertura: _mil(22, desvio: 10),
      });
      expect(poucas.medidas[MedidaDaPartida.meioJogo]!.poucas, isTrue);
      expect(poucas.medidas[MedidaDaPartida.abertura]!.poucas, isTrue);
      expect(poucas.medidas[MedidaDaPartida.punir]!.poucas, isTrue);
      expect(poucas.asQueFogem, isEmpty);
      expect(poucas.soPoucas, isTrue);
      expect(ler({MedidaDaPartida.relogio: _mil(20)}).soPoucas, isFalse);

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
