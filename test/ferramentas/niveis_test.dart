// A ferramenta dos níveis (C02b1): o motor (falso, um roteiro que fala UCI), a
// análise, o alisamento, a tabela, o relatório e o pacote do Stockfish.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/medidas_da_partida.dart';
import 'package:icheckmate/dominio/regua_da_perda.dart';
import 'package:icheckmate/dominio/tabela_de_niveis.dart';

import '../../ferramentas/niveis/analise.dart';
import '../../ferramentas/niveis/comum.dart';
import '../../ferramentas/niveis/motor_uci.dart';
import '../../ferramentas/niveis/pacote_do_motor.dart';
import '../../ferramentas/niveis/relatorio.dart';
import '../../ferramentas/niveis/sorteio.dart';
import '../../ferramentas/niveis/tabela.dart';
import '../apoio/partidas_dos_niveis.dart';

const _hora = Duration(hours: 1);

Future<MotorUci> _abrir(
  String modo, {
  String? registro,
  Duration espera = const Duration(seconds: 60),
}) async {
  final motor = await MotorUci.abrir(
    'bash',
    argumentos: ['test/amostras/niveis/motor_falso.sh', modo, ?registro],
    espera: espera,
  );
  addTearDown(motor.fechar);
  return motor;
}

Matcher _erro(String texto) => throwsA(
  isA<ErroDosNiveis>().having((e) => e.mensagem, 'mensagem', contains(texto)),
);

/// [porCelula] partidas em cada célula, curtas para o motor falso andar logo.
List<List<PartidaSorteada>> _sorteadas(int porCelula) => [
  for (final (i, celula) in celulas.indexed)
    [
      for (var n = 0; n < porCelula; n++)
        PartidaSorteada(
          celula: i,
          resultado: const ['1-0', '0-1', '1/2-1/2'][(i + n) % 3],
          ritmo: celula.ritmo == RitmoDaTabela.blitz ? '180+2' : '600+0',
          brancas: inicioDaFaixa(celula.faixa),
          pretas: inicioDaFaixa(celula.faixa),
          lances: pgnDoLichess(_linhas[(i + n) % _linhas.length])
              .split('\n\n')[1],
        ),
    ],
];

/// Com final, para todas as medidas terem caso.
final _linhas = [
  for (final linha in const [
    'e4 e5 Nf3 Nc6 Bc4 Bc5 O-O Nf6 d3 O-O',
    linhaComFinal,
  ])
    linha.split(' '),
];

ContagemDaMedida _c(int x, int n) => ContagemDaMedida.daPartida(x, n);

void main() {
  group('motor', () {
    test('conversa: opções, ucinewgame por partida e posições na ordem', () async {
      final pasta = Directory.systemTemp.createTempSync('niveis');
      addTearDown(() => pasta.deleteSync(recursive: true));
      final registro = '${pasta.path}/registro';
      final motor = await _abrir('certo', registro: registro);
      // A posição inicial volta no 4º meio-lance: é buscada de novo.
      final repetida = PartidaSorteada(
        celula: 3,
        resultado: '1-0',
        ritmo: '180+2',
        brancas: 1500,
        pretas: 1500,
        lances: pgnDoLichess(const ['Nf3', 'Nf6', 'Ng1', 'Ng8'])
            .split('\n\n')[1],
      );
      final resultado = await analisar(
        [
          for (var i = 0; i < 16; i++) [if (i == 3) repetida],
        ],
        [motor],
        limite: _hora,
      );
      expect(resultado.posicoes, 5);
      const inicial =
          'position fen rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';
      final ditos = File(registro).readAsLinesSync();
      expect(ditos.take(8), [
        'uci',
        'setoption name Threads value 1',
        'setoption name Hash value 16',
        'setoption name MultiPV value 1',
        'isready',
        'ucinewgame',
        'isready',
        inicial,
      ]);
      expect(ditos.where((l) => l == 'ucinewgame').length, 1);
      expect(ditos.where((l) => l == inicial).length, 2);
      expect(ditos.where((l) => l == 'go nodes $nosPorPosicao').length, 5);
      expect(ditos.last, 'go nodes $nosPorPosicao');
      expect(ditos[ditos.length - 2], inicial);
    });

    test(
      'vale o último bloco completo; o fim de jogo não vai ao motor',
      () async {
        final motor = await _abrir('certo');
        final avaliada = await motor.avaliar(chaveDaProva);
        // 61 das pretas; o 51 é só um limite.
        expect(avaliada!.avaliacao.centipeoes, -61);
        expect(avaliada.melhorLance, 'c8g4');
        final mate = await motor.avaliar(
          'rnb1kbnr/pppp1ppp/8/4p3/6Pq/5P2/PPPPP2P/RNBQKBNR w KQkq -',
        );
        expect((mate!.avaliacao.mateEm, mate.melhorLance), (-1, null));
        final afogado = await motor.avaliar('7k/5Q2/6K1/8/8/8/8/8 b - -');
        expect((afogado!.avaliacao.centipeoes, afogado.melhorLance), (0, null));
        // 9 damas brancas e 8 peões: o Stockfish fecharia.
        final demais = await motor.avaliar(
          'k7/8/8/QQQQQQQQ/8/8/PPPPPPPP/K6Q w - -',
        );
        expect(demais, null);
      },
    );

    test(
      'a prova: certa passa; errada falha com os números que vieram',
      () async {
        await (await _abrir('certo')).provar();
        await expectLater(
          (await _abrir('prova-errada')).provar(),
          _erro('A prova do motor deu nodes 30111 e bestmove c8g4'),
        );
      },
    );

    test('motor que morre ou que não responde: a análise falha', () async {
      final bons = [await _abrir('certo'), await _abrir('morre')];
      await expectLater(
        analisar(_sorteadas(2), bons, limite: _hora),
        _erro('O motor parou sozinho (código 3)'),
      );
      final mudo = await _abrir('mudo', espera: const Duration(seconds: 1));
      await expectLater(
        analisar(_sorteadas(1), [mudo], limite: _hora),
        _erro('O motor não respondeu em 1 s'),
      );
    });
  });

  group('análise', () {
    test('a mesma com 1 e com 3 motores, e a tabela sai com os mesmos '
        'bytes', () async {
      final sorteadas = _sorteadas(3);
      Future<ResultadoDaAnalise> com(int motores) async => analisar(sorteadas, [
        for (var i = 0; i < motores; i++) await _abrir('certo'),
      ], limite: _hora);
      String tabela(ResultadoDaAnalise r) => escreverTabela(
        r.celulas,
        mes: '2026-11',
        rede: 'nn-000000000000.nnue',
        porCelula: 3,
        data: '2026-12-28',
      );
      final um = await com(1);
      final tres = await com(3);
      expect(um.parada, FimDaAnalise.quantidade);
      expect(um.celulas.map((c) => c.partidas), List.filled(16, 3));
      // Cada partida conta pelos dois lados.
      expect(um.celulas.first.medidas[MedidaDaPartida.abertura]!.partidas, 6);
      expect(tabela(tres), tabela(um));
      // O que passa pelo arquivo entre as etapas é igual.
      final volta = ResultadoDaAnalise.deJson(
        jsonDecode(jsonEncode(um.paraJson())) as Map<String, Object?>,
      );
      expect(tabela(volta), tabela(um));

      final lida = TabelaDeNiveis.ler(tabela(um));
      for (final ritmo in RitmoDaTabela.values) {
        for (var faixa = 0; faixa < faixasDaTabela; faixa++) {
          // As mesmas partidas vistas dos dois lados.
          expect(
            lida.linha(MedidaDaPartida.salvar, ritmo, faixa).alisada,
            closeTo(
              1 - lida.linha(MedidaDaPartida.converter, ritmo, faixa).alisada,
              1.5e-6,
            ),
          );
        }
      }

      final relatorio = escreverRelatorio(
        lida,
        sorteio: ResultadoDoSorteio(
          lidas: 1234567,
          fora: const {MotivoDeFora.bot: 9},
          validas: List.filled(16, 50),
          primeira: '2026.11.01 00:00:00',
          ultima: '2026.11.01 20:00:00',
          parada: FimDaLeitura.cota,
          milissegundos: 61000,
        ),
        analise: um,
        segundosDaCompilacao: 24,
      );
      expect(relatorio, contains('- Lidas: 1.234.567 partidas, de 2026.11.01'));
      expect(
        relatorio,
        contains('leitura 1 min 1 s; compilação do motor 24 s'),
      );
      expect(relatorio, contains('| Blitz 800–999 | 50 | 3 | 3 |'));
      expect(relatorio, contains('| com BOT | 9 |'));
      expect(relatorio, contains('| 1000 a 1199 | 16,2 / '));
      expect(relatorio, contains('**Atenção: não separam os ratings:'));
      for (final medida in MedidaDaPartida.values) {
        expect(relatorio, contains('## ${nomeDaMedida(medida)}\n'));
      }
    });

    test(
      'parada por tempo: as células ficam com quase a mesma quantidade',
      () async {
        var olhadas = 0;
        final resultado = await analisar(
          _sorteadas(3),
          [await _abrir('certo')],
          limite: _hora,
          // Olhado antes de cada partida: cabem 20.
          relogio: () => ++olhadas > 20 ? _hora : Duration.zero,
        );
        expect(resultado.parada, FimDaAnalise.tempo);
        expect(resultado.celulas.map((c) => c.partidas), [
          ...List.filled(4, 2),
          ...List.filled(12, 1),
        ]);
      },
    );

    test('lance ilegal deixa só aquela partida de fora', () async {
      final sorteadas = _sorteadas(1);
      final boa = sorteadas[0].single;
      sorteadas[0].add(
        PartidaSorteada(
          celula: 0,
          resultado: boa.resultado,
          ritmo: boa.ritmo,
          brancas: boa.brancas,
          pretas: boa.pretas,
          lances: boa.lances.replaceFirst('e4', 'e5'),
        ),
      );
      final resultado = await analisar(sorteadas, [
        await _abrir('certo'),
      ], limite: _hora);
      expect(resultado.recusadas, {MotivoDaRecusa.naoSeLe: 1});
      expect(resultado.celulas.first.partidas, 1);
    });
  });

  group('alisamento', () {
    test('quem sai da ordem se junta com o vizinho, com o peso dos casos', () {
      // 20%, 30% (de 10) e 10% (de 30), 40%: 30% e 10% viram 6/40 = 15%, que
      // ainda é menos que 20% (de 10): 8/50 = 16%.
      expect(alisar([_c(2, 10), _c(3, 10), _c(3, 30), _c(4, 10)], sobe: true), [
        0.16,
        0.16,
        0.16,
        0.4,
      ]);
      expect(
        alisar([_c(4, 10), _c(3, 30), _c(3, 10), _c(2, 10)], sobe: false),
        [0.4, 0.16, 0.16, 0.16],
      );
      // Já em ordem: não muda.
      expect(alisar([_c(1, 10), _c(2, 10)], sobe: true), [0.1, 0.2]);
    });

    test('faixa sem caso fica com a da vizinha', () {
      expect(alisar([_c(0, 0), _c(1, 10), _c(0, 0), _c(2, 10)], sobe: true), [
        0.1,
        0.1,
        0.1,
        0.2,
      ]);
      expect(alisar([_c(0, 0), _c(0, 0)], sobe: true), null);
    });

    test('salvar alisada é 100 menos converter em todas as faixas', () {
      // Taxas de converter fora de ordem em vários lugares.
      const converter = [
        (30, 50),
        (45, 60),
        (20, 40),
        (0, 0),
        (33, 45),
        (30, 50),
        (41, 50),
        (39, 50),
      ];
      final a = alisar([
        for (final (x, n) in converter) _c(x, n),
      ], sobe: MedidaDaPartida.converter.sobeComORating)!;
      final b = alisar([
        for (final (x, n) in converter) _c(n - x, n),
      ], sobe: MedidaDaPartida.salvar.sobeComORating)!;
      for (var i = 0; i < 8; i++) {
        expect(b[i], closeTo(1 - a[i], 1e-12), reason: 'faixa $i');
      }
      expect(MedidaDaPartida.salvar.maisEMelhor, isTrue);
    });
  });

  test('tabela: célula sem partida e medida sem caso falham', () {
    String escrever(List<SomaDaCelula> somas) => escreverTabela(
      somas,
      mes: '2026-11',
      rede: 'nn',
      porCelula: 1,
      data: '2026-12-28',
    );
    final somas = [for (final _ in celulas) SomaDaCelula()..partidas = 1];
    expect(() => escrever(somas), _erro('Nenhum caso de "abertura" em Blitz'));
    somas[9].partidas = 0;
    expect(
      () => escrever(somas),
      _erro('Sem nenhuma partida analisada em: Rápida 1000–1199'),
    );
  });

  group('pacote do motor', () {
    test('o do app: a rede e a pasta saem do que o pubspec.lock fixou', () {
      final arquivo = File('.dart_tool/package_config.json').absolute;
      final pasta = pastaDoPacote(arquivo.readAsStringSync(), arquivo.uri);
      String ler(String nome) =>
          File.fromUri(pasta.resolve(nome)).readAsStringSync();
      final rede = redeDoPacote(ler('android/CMakeLists.txt'));
      expect(rede.endereco, endsWith('/${rede.nome}'));
      // O nome da rede é o começo do SHA-256 dela.
      expect(rede.nome, 'nn-${rede.sha256.substring(0, 12)}.nnue');
      final versao = versaoDoPacote(ler('pubspec.yaml'));
      expect(
        File('pubspec.lock').readAsStringSync(),
        matches(
          RegExp(
            '  $pacoteDoMotor:\n(    .*\n)*    version: "${RegExp.escape(versao)}"',
          ),
        ),
      );
    });

    test('sem o pacote ou com o CMakeLists.txt mudado, falha', () {
      expect(
        () => pastaDoPacote('{"packages": []}', Uri.parse('file:///x/')),
        _erro('rode flutter pub get'),
      );
      expect(() => redeDoPacote('project(x)'), _erro('achei 0'));
    });
  });
}
