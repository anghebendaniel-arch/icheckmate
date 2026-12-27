/// As aberturas de "Montar com ajuda" (R09b): lista fixa, com o estilo escrito
/// à mão (o da linha principal). Os nomes são dados, em inglês.
library;

import 'aberturas.dart';
import 'arvore.dart';
import 'consulta_da_base.dart';
import 'linha_do_estudo.dart' show textoDaFicha;
import 'repertorio.dart';

enum EstiloDaAbertura { solida, equilibrada, agressiva }

/// As seções da lista, na ordem da tela.
enum GrupoDeAberturas {
  comE4(CorDoRepertorio.brancas),
  comD4(CorDoRepertorio.brancas),
  outras(CorDoRepertorio.brancas),
  contraE4(CorDoRepertorio.pretas),
  contraD4(CorDoRepertorio.pretas);

  const GrupoDeAberturas(this.cor);

  final CorDoRepertorio cor;
}

class AberturaParaMontar {
  AberturaParaMontar._(this.grupo, this.linha, this.nome, this.estilo);

  final GrupoDeAberturas grupo;

  /// Em SAN, sem números; acaba no lance da pessoa.
  final String linha;
  final String nome;
  final EstiloDaAbertura estilo;

  CorDoRepertorio get cor => grupo.cor;

  /// A linha, lance a lance.
  late final List<LanceDaMontagem> lances = () {
    final lances = <LanceDaMontagem>[];
    for (final san in lancesDoPgn(linha)) {
      final origem = lances.lastOrNull?.destino ?? chaveInicial;
      final posicao = posicaoDaChave(origem);
      lances.add(lanceDaMontagem(origem, posicao.parseSan(san)!, posicao)!);
    }
    return List<LanceDaMontagem>.unmodifiable(lances);
  }();

  /// A posição de onde a montagem parte.
  String get chave => lances.last.destino;

  /// "1. e4 c6 2. d4".
  late final String numerada = [
    for (final (i, l) in lances.indexed) textoDaFicha(i, l.san),
  ].join(' ');
}

final List<AberturaParaMontar> aberturasParaMontar = List.unmodifiable([
  for (final (grupo, linhas) in _lista)
    for (final (linha, nome, estilo) in linhas)
      AberturaParaMontar._(grupo, linha, nome, estilo),
]);

const _solida = EstiloDaAbertura.solida;
const _equilibrada = EstiloDaAbertura.equilibrada;
const _agressiva = EstiloDaAbertura.agressiva;

const _lista = [
  (
    GrupoDeAberturas.comE4,
    [
      ('e4 e5 Nf3 Nc6 Bc4', 'Italian Game', _equilibrada),
      ('e4 e5 Nf3 Nc6 Bb5', 'Ruy Lopez', _equilibrada),
      ('e4 e5 Nf3 Nc6 d4', 'Scotch Game', _agressiva),
      ('e4 e5 Nc3', 'Vienna Game', _equilibrada),
      ('e4 e5 f4', "King's Gambit", _agressiva),
      ('e4 e5 d4 exd4 c3', 'Danish Gambit', _agressiva),
    ],
  ),
  (
    GrupoDeAberturas.comD4,
    [
      ('d4 d5 Bf4', 'London System', _solida),
      ('d4 d5 c4', "Queen's Gambit", _equilibrada),
    ],
  ),
  (GrupoDeAberturas.outras, [('c4', 'English Opening', _equilibrada)]),
  (
    GrupoDeAberturas.contraE4,
    [
      ('e4 e5', "King's Pawn Game", _equilibrada),
      ('e4 c5', 'Sicilian Defense', _agressiva),
      ('e4 e6', 'French Defense', _solida),
      ('e4 d5', 'Scandinavian Defense', _equilibrada),
      ('e4 c6', 'Caro-Kann Defense', _solida),
      ('e4 d6', 'Pirc Defense', _agressiva),
      ('e4 g6', 'Modern Defense', _equilibrada),
      ('e4 Nf6', 'Alekhine Defense', _agressiva),
    ],
  ),
  (
    GrupoDeAberturas.contraD4,
    [
      ('d4 d5', "Queen's Pawn Game", _solida),
      ('d4 Nf6 c4 g6', "King's Indian Defense", _agressiva),
      ('d4 d5 c4 c6', 'Slav Defense', _solida),
      ('d4 d5 c4 e6', "Queen's Gambit Declined", _solida),
      ('d4 Nf6 c4 e6 Nc3 Bb4', 'Nimzo-Indian Defense', _solida),
      ('d4 Nf6 c4 e6 Nf3 b6', "Queen's Indian Defense", _solida),
      ('d4 Nf6 c4 g6 Nc3 d5', 'Grünfeld Defense', _agressiva),
      ('d4 Nf6 c4 c5', 'Benoni Defense', _agressiva),
      ('d4 Nf6 c4 e5', 'Budapest Gambit', _agressiva),
      ('d4 f5', 'Dutch Defense', _agressiva),
    ],
  ),
];

/// Uma linha da lista: a [parte] do último lance da abertura na posição de
/// antes dele, na faixa.
typedef AberturaNaLista = ({AberturaParaMontar abertura, double parte});

/// As seções de [cor] com o que tem [pesquisa] no nome (sem diferença de
/// maiúscula e acento), da que tem mais partidas na faixa para a que tem menos.
/// Seção vazia não entra.
List<(GrupoDeAberturas, List<AberturaNaLista>)> aberturasNaLista(
  ConsultaDaBase consulta,
  CorDoRepertorio cor, {
  String pesquisa = '',
}) {
  final procurado = normalizar(pesquisa.trim());
  int partidas(AberturaParaMontar a) => consulta.lugar(a.chave).partidas;
  final secoes = <(GrupoDeAberturas, List<AberturaNaLista>)>[];
  for (final grupo in GrupoDeAberturas.values.where((g) => g.cor == cor)) {
    final achadas = [
      for (final a in aberturasParaMontar)
        if (a.grupo == grupo && normalizar(a.nome).contains(procurado)) a,
    ];
    if (achadas.isEmpty) continue;
    // O sort do Dart não mantém a ordem no empate.
    achadas.sort((a, b) {
      final porPartidas = partidas(b).compareTo(partidas(a));
      return porPartidas != 0 ? porPartidas : a.nome.compareTo(b.nome);
    });
    secoes.add((
      grupo,
      [
        for (final a in achadas)
          (
            abertura: a,
            parte:
                consulta
                    .lugar(a.lances.last.origem)
                    .respostas
                    .where((r) => r.uci == a.lances.last.uci)
                    .map((r) => r.parte)
                    .firstOrNull ??
                0,
          ),
      ],
    ));
  }
  return secoes;
}
