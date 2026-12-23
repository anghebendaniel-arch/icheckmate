/// Escritor de PGN (P04): a árvore do repertório no formato do Chess Prep
/// (docs/referencia/formato-chess-prep.md) e o nome sugerido do arquivo. Sem
/// Flutter, sem banco e sem texto de tela.
///
/// A árvore do app é por posição; o PGN é uma árvore de linhas. Cada caminho
/// que chega a uma posição escreve de novo a continuação dela, como o Chess
/// Prep. Se assim o arquivo passaria do limite da importação, a continuação
/// sai só na 1ª vez em que a posição aparece.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'arvore.dart';
import 'comentario.dart';
import 'leitor_de_pgn.dart' show limiteDeBytesDoPgn;

/// O que o escritor precisa, num valor só (vai a um isolate).
typedef PgnAEscrever = ({
  ArvoreDoRepertorio arvore,
  String nome,

  /// O dia do export, no horário do aparelho.
  DateTime data,
  bool incluirComentarios,
});

/// O arquivo pronto para gravar: UTF-8 sem BOM.
Uint8List escreverPgnEmBytes(PgnAEscrever pedido) =>
    utf8.encode(escreverPgn(pedido));

/// Cabeçalho de 7 linhas, uma vazia e a árvore numa linha só, com LF.
/// [limiteDeBytes]: tamanho do arquivo, em bytes do UTF-8, a partir do qual
/// as continuações repetidas ficam de fora (os testes usam um menor).
String escreverPgn(
  PgnAEscrever pedido, {
  int limiteDeBytes = limiteDeBytesDoPgn,
}) {
  final cabecalho = _cabecalho(pedido.nome, pedido.data);
  final livres =
      limiteDeBytes - _bytesDe(cabecalho) - '*\n'.length; // o fim do texto
  final arvore = pedido.arvore;
  final comentarios = pedido.incluirComentarios;
  final lances =
      _Escrita(arvore, comentarios, repetir: true, limite: livres).texto() ??
      _Escrita(arvore, comentarios, repetir: false).texto()!;
  return '$cabecalho$lances*\n';
}

String _cabecalho(String nome, DateTime data) {
  String digitos(int n, int quantos) => n.toString().padLeft(quantos, '0');
  final evento = nome.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
  final dia =
      '${digitos(data.year, 4)}.${digitos(data.month, 2)}.'
      '${digitos(data.day, 2)}';
  return '[Event "$evento"]\n'
      '[Site "iCheckmate"]\n'
      '[Date "$dia"]\n'
      '[Round "?"]\n'
      '[White "?"]\n'
      '[Black "?"]\n'
      '[Result "*"]\n'
      '\n';
}

int _bytesDe(String texto) => utf8.encode(texto).length;

/// Um passo da escrita, tirado de uma pilha: repertório fundo não estoura a
/// pilha de chamadas.
sealed class _Passo {
  const _Passo();
}

/// Escrever o que vem depois da posição [posicaoId], alcançada após
/// [meioLance] meios-lances.
class _Continuar extends _Passo {
  const _Continuar(this.posicaoId, this.meioLance);
  final int posicaoId;
  final int meioLance;
}

/// Escrever [lance] e a continuação dele entre parênteses.
class _Variante extends _Passo {
  const _Variante(this.lance, this.meioLance);
  final LanceDaArvore lance;
  final int meioLance;
}

class _FecharVariante extends _Passo {
  const _FecharVariante();
}

/// A posição deixa de estar no caminho atual.
class _Sair extends _Passo {
  const _Sair(this.posicaoId);
  final int posicaoId;
}

class _Escrita {
  _Escrita(
    this._arvore,
    this._comComentarios, {
    required this.repetir,
    this.limite,
  });

  final ArvoreDoRepertorio _arvore;
  final bool _comComentarios;

  /// Escrever a continuação em cada caminho que chega à posição; falso: só na
  /// 1ª vez em que ela aparece.
  final bool repetir;

  /// Mais bytes do que isto: [texto] desiste.
  final int? limite;

  final _saida = StringBuffer();
  int _bytes = 0;

  /// O próximo lance das pretas leva o número.
  bool _numerar = true;

  /// Com [repetir], as posições do caminho atual (um ciclo para ali); sem,
  /// todas as que já apareceram.
  final _vistas = <int>{};
  final _pilha = <_Passo>[];

  /// Os comentários já numa linha e o tamanho em bytes: na transposição, o
  /// mesmo sai várias vezes.
  final _comentarios = <int, (String, int)?>{};

  /// Os lances, cada palavra seguida de um espaço; nulo se passou de
  /// [limite].
  String? texto() {
    final raiz = _arvore.raiz;
    if (raiz == null) return '';
    if (!repetir) _vistas.add(raiz.id);
    _pilha.add(_Continuar(raiz.id, 0));
    while (_pilha.isNotEmpty) {
      switch (_pilha.removeLast()) {
        case _Continuar(:final posicaoId, :final meioLance):
          _continuar(posicaoId, meioLance);
        case _Variante(:final lance, :final meioLance):
          _palavra('(');
          _numerar = true;
          _pilha.add(const _FecharVariante());
          _escreverLance(lance, meioLance);
          _empilharDepoisDe(lance, meioLance);
        case _FecharVariante():
          _palavra(')');
          _numerar = true;
        case _Sair(:final posicaoId):
          _vistas.remove(posicaoId);
      }
      if (limite case final limite? when _bytes > limite) return null;
    }
    return _saida.toString();
  }

  /// O lance principal, cada variante inteira e a continuação do principal.
  void _continuar(int posicaoId, int meioLance) {
    if (repetir) {
      if (!_vistas.add(posicaoId)) return; // ciclo: a linha para aqui
      _pilha.add(_Sair(posicaoId));
    }
    final lances = _arvore.lancesDe(_arvore.posicaoPorId(posicaoId)!);
    if (lances.isEmpty) return;
    _escreverLance(lances.first, meioLance);
    _empilharDepoisDe(lances.first, meioLance);
    for (final lance in lances.skip(1).toList().reversed) {
      _pilha.add(_Variante(lance, meioLance));
    }
  }

  void _empilharDepoisDe(LanceDaArvore lance, int meioLance) {
    // Sem repetir, a posição conta como vista já quando o lance é escrito.
    if (repetir || _vistas.add(lance.paraPosicaoId)) {
      _pilha.add(_Continuar(lance.paraPosicaoId, meioLance + 1));
    }
  }

  void _escreverLance(LanceDaArvore lance, int meioLance) {
    final numero = meioLance ~/ 2 + 1;
    if (meioLance.isEven) {
      _palavra('$numero.');
    } else if (_numerar) {
      _palavra('$numero...');
    }
    _palavra(lance.san);
    _numerar = false;
    if (!_comComentarios) return;
    final comentario = _comentarios.putIfAbsent(lance.id, () {
      final texto = comentarioNumaLinha(lance.comentario ?? '');
      return texto.isEmpty ? null : ('{$texto}', _bytesDe(texto) + 2);
    });
    if (comentario == null) return;
    _palavra(comentario.$1, bytes: comentario.$2);
    _numerar = true;
  }

  /// [bytes]: o tamanho em UTF-8, quando [palavra] não é só ASCII.
  void _palavra(String palavra, {int? bytes}) {
    _saida
      ..write(palavra)
      ..write(' ');
    _bytes += (bytes ?? palavra.length) + 1;
  }
}

final _proibidos = RegExp(r'[\\/:*?"<>|\x00-\x1F\x7F-\x9F]');
final _soPontos = RegExp(r'^\.*$');

/// O nome sugerido na tela "Salvar": o do repertório, sem os caracteres que
/// os sistemas de arquivos recusam.
String nomeDoArquivoPgn(String nomeDoRepertorio) {
  final nome = nomeDoRepertorio.replaceAll(_proibidos, '-').trim();
  return _soPontos.hasMatch(nome) ? 'repertorio.pgn' : '$nome.pgn';
}
