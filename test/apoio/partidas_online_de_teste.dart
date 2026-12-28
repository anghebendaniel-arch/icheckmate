// Partidas online inventadas (C02a), a rede falsa e os corpos como os dois sites
// os mandam. Usado pelos testes e pelos cenários do emulador: nada daqui veio
// de uma conta de verdade.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart' show ValueChanged;
import 'package:icheckmate/app/rede_das_partidas.dart';
import 'package:icheckmate/dominio/erro_da_rede.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/repertorio.dart';

const contaDeExemplo = 'jogador_exemplo';

/// O dia dos testes e dos cenários: fixo, para o ano das datas não mudar.
DateTime hojeDosTestes() => DateTime(2026, 12, 27, 12);

var _proxima = 0;

/// Uma partida: por padrão, vitória de brancas por desistência, no Chess.com,
/// sem relógio.
PartidaOnline partida({
  String lances = 'e4 e5 Nf3 Nc6',
  SiteDePartidas site = SiteDePartidas.chessCom,
  String? endereco,
  DateTime? data,
  CorDoRepertorio cor = CorDoRepertorio.brancas,
  ResultadoDaPartida resultado = ResultadoDaPartida.vitoria,
  FimDaPartida? fim,
  RitmoDaPartida ritmo = RitmoDaPartida.blitz,
  int segundosIniciais = 300,
  int acrescimo = 0,
  int meuRating = 1210,
  int ratingDele = 1200,
  bool meuBerserk = false,
  bool berserkDele = false,
  List<int> relogios = const [],
}) => PartidaOnline(
  site: site,
  endereco:
      endereco ??
      (site == SiteDePartidas.chessCom
          ? 'https://www.chess.com/game/live/${_proxima++}'
          : 'https://lichess.org/${_proxima++}'),
  data: data ?? DateTime.utc(2026, 12, 10, 15),
  cor: cor,
  resultado: resultado,
  fim:
      fim ??
      (resultado == ResultadoDaPartida.empate
          ? FimDaPartida.empate
          : FimDaPartida.desistencia),
  ritmo: ritmo,
  segundosIniciais: segundosIniciais,
  acrescimo: acrescimo,
  meuRating: meuRating,
  ratingDele: ratingDele,
  meuBerserk: meuBerserk,
  berserkDele: berserkDele,
  sans: lances.split(' '),
  relogios: relogios,
);

/// [quantas] partidas iguais, uma por hora a partir de [data], para trás.
List<PartidaOnline> variasPartidas(
  int quantas, {
  required DateTime data,
  String prefixo = 'x',
  SiteDePartidas site = SiteDePartidas.chessCom,
}) => [
  for (var i = 0; i < quantas; i++)
    partida(
      site: site,
      endereco: site == SiteDePartidas.chessCom
          ? 'https://www.chess.com/game/live/$prefixo$i'
          : 'https://lichess.org/$prefixo$i',
      data: data.subtract(Duration(hours: i)),
    ),
];

/// O mesmo conjunto sempre: 76 partidas de três meses, com relógio em todas. De
/// pretas, 36 Caro-Kann acima da média e outras com menos; de brancas, 24.
List<PartidaOnline> partidasDeExemplo({String prefixo = 'ex'}) {
  const advance = 'e4 c6 d4 d5 e5 Bf5 Nf3 e6 Be2 c5 O-O Nc6';
  const exchange = 'e4 c6 d4 d5 exd5 cxd5 Bd3 Nc6 c3 Nf6 Bf4 Bg4';
  const classical = 'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Bf5 Ng3 Bg6';
  const gambitoDaDama = 'd4 d5 c4 e6 Nc3 Nf6 Bg5 Be7';
  const indiaDoRei = 'd4 Nf6 c4 g6 Nc3 Bg7 e4 d6';
  const italiana = 'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d3 d6';
  const london = 'd4 d5 Bf4 Nf6 e3 e6 Nf3 c5';
  const vienna = 'e4 e5 Nc3 Nf6 f4 d5';
  // Lances, cor, vitórias, empates e derrotas.
  const grupos = [
    (advance, CorDoRepertorio.pretas, 15, 1, 2),
    (exchange, CorDoRepertorio.pretas, 8, 1, 4),
    (classical, CorDoRepertorio.pretas, 3, 0, 2),
    (gambitoDaDama, CorDoRepertorio.pretas, 2, 0, 9),
    (indiaDoRei, CorDoRepertorio.pretas, 1, 0, 4),
    (italiana, CorDoRepertorio.brancas, 8, 1, 5),
    (london, CorDoRepertorio.brancas, 3, 1, 4),
    (vienna, CorDoRepertorio.brancas, 1, 0, 1),
  ];
  const fins = [
    FimDaPartida.desistencia,
    FimDaPartida.mate,
    FimDaPartida.tempo,
    FimDaPartida.desistencia,
    FimDaPartida.saiu,
  ];
  final partidas = <PartidaOnline>[];
  for (final (lances, cor, vitorias, empates, derrotas) in grupos) {
    for (final (resultado, quantas) in [
      (ResultadoDaPartida.vitoria, vitorias),
      (ResultadoDaPartida.empate, empates),
      (ResultadoDaPartida.derrota, derrotas),
    ]) {
      for (var i = 0; i < quantas; i++) {
        final n = partidas.length;
        final sans = completarPartida(lances.split(' '), 34, n);
        partidas.add(
          partida(
            lances: sans.join(' '),
            endereco: 'https://www.chess.com/game/live/$prefixo$n',
            // Outubro, novembro e dezembro, longe da virada do mês.
            data: DateTime.utc(2026, 10 + i % 3, 5 + n % 12, 15, n % 60),
            cor: cor,
            resultado: resultado,
            fim: resultado == ResultadoDaPartida.empate
                ? null
                : fins[(n + i) % fins.length],
            ratingDele: 1150 + n % 9 * 10,
            relogios: _relogios(sans.length, cor, n),
          ),
        );
      }
    }
  }
  return partidas..sort(daMaisNova);
}

/// Completa a linha até [ate] meios-lances com lances legais quaisquer, sempre
/// os mesmos para a mesma [semente].
List<String> completarPartida(List<String> sans, int ate, int semente) {
  final saida = [...sans];
  Position posicao = Chess.initial;
  for (final san in sans) {
    posicao = posicao.play(posicao.parseSan(san)!);
  }
  var sorteio = semente * 7919 + 17;
  while (saida.length < ate && !posicao.isGameOver) {
    final lances = [
      for (final MapEntry(key: de, value: para) in posicao.legalMoves.entries)
        for (final casa in para.squares)
          if (posicao.board.roleAt(de) != Role.pawn ||
              !SquareSet.backranks.has(casa))
            NormalMove(from: de, to: casa),
    ];
    if (lances.isEmpty) break;
    sorteio = (sorteio * 1103515245 + 12345) & 0x7fffffff;
    final (seguinte, san) = posicao.makeSan(
      lances[(sorteio >> 8) % lances.length],
    );
    saida.add(san);
    posicao = seguinte;
  }
  return saida;
}

/// 5 minutos para cada um; a pessoa gasta mais tempo que o adversário.
List<int> _relogios(int lances, CorDoRepertorio cor, int n) {
  final restam = [30000, 30000];
  final eu = cor == CorDoRepertorio.brancas ? 0 : 1;
  return [
    for (var i = 0; i < lances; i++)
      restam[i % 2] -= (i % 2 == eu ? 520 : 410) + (i * 37 + n * 13) % 300,
  ];
}

// Os corpos, como os sites os mandam.

const _chessCom = 'https://api.chess.com/pub/player';

/// A resposta da lista de meses; do mais velho para o mais novo.
Uint8List corpoDosMeses(
  Iterable<(int, int)> meses, {
  String conta = contaDeExemplo,
}) => _bytes(
  jsonEncode({
    'archives': [
      for (final (ano, mes) in meses) enderecoDoMes(ano, mes, conta),
    ],
  }),
);

String enderecoDoMes(int ano, int mes, [String conta = contaDeExemplo]) =>
    '$_chessCom/$conta/games/$ano/${'$mes'.padLeft(2, '0')}';

Uint8List corpoDoMes(
  Iterable<PartidaOnline> partidas, {
  String conta = contaDeExemplo,
  String ritmo = 'blitz',
}) => _bytes(
  jsonEncode({
    'games': [
      for (final (i, p) in partidas.indexed)
        _jogoDoChessCom(p, conta, ritmo, i),
    ],
  }),
);

Map<String, Object> _jogoDoChessCom(
  PartidaOnline p,
  String conta,
  String ritmo,
  int i,
) {
  final motivo = switch (p.fim) {
    FimDaPartida.mate => 'checkmated',
    FimDaPartida.desistencia => 'resigned',
    FimDaPartida.tempo => 'timeout',
    FimDaPartida.saiu => 'abandoned',
    FimDaPartida.outro => 'outro',
    FimDaPartida.empate => 'agreed',
  };
  final (eu, ele) = switch (p.resultado) {
    ResultadoDaPartida.vitoria => ('win', motivo),
    ResultadoDaPartida.derrota => (motivo, 'win'),
    ResultadoDaPartida.empate => (motivo, motivo),
  };
  final daPessoa = {'username': conta, 'rating': p.meuRating, 'result': eu};
  final doOutro = {
    'username': 'adversario_$i',
    'rating': p.ratingDele,
    'result': ele,
  };
  final brancas = p.cor == CorDoRepertorio.brancas;
  return {
    'url': p.endereco,
    'pgn': _pgn(p),
    'time_control': '${p.segundosIniciais}+${p.acrescimo}',
    'end_time': p.data.millisecondsSinceEpoch ~/ 1000,
    'rated': true,
    'time_class': ritmo,
    'rules': 'chess',
    'white': brancas ? daPessoa : doOutro,
    'black': brancas ? doOutro : daPessoa,
  };
}

String _pgn(PartidaOnline p) {
  final texto = StringBuffer('[Event "Live Chess"]\n\n');
  for (final (i, san) in p.sans.indexed) {
    texto.write('${i ~/ 2 + 1}${i.isEven ? '.' : '...'} $san ');
    if (p.relogios.isEmpty) continue;
    final c = p.relogios[i];
    texto.write(
      '{[%clk 0:${'${c ~/ 6000}'.padLeft(2, '0')}:'
      '${'${c ~/ 100 % 60}'.padLeft(2, '0')}.${c ~/ 10 % 10}]} ',
    );
  }
  return '$texto*\n';
}

Uint8List corpoDoLichess(
  Iterable<PartidaOnline> partidas, {
  String conta = contaDeExemplo,
}) => _bytes(
  [
    for (final (i, p) in partidas.indexed)
      '${jsonEncode(_jogoDoLichess(p, conta, i))}\n',
  ].join(),
);

Map<String, Object> _jogoDoLichess(PartidaOnline p, String conta, int i) {
  final brancas = p.cor == CorDoRepertorio.brancas;
  final daPessoa = {
    'user': {'name': conta, 'id': conta.toLowerCase()},
    'rating': p.meuRating,
  };
  final doOutro = {
    'user': {'name': 'adversario_$i', 'id': 'adversario_$i'},
    'rating': p.ratingDele,
  };
  return {
    'id': p.endereco.split('/').last,
    'rated': true,
    'variant': 'standard',
    'speed': 'blitz',
    'createdAt': p.data.millisecondsSinceEpoch,
    'lastMoveAt': p.data.millisecondsSinceEpoch + 600000,
    'status': 'resign',
    'players': {
      'white': brancas ? daPessoa : doOutro,
      'black': brancas ? doOutro : daPessoa,
    },
    if (p.resultado != ResultadoDaPartida.empate)
      'winner': (p.resultado == ResultadoDaPartida.vitoria) == brancas
          ? 'white'
          : 'black',
    'moves': p.sans.join(' '),
    'clock': {'initial': p.segundosIniciais, 'increment': p.acrescimo},
    if (p.relogios.isNotEmpty) 'clocks': p.relogios,
  };
}

Uint8List _bytes(String texto) => Uint8List.fromList(utf8.encode(texto));

/// A rede dos testes: responde o que estiver em [respostas] e anota os
/// [pedidos]. As chaves: "meses/conta", o endereço do mês e "lichess/conta".
class RedeFalsa {
  /// Os bytes, ou o [ErroDaRede] a lançar. Sem resposta: 404.
  final Map<String, Object> respostas = {};

  /// O pedido fica esperando até o completer; "Cancelar" o termina com erro.
  final Map<String, Completer<void>> segurar = {};
  final List<String> pedidos = [];

  /// O `since` do último pedido ao Lichess.
  DateTime? desde;
  int abertas = 0;
  int fechadas = 0;

  ConexaoDasPartidas abrir() {
    abertas++;
    return _ConexaoFalsa(this);
  }

  /// Responde como o Chess.com, com cada mês das [partidas].
  void porNoChessCom(
    Iterable<PartidaOnline> partidas, {
    String conta = contaDeExemplo,
  }) {
    final porMes = <(int, int), List<PartidaOnline>>{};
    for (final p in partidas) {
      porMes.putIfAbsent((p.data.year, p.data.month), () => []).add(p);
    }
    final meses = porMes.keys.toList()
      ..sort((a, b) => (a.$1 * 12 + a.$2).compareTo(b.$1 * 12 + b.$2));
    respostas['meses/$conta'] = corpoDosMeses(meses, conta: conta);
    for (final MapEntry(key: (ano, mes), value: doMes) in porMes.entries) {
      respostas[enderecoDoMes(ano, mes, conta)] = corpoDoMes(
        doMes,
        conta: conta,
      );
    }
  }

  void porNoLichess(
    Iterable<PartidaOnline> partidas, {
    String conta = contaDeExemplo,
  }) => respostas['lichess/$conta'] = corpoDoLichess(partidas, conta: conta);
}

class _ConexaoFalsa implements ConexaoDasPartidas {
  _ConexaoFalsa(this._rede);

  final RedeFalsa _rede;
  final Completer<void> _fechou = Completer<void>();

  Future<Uint8List> _responder(String chave) async {
    _rede.pedidos.add(chave);
    if (_rede.segurar[chave] case final espera?) {
      await Future.any([espera.future, _fechou.future]);
    }
    if (_fechou.isCompleted) {
      throw const ErroDaRede(ErroDaRede.conexaoFalhou);
    }
    return switch (_rede.respostas[chave]) {
      final Uint8List bytes => bytes,
      null => throw const ErroDaRede.status(404),
      final erro => throw erro,
    };
  }

  @override
  Future<Uint8List> mesesDoChessCom(String conta) =>
      _responder('meses/${conta.toLowerCase()}');

  @override
  Future<Uint8List> mesDoChessCom(String endereco) => _responder(endereco);

  @override
  Future<Uint8List> partidasDoLichess(
    String conta, {
    DateTime? desde,
    required ValueChanged<int> aoChegar,
  }) async {
    _rede.desde = desde;
    final bytes = await _responder('lichess/${conta.toLowerCase()}');
    final linhas = bytes.where((b) => b == 10).length;
    for (var i = 1; i <= linhas; i++) {
      aoChegar(i);
    }
    return bytes;
  }

  @override
  void fechar() {
    _rede.fechadas++;
    if (!_fechou.isCompleted) _fechou.complete();
  }
}
