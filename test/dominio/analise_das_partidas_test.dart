// Os cálculos de "Minhas partidas" (C02a): pontos, veredito, aberturas, teoria e
// relógio. As aberturas e a teoria usam as bases de verdade.
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/aberturas_das_partidas.dart';
import 'package:icheckmate/dominio/analise_das_partidas.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/partidas_do_chess_com.dart';
import 'package:icheckmate/dominio/partidas_do_lichess.dart';
import 'package:icheckmate/dominio/placar.dart';
import 'package:icheckmate/dominio/relogio_das_partidas.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import '../apoio/arvore_de_teste.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/partidas_online_de_teste.dart';

const _brancas = CorDoRepertorio.brancas;
const _pretas = CorDoRepertorio.pretas;
const _derrota = ResultadoDaPartida.derrota;

void main() {
  late final BaseDeAberturas aberturas;
  late final BaseDeLances lances;
  setUpAll(() {
    aberturas = baseDeAberturasDeVerdade();
    lances = baseDeLancesDeVerdade();
  });

  AnaliseDasPartidas analisar(List<PartidaOnline> partidas) => analisarPartidas(
    (partidas: partidas, aberturas: aberturas, lances: lances),
  );

  List<AberturaJogada> asDe(CorDoRepertorio cor, List<PartidaOnline> ps) =>
      analisar(ps).aberturas![cor]!.aberturas;

  group('pontos e veredito', () {
    test('vitórias e metade dos empates, sobre as partidas', () {
      const placar = Placar(vitorias: 145, empates: 15, derrotas: 140);
      expect(placar.partidas, 300);
      expect(placar.pontos, closeTo(0.5083, 0.0001));
      expect(const Placar().pontos, isNull);
    });

    test('as três faixas e "poucas", com a borda de 98 ÷ √n', () {
      Veredito de(int v, int d, double media) =>
          vereditoDe(Placar(vitorias: v, derrotas: d), media);
      expect(de(29, 0, 0.1), Veredito.poucas);
      // 49 partidas: 14 pontos para cada lado.
      expect(de(49, 0, 0.86), Veredito.naMedia);
      expect(de(49, 0, 0.859), Veredito.acima);
      expect(de(0, 49, 0.14), Veredito.naMedia);
      expect(de(0, 49, 0.141), Veredito.abaixo);
    });

    test('de uma cor só: a outra fica sem pontos e sem aberturas', () {
      final analise = analisar([for (var i = 0; i < 3; i++) partida()]);
      expect(analise.porCor[_pretas]!.pontos, isNull);
      expect(analise.aberturas![_pretas]!.aberturas, isEmpty);
      expect(analise.aberturas![_pretas]!.emOutras, 0);
      expect(analise.aberturas![_brancas]!.aberturas, hasLength(1));
    });
  });

  group('grupo e variante', () {
    test('o London System é um grupo só, dentro de qualquer outro', () {
      for (final (nome, variante) in [
        ('London System', ''),
        ('London System, with Bd3', 'with Bd3'),
        ('London System: Poisoned Pawn Variation', 'Poisoned Pawn Variation'),
        ("Queen's Pawn Game: London System", ''),
        ("Queen's Pawn Game: London System, with e6", 'with e6'),
        ('Indian Defense: London System', ''),
        ('Indian Defense: Accelerated London System', ''),
        (
          "Queen's Pawn Game: Accelerated London System, "
              'Steinitz Countergambit, Morris Countergambit',
          'Steinitz Countergambit',
        ),
      ]) {
        expect(grupoDaAbertura(nome), (
          grupo: 'London System',
          variante: variante,
        ), reason: nome);
      }
    });

    test('o grupo acaba no ":" ou na vírgula, e a variante, na seguinte', () {
      for (final (nome, grupo, variante) in [
        (
          'Caro-Kann Defense: Advance Variation, Short Variation',
          'Caro-Kann Defense',
          'Advance Variation',
        ),
        ('Caro-Kann Defense', 'Caro-Kann Defense', ''),
        (
          "Queen's Indian Defense, with e3, Bb4+ Line",
          "Queen's Indian Defense",
          'with e3',
        ),
        (
          'Vienna Gambit, with Max Lange Defense: Steinitz Gambit',
          'Vienna Game',
          'Vienna Gambit',
        ),
        ('Vienna Game: Vienna Gambit', 'Vienna Game', 'Vienna Gambit'),
      ]) {
        expect(grupoDaAbertura(nome), (
          grupo: grupo,
          variante: variante,
        ), reason: nome);
      }
    });

    test('o Vienna Gambit com 2... Nc6 e com 2... Nf6: mesmo grupo e mesma '
        'variante', () {
      final nomes = {
        for (final sans in ['e4 e5 Nc3 Nc6 f4', 'e4 e5 Nc3 Nf6 f4'])
          PartidaJogada(partida(lances: sans), aberturas).nome,
      };
      expect(nomes, {(grupo: 'Vienna Game', variante: 'Vienna Gambit')});
    });

    test('variantes com 2 partidas ou mais; o resto em "outras"', () {
      final [caro] = asDe(_pretas, [
        for (final sans in [
          'e4 c6 d4 d5 e5',
          'e4 c6 d4 d5 e5',
          'e4 c6 d4 d5 e5',
          'e4 c6 d4 d5 exd5 cxd5',
          'e4 c6 d4 d5 exd5 cxd5',
          'e4 c6 d4 d5 f3',
          'e4 c6 a3 a6',
        ])
          partida(lances: sans, cor: _pretas),
      ]);
      expect(caro.nome, 'Caro-Kann Defense');
      expect(
        [for (final v in caro.variantes) (v.nome, v.placar.partidas)],
        [('Advance Variation', 3), ('Exchange Variation', 2)],
      );
      expect(caro.emOutrasVariantes, 2);
    });
  });

  group('suas aberturas', () {
    test('da mais jogada à menos; com menos de 3 ou sem nome, no resto', () {
      final partidas = [
        for (var i = 0; i < 3; i++) partida(lances: 'e4 e5 Nc3 Nf6'),
        for (var i = 0; i < 3; i++) partida(lances: 'd4 d5 Bf4 Nf6'),
        for (var i = 0; i < 4; i++) partida(lances: 'e4 e5 Nf3 Nc6 Bc4 Bc5'),
        for (var i = 0; i < 2; i++) partida(lances: 'c4 e5 Nc3 Nf6'),
      ];
      final brancas = analisar(partidas).aberturas![_brancas]!;
      expect(
        [for (final a in brancas.aberturas) a.nome],
        ['Italian Game', 'London System', 'Vienna Game'],
      );
      expect(brancas.emOutras, 2);
    });

    test('a posição da abertura por transposição, pela linha mais repetida', () {
      // A francesa do avanço, por 1. e4 e6 e por 1. d4 e6 2. e4: a posição é a
      // de depois de 1. e4 e6 (2 lances) ou de 1. d4 e6 2. e4 (3).
      final [francesa] = asDe(_pretas, [
        partida(lances: 'e4 e6 d4 d5 e5 c5', cor: _pretas),
        partida(lances: 'd4 e6 e4 d5 e5 c5', cor: _pretas),
        partida(lances: 'd4 e6 e4 d5 Nc3 Nf6', cor: _pretas),
      ]);
      expect(francesa.nome, 'French Defense');
      expect([for (final l in francesa.linha!) l.san], ['d4', 'e6', 'e4']);
      expect(francesa.chave, chaveDepoisDe('d4 e6 e4'));
      expect(francesa.linha!.last.destino, francesa.chave);
      expect(francesa.nomeDaPosicao!.nome, startsWith('French Defense'));
    });

    test('empate na posição: a mais curta', () {
      final [francesa] = asDe(_pretas, [
        partida(lances: 'd4 e6 e4 d5', cor: _pretas),
        partida(lances: 'e4 e6 d4 d5', cor: _pretas),
        partida(lances: 'd4 e6 e4 d5', cor: _pretas),
        partida(lances: 'e4 e6 d4 d5', cor: _pretas),
      ]);
      expect([for (final l in francesa.linha!) l.san], ['e4', 'e6']);
    });

    test('linha que repete posição não serve; só com elas, fica sem linha', () {
      const volta = 'Nf3 Nf6 Ng1 Ng8 e4 c6 d4 d5';
      final comOutra = asDe(_pretas, [
        for (var i = 0; i < 3; i++) partida(lances: volta, cor: _pretas),
        partida(lances: 'e4 c6 d4 d5', cor: _pretas),
      ]).single;
      expect([for (final l in comOutra.linha!) l.san], ['e4', 'c6']);
      final soElas = asDe(_pretas, [
        for (var i = 0; i < 3; i++) partida(lances: volta, cor: _pretas),
      ]).single;
      expect(soElas.linha, isNull);
      expect(soElas.chave, chaveDepoisDe('e4 c6'));
    });

    test('rating médio dos adversários separado por site', () {
      final [italiana] = asDe(_brancas, [
        for (final (site, rating) in [
          (SiteDePartidas.chessCom, 1180),
          (SiteDePartidas.chessCom, 1190),
          (SiteDePartidas.lichess, 1460),
        ])
          partida(
            lances: 'e4 e5 Nf3 Nc6 Bc4 Bc5',
            site: site,
            ratingDele: rating,
          ),
      ]);
      expect(italiana.adversarios, {
        SiteDePartidas.chessCom: 1185,
        SiteDePartidas.lichess: 1460,
      });
    });
  });

  group('teoria, com a base de verdade', () {
    /// Italiana: teoria até 3... Bc5; 4. h3 não é, e 4. c3 é.
    const dentro = 'e4 e5 Nf3 Nc6 Bc4 Bc5';

    test('a média, quem saiu primeiro e quem acabou dentro dela', () {
      final chaves = [
        for (final p in posicoesDaLinha('$dentro h3 a5')) chaveDaPosicao(p),
      ];
      final teoria = lances.lancesDeTeoria(chaves);
      expect(teoria, 6, reason: '4. h3 não é teoria');
      final [italiana] = asDe(_brancas, [
        partida(lances: '$dentro h3 a5'), // a pessoa saiu
        partida(lances: '$dentro c3 a5'), // o adversário saiu
        partida(lances: dentro), // acabou dentro
      ]);
      expect((italiana.teoria!.eu, italiana.teoria!.ele), (1, 1));
      expect(italiana.teoria!.lances, closeTo((6 + 7 + 6) / 3 / 2, 0.001));
    });

    test('de pretas, o meio-lance ímpar é da pessoa', () {
      final [italiana] = asDe(_pretas, [
        for (var i = 0; i < 3; i++)
          partida(lances: '$dentro c3 a5', cor: _pretas),
      ]);
      expect((italiana.teoria!.eu, italiana.teoria!.ele), (3, 0));
    });

    test(
      'meses com 5 partidas ou mais, os 6 últimos; com um só, sem barras',
      () {
        List<PartidaOnline> doMes(int ano, int mes, int quantas) => [
          for (var i = 0; i < quantas; i++)
            partida(lances: dentro, data: DateTime.utc(ano, mes, 10 + i, 15)),
        ];
        TeoriaDaAbertura teoriaDe(List<PartidaOnline> ps) =>
            asDe(_brancas, ps).single.teoria!;
        expect(
          [
            for (final m in teoriaDe([
              for (var mes = 5; mes <= 12; mes++)
                ...doMes(2025, mes, mes == 11 ? 4 : 5),
              ...doMes(2026, 1, 6),
            ]).meses)
              (m.ano, m.mes, m.lances),
          ],
          [
            (2025, 7, 3.0),
            (2025, 8, 3.0),
            (2025, 9, 3.0),
            (2025, 10, 3.0),
            (2025, 12, 3.0),
            (2026, 1, 3.0),
          ],
        );
        expect(
          teoriaDe([...doMes(2026, 1, 9), ...doMes(2026, 2, 4)]).meses,
          isEmpty,
        );
      },
    );
  });

  group('relógio', () {
    RelogioDasPartidas de(List<PartidaOnline> ps) => RelogioDasPartidas.de(ps);
    const seis = 'e4 e5 Nf3 Nc6 Bc4 Bc5';

    test('sem acréscimo: o 1º lance de cada lado não conta', () {
      final relogio = de([
        partida(
          lances: seis,
          relogios: [29900, 29000, 29700, 28500, 29300, 28100],
        ),
      ]);
      expect(relogio.porLance!.eu, closeTo((2 + 4) / 2, 0.001));
      expect(relogio.porLance!.eles, closeTo((5 + 4) / 2, 0.001));
      expect(relogio.noComeco, relogio.porLance);
    });

    test('com acréscimo; quem está em berserk não o ganha; mínimo de 0', () {
      PartidaOnline com({bool meu = false}) => partida(
        lances: seis,
        cor: _pretas,
        acrescimo: 2,
        meuBerserk: meu,
        relogios: [18000, 18000, 18100, 17900, 18400, 17800],
      );
      // Pretas: 1 s a menos no relógio e 2 s de acréscimo.
      expect(de([com()]).porLance!.eu, closeTo(3, 0.001));
      expect(de([com(meu: true)]).porLance!.eu, closeTo(1, 0.001));
      // Brancas: 1 s de tempo e depois −1, que vira 0.
      expect(de([com()]).porLance!.eles, closeTo(0.5, 0.001));
    });

    test('"nos 10 primeiros" vai do 2º ao 10º', () {
      const lances =
          'Nf3 Nf6 Ng1 Ng8 Nf3 Nf6 Ng1 Ng8 Nf3 Nf6 Ng1 Ng8 '
          'Nf3 Nf6 Ng1 Ng8 Nf3 Nf6 Ng1 Ng8 Nf3 Nf6 Ng1 Ng8';
      var meu = 30000;
      final relogio = de([
        partida(
          lances: lances,
          relogios: [
            for (var i = 0; i < 24; i++)
              // 1 s até o 10º lance e 7 s do 11º em diante.
              i.isOdd ? 30000 : (meu -= i ~/ 2 < 10 ? 100 : 700),
          ],
        ),
      ]);
      expect(relogio.noComeco!.eu, closeTo(1, 0.001));
      expect(relogio.porLance!.eu, closeTo((9 * 1 + 2 * 7) / 11, 0.001));
    });

    test(
      'partida sem relógio fica fora; nenhuma com relógio, sem os pares',
      () {
        const relogios = [29900, 29000, 29700, 28500];
        final uma = partida(relogios: relogios);
        expect(de([uma, partida()]).porLance, de([uma]).porLance);
        expect(de([partida()]).porLance, isNull);
        expect(de([partida()]).noComeco, isNull);
      },
    );

    List<PartidaOnline> derrotas(int todas, int noTempo) => [
      for (var i = 0; i < todas; i++)
        partida(
          resultado: _derrota,
          fim: i < noTempo ? FimDaPartida.tempo : FimDaPartida.mate,
        ),
    ];

    test('as três frases das derrotas no tempo', () {
      expect(de(derrotas(140, 35)).umaEmCada, 4);
      expect(de(derrotas(10, 5)).umaEmCada, 2);
      expect(de(derrotas(21, 2)).umaEmCada, isNull, reason: '10,5 vira 11');
      expect(de(derrotas(20, 2)).umaEmCada, 10);
      expect(de(derrotas(10, 6)).umaEmCada, isNull, reason: 'mais da metade');
      final nenhuma = de(derrotas(10, 0));
      expect((nenhuma.umaEmCada, nenhuma.derrotasNoTempo), (null, 0));
    });

    test('no tempo em cada 100: só com 20 derrotas de cada lado', () {
      List<PartidaOnline> vitorias(int n, int noTempo) => [
        for (var i = 0; i < n; i++)
          partida(fim: i < noTempo ? FimDaPartida.tempo : FimDaPartida.mate),
      ];
      expect(de([...derrotas(20, 5), ...vitorias(25, 5)]).noTempo, (
        eu: 25.0,
        eles: 20.0,
      ));
      expect(de([...derrotas(19, 5), ...vitorias(25, 5)]).noTempo, isNull);
      expect(de([...derrotas(20, 5), ...vitorias(19, 5)]).noTempo, isNull);
    });
  });

  test('como a pessoa perdeu, do maior ao menor, sem os zerados', () {
    final analise = analisar([
      for (final fim in [
        FimDaPartida.outro,
        FimDaPartida.mate,
        FimDaPartida.saiu,
        FimDaPartida.mate,
      ])
        partida(resultado: _derrota, fim: fim),
      partida(fim: FimDaPartida.tempo),
    ]);
    expect(analise.comoPerdeu, [
      (fim: FimDaPartida.mate, derrotas: 2),
      (fim: FimDaPartida.saiu, derrotas: 1),
      (fim: FimDaPartida.outro, derrotas: 1),
    ]);
  });

  test('sem as bases, o resto aparece', () {
    final ps = partidasDeExemplo();
    final sem = analisarPartidas((partidas: ps, aberturas: null, lances: null));
    expect(sem.aberturas, isNull);
    expect(sem.geral.partidas, ps.length);
    final semLances = analisarPartidas((
      partidas: ps,
      aberturas: aberturas,
      lances: null,
    ));
    expect(semLances.comTeoria, isFalse);
    expect(semLances.aberturas![_pretas]!.aberturas.first.teoria, isNull);
  });

  test('o conjunto dos cenários tem o que as capturas mostram', () {
    final ps = partidasDeExemplo();
    final analise = analisar(ps);
    expect(ps.length, greaterThanOrEqualTo(60));
    expect(analise.relogio.noTempo, isNotNull);
    expect(analise.relogio.porLance, isNotNull);
    final caro = analise.aberturas![_pretas]!.aberturas.first;
    expect(caro.nome, 'Caro-Kann Defense');
    expect(caro.placar.partidas, greaterThanOrEqualTo(30));
    expect(caro.veredito, Veredito.acima);
    expect(caro.variantes.length, greaterThanOrEqualTo(2));
    expect(caro.teoria!.meses, hasLength(3));
    expect(ps.every((p) => p.relogios.isNotEmpty), isTrue);
  });

  // Os testes de tela rodam tudo na mesma linha: se algo não pudesse ir de um
  // isolate a outro, só o celular mostraria.
  test('a leitura e os cálculos pela linha separada de verdade, com as duas '
      'bases de verdade; 300 partidas', () async {
    final ps = [
      for (var i = 0; i < 4; i++) ...partidasDeExemplo(prefixo: 'v$i-'),
    ].take(300).toList();
    final doChessCom = await compute(lerMesDoChessCom, (
      bytes: corpoDoMes(ps),
      nome: contaDeExemplo,
    ));
    expect(doChessCom.partidas, hasLength(300));
    final doLichess = await compute(lerPartidasDoLichess, (
      bytes: corpoDoLichess(ps),
      nome: contaDeExemplo,
    ));
    expect(doLichess.partidas, hasLength(300));
    expect(
      await compute(lerMesesDoChessCom, corpoDosMeses([(2026, 11)])),
      hasLength(1),
    );
    final guardadas = {
      SiteDePartidas.chessCom: PartidasDaConta(
        nome: contaDeExemplo,
        partidas: doChessCom.partidas,
      ),
    };
    final texto = await compute(jsonDasPartidas, guardadas);
    final lidas = await compute(partidasDoJson, texto);
    final relogio = Stopwatch()..start();
    final analise = await compute(analisarPartidas, (
      partidas: lidas[SiteDePartidas.chessCom]!.partidas,
      aberturas: aberturas,
      lances: lances,
    ));
    // ignore: avoid_print, o tempo medido vai para o resumo da sprint
    print('análise de 300 partidas: ${relogio.elapsedMilliseconds} ms');
    expect(analise.geral.partidas, 300);
    expect(analise.aberturas![_pretas]!.aberturas.first.linha, isNotEmpty);
  });
}
