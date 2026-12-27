/// A leitura das partidas que a API pública do Lichess devolve (C02a): um JSON
/// por linha, da mais nova para a mais velha.
library;

import 'dart:convert';

import 'leitura_de_partidas.dart';
import 'partida_online.dart';
import 'repertorio.dart';

/// As partidas em que um dos lados é [nome].
LeituraDePartidas lerPartidasDoLichess(
  ({List<int> bytes, String nome}) pedido,
) => lerCadaUma(
  LineSplitter.split(textoDaResposta(pedido.bytes))
      .where((linha) => linha.trim().isNotEmpty),
  (linha) =>
      _lerPartida(jsonDecode(linha) as Map<String, Object?>, pedido.nome),
);

/// Partidas que não chegaram a acabar.
const _semFim = {'aborted', 'noStart', 'created', 'started'};

PartidaLida? _lerPartida(Map<String, Object?> jogo, String nome) {
  if (jogo['variant'] != 'standard' || jogo['rated'] == false) return null;
  if (_semFim.contains(jogo['status'])) return null;
  final ritmo = switch (jogo['speed']) {
    'blitz' => RitmoDaPartida.blitz,
    'rapid' => RitmoDaPartida.rapida,
    'classical' => RitmoDaPartida.classica,
    _ => null,
  };
  if (ritmo == null) return null;

  final jogadores = jogo['players']! as Map<String, Object?>;
  final brancas = jogadores['white']! as Map<String, Object?>;
  final pretas = jogadores['black']! as Map<String, Object?>;
  final CorDoRepertorio cor;
  if (_ehDe(brancas, nome)) {
    cor = CorDoRepertorio.brancas;
  } else if (_ehDe(pretas, nome)) {
    cor = CorDoRepertorio.pretas;
  } else {
    return (partida: null);
  }
  final (eu, ele, minhaCor) = cor == CorDoRepertorio.brancas
      ? (brancas, pretas, 'white')
      : (pretas, brancas, 'black');
  final (resultado, fim) = switch (jogo['winner']) {
    null => (ResultadoDaPartida.empate, FimDaPartida.empate),
    final vencedor => (
      vencedor == minhaCor
          ? ResultadoDaPartida.vitoria
          : ResultadoDaPartida.derrota,
      _fimDe(jogo['status']! as String),
    ),
  };
  final lances = (jogo['moves'] as String? ?? '').trim();
  final sans = lances.isEmpty ? const <String>[] : lances.split(' ');
  conferirLances(sans);
  final relogio = jogo['clock']! as Map<String, Object?>;
  // Pode vir um a mais, o de quem não chegou a jogar.
  final relogios = (jogo['clocks'] as List?)?.cast<int>() ?? const <int>[];
  final partida = PartidaOnline(
    site: SiteDePartidas.lichess,
    endereco: 'https://lichess.org/${jogo['id']! as String}',
    data: DateTime.fromMillisecondsSinceEpoch(
      jogo['createdAt']! as int,
      isUtc: true,
    ),
    cor: cor,
    resultado: resultado,
    fim: fim,
    ritmo: ritmo,
    segundosIniciais: relogio['initial']! as int,
    acrescimo: relogio['increment']! as int,
    meuRating: eu['rating']! as int,
    ratingDele: ele['rating']! as int,
    meuBerserk: eu['berserk'] == true,
    berserkDele: ele['berserk'] == true,
    sans: sans,
    relogios: relogios.length < sans.length
        ? const []
        : relogios.sublist(0, sans.length),
  );
  return (partida: sans.length < minimoDeMeiosLances ? null : partida);
}

bool _ehDe(Map<String, Object?> jogador, String nome) => switch (jogador) {
  {'user': {'id': final String id}} => mesmaConta(id, nome),
  _ => false,
};

/// Aqui, `timeout` é quem saiu da partida; no Chess.com, quem perdeu no tempo.
FimDaPartida _fimDe(String status) => switch (status) {
  'mate' => FimDaPartida.mate,
  'resign' => FimDaPartida.desistencia,
  'outoftime' => FimDaPartida.tempo,
  'timeout' => FimDaPartida.saiu,
  _ => FimDaPartida.outro,
};
