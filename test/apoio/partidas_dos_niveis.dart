// O PGN de um mês do Lichess, inventado, para a ferramenta dos níveis (C02b1):
// uma partida em cada célula por volta, com o relógio andando, resultado e data.
// Também serve ao ensaio do roteiro:
//
//     dart run test/apoio/partidas_dos_niveis.dart <voltas> > mes.pgn
import 'dart:io';

import 'package:icheckmate/dominio/tabela_de_niveis.dart';

import 'partidas_de_teste.dart';

/// Uma partida no formato do Lichess. Os padrões passam no filtro: blitz,
/// 1400–1599. Valor nulo em [mais] tira o cabeçalho.
String pgnDoLichess(
  List<String> lances, {
  String ritmo = '180+2',
  int brancas = 1450,
  int pretas = 1550,
  String resultado = '1-0',
  int hora = 0,
  Map<String, String?> mais = const {},
  bool comRelogio = true,
}) {
  final base = int.tryParse(ritmo.split('+').first) ?? 300;
  final cabecalhos = <String, String?>{
    'Event': 'Rated game',
    'White': 'nome_inventado_1',
    'Black': 'nome_inventado_2',
    'Result': resultado,
    'UTCDate': '2026.11.${'${hora ~/ 24 % 30 + 1}'.padLeft(2, '0')}',
    'UTCTime': '${'${hora % 24}'.padLeft(2, '0')}:00:00',
    'WhiteElo': '$brancas',
    'BlackElo': '$pretas',
    'TimeControl': ritmo,
    'Termination': 'Normal',
    ...mais,
  };
  final pgn = StringBuffer();
  for (final MapEntry(key: nome, value: valor) in cabecalhos.entries) {
    if (valor != null) pgn.write('[$nome "$valor"]\n');
  }
  pgn.write('\n');
  for (final (i, lance) in lances.indexed) {
    pgn.write('${i ~/ 2 + 1}${i.isEven ? '.' : '...'} $lance ');
    if (!comRelogio) continue;
    // O relógio cai até acabar no 40º lance.
    final resta = (base * (1 - i ~/ 2 / 40)).clamp(0, base).round();
    final segundos = '${resta % 60}'.padLeft(2, '0');
    pgn.write('{ [%clk 0:${'${resta ~/ 60}'.padLeft(2, '0')}:$segundos] } ');
  }
  pgn.write('$resultado\n\n');
  return pgn.toString();
}

/// Chega a 6 peças no 13º lance: sem ela, nenhuma inventada teria um final.
const linhaComFinal =
    'Nh3 b5 Ng5 a6 Nxh7 Rxh7 a3 e5 e3 Nc6 Bxb5 axb5 Qf3 Qe7 Qxc6 dxc6 d3 Qb4+ '
    'axb4 Rxa1 e4 Rxb1 Kd2 Rxc1 Rxc1 Bg4 Rf1 f5';

/// [voltas] partidas em cada célula, sempre as mesmas.
Iterable<String> mesInventado(int voltas) sync* {
  const celulas = 2 * faixasDaTabela;
  const resultados = ['1-0', '0-1', '1/2-1/2'];
  final jogos = partidasDeTeste(voltas * celulas, semente: 7);
  for (final (i, jogo) in jogos.indexed) {
    // Menos de 4 meios-lances não passa no filtro.
    final lances = i ~/ celulas % 5 == 0
        ? linhaComFinal.split(' ')
        : jogo.lances.length < 4
        ? const ['e4', 'e5', 'Nf3', 'Nc6']
        : jogo.lances;
    final rating = inicioDaFaixa(i % faixasDaTabela);
    yield pgnDoLichess(
      lances,
      ritmo: i % celulas < faixasDaTabela ? '180+2' : '600+0',
      brancas: rating + i % 200,
      pretas: rating + i * 7 % 200,
      resultado: resultados[i % 3],
      hora: i ~/ 60,
    );
  }
}

void main(List<String> argumentos) =>
    mesInventado(int.parse(argumentos.single)).forEach(stdout.write);
