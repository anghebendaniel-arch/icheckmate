/// A leitura do que a API pública do Chess.com devolve (C02a): a lista dos
/// meses e as partidas de um mês.
library;

import 'dart:convert';

import 'package:dartchess/dartchess.dart';

import 'erro_da_rede.dart';
import 'leitura_de_partidas.dart';
import 'partida_online.dart';
import 'repertorio.dart';

/// Um mês com partidas.
typedef MesDoChessCom = ({String endereco, int ano, int mes});

/// O mês de [data] como um número que só cresce, para comparar.
int numeroDoMes(int ano, int mes) => ano * 12 + mes;

final _fimDoMes = RegExp(r'/(\d{4})/(\d{2})$');

/// Os meses, do mais novo para o mais velho.
List<MesDoChessCom> lerMesesDoChessCom(List<int> bytes) {
  final meses = _doJson(bytes, 'archives').map((endereco) {
    final fim = endereco is String ? _fimDoMes.firstMatch(endereco) : null;
    if (fim == null) throw const ErroDaRede(ErroDaRede.respostaInvalida);
    return (
      endereco: endereco! as String,
      ano: int.parse(fim[1]!),
      mes: int.parse(fim[2]!),
    );
  }).toList();
  return meses..sort(
    (a, b) => numeroDoMes(b.ano, b.mes).compareTo(numeroDoMes(a.ano, a.mes)),
  );
}

/// As partidas de um mês em que um dos lados é [nome].
LeituraDePartidas lerMesDoChessCom(({List<int> bytes, String nome}) pedido) =>
    lerCadaUma(
      _doJson(pedido.bytes, 'games'),
      (item) => _lerPartida(item! as Map<String, Object?>, pedido.nome),
    );

List<Object?> _doJson(List<int> bytes, String campo) {
  try {
    final dados = jsonDecode(textoDaResposta(bytes));
    if (dados is Map && dados[campo] is List) return dados[campo] as List;
  } on FormatException {
    // O JSON não abre: cai no erro de baixo, sem a mensagem, que cita o texto.
  }
  throw const ErroDaRede(ErroDaRede.respostaInvalida);
}

PartidaLida? _lerPartida(Map<String, Object?> jogo, String nome) {
  if (jogo['rules'] != 'chess' || jogo['rated'] == false) return null;
  final tempo = _tempoDe(jogo['time_control']! as String);
  final ritmo = switch (jogo['time_class']) {
    'bullet' || 'daily' => null,
    'blitz' => RitmoDaPartida.blitz,
    'rapid' => RitmoDaPartida.rapida,
    _ => _ritmoDe(tempo),
  };
  if (ritmo == null || tempo == null) return null;

  final lido = PgnGame.parsePgn(jogo['pgn']! as String);
  final brancas = jogo['white']! as Map<String, Object?>;
  final pretas = jogo['black']! as Map<String, Object?>;
  final CorDoRepertorio cor;
  if (mesmaConta(brancas['username']! as String, nome)) {
    cor = CorDoRepertorio.brancas;
  } else if (mesmaConta(pretas['username']! as String, nome)) {
    cor = CorDoRepertorio.pretas;
  } else {
    return (partida: null);
  }
  final (eu, ele) = cor == CorDoRepertorio.brancas
      ? (brancas, pretas)
      : (pretas, brancas);
  final (resultado, fim) = _resultado(
    eu['result']! as String,
    ele['result']! as String,
  );
  final lances = lido.moves.mainline().toList();
  final sans = [for (final l in lances) l.san];
  if (lido.headers.containsKey('FEN')) return (partida: null);
  conferirLances(sans);
  final partida = PartidaOnline(
    site: SiteDePartidas.chessCom,
    endereco: jogo['url']! as String,
    data: DateTime.fromMillisecondsSinceEpoch(
      (jogo['end_time']! as int) * 1000,
      isUtc: true,
    ),
    cor: cor,
    resultado: resultado,
    fim: fim,
    ritmo: ritmo,
    segundosIniciais: tempo.inicial,
    acrescimo: tempo.acrescimo,
    meuRating: eu['rating']! as int,
    ratingDele: ele['rating']! as int,
    meuBerserk: false,
    berserkDele: false,
    sans: sans,
    relogios: _relogios(lances),
  );
  return (partida: sans.length < minimoDeMeiosLances ? null : partida);
}

typedef _Tempo = ({int inicial, int acrescimo});

/// "300" e "180+2"; nulo com "/", que é a partida por dia.
_Tempo? _tempoDe(String texto) {
  if (texto.contains('/')) return null;
  final partes = texto.split('+').map(int.parse).toList();
  return (inicial: partes[0], acrescimo: partes.length > 1 ? partes[1] : 0);
}

/// Sem `time_class`: a conta do site, com 40 lances. Nulo para bullet e por dia.
RitmoDaPartida? _ritmoDe(_Tempo? tempo) {
  if (tempo == null) return null;
  final segundos = tempo.inicial + 40 * tempo.acrescimo;
  if (segundos < 180) return null;
  return segundos < 600 ? RitmoDaPartida.blitz : RitmoDaPartida.rapida;
}

const _empates = {
  'agreed',
  'repetition',
  'stalemate',
  'insufficient',
  '50move',
  'timevsinsufficient',
};

(ResultadoDaPartida, FimDaPartida) _resultado(String eu, String ele) {
  if (eu == 'win') return (ResultadoDaPartida.vitoria, _fimDe(ele));
  if (ele == 'win') return (ResultadoDaPartida.derrota, _fimDe(eu));
  if (_empates.contains(eu) && _empates.contains(ele)) {
    return (ResultadoDaPartida.empate, FimDaPartida.empate);
  }
  throw const FormatException('Partida sem vencedor nem empate');
}

FimDaPartida _fimDe(String deQuemPerdeu) => switch (deQuemPerdeu) {
  'checkmated' => FimDaPartida.mate,
  'resigned' => FimDaPartida.desistencia,
  'timeout' => FimDaPartida.tempo,
  'abandoned' => FimDaPartida.saiu,
  _ => FimDaPartida.outro,
};

/// O `[%clk]` de cada lance, em centésimos; vazia se algum não tem.
List<int> _relogios(List<PgnNodeData> lances) {
  final relogios = <int>[];
  for (final lance in lances) {
    final relogio = (lance.comments ?? const [])
        .map((c) => PgnComment.fromPgn(c).clock)
        .nonNulls
        .firstOrNull;
    if (relogio == null) return const [];
    relogios.add(relogio.inMilliseconds ~/ 10);
  }
  return relogios;
}
