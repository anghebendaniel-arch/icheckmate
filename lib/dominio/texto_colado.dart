/// O texto colado no Tabuleiro livre (P05): um FEN ou um PGN, do qual entra
/// só a linha principal do 1º jogo. Nada é gravado. Sem Flutter e sem texto
/// de tela.
library;

import 'package:dartchess/dartchess.dart';

import 'aberturas.dart';
import 'arvore.dart';
import 'conferencia_do_pgn.dart';
import 'linha_do_estudo.dart';
import 'linha_jogada.dart';

/// Maior texto que o "Colar" lê; maior que isso é caso de importar o arquivo.
const limiteDoTextoColado = 20000;

/// O que ficou de fora do texto colado.
enum AvisoDoTextoColado { semVariantes, soOPrimeiroJogo }

/// Por que o texto colado não abriu.
enum TipoDeErroDoTextoColado {
  /// Lance ilegal ou que não se entende na linha principal.
  lanceIlegal,

  /// FEN (colado ou do cabeçalho) que não é uma posição possível.
  fenInvalido,

  /// Nem FEN nem PGN, PGN sem lances e sem FEN, ou de outra variante.
  naoEntendido,

  /// Passa de [limiteDoTextoColado].
  grandeDemais,
}

/// Erro no texto colado. [lance] vem numerado pela posição de onde ele sai
/// ("3. Bb4", "12… Kg8"), só em [TipoDeErroDoTextoColado.lanceIlegal].
class ErroDoTextoColado implements Exception {
  const ErroDoTextoColado(this.tipo, {this.lance});

  final TipoDeErroDoTextoColado tipo;
  final String? lance;

  @override
  String toString() => 'ErroDoTextoColado(${tipo.name}, $lance)';
}

/// O texto colado, lido.
class TextoColado {
  const TextoColado(this.linha, {this.ladoEmbaixo, this.aviso});

  /// Na última posição.
  final LinhaJogada linha;

  /// O lado que joga, quando o texto é só uma posição; nulo numa linha (o
  /// tabuleiro fica como está).
  final Side? ladoEmbaixo;

  final AvisoDoTextoColado? aviso;
}

/// 8 fileiras separadas por "/". Outros sinais (o ":" de um link) não: não é
/// FEN.
final _tabuleiroDoFen = RegExp(r'^[A-Za-z0-9~]*(?:/[A-Za-z0-9~]*){7}$');
final _espacosDoFen = RegExp(r'[\s_]+');

/// Um cabeçalho no começo do texto; o mesmo desenho do dartchess.
final _cabecalho = RegExp(
  r'\[([A-Za-z0-9][A-Za-z0-9_+#=:-]*)\s+"((?:[^"\\]|\\"|\\\\)*)"\s*\]',
);

/// O que `Variant` diz quando o jogo é de xadrez comum. O Chess960 fica de
/// fora: o roque dele, na forma e1g1, se confunde com um lance de rei.
const _xadrezComum = {
  'chess',
  'standard',
  'from position',
  'classical',
  'normal',
};

/// Lê [texto]; se não serve, lança [ErroDoTextoColado].
TextoColado lerTextoColado(String texto) {
  if (texto.length > limiteDoTextoColado) {
    throw const ErroDoTextoColado(TipoDeErroDoTextoColado.grandeDemais);
  }
  var limpo = texto.replaceAll('\r\n', '\n');
  if (limpo.startsWith('\uFEFF')) limpo = limpo.substring(1);
  limpo = limpo.trim();
  if (!limpo.contains('\n') &&
      _tabuleiroDoFen.hasMatch(limpo.split(_espacosDoFen).first)) {
    return _soAPosicao(_posicaoDoFen(limpo));
  }
  return _lerPgn(limpo);
}

TextoColado _soAPosicao(Position posicao, {AvisoDoTextoColado? aviso}) =>
    TextoColado(
      LinhaJogada.de(posicao),
      ladoEmbaixo: posicao.turn,
      aviso: aviso,
    );

/// A posição do [fen]. A inicial é sempre [Chess.initial], no lance 1.
Position _posicaoDoFen(String fen) {
  try {
    final lido = Setup.parseFen(fen.trim());
    final posicao = Chess.fromSetup(
      Setup(
        board: lido.board,
        turn: lido.turn,
        castlingRights: lido.castlingRights,
        epSquare: lido.epSquare,
        halfmoves: lido.halfmoves,
        fullmoves: lido.fullmoves < 1 ? 1 : lido.fullmoves,
      ),
    );
    return chaveDaPosicao(posicao) == chaveInicial ? Chess.initial : posicao;
  } on FenException {
    throw const ErroDoTextoColado(TipoDeErroDoTextoColado.fenInvalido);
  } on PositionSetupException {
    throw const ErroDoTextoColado(TipoDeErroDoTextoColado.fenInvalido);
  }
}

TextoColado _lerPgn(String texto) {
  final (:cabecalhos, :resto) = _separarCabecalhos(texto);
  final variante = cabecalhos['Variant'];
  if (variante != null &&
      !_xadrezComum.contains(variante.trim().toLowerCase())) {
    throw const ErroDoTextoColado(TipoDeErroDoTextoColado.naoEntendido);
  }
  final fen = cabecalhos['FEN'];
  final partida = fen == null ? Chess.initial : _posicaoDoFen(fen);
  final antes = partida.ply;

  final TextoConferido conferido;
  try {
    conferido = conferirTextoDosLances(
      resto,
      meiosLancesDaPartida: antes,
      soLinhaPrincipal: true,
    );
  } on ErroDePgn catch (erro) {
    throw erro.semSinalDeLance
        ? const ErroDoTextoColado(TipoDeErroDoTextoColado.naoEntendido)
        : ErroDoTextoColado(
            TipoDeErroDoTextoColado.lanceIlegal,
            lance: erro.lance,
          );
  }
  // O dartchess não para no 2º jogo: só recebe o texto do 1º.
  final jogo = PgnGame.parsePgn(resto.substring(0, conferido.fimDoJogo));
  final lances = <LanceNormalizado>[];
  var posicao = partida;
  for (final no in jogo.moves.mainline()) {
    final lance = posicao.parseSan(no.san);
    final jogado = lance == null ? null : normalizarLance(posicao, lance);
    if (jogado == null) {
      throw ErroDoTextoColado(
        TipoDeErroDoTextoColado.lanceIlegal,
        lance: lanceNumerado(antes + lances.length, no.san),
      );
    }
    lances.add(jogado);
    posicao = jogado.destino;
  }
  final aviso = conferido.temVariantes
      ? AvisoDoTextoColado.semVariantes
      : conferido.temMaisJogos
      ? AvisoDoTextoColado.soOPrimeiroJogo
      : null;
  if (lances.isNotEmpty) {
    return TextoColado(LinhaJogada.de(partida, lances), aviso: aviso);
  }
  if (fen == null) {
    throw const ErroDoTextoColado(TipoDeErroDoTextoColado.naoEntendido);
  }
  return _soAPosicao(partida, aviso: aviso);
}

/// Os cabeçalhos do 1º jogo e o texto depois deles, que pode começar na mesma
/// linha do último (PGN colado numa linha só). Comentário e linha de ";" ou
/// "%" entre os cabeçalhos são pulados; cabeçalho malfeito, até o "]" ou o
/// fim da linha.
({Map<String, String> cabecalhos, String resto}) _separarCabecalhos(
  String texto,
) {
  final cabecalhos = <String, String>{};
  var i = 0;
  while (true) {
    while (i < texto.length && texto[i].trim().isEmpty) {
      i++;
    }
    if (i == texto.length) break;
    final c = texto[i];
    if (c == '[') {
      final achado = _cabecalho.matchAsPrefix(texto, i);
      if (achado != null) {
        cabecalhos[achado[1]!] = achado[2]!
            .replaceAll(r'\"', '"')
            .replaceAll(r'\\', r'\');
        i = achado.end;
        continue;
      }
    } else if (c != '{' && c != ';' && c != '%') {
      break;
    }
    final fecho = switch (c) {
      '[' => RegExp(r'[\]\n]'),
      '{' => RegExp('}'),
      _ => RegExp(r'\n'),
    }.firstMatch(texto.substring(i));
    i = fecho == null ? texto.length : i + fecho.end;
  }
  return (cabecalhos: cabecalhos, resto: texto.substring(i));
}
