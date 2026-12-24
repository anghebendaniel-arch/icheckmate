/// Reconhecimento do nome da abertura pela posição (TEC-02).
///
/// A base é a do Lichess (`assets/aberturas/*.tsv`, CC0): cada linha tem o
/// código ECO, o nome e os lances em PGN. A busca é pela posição, não pela
/// sequência de lances, para achar o nome também por transposição.
library;

import 'package:dartchess/dartchess.dart';

/// Uma abertura da base: código ECO e nome (em inglês, como no Lichess).
class Abertura {
  const Abertura(this.eco, this.nome);

  final String eco;
  final String nome;

  /// Texto mostrado na tela: `<ECO> <nome>`, por exemplo "C50 Italian Game".
  String get rotulo => '$eco $nome';

  @override
  bool operator ==(Object other) =>
      other is Abertura && other.eco == eco && other.nome == nome;

  @override
  int get hashCode => Object.hash(eco, nome);

  @override
  String toString() => rotulo;
}

/// Chave da posição: os 4 primeiros campos do FEN do dartchess (peças, vez,
/// roques e en passant), sem os contadores de lances.
///
/// O dartchess só escreve a casa de en passant quando a captura é legal, como
/// o python-chess com que a base foi conferida. Por isso 1. e4 dá a mesma
/// chave da base; um FEN montado à mão, com "e3", não acharia o nome.
String chaveDaPosicao(Position posicao) =>
    posicao.fen.split(' ').take(4).join(' ');

/// Base de aberturas: da chave da posição para a abertura.
class BaseDeAberturas {
  BaseDeAberturas._(this._porPosicao, this.repetidas);

  /// Monta a base a partir do conteúdo dos arquivos TSV (com cabeçalho
  /// `eco`, `name`, `pgn`). Linha com lance ilegal ou formato errado lança
  /// [FormatException]: a base vem de arquivos fixos, conferidos por teste.
  ///
  /// Posição repetida fica com a primeira abertura, e a linha repetida vai
  /// para [repetidas] (o teste confere que a base não tem nenhuma).
  factory BaseDeAberturas.deTsv(Iterable<String> arquivos) {
    final porPosicao = <String, Abertura>{};
    final repetidas = <String>[];
    for (final arquivo in arquivos) {
      final linhas = arquivo.split('\n');
      for (var i = 0; i < linhas.length; i++) {
        final linha = linhas[i].trimRight();
        if (linha.isEmpty) continue;
        final campos = linha.split('\t');
        if (campos.length != 3) {
          throw FormatException('Linha ${i + 1} sem 3 colunas', linha);
        }
        if (i == 0 && campos[0] == 'eco') continue; // cabeçalho
        final posicao = posicoesDaLinha(campos[2]).last;
        final chave = chaveDaPosicao(posicao);
        if (porPosicao.containsKey(chave)) {
          repetidas.add(linha);
          continue;
        }
        porPosicao[chave] = Abertura(campos[0], campos[1]);
      }
    }
    return BaseDeAberturas._(porPosicao, List.unmodifiable(repetidas));
  }

  final Map<String, Abertura> _porPosicao;

  /// Linhas cuja posição já estava na base (ficaram de fora).
  final List<String> repetidas;

  /// Número de posições com nome.
  int get tamanho => _porPosicao.length;

  /// A abertura desta posição, se ela estiver na base.
  Abertura? daPosicao(Position posicao) => _porPosicao[chaveDaPosicao(posicao)];

  /// A abertura da última posição da linha que está na base; `null` se
  /// nenhuma estiver. [posicoes] vai da primeira posição à atual.
  Abertura? daLinha(List<Position> posicoes) {
    for (var i = posicoes.length - 1; i >= 0; i--) {
      final abertura = daPosicao(posicoes[i]);
      if (abertura != null) return abertura;
    }
    return null;
  }

  /// Como [daLinha], pelas chaves das posições (as da árvore já são as da
  /// base), sem montar nenhuma.
  Abertura? daLinhaDeChaves(List<String> chaves) {
    for (final chave in chaves.reversed) {
      if (_porPosicao[chave] case final abertura?) return abertura;
    }
    return null;
  }
}

/// Os lances em SAN de um PGN simples, sem números de lance ("1. e4 e5" →
/// ["e4", "e5"]).
List<String> lancesDoPgn(String pgn) => pgn
    .split(RegExp(r'\s+'))
    .where((t) => t.isNotEmpty && !RegExp(r'^\d+\.+$').hasMatch(t))
    .toList();

/// Joga os lances em SAN a partir da posição inicial e devolve todas as
/// posições da linha, da inicial à última. Lance ilegal lança
/// [FormatException].
List<Position> posicoesDaLinha(String pgn) {
  final posicoes = <Position>[Chess.initial];
  for (final lance in lancesDoPgn(pgn)) {
    final move = posicoes.last.parseSan(lance);
    if (move == null) throw FormatException('Lance ilegal "$lance"', pgn);
    posicoes.add(posicoes.last.playUnchecked(move));
  }
  return posicoes;
}
