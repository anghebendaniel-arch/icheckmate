/// A análise das partidas sorteadas (C02b1): cada posição passa pelo motor uma
/// vez, na ordem da partida, e a partida conta duas vezes, uma por lado.
library;

import 'package:dartchess/dartchess.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/leitura_de_partidas.dart';
import 'package:icheckmate/dominio/medidas_da_partida.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/tabela_de_niveis.dart';

import 'comum.dart';
import 'motor_uci.dart';
import 'sorteio.dart';

/// Por que a análise acabou.
enum FimDaAnalise {
  quantidade('todas as sorteadas'),
  tempo('tempo');

  const FimDaAnalise(this.texto);
  final String texto;
}

/// Por que uma sorteada não foi contada.
enum MotivoDaRecusa {
  naoSeLe('lance ilegal ou relógio que não se lê'),
  naoAceita('posição que o Stockfish não aceita');

  const MotivoDaRecusa(this.texto);
  final String texto;
}

/// A soma de uma célula: [partidas] analisadas, cada uma pelos dois lados.
class SomaDaCelula {
  int partidas = 0;
  ContagemDasMedidas medidas = nenhumaMedida;
}

class ResultadoDaAnalise {
  const ResultadoDaAnalise({
    required this.celulas,
    required this.sorteadas,
    required this.recusadas,
    required this.posicoes,
    required this.motores,
    required this.parada,
    required this.milissegundos,
  });

  factory ResultadoDaAnalise.deJson(Map<String, Object?> json) =>
      ResultadoDaAnalise(
        celulas: [
          for (final c in json['celulas']! as List<Object?>)
            _celulaDeJson(c! as Map<String, Object?>),
        ],
        sorteadas: (json['sorteadas']! as List<Object?>).cast<int>(),
        recusadas: (json['recusadas']! as Map<String, Object?>).map(
          (nome, n) => MapEntry(MotivoDaRecusa.values.byName(nome), n! as int),
        ),
        posicoes: json['posicoes']! as int,
        motores: json['motores']! as int,
        parada: FimDaAnalise.values.byName(json['parada']! as String),
        milissegundos: json['milissegundos']! as int,
      );

  /// Na ordem das células, como [sorteadas].
  final List<SomaDaCelula> celulas;
  final List<int> sorteadas;
  final Map<MotivoDaRecusa, int> recusadas;

  /// As que foram ao motor ou acabaram a partida.
  final int posicoes;
  final int motores;
  final FimDaAnalise parada;
  final int milissegundos;

  Map<String, Object> paraJson() => {
    'celulas': [for (final c in celulas) _jsonDaCelula(c)],
    'sorteadas': sorteadas,
    'recusadas': recusadas.map((motivo, n) => MapEntry(motivo.name, n)),
    'posicoes': posicoes,
    'motores': motores,
    'parada': parada.name,
    'milissegundos': milissegundos,
  };
}

Map<String, Object> _jsonDaCelula(SomaDaCelula celula) => {
  'partidas': celula.partidas,
  'medidas': {
    for (final MapEntry(key: medida, value: c) in celula.medidas.entries)
      medida.texto: [
        c.partidas,
        c.somaX,
        c.somaN,
        c.somaXX,
        c.somaXN,
        c.somaNN,
      ],
  },
};

SomaDaCelula _celulaDeJson(Map<String, Object?> json) {
  final medidas = json['medidas']! as Map<String, Object?>;
  ContagemDaMedida ler(MedidaDaPartida medida) {
    final [partidas, x, n, xx, xn, nn] =
        (medidas[medida.texto]! as List<Object?>).cast<int>();
    return ContagemDaMedida(
      partidas: partidas,
      somaX: x,
      somaN: n,
      somaXX: xx,
      somaXN: xn,
      somaNN: nn,
    );
  }

  return SomaDaCelula()
    ..partidas = json['partidas']! as int
    ..medidas = {for (final m in MedidaDaPartida.values) m: ler(m)};
}

/// A partida sorteada pelos olhos de cada lado: brancas e pretas. Lança se ela
/// não se lê.
List<PartidaOnline> osDoisLados(PartidaSorteada sorteada) {
  final lances = PgnGame.parsePgn(sorteada.lances).moves.mainline().toList();
  final sans = [for (final lance in lances) lance.san];
  final relogios = relogiosDosLances(lances);
  if (sans.length < minimoDeMeiosLances || relogios.isEmpty) {
    throw const FormatException('Partida sem lances ou sem relógio');
  }
  final [base, acrescimo] = sorteada.ritmo.split('+').map(int.parse).toList();
  PartidaOnline lado(CorDoRepertorio cor) {
    final brancas = cor == CorDoRepertorio.brancas;
    return PartidaOnline(
      site: SiteDePartidas.lichess,
      endereco: '',
      data: DateTime.utc(2000),
      cor: cor,
      resultado: sorteada.resultado == '1/2-1/2'
          ? ResultadoDaPartida.empate
          : (sorteada.resultado == '1-0') == brancas
          ? ResultadoDaPartida.vitoria
          : ResultadoDaPartida.derrota,
      // Não entra em medida nenhuma.
      fim: FimDaPartida.outro,
      ritmo: switch (celulas[sorteada.celula].ritmo) {
        RitmoDaTabela.blitz => RitmoDaPartida.blitz,
        RitmoDaTabela.rapida => RitmoDaPartida.rapida,
      },
      segundosIniciais: base,
      acrescimo: acrescimo,
      meuRating: brancas ? sorteada.brancas : sorteada.pretas,
      ratingDele: brancas ? sorteada.pretas : sorteada.brancas,
      meuBerserk: false,
      berserkDele: false,
      sans: sans,
      relogios: relogios,
    );
  }

  return [lado(CorDoRepertorio.brancas), lado(CorDoRepertorio.pretas)];
}

/// Analisa [sorteadas] (por célula) com todos os [motores], cada um com uma
/// partida por vez. As células se revezam, para uma parada por tempo deixar
/// todas com quase a mesma quantidade.
Future<ResultadoDaAnalise> analisar(
  List<List<PartidaSorteada>> sorteadas,
  List<MotorUci> motores, {
  required Duration limite,
  Duration Function()? relogio,
  void Function(int feitas, int total)? aCadaPartida,
}) async {
  final cronometro = Stopwatch()..start();
  final passou = relogio ?? () => cronometro.elapsed;
  final maior = sorteadas.fold(0, (n, s) => s.length > n ? s.length : n);
  final fila = [
    for (var i = 0; i < maior; i++)
      for (final daCelula in sorteadas)
        if (i < daCelula.length) daCelula[i],
  ];
  final somas = [for (final _ in celulas) SomaDaCelula()];
  final recusadas = <MotivoDaRecusa, int>{};
  var proxima = 0;
  var feitas = 0;
  var posicoes = 0;
  var parada = FimDaAnalise.quantidade;

  Future<void> trabalhar(MotorUci motor) async {
    while (proxima < fila.length) {
      if (passou() >= limite) {
        parada = FimDaAnalise.tempo;
        return;
      }
      final sorteada = fila[proxima++];
      final (:medidas, :recusa, posicoes: vistas) = await _analisarUma(
        sorteada,
        motor,
      );
      posicoes += vistas;
      if (recusa != null) {
        recusadas[recusa] = (recusadas[recusa] ?? 0) + 1;
      } else {
        final soma = somas[sorteada.celula]..partidas += 1;
        soma.medidas = medidas.fold(soma.medidas, somarMedidas);
      }
      aCadaPartida?.call(++feitas, fila.length);
    }
  }

  await Future.wait(motores.map(trabalhar), eagerError: true);
  return ResultadoDaAnalise(
    celulas: somas,
    sorteadas: [for (final s in sorteadas) s.length],
    recusadas: recusadas,
    posicoes: posicoes,
    motores: motores.length,
    parada: parada,
    milissegundos: passou().inMilliseconds,
  );
}

Future<
  ({List<ContagemDasMedidas> medidas, MotivoDaRecusa? recusa, int posicoes})
>
_analisarUma(PartidaSorteada sorteada, MotorUci motor) async {
  final List<PartidaOnline> lados;
  final List<Position> posicoes;
  try {
    lados = osDoisLados(sorteada);
    posicoes = posicoesDaPartida(lados.first.sans);
  } on FormatException {
    return (
      medidas: const <ContagemDasMedidas>[],
      recusa: MotivoDaRecusa.naoSeLe,
      posicoes: 0,
    );
  }
  await motor.partidaNova();
  final avaliadas = <PosicaoAvaliada>[];
  for (final posicao in posicoes) {
    final avaliada = await motor.avaliar(chaveDaPosicao(posicao));
    if (avaliada == null) {
      return (
        medidas: const <ContagemDasMedidas>[],
        recusa: MotivoDaRecusa.naoAceita,
        posicoes: avaliadas.length,
      );
    }
    avaliadas.add(avaliada);
  }
  return (
    medidas: [for (final lado in lados) medidasDaPartida(lado, avaliadas)],
    recusa: null,
    posicoes: avaliadas.length,
  );
}
