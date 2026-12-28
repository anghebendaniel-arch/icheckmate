/// Níveis por rating (C02b1): a ferramenta. Cada etapa é um comando. Quem chama
/// tudo na ordem é o rodar.sh.
///
///     dart run ferramentas/niveis/gerar.dart <comando> [opções]
///
/// - `pacote`: escreve, uma por linha, a pasta do Stockfish do app, a versão do
///   pacote e o endereço, o nome e o SHA-256 da rede.
/// - `provar --motor=ARQUIVO`: falha se não é o Stockfish do app.
/// - `sortear --saida=PASTA --cota=N --por-celula=N [--minutos=N]`: sorteia as
///   partidas da entrada padrão; deixa sorteadas.jsonl, sorteio.json e
///   sorteio.parada (cota, tempo ou fim).
/// - `avaliar --pasta=PASTA --motor=ARQUIVO [--minutos=N] [--motores=N]`: prova
///   os motores e avalia as sorteadas; deixa analise.json.
/// - `escrever --pasta=PASTA --mes=AAAA-MM --rede=NOME --por-celula=N
///   [--compilacao=SEGUNDOS] [--data=AAAA-MM-DD]`: escreve
///   niveis_por_rating.tsv e relatorio.md.
library;

import 'dart:convert';
import 'dart:io';

import 'package:icheckmate/dominio/tabela_de_niveis.dart';

import '../base_de_lances/relatorio.dart' show milhar;
import 'analise.dart';
import 'comum.dart';
import 'motor_uci.dart';
import 'pacote_do_motor.dart';
import 'relatorio.dart';
import 'sorteio.dart';
import 'tabela.dart';

Future<void> main(List<String> argumentos) async {
  try {
    final opcoes = _Opcoes(argumentos.skip(1));
    switch (argumentos.firstOrNull) {
      case 'pacote':
        _pacote();
      case 'provar':
        final motor = await MotorUci.abrir(opcoes.texto('motor'));
        try {
          await motor.provar();
        } finally {
          motor.fechar();
        }
        stdout.writeln('Prova do motor certa.');
      case 'sortear':
        _sortear(opcoes);
      case 'avaliar':
        await _avaliar(opcoes);
      case 'escrever':
        _escrever(opcoes);
      case final outro:
        throw ErroDosNiveis('Comando desconhecido: $outro');
    }
  } on ErroDosNiveis catch (e) {
    _falhar(e.mensagem);
  } on FormatException catch (e) {
    _falhar('$e');
  } on ProcessException catch (e) {
    _falhar('O motor não abriu: ${e.message}');
  }
}

void _falhar(String mensagem) {
  stderr.writeln('ERRO: $mensagem');
  exitCode = 1;
}

/// Opções no formato --nome=valor.
class _Opcoes {
  _Opcoes(Iterable<String> argumentos) {
    for (final a in argumentos) {
      final m = RegExp(r'^--([a-z-]+)=(.+)$').firstMatch(a);
      if (m == null) throw ErroDosNiveis('Opção que não entendi: $a');
      _valores[m[1]!] = m[2]!;
    }
  }

  final _valores = <String, String>{};

  String texto(String nome, [String? padrao]) =>
      _valores[nome] ?? padrao ?? (throw ErroDosNiveis('Falta --$nome'));

  int numero(String nome, [int? padrao]) {
    final valor = texto(nome, padrao?.toString());
    return int.tryParse(valor) ??
        (throw ErroDosNiveis('--$nome não é um número: $valor'));
  }
}

void _pacote() {
  final configuracao = File('.dart_tool/package_config.json').absolute;
  final pasta = pastaDoPacote(
    configuracao.readAsStringSync(),
    configuracao.uri,
  );
  String ler(String caminho) =>
      File.fromUri(pasta.resolve(caminho)).readAsStringSync();
  final rede = redeDoPacote(ler('android/CMakeLists.txt'));
  final fonte = Directory.fromUri(
    pasta.resolve(
      'ios/$pacoteDoMotor/Sources/$pacoteDoMotor/StockfishLight/src',
    ),
  );
  if (!fonte.existsSync()) {
    throw ErroDosNiveis('O código do Stockfish não está em ${fonte.path}');
  }
  stdout.writeAll([
    fonte.path,
    versaoDoPacote(ler('pubspec.yaml')),
    rede.endereco,
    rede.nome,
    rede.sha256,
    '',
  ], '\n');
}

void _sortear(_Opcoes opcoes) {
  final saida = opcoes.texto('saida');
  final sorteio = Sorteio(
    cota: opcoes.numero('cota'),
    porCelula: opcoes.numero('por-celula'),
    limite: Duration(minutes: opcoes.numero('minutos', 60)),
  );
  final entrada = File('/dev/stdin').openSync();
  final resultado = sorteio.lerTudo(entrada);
  entrada.closeSync();
  File('$saida/sorteadas.jsonl').writeAsStringSync(
    [
      for (final daCelula in sorteio.sorteadas())
        for (final partida in daCelula) '${jsonEncode(partida.paraJson())}\n',
    ].join(),
  );
  File('$saida/sorteio.json')
      .writeAsStringSync(jsonEncode(resultado.paraJson()));
  File('$saida/sorteio.parada').writeAsStringSync(resultado.parada.name);
  stdout.writeln(
    '${milhar(resultado.lidas)} partidas lidas em '
    '${resultado.milissegundos / 1000} s; válidas por célula: '
    '${resultado.validas.map(milhar).join(' / ')}; parou por: '
    '${resultado.parada.name}',
  );
  // Já aqui, e não depois de horas de análise.
  exigirTodasAsCelulas(resultado.validas, 'válida');
}

Future<void> _avaliar(_Opcoes opcoes) async {
  final pasta = opcoes.texto('pasta');
  final sorteadas = [for (final _ in celulas) <PartidaSorteada>[]];
  for (final linha in File('$pasta/sorteadas.jsonl').readAsLinesSync()) {
    final partida = PartidaSorteada.deJson(
      jsonDecode(linha) as Map<String, Object?>,
    );
    sorteadas[partida.celula].add(partida);
  }
  final motores = <MotorUci>[];
  try {
    final quantos = opcoes.numero('motores', Platform.numberOfProcessors);
    for (var i = 0; i < quantos; i++) {
      motores.add(await MotorUci.abrir(opcoes.texto('motor')));
      await motores.last.provar();
    }
    stdout.writeln('Prova do motor certa, em $quantos processos.');
    final cronometro = Stopwatch()..start();
    final resultado = await analisar(
      sorteadas,
      motores,
      limite: Duration(minutes: opcoes.numero('minutos', 230)),
      aCadaPartida: (feitas, total) {
        if (feitas % 500 != 0) return;
        stdout.writeln(
          '${milhar(feitas)} de ${milhar(total)} partidas, em '
          '${cronometro.elapsed.inMinutes} min',
        );
      },
    );
    File('$pasta/analise.json')
        .writeAsStringSync(jsonEncode(resultado.paraJson()));
    stdout.writeln(
      'Análise: ${milhar(resultado.posicoes)} posições em '
      '${resultado.milissegundos / 1000} s; parou por: '
      '${resultado.parada.texto}',
    );
  } finally {
    for (final motor in motores) {
      motor.fechar();
    }
  }
}

void _escrever(_Opcoes opcoes) {
  final pasta = opcoes.texto('pasta');
  Map<String, Object?> ler(String nome) =>
      jsonDecode(File('$pasta/$nome').readAsStringSync())
          as Map<String, Object?>;
  final sorteio = ResultadoDoSorteio.deJson(ler('sorteio.json'));
  final analise = ResultadoDaAnalise.deJson(ler('analise.json'));
  final texto = escreverTabela(
    analise.celulas,
    mes: opcoes.texto('mes'),
    rede: opcoes.texto('rede'),
    porCelula: opcoes.numero('por-celula'),
    data: opcoes.texto(
      'data',
      DateTime.now().toUtc().toIso8601String().substring(0, 10),
    ),
  );
  // Lida pelo leitor do app antes de sair daqui.
  final tabela = TabelaDeNiveis.ler(texto);
  File('$pasta/niveis_por_rating.tsv').writeAsStringSync(texto);
  File('$pasta/relatorio.md').writeAsStringSync(
    escreverRelatorio(
      tabela,
      sorteio: sorteio,
      analise: analise,
      segundosDaCompilacao: opcoes.numero('compilacao', 0),
    ),
  );
  stdout.writeln('Tabela e relatório em $pasta');
}
