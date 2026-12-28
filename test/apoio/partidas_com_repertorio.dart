// Um repertório de pretas, um de brancas e partidas inventadas que passam por
// eles (C03): à parte de partidasDeExemplo, que outros testes contam. Usado
// pelos testes e pelos cenários 128 a 136.
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import 'partidas_online_de_teste.dart';

const _pretas = CorDoRepertorio.pretas;
const _brancas = CorDoRepertorio.brancas;

const caroKannDasPartidas = (
  nome: 'Caro-Kann para treinar',
  cor: _pretas,
  linhas: [
    'e4 c6 d4 d5 e5 c5 Nf3 Nc6',
    'e4 c6 d4 d5 e5 c5 c3 Nc6',
    'e4 c6 d4 d5 exd5 cxd5 Bd3 Nc6 c3 Nf6',
    'e4 c6 Nf3 d5',
  ],
);

const italianaDasPartidas = (
  nome: 'Italiana',
  cor: _brancas,
  linhas: ['e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d3', 'e4 c5 Nf3 d6 d4'],
);

/// Os lances, a cor, quantas e quanto a pessoa pensou, em segundos, num dos
/// lances dela, contados de 1.
const _grupos = [
  // Você saiu.
  ('e4 c6 d4 d5 e5 Bf5 Nf3 e6', _pretas, 7, null),
  ('e4 e5 Nf3 Nc6 Bc4 Bc5 O-O Nf6', _brancas, 4, null),
  ('e4 c6 d4 d5 exd5 cxd5 Bd3 Nc6 c3 e6', _pretas, 3, null),
  ('e4 c6 Nf3 g6', _pretas, 1, null),
  ('e4 e5 d4 exd4', _brancas, 1, null),
  // O adversário saiu.
  ('e4 c6 d4 d5 e5 c5 dxc5 Nc6', _pretas, 4, (3, 14)),
  ('e4 c6 d4 d5 e5 c5 dxc5 e6', _pretas, 2, (3, 13)),
  ('e4 c6 d4 d5 Nc3 dxe4', _pretas, 5, null),
  ('e4 e6 d4 d5', _brancas, 3, null),
  ('e4 d5 exd5 Qxd5', _brancas, 1, null),
  // Ninguém.
  ('e4 c6 d4 d5 exd5 cxd5 Bd3 Nc6 c3 Nf6 Bf4 Bg4', _pretas, 4, null),
  ('e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d3 d6', _brancas, 3, (4, 21)),
  // Nem passaram.
  ('d4 Nf6 c4 g6', _pretas, 2, null),
  ('d4 d5 Nf3 Nf6', _brancas, 2, null),
];

const quantasPassam = 38;

/// 42 partidas, sempre as mesmas, com relógio em todas; 38 passam pelos dois
/// repertórios.
List<PartidaOnline> partidasComRepertorio() {
  final partidas = <PartidaOnline>[];
  for (final (lances, cor, quantas, demora) in _grupos) {
    for (var i = 0; i < quantas; i++) {
      final n = partidas.length;
      final sans = completarPartida(lances.split(' '), 24, n);
      partidas.add(
        partida(
          lances: sans.join(' '),
          endereco: 'https://www.chess.com/game/live/rep$n',
          data: DateTime.utc(2026, 12, 22 - i * 3, 15, n),
          cor: cor,
          resultado:
              ResultadoDaPartida.values[n % ResultadoDaPartida.values.length],
          fim: switch (n % ResultadoDaPartida.values.length) {
            final r
                when ResultadoDaPartida.values[r] ==
                    ResultadoDaPartida.empate =>
              null,
            _ => const [
              FimDaPartida.desistencia,
              FimDaPartida.mate,
              FimDaPartida.tempo,
              FimDaPartida.saiu,
              FimDaPartida.outro,
            ][n % 5],
          },
          acrescimo: i.isOdd ? 2 : 0,
          segundosIniciais: i.isOdd ? 180 : 300,
          ratingDele: 1180 + n % 7 * 13,
          relogios: _relogios(
            sans.length,
            cor,
            inicial: i.isOdd ? 180 : 300,
            acrescimo: i.isOdd ? 2 : 0,
            demora: demora,
            // Em volta de 4 s.
            meu: (lance) => 3 + (lance + n) % 3,
          ),
        ),
      );
    }
  }
  return partidas..sort(daMaisNova);
}

List<int> _relogios(
  int meiosLances,
  CorDoRepertorio cor, {
  required int inicial,
  required int acrescimo,
  required (int, int)? demora,
  required int Function(int lance) meu,
}) {
  final restam = [inicial * 100, inicial * 100];
  final eu = cor == _brancas ? 0 : 1;
  return [
    for (var i = 0; i < meiosLances; i++)
      if (i < 2)
        restam[i]
      else
        restam[i % 2] +=
            100 *
            (acrescimo -
                switch (i ~/ 2 + 1) {
                  _ when i % 2 != eu => 3,
                  final lance when lance == demora?.$1 => demora!.$2,
                  final lance => meu(lance),
                }),
  ];
}
