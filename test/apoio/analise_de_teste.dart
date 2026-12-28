// As partidas da análise completa (C02b2) nos testes de tela e nos cenários do
// emulador: lances, resultados, relógios e avaliações inventados, sempre os
// mesmos. Com a [tabelaDaAnalise], dão as três cores e frases boas e ruins.
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import 'partidas_online_de_teste.dart';

const _comecos = [
  'e4 c6 d4 d5 e5 Bf5 Nf3 e6 Be2 c5 O-O Nc6',
  'd4 d5 c4 e6 Nc3 Nf6 Bg5 Be7',
  'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d3 d6',
];

/// 6 peças, sem contar peões e reis, no 9º lance: o resto é final.
const _jaNoFinal =
    'e3 e6 Nh3 Qf6 Bb5 a6 Na3 axb5 b3 Rxa3 Bxa3 Qxa1 Bxf8 Qxd1+ Kxd1 Kxf8 Rf1 '
    'd5 e4 f5';

const _meiosLances = 64;

/// 120 partidas de outubro a dezembro, metade de cada cor, 3 de cada 4 do
/// Lichess, com a pessoa perto de 1500.
List<PartidaOnline> partidasDaAnalise({
  int quantas = 120,
  String prefixo = 'a',
}) => [
  for (var n = 0; n < quantas; n++)
    () {
      final cor = n % 2 == 0 ? CorDoRepertorio.brancas : CorDoRepertorio.pretas;
      final comeco = n % 5 < 2 ? _jaNoFinal : _comecos[n % 3];
      final sans = completarPartida(comeco.split(' '), _meiosLances, n);
      final doLichess = n % 4 != 3;
      return partida(
        lances: sans.join(' '),
        site: doLichess ? SiteDePartidas.lichess : SiteDePartidas.chessCom,
        endereco: doLichess
            ? 'https://lichess.org/$prefixo$n'
            : 'https://www.chess.com/game/live/$prefixo$n',
        // De 15/10 a 27/12, da mais nova para a mais velha.
        data: DateTime.utc(
          2026,
          12,
          27,
          9,
        ).subtract(Duration(hours: n * 73 * 24 ~/ (quantas - 1))),
        cor: cor,
        resultado: switch (n % 5) {
          0 || 3 => ResultadoDaPartida.derrota,
          2 when n % 10 == 2 => ResultadoDaPartida.empate,
          _ => ResultadoDaPartida.vitoria,
        },
        meuRating: 1500 + n % 3 * 4,
        ratingDele: 1480 + n % 9 * 6,
        relogios: _relogios(sans.length, n),
      );
    }(),
];

/// 5 minutos para cada um; em 1 de cada 4 partidas o tempo quase acaba.
List<int> _relogios(int lances, int n) {
  final gasto = n % 4 == 0 ? 1060 : 620;
  return [
    for (var i = 0; i < lances; i++) 30000 - (i ~/ 2 + 1) * gasto * 9 ~/ 10,
  ];
}

/// As avaliações de uma partida, em centipeões das brancas: um lado erra, o
/// outro às vezes devolve, e no fim um deles fica ganho.
List<int> centipeoesInventados(List<String> chaves) {
  final semente = chaves.last.codeUnits.fold(7, (a, b) => (a * 31 + b) % 9973);
  final brancasGanham = semente.isEven;
  final valores = [0];
  var agora = 0;
  for (var i = 1; i < chaves.length; i++) {
    final dasBrancas = i.isOdd;
    final sorte = (semente * 17 + i * i * 13 + i * 7) % 100;
    final sinal = dasBrancas ? -1 : 1;
    if (i > chaves.length * 3 ~/ 4) {
      agora = brancasGanham ? 420 : -420;
    } else if (agora * sinal > 100) {
      // Está pior: o adversário devolve ou não.
      agora = agora;
    } else if (agora * -sinal > 100) {
      if (sorte < 45) agora = 0;
    } else if (sorte < 8) {
      agora = sinal * 130;
    } else if (sorte < 16) {
      agora = sinal * 230;
    }
    valores.add(agora);
  }
  return valores;
}
