// O sorteio das partidas dos níveis (C02b1): filtro por motivo, chance igual,
// semente fixa e paradas.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/tabela_de_niveis.dart';

import '../../ferramentas/niveis/analise.dart';
import '../../ferramentas/niveis/comum.dart';
import '../../ferramentas/niveis/sorteio.dart';
import '../apoio/partidas_dos_niveis.dart';

const _lances = ['e4', 'e5', 'Nf3', 'Nc6'];
const _hora = Duration(hours: 1);

(ResultadoDoSorteio, List<List<PartidaSorteada>>) _sortear(
  String pgn, {
  int cota = 1000000,
  int porCelula = 100,
  int pedaco = 1 << 20,
  Duration Function()? relogio,
}) {
  final pasta = Directory.systemTemp.createTempSync('niveis');
  try {
    final arquivo = File('${pasta.path}/mes.pgn')..writeAsStringSync(pgn);
    final aberto = arquivo.openSync();
    final sorteio = Sorteio(
      cota: cota,
      porCelula: porCelula,
      limite: _hora,
      relogio: relogio,
    );
    final resultado = sorteio.lerTudo(aberto, pedaco: pedaco);
    aberto.closeSync();
    return (resultado, sorteio.sorteadas());
  } finally {
    pasta.deleteSync(recursive: true);
  }
}

String _json(List<List<PartidaSorteada>> sorteadas) => jsonEncode([
  for (final s in sorteadas) [for (final p in s) p.paraJson()],
]);

void main() {
  test('lê a amostra no formato do Lichess, sem guardar os nomes', () {
    final pgn = File('test/amostras/niveis/partidas.pgn').readAsStringSync();
    final (resultado, sorteadas) = _sortear(pgn);
    expect(resultado.lidas, 2);
    expect(resultado.fora, isEmpty);
    expect(resultado.primeira, '2026.11.01 00:00:05');
    expect(resultado.ultima, '2026.11.01 00:00:06');
    expect(resultado.parada, FimDaLeitura.fim);
    final blitz =
        sorteadas[celulas.indexOf((ritmo: RitmoDaTabela.blitz, faixa: 3))]
            .single;
    final rapida =
        sorteadas[celulas.indexOf((ritmo: RitmoDaTabela.rapida, faixa: 7))]
            .single;
    expect(rapida.resultado, '1/2-1/2');
    final [brancas, pretas] = osDoisLados(blitz);
    expect(brancas.sans, _lances);
    expect(brancas.relogios, [18000, 17900, 17800, 17500]);
    expect((brancas.segundosIniciais, brancas.acrescimo), (180, 2));
    expect(
      (brancas.resultado.name, pretas.resultado.name),
      ('vitoria', 'derrota'),
    );
    expect((brancas.meuRating, pretas.meuRating), (1450, 1599));
    expect(_json(sorteadas), isNot(contains('nome_inventado')));
    expect(jsonEncode(resultado.paraJson()), isNot(contains('nome_inventado')));
  });

  test('cada motivo de ficar de fora', () {
    String pgn({
      Map<String, String?> mais = const {},
      String ritmo = '180+2',
      int brancas = 1450,
      int pretas = 1550,
    }) => pgnDoLichess(
      _lances,
      mais: mais,
      ritmo: ritmo,
      brancas: brancas,
      pretas: pretas,
    );
    final casos = <(MotivoDeFora?, String)>[
      (null, pgn()),
      (null, pgn(mais: {'Variant': 'Standard'})),
      (null, pgn(mais: {'Termination': 'Time forfeit'})),
      (MotivoDeFora.posicaoOuVariante, pgn(mais: {'Variant': 'Chess960'})),
      (MotivoDeFora.posicaoOuVariante, pgn(mais: {'FEN': '8/8/8/8 w - -'})),
      (MotivoDeFora.posicaoOuVariante, pgn(mais: {'SetUp': '1'})),
      (MotivoDeFora.bot, pgn(mais: {'WhiteTitle': 'BOT'})),
      (MotivoDeFora.bot, pgn(mais: {'BlackTitle': 'BOT'})),
      (MotivoDeFora.semRating, pgn(mais: {'WhiteElo': '?'})),
      (MotivoDeFora.semRating, pgn(mais: {'BlackElo': null})),
      (MotivoDeFora.foraDaEscala, pgn(brancas: 799, pretas: 799)),
      (MotivoDeFora.foraDaEscala, pgn(brancas: 2399, pretas: 2400)),
      (MotivoDeFora.faixasDiferentes, pgn(brancas: 1599, pretas: 1600)),
      (MotivoDeFora.ritmo, pgn(ritmo: '-')),
      (MotivoDeFora.ritmo, pgn(ritmo: '179+0')),
      (MotivoDeFora.ritmo, pgn(ritmo: '1500+0')),
      (null, pgn(ritmo: '0+5')), // 200 s
      (MotivoDeFora.resultado, pgn(mais: {'Result': '*'})),
      (MotivoDeFora.terminacao, pgn(mais: {'Termination': 'Unterminated'})),
      (MotivoDeFora.terminacao, pgn(mais: {'Termination': 'Rules infraction'})),
      (MotivoDeFora.poucosLances, pgnDoLichess(_lances.sublist(0, 3))),
      (MotivoDeFora.poucosLances, pgnDoLichess(const [])),
      (MotivoDeFora.semRelogio, pgnDoLichess(_lances, comRelogio: false)),
      (
        MotivoDeFora.semRelogio,
        pgnDoLichess(_lances)
            .replaceFirst(RegExp(r'\{[^}]*\} (?=2\.)'), '{ sem } '),
      ),
    ];
    for (final (motivo, texto) in casos) {
      final (resultado, sorteadas) = _sortear(texto);
      expect(resultado.lidas, 1, reason: texto);
      expect(
        resultado.fora,
        motivo == null ? isEmpty : {motivo: 1},
        reason: texto,
      );
      expect(sorteadas.expand((s) => s).length, motivo == null ? 1 : 0);
    }
  });

  test('o sorteio é igual em duas execuções e com qualquer pedaço', () {
    final pgn = mesInventado(12).join();
    final (resultado, sorteadas) = _sortear(pgn, porCelula: 4);
    expect(resultado.lidas, 12 * 16);
    expect(resultado.validas, List.filled(16, 12));
    expect(sorteadas.map((s) => s.length), List.filled(16, 4));
    for (final (i, s) in sorteadas.indexed) {
      expect(s.every((p) => p.celula == i), isTrue);
    }
    final (outro, outras) = _sortear(pgn, porCelula: 4, pedaco: 777);
    expect(_json(outras), _json(sorteadas));
    expect(outro.lidas, resultado.lidas);
  });

  test('cada partida válida tem a mesma chance', () {
    // 40 partidas numa célula, 10 sorteadas, com 400 sementes: cada uma sai
    // em 100 delas, com desvio de 8,7. O limite é de 4,5 desvios.
    final vezes = List.filled(40, 0);
    final pgn = [
      for (var i = 0; i < 40; i++) pgnDoLichess(_lances, brancas: 1400 + i),
    ].join();
    final pasta = Directory.systemTemp.createTempSync('niveis');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final arquivo = File('${pasta.path}/mes.pgn')..writeAsStringSync(pgn);
    for (var semente = 0; semente < 400; semente++) {
      final sorteio = Sorteio(
        cota: 1000,
        porCelula: 10,
        limite: _hora,
        semente: semente * 100,
      );
      final aberto = arquivo.openSync();
      sorteio.lerTudo(aberto, pedaco: 1 << 14);
      aberto.closeSync();
      for (final p in sorteio.sorteadas().expand((s) => s)) {
        vezes[p.brancas - 1400]++;
      }
    }
    expect(vezes.every((v) => v > 60 && v < 140), isTrue, reason: '$vezes');
  });

  test('para na cota, sem ler a seguinte, e no tempo', () {
    final pgn = mesInventado(3).join();
    final (cota, _) = _sortear(pgn, cota: 20);
    expect((cota.parada, cota.lidas), (FimDaLeitura.cota, 20));
    final (tempo, _) = _sortear(pgn, pedaco: 4096, relogio: () => _hora);
    expect(tempo.parada, FimDaLeitura.tempo);
    expect(tempo.lidas, lessThan(48));
  });

  test('célula sem nenhuma partida falha dizendo qual', () {
    expect(
      () => exigirTodasAsCelulas([
        for (var i = 0; i < 16; i++) i == 0 || i == 15 ? 0 : 1,
      ], 'válida'),
      throwsA(
        isA<ErroDosNiveis>().having(
          (e) => e.mensagem,
          'mensagem',
          'Sem nenhuma partida válida em: Blitz 800–999, Rápida 2200–2399',
        ),
      ),
    );
  });
}
