/// Quais partidas valem, em que faixa entram e quando parar de ler. O
/// resultado é a árvore de contagem e os números do relatório.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:icheckmate/dominio/base_de_lances.dart';

import 'arvore_de_contagem.dart';
import 'leitor_de_partidas.dart';

/// Por que a leitura acabou.
enum Parada { cota, tempo, fim }

/// Por que uma partida ficou de fora.
enum Descarte {
  posicaoOuVariante('posição de saída própria ou variante'),
  bot('com BOT'),
  semRating('sem rating numérico'),
  ratingBaixo('rating abaixo de $ratingDeMestre'),
  correspondencia('correspondência ou sem ritmo'),
  rapidaDemais('bala e ultrabala (menos de $segundosNoMinimo s)'),
  poucosLances('lances de menos'),
  faixaCheia('faixa já cheia');

  const Descarte(this.texto);
  final String texto;
}

const segundosNoMinimo = 180;
const ratingDeMestre = 2200;
const lancesNoMinimo = 2;
const lancesDeMestresNoMinimo = 16;
const lancesPorPartida = 40;

/// Tempo da partida pelo TimeControl ("180+2" → 180 + 40 × 2), ou nulo se for
/// correspondência ("-") ou não vier.
int? segundosDoRitmo(String ritmo) {
  final partes = ritmo.split('+');
  if (partes.length != 2) return null;
  final base = int.tryParse(partes[0]);
  final acrescimo = int.tryParse(partes[1]);
  return base == null || acrescimo == null ? null : base + 40 * acrescimo;
}

/// O que uma leitura contou.
class ResultadoDaLeitura {
  ResultadoDaLeitura({
    required this.lidas,
    required this.contadas,
    required this.descartes,
    required this.parada,
    required this.nos,
    required this.milissegundos,
    required this.picoDeMemoria,
  });

  factory ResultadoDaLeitura.deJson(Map<String, Object?> json) =>
      ResultadoDaLeitura(
        lidas: json['lidas']! as int,
        contadas: (json['contadas']! as List<Object?>).cast<int>(),
        descartes: (json['descartes']! as Map<String, Object?>).map(
          (nome, n) => MapEntry(Descarte.values.byName(nome), n! as int),
        ),
        parada: Parada.values.byName(json['parada']! as String),
        nos: json['nos']! as int,
        milissegundos: json['milissegundos']! as int,
        picoDeMemoria: json['picoDeMemoria']! as int,
      );

  final int lidas;

  /// Uma contagem por faixa (nos mestres, uma só).
  final List<int> contadas;
  final Map<Descarte, int> descartes;
  final Parada parada;
  final int nos;
  final int milissegundos;
  final int picoDeMemoria;

  Map<String, Object?> paraJson() => {
    'lidas': lidas,
    'contadas': contadas,
    'descartes': descartes.map((d, n) => MapEntry(d.name, n)),
    'parada': parada.name,
    'nos': nos,
    'milissegundos': milissegundos,
    'picoDeMemoria': picoDeMemoria,
  };
}

/// Base das duas contagens: números, árvore e parada pelo tempo.
abstract class Contagem implements OuvinteDePartidas {
  Contagem(this.arvore, {this.limite, Duration Function()? relogio})
    : contadas = List.filled(arvore.faixas, 0) {
    final cronometro = Stopwatch()..start();
    _relogio = relogio ?? () => cronometro.elapsed;
  }

  final ArvoreDeContagem arvore;
  final List<int> contadas;
  final descartes = <Descarte, int>{};

  /// Tempo máximo de leitura; nulo = sem limite.
  final Duration? limite;
  late final Duration Function() _relogio;

  int lidas = 0;
  Parada? _parada;
  var _faixa = 0;

  /// A faixa da partida, ou o motivo de ela ficar de fora.
  (int, Descarte?) avaliar(Cabecalhos cabecalhos);

  int get lancesNecessarios;

  /// Depois de cada partida contada: as cotas encheram?
  bool get cheia => false;

  void descartar(Descarte motivo) =>
      descartes[motivo] = (descartes[motivo] ?? 0) + 1;

  @override
  bool cabecalhosProntos(Cabecalhos cabecalhos) {
    lidas++;
    final (faixa, motivo) = avaliar(cabecalhos);
    _faixa = faixa;
    if (motivo != null) descartar(motivo);
    return motivo == null;
  }

  @override
  bool partida(Uint16List lances, int quantos) {
    if (quantos < lancesNecessarios) {
      descartar(Descarte.poucosLances);
      return true;
    }
    arvore.somar(lances, quantos, _faixa);
    contadas[_faixa]++;
    if (cheia) _parada = Parada.cota;
    return _parada == null;
  }

  /// Lê [arquivo] (pode ser a entrada padrão) até o fim ou até a parada. O
  /// tempo é olhado a cada pedaço lido.
  ResultadoDaLeitura lerTudo(RandomAccessFile arquivo, {int pedaco = 1 << 20}) {
    final leitor = LeitorDePartidas(
      arvore.vocabulario,
      this,
      maximo: lancesPorPartida,
    );
    final dados = Uint8List(pedaco);
    while (true) {
      final lidos = arquivo.readIntoSync(dados);
      if (lidos == 0) {
        leitor.terminar();
        _parada ??= Parada.fim;
        break;
      }
      if (!leitor.ler(dados, lidos)) break;
      if (limite case final limite? when _relogio() >= limite) {
        _parada = Parada.tempo;
        break;
      }
    }
    return ResultadoDaLeitura(
      lidas: lidas,
      contadas: contadas,
      descartes: descartes,
      parada: _parada!,
      nos: arvore.nos,
      milissegundos: _relogio().inMilliseconds,
      picoDeMemoria: ProcessInfo.maxRss,
    );
  }
}

/// Partidas comuns do Lichess: quatro faixas, com cota em cada uma.
class ContagemDasComuns extends Contagem {
  ContagemDasComuns({
    required this.porFaixa,
    int visitasAntesDoFilho = 2,
    super.limite,
    super.relogio,
  }) : super(
         ArvoreDeContagem(
           faixas: FaixaDeRating.values.length,
           visitasAntesDoFilho: visitasAntesDoFilho,
         ),
       );

  final int porFaixa;

  @override
  int get lancesNecessarios => lancesNoMinimo;

  @override
  bool get cheia => contadas.every((n) => n >= porFaixa);

  @override
  (int, Descarte?) avaliar(Cabecalhos c) {
    if (c.temFen || c.temSetUp || c.variante.isNotEmpty) {
      return (0, Descarte.posicaoOuVariante);
    }
    if (c.temBot) return (0, Descarte.bot);
    if (c.brancas < 0 || c.pretas < 0) return (0, Descarte.semRating);
    final segundos = segundosDoRitmo(c.ritmo);
    if (segundos == null) return (0, Descarte.correspondencia);
    if (segundos < segundosNoMinimo) return (0, Descarte.rapidaDemais);
    final faixa = FaixaDeRating.dosRatings(c.brancas, c.pretas).index;
    return (faixa, contadas[faixa] >= porFaixa ? Descarte.faixaCheia : null);
  }
}

/// Transmissões do Lichess: os dois com 2200 ou mais, sem cota e sem o corte
/// de memória.
class ContagemDosMestres extends Contagem {
  ContagemDosMestres() : super(ArvoreDeContagem(faixas: 1));

  @override
  int get lancesNecessarios => lancesDeMestresNoMinimo;

  @override
  (int, Descarte?) avaliar(Cabecalhos c) {
    final variante = c.variante.isNotEmpty && c.variante != 'Standard';
    if (c.temFen || c.temSetUp || variante) {
      return (0, Descarte.posicaoOuVariante);
    }
    if (c.brancas < 0 || c.pretas < 0) return (0, Descarte.semRating);
    if (c.brancas < ratingDeMestre || c.pretas < ratingDeMestre) {
      return (0, Descarte.ratingBaixo);
    }
    return (0, null);
  }
}
