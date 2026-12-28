/// As medidas de uma partida avaliada pelo motor (C02b1): em cada parte do
/// jogo, quantos casos e quantos erros ou acertos de um lado, e a soma delas em
/// muitas partidas. A tabela por rating (ferramentas/niveis/) e a análise
/// completa do app contam por aqui.
library;

import 'dart:math' as math;

import 'package:dartchess/dartchess.dart';

import 'arvore.dart';
import 'leitura_de_partidas.dart';
import 'partida_online.dart';
import 'regua_da_perda.dart';
import 'repertorio.dart';
import 'saida_do_motor.dart';

/// O que se mede. [texto] vai na tabela: nunca renomear.
enum MedidaDaPartida {
  abertura('abertura', maisEMelhor: false, sobeComORating: false),
  meioJogo(
    'meio_jogo',
    maisEMelhor: false,
    sobeComORating: false,
    temNivel: false,
  ),
  finalDaPartida(
    'final',
    maisEMelhor: false,
    sobeComORating: false,
    temNivel: false,
  ),
  errosGraves('erros_graves', maisEMelhor: false, sobeComORating: false),
  punir('punir', maisEMelhor: true, sobeComORating: true, temNivel: false),
  converter(
    'converter',
    maisEMelhor: true,
    sobeComORating: true,
    minimoDeCasos: 50,
    temNivel: false,
  ),

  /// Salvar é melhor, mas a taxa desce com o rating: numa faixa, quem está
  /// perdido joga contra gente que converte mais. São as partidas de
  /// [converter] vistas do outro lado.
  salvar(
    'salvar',
    maisEMelhor: true,
    sobeComORating: false,
    minimoDeCasos: 50,
    temNivel: false,
  ),

  /// Jogar com pouco tempo aumenta com o rating (na tabela de 28/12/2026, de 4,3
  /// para 10,3 em 100 no blitz), mas continua pior do que não jogar.
  relogio('relogio', maisEMelhor: false, sobeComORating: true, temNivel: false);

  const MedidaDaPartida(
    this.texto, {
    required this.maisEMelhor,
    required this.sobeComORating,
    this.minimoDeCasos = 300,
    this.temNivel = true,
  });

  final String texto;

  /// Taxa maior que a dos outros é boa notícia.
  final bool maisEMelhor;

  /// Para que lado a taxa vai quando o rating sobe: só para alisar a tabela e
  /// andar nela.
  final bool sobeComORating;

  /// Com menos casos que isto, "poucas": lances, ou partidas em [converter] e
  /// [salvar].
  final int minimoDeCasos;

  /// Falso: só a comparação com o normal do rating. Com 300 partidas, na tabela
  /// de 28/12/2026, a faixa da abertura e dos erros graves tem de 165 a 465
  /// pontos em qualquer rating; nas outras ela não diz nada: no blitz, perto de
  /// 1500, passa de 800 no meio-jogo e de 1.000 em punir, e pega quase a escala
  /// toda no final, em converter e no relógio.
  final bool temNivel;
}

/// Uma posição avaliada. [melhorLance] em UCI, como o motor o escreve; nulo
/// quando o jogo acabou.
typedef PosicaoAvaliada = ({Avaliacao avaliacao, String? melhorLance});

/// Quantos lances da pessoa são a abertura.
const lancesDaAbertura = 10;

/// Com tantas peças ou menos, dos dois lados e sem contar peões e reis, é final.
const pecasDoFinal = 6;

/// A vantagem a converter, em centipeões; do outro lado, a posição perdida.
const vantagemGanha = 300;

/// x casos em que aconteceu, de n, somados por partida: a margem sai da
/// diferença entre as partidas, porque os lances de uma se parecem.
class ContagemDaMedida {
  const ContagemDaMedida({
    required this.partidas,
    required this.somaX,
    required this.somaN,
    required this.somaXX,
    required this.somaXN,
    required this.somaNN,
  });

  static const vazia = ContagemDaMedida(
    partidas: 0,
    somaX: 0,
    somaN: 0,
    somaXX: 0,
    somaXN: 0,
    somaNN: 0,
  );

  /// A de uma partida, de um lado.
  const ContagemDaMedida.daPartida(int x, int n)
    : partidas = n > 0 ? 1 : 0,
      somaX = x,
      somaN = n,
      somaXX = x * x,
      somaXN = x * n,
      somaNN = n * n;

  /// As que têm algum caso.
  final int partidas;
  final int somaX;
  final int somaN;
  final int somaXX;
  final int somaXN;
  final int somaNN;

  /// De 0 a 1; nula sem nenhum caso.
  double? get taxa => somaN == 0 ? null : somaX / somaN;

  /// 2 × √(Σ(x − taxa × n)²) ÷ Σn, nas somas guardadas. Nula sem nenhum caso.
  double? get margem {
    final taxa = this.taxa;
    if (taxa == null) return null;
    final quadrados = somaXX - 2 * taxa * somaXN + taxa * taxa * somaNN;
    return 2 * math.sqrt(math.max(0, quadrados)) / somaN;
  }

  ContagemDaMedida operator +(ContagemDaMedida outra) => ContagemDaMedida(
    partidas: partidas + outra.partidas,
    somaX: somaX + outra.somaX,
    somaN: somaN + outra.somaN,
    somaXX: somaXX + outra.somaXX,
    somaXN: somaXN + outra.somaXN,
    somaNN: somaNN + outra.somaNN,
  );
}

/// Uma contagem por medida, todas sempre presentes.
typedef ContagemDasMedidas = Map<MedidaDaPartida, ContagemDaMedida>;

ContagemDasMedidas somarMedidas(ContagemDasMedidas a, ContagemDasMedidas b) => {
  for (final medida in MedidaDaPartida.values) medida: a[medida]! + b[medida]!,
};

final ContagemDasMedidas nenhumaMedida = {
  for (final medida in MedidaDaPartida.values) medida: ContagemDaMedida.vazia,
};

/// As medidas de [partida] do lado da pessoa. [avaliadas]: da posição inicial à
/// última, uma a mais que os lances. Lance ilegal lança [FormatException].
ContagemDasMedidas medidasDaPartida(
  PartidaOnline partida,
  List<PosicaoAvaliada> avaliadas,
) {
  final sans = partida.sans;
  if (avaliadas.length != sans.length + 1) {
    throw ArgumentError(
      '${avaliadas.length} posições avaliadas para ${sans.length} lances',
    );
  }
  final posicoes = posicoesDaPartida(sans);
  final perdas = [
    for (var i = 0; i < sans.length; i++)
      _perda(posicoes[i], sans[i], avaliadas[i], avaliadas[i + 1].avaliacao),
  ];
  final eu = partida.cor == CorDoRepertorio.brancas ? Side.white : Side.black;
  final casos = {for (final m in MedidaDaPartida.values) m: (x: 0, n: 0)};
  void contar(MedidaDaPartida medida, bool aconteceu) {
    final (:x, :n) = casos[medida]!;
    casos[medida] = (x: aconteceu ? x + 1 : x, n: n + 1);
  }

  var ganhou = false;
  var perdeu = false;
  for (var i = 0; i < sans.length; i++) {
    final vantagem = _vantagemDe(avaliadas[i + 1].avaliacao, eu);
    if (posicoes[i].turn != eu) {
      perdeu |= vantagem <= -vantagemGanha;
      continue;
    }
    ganhou |= vantagem >= vantagemGanha;
    contar(
      i ~/ 2 < lancesDaAbertura
          ? MedidaDaPartida.abertura
          : _pecas(posicoes[i].board) <= pecasDoFinal
          ? MedidaDaPartida.finalDaPartida
          : MedidaDaPartida.meioJogo,
      perdas[i] >= Gravidade.erro.corte,
    );
    contar(MedidaDaPartida.errosGraves, perdas[i] >= Gravidade.erroGrave.corte);
    if (i > 0 && perdas[i - 1] >= Gravidade.erroGrave.corte) {
      contar(MedidaDaPartida.punir, perdas[i] < Gravidade.imprecisao.corte);
    }
    if (_poucoTempo(partida, i) case final pouco?) {
      contar(MedidaDaPartida.relogio, pouco);
    }
  }
  if (ganhou) {
    contar(
      MedidaDaPartida.converter,
      partida.resultado == ResultadoDaPartida.vitoria,
    );
  }
  if (perdeu) {
    contar(
      MedidaDaPartida.salvar,
      partida.resultado != ResultadoDaPartida.derrota,
    );
  }
  return casos.map(
    (medida, caso) =>
        MapEntry(medida, ContagemDaMedida.daPartida(caso.x, caso.n)),
  );
}

/// Quanto custou o lance [san]. O que o motor também escolheu não custa nada
/// (E06), escreva ele o roque como for.
double _perda(
  Position origem,
  String san,
  PosicaoAvaliada antes,
  Avaliacao depois,
) {
  if (antes.melhorLance case final uci?) {
    final melhor = Move.parse(uci);
    if (melhor != null &&
        normalizarLance(origem, melhor)?.uci ==
            normalizarLance(origem, origem.parseSan(san)!)!.uci) {
      return 0;
    }
  }
  return pontosPerdidos(antes.avaliacao, depois, lado: origem.turn);
}

/// Em centipeões, a favor de [lado]; o mate passa de qualquer vantagem.
num _vantagemDe(Avaliacao avaliacao, Side lado) {
  final dasBrancas = avaliacao.mateEm == null
      ? avaliacao.centipeoes!
      : avaliacao.mateEm! * double.infinity;
  return lado == Side.white ? dasBrancas : -dasBrancas;
}

/// Dos dois lados, sem peões nem reis.
int _pecas(Board board) =>
    board.occupied.size - board.pawns.size - board.kings.size;

/// O lance de índice [i] foi pensado com menos de 10% do tempo inicial? Nulo no
/// 1º lance de cada lado, sem relógio e sem tempo inicial (0+5).
bool? _poucoTempo(PartidaOnline p, int i) {
  if (i < 2 || i >= p.relogios.length || p.segundosIniciais <= 0) return null;
  // 10% em centésimos: segundos × 100 ÷ 10.
  return p.relogios[i - 2] < p.segundosIniciais * 10;
}
