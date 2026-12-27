// A leitura das partidas do Chess.com e do Lichess (C02a), com as amostras
// inventadas de test/amostras/partidas_online/: nenhuma veio dos sites.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/erro_da_rede.dart';
import 'package:icheckmate/dominio/leitura_de_partidas.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/partidas_do_chess_com.dart';
import 'package:icheckmate/dominio/partidas_do_lichess.dart';
import 'package:icheckmate/dominio/repertorio.dart';

const _pasta = 'test/amostras/partidas_online';
const _eu = 'JOGADOR_exemplo';

LeituraDePartidas _doChessCom() => lerMesDoChessCom((
  bytes: File('$_pasta/chess_com_mes.json').readAsBytesSync(),
  nome: _eu,
));

LeituraDePartidas _doLichess() => lerPartidasDoLichess((
  bytes: File('$_pasta/lichess.ndjson').readAsBytesSync(),
  nome: _eu,
));

final Matcher _respostaInvalida = throwsA(
  isA<ErroDaRede>().having((e) => e.codigo, 'codigo', 'resposta_invalida'),
);

typedef _Fim = (ResultadoDaPartida, FimDaPartida);

List<_Fim> _fins(Iterable<PartidaOnline> partidas) => [
  for (final p in partidas) (p.resultado, p.fim),
];

void main() {
  const vitoria = ResultadoDaPartida.vitoria;
  const derrota = ResultadoDaPartida.derrota;
  const empate = (ResultadoDaPartida.empate, FimDaPartida.empate);

  group('Chess.com', () {
    test('os meses, do mais novo para o mais velho', () {
      final meses = lerMesesDoChessCom(
        File('$_pasta/chess_com_meses.json').readAsBytesSync(),
      );
      expect(
        [for (final m in meses) (m.ano, m.mes)],
        [(2026, 11), (2026, 10), (2026, 9)],
      );
      expect(meses.first.endereco, endsWith('/games/2026/11'));
    });

    test('cada result vira o resultado e o motivo de quem perdeu', () {
      expect(_fins(_doChessCom().partidas.take(16)), [
        for (final fim in [
          FimDaPartida.mate,
          FimDaPartida.desistencia,
          FimDaPartida.tempo,
          FimDaPartida.saiu,
          FimDaPartida.outro,
        ]) ...[(vitoria, fim), (derrota, fim)],
        for (var i = 0; i < 6; i++) empate,
      ]);
    });

    test('só entram as que servem, e uma estragada não derruba as outras', () {
      final lido = _doChessCom();
      // 16 dos resultados, o nome com maiúsculas, sem rated, duas sem
      // time_class e uma sem relógio.
      expect(lido.partidas, hasLength(21));
      // Mais a do FEN, a curta, a dos outros e as duas estragadas.
      expect(lido.passaram, 26);
      expect(lido.lidas, 24);
    });

    test('o ritmo pelo time_control, sem time_class', () {
      final [rapida, blitz, semRelogio] = _doChessCom().partidas.sublist(18);
      expect(
        (rapida.ritmo, rapida.segundosIniciais, rapida.acrescimo),
        (RitmoDaPartida.rapida, 300, 10),
      );
      expect(
        (blitz.ritmo, blitz.segundosIniciais, blitz.acrescimo),
        (RitmoDaPartida.blitz, 180, 2),
      );
      expect(semRelogio.relogios, isEmpty);
    });

    test('a cor, os ratings, a data, os lances e o relógio', () {
      final [branca, preta, ...] = _doChessCom().partidas;
      expect(branca.cor, CorDoRepertorio.brancas);
      expect((branca.meuRating, branca.ratingDele), (1201, 1101));
      expect(branca.data, DateTime.utc(2026, 11, 5, 15));
      expect(branca.endereco, 'https://www.chess.com/game/live/9000001');
      expect(branca.sans, ['e4', 'e5', 'Nf3', 'Nc6', 'Bc4', 'Bc5']);
      // O 1º é 0:04:59.1: com a fração de segundo.
      expect(branca.relogios, [29910, 29810, 29620, 29420, 29130, 28830]);
      expect(preta.cor, CorDoRepertorio.pretas);
      expect((preta.meuRating, preta.ratingDele), (1202, 1102));
    });

    test('resposta que não é o JSON esperado', () {
      for (final corpo in ['', '<html>', '[]', '{"games": 3}', '{"code": 0}']) {
        expect(
          () => lerMesDoChessCom((bytes: utf8.encode(corpo), nome: _eu)),
          _respostaInvalida,
          reason: corpo,
        );
        expect(
          () => lerMesesDoChessCom(utf8.encode(corpo)),
          _respostaInvalida,
          reason: corpo,
        );
      }
      expect(
        () => lerMesesDoChessCom(utf8.encode('{"archives": ["x"]}')),
        _respostaInvalida,
      );
      expect(
        () => lerMesDoChessCom((bytes: [0xFF, 0xFE], nome: _eu)),
        _respostaInvalida,
      );
    });
  });

  group('Lichess', () {
    test('cada status; timeout é quem saiu, e não o tempo', () {
      expect(_fins(_doLichess().partidas), [
        (vitoria, FimDaPartida.mate),
        (derrota, FimDaPartida.desistencia),
        (vitoria, FimDaPartida.tempo),
        (vitoria, FimDaPartida.saiu),
        (derrota, FimDaPartida.saiu),
        (derrota, FimDaPartida.tempo),
        (vitoria, FimDaPartida.outro),
        empate,
        empate,
        empate,
        (vitoria, FimDaPartida.mate),
        (vitoria, FimDaPartida.mate),
        (vitoria, FimDaPartida.desistencia),
      ]);
    });

    test('só entram as que servem', () {
      final lido = _doLichess();
      // Mais a curta e a dos outros; e as duas estragadas, que não se leem.
      expect(lido.passaram, 17);
      expect(lido.lidas, 15);
      expect(lido.partidas.map((p) => p.ritmo).toSet(), {
        RitmoDaPartida.blitz,
        RitmoDaPartida.rapida,
        RitmoDaPartida.classica,
      });
    });

    test('o endereço, a data, o berserk e o relógio', () {
      final partidas = _doLichess().partidas;
      final primeira = partidas.first;
      expect(primeira.endereco, 'https://lichess.org/lich0001');
      expect(primeira.data, DateTime.utc(2026, 11, 20, 15));
      expect((primeira.segundosIniciais, primeira.acrescimo), (180, 2));
      expect((primeira.meuRating, primeira.ratingDele), (1501, 1451));
      expect(primeira.relogios, [18000, 17900, 17800, 17700, 17600, 17500]);
      expect(
        (partidas[10].meuBerserk, partidas[10].berserkDele),
        (true, false),
      );
      expect(
        (partidas[11].meuBerserk, partidas[11].berserkDele),
        (false, true),
      );
      // Um relógio a mais no fim é cortado; sem `clocks`, vazio.
      expect(partidas[11].relogios, hasLength(6));
      expect(partidas[12].relogios, isEmpty);
    });

    test('uma página no lugar das partidas: nenhuma se lê', () {
      final lido = lerPartidasDoLichess((
        bytes: utf8.encode('<html>\n</html>\n'),
        nome: _eu,
      ));
      expect((lido.passaram, lido.lidas), (2, 0));
    });
  });

  test(
    'o nome dos adversários não aparece no arquivo, e ele se lê de volta',
    () {
      final guardadas = {
        SiteDePartidas.chessCom: PartidasDaConta(
          nome: 'jogador_exemplo',
          partidas: _doChessCom().partidas,
        ),
        SiteDePartidas.lichess: PartidasDaConta(
          nome: 'jogador_exemplo',
          partidas: _doLichess().partidas,
        ),
      };
      final texto = jsonDasPartidas(guardadas);
      expect(texto, contains('jogador_exemplo'));
      expect(texto, isNot(contains('rival_')));
      expect(texto, isNot(contains('oponente_')));

      final lidas = partidasDoJson(texto);
      expect(jsonDasPartidas(lidas), texto);
      expect(lidas[SiteDePartidas.lichess]!.partidas.last.relogios, isEmpty);
    },
  );

  test('arquivo de outra versão: vazio; estragado: erro sem os dados', () {
    expect(partidasDoJson('{"versao": 2, "contas": {}}'), isEmpty);
    for (final texto in [
      '',
      '[]',
      '{"versao": 1}',
      '{"versao": 1, "contas": {"lichess": {"nome": "segredo"}}}',
    ]) {
      expect(
        () => partidasDoJson(texto),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            isNot(contains('segredo')),
          ),
        ),
      );
    }
  });

  test('o nome de usuário: espaços, "@" e o que vale', () {
    expect(limparConta('  @Fulano '), 'Fulano');
    expect(limparConta('fulano'), 'fulano');
    for (final nome in ['ab', 'A_b-9', 'a' * 30]) {
      expect(contaValida(nome), isTrue, reason: nome);
    }
    for (final nome in ['a', 'a' * 31, 'a b', 'a.b', 'joão', 'a/b', '']) {
      expect(contaValida(nome), isFalse, reason: nome);
    }
  });
}
