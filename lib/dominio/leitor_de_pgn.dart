/// Leitor de PGN (P01a; tela e gravação na P01b): lê um arquivo do Chess Prep
/// (PGN com cabeçalho ou texto puro) ou PGN de outro lugar e devolve a
/// árvore do repertório já juntada por posição, com as mesmas regras do
/// estudo ([normalizarLance] e o critério do "repete"). Sem Flutter, sem
/// banco e sem texto de tela: a P01b transforma tipos e lances em texto.
library;

import 'dart:collection';
import 'dart:convert';

import 'package:dartchess/dartchess.dart';

import 'aberturas.dart';
import 'arvore.dart';
import 'conferencia_do_pgn.dart';
import 'linha_do_estudo.dart';
import 'repertorio.dart';

export 'conferencia_do_pgn.dart'
    show ErroDePgn, TipoDeErroDePgn, limiteDeBytesDoPgn, limiteDeLancesDoPgn;

/// O que o leitor deixou de fora ou juntou, sem parar a leitura.
enum TipoDeAviso {
  /// Jogo que começa fora da posição inicial (FEN diferente ou inválido, ou
  /// outra variante do xadrez): ficou de fora.
  posicaoInicialDiferente,

  /// Lance que voltaria a uma posição anterior (o "repete" do estudo): não
  /// entrou; a linha continua da posição de destino.
  repete,

  /// O mesmo lance, por dois caminhos, com comentários diferentes: ficou o 1º.
  comentarioDiferente,

  /// Comentário antes do 1º lance do jogo ou de uma variante, ou de um lance
  /// que não entrou: ficou de fora.
  comentarioIgnorado,
}

/// Um aviso da leitura. [jogo] começa em 1; [lance] numerado como no estudo
/// ("12… Kg8"), nulo quando o aviso é do jogo inteiro.
class AvisoDoPgn {
  const AvisoDoPgn(this.tipo, {required this.jogo, this.lance});

  final TipoDeAviso tipo;
  final int jogo;
  final String? lance;

  @override
  bool operator ==(Object other) =>
      other is AvisoDoPgn &&
      other.tipo == tipo &&
      other.jogo == jogo &&
      other.lance == lance;

  @override
  int get hashCode => Object.hash(tipo, jogo, lance);

  @override
  String toString() => 'AvisoDoPgn(${tipo.name}, jogo $jogo, $lance)';
}

/// Um lance da árvore lida. [ordem]: ordem entre os lances da mesma origem,
/// a partir de 1, na ordem em que aparecem pela 1ª vez no texto (como no
/// banco). [uci] e [san] na forma padrão do estudo.
class LanceLido {
  const LanceLido({
    required this.chaveDeOrigem,
    required this.chaveDeDestino,
    required this.uci,
    required this.san,
    required this.ordem,
    this.comentario,
  });

  final String chaveDeOrigem;
  final String chaveDeDestino;
  final String uci;
  final String san;
  final int ordem;
  final String? comentario;

  @override
  String toString() => 'LanceLido($san, $uci, ordem $ordem)';
}

/// O repertório lido, pronto para gravar.
class PgnLido {
  const PgnLido({
    required this.nome,
    required this.lances,
    required this.totalDePosicoes,
    required this.corSugerida,
    required this.bifurcacoesDasBrancas,
    required this.bifurcacoesDasPretas,
    required this.posicoesComMaisDeUmCaminho,
    required this.avisos,
  });

  /// O 1º Event válido do arquivo (sem espaços nas pontas); nulo se ausente,
  /// vazio ou "?".
  final String? nome;

  /// Na ordem em que cada lance aparece pela 1ª vez no texto.
  final List<LanceLido> lances;

  /// Todas as posições menos a inicial (o "N posições" do cartão).
  final int totalDePosicoes;

  /// A cor que ramifica menos; nula no empate (inclusive 0 a 0).
  final CorDoRepertorio? corSugerida;

  /// Posições com brancas a jogar e 2 ou mais lances guardados.
  final int bifurcacoesDasBrancas;

  /// Posições com pretas a jogar e 2 ou mais lances guardados.
  final int bifurcacoesDasPretas;

  /// Posições a que chegam 2 ou mais lances diferentes.
  final int posicoesComMaisDeUmCaminho;

  final List<AvisoDoPgn> avisos;
}

/// Lê [bytes]: UTF-8 e, se o UTF-8 for inválido, Latin-1 (PGN antigo do
/// Windows). Mais de [limiteDeBytesDoPgn]: erro antes de decodificar. Ver
/// [lerPgn].
PgnLido lerPgnDosBytes(List<int> bytes) {
  if (bytes.length > limiteDeBytesDoPgn) {
    throw const ErroDePgn(TipoDeErroDePgn.arquivoGrande);
  }
  String texto;
  try {
    texto = utf8.decode(bytes);
  } on FormatException {
    texto = latin1.decode(bytes, allowInvalid: true);
  }
  return lerPgn(texto);
}

/// Lê [texto] (sem BOM; CRLF e LF valem igual). Erro no arquivo lança
/// [ErroDePgn] e nada é devolvido pela metade.
PgnLido lerPgn(String texto) {
  var limpo = texto.replaceAll('\r\n', '\n');
  if (limpo.startsWith('\uFEFF')) limpo = limpo.substring(1);
  conferirTextoDosLances(limpo);
  final jogos = PgnGame.parseMultiGamePgn(
    limpo,
    initHeaders: PgnGame.emptyHeaders,
  );
  final montagem = _Montagem();
  String? nome;
  for (var i = 0; i < jogos.length; i++) {
    final jogo = jogos[i];
    final evento = jogo.headers['Event']?.trim();
    if (nome == null && evento != null && evento.isNotEmpty && evento != '?') {
      nome = evento;
    }
    final inicial = _posicaoInicial(jogo.headers);
    if (inicial == null) {
      montagem.avisar(TipoDeAviso.posicaoInicialDiferente, i + 1);
      continue;
    }
    if (_textoDosComentarios(jogo.comments) != null) {
      montagem.avisar(TipoDeAviso.comentarioIgnorado, i + 1);
    }
    montagem.lerJogo(jogo.moves, inicial, i + 1);
  }
  if (montagem.lances.isEmpty) {
    throw const ErroDePgn(TipoDeErroDePgn.semLances);
  }
  return montagem.resultado(nome);
}

/// A posição inicial do jogo; nula se o jogo começa em outra (FEN diferente
/// ou inválido, ou variante que não é o xadrez).
Position? _posicaoInicial(Map<String, String> cabecalho) {
  final variante = cabecalho['Variant'];
  if (variante != null && Rule.fromPgn(variante) != Rule.chess) return null;
  if (!cabecalho.containsKey('FEN')) return Chess.initial;
  try {
    final posicao = PgnGame.startingPosition(cabecalho);
    return chaveDaPosicao(posicao) == chaveInicial ? posicao : null;
  } on FenException {
    return null;
  } on PositionSetupException {
    return null;
  }
}

/// Os comentários juntados por um espaço, sem os comandos entre colchetes
/// e sem espaços nas pontas; nulo se não sobra nada.
String? _textoDosComentarios(List<String>? comentarios) {
  if (comentarios == null) return null;
  final textos = [
    for (final c in comentarios)
      if (PgnComment.fromPgn(c).text?.trim() case final t? when t.isNotEmpty) t,
  ];
  return textos.isEmpty ? null : textos.join(' ');
}

class _LanceEmMontagem {
  _LanceEmMontagem(this.de, this.para, this.uci, this.san, this.ordem);

  final String de;
  final String para;
  final String uci;
  final String san;
  final int ordem;
  String? comentario;
}

/// Um passo do percurso: jogar [no] (um lance) em [posicao], ou, com
/// [expandir], jogar os filhos de [no] a partir de [posicao].
typedef _Passo = ({
  PgnNode<PgnNodeData> no,
  Position posicao,
  String chave,
  int meioLance,
  bool expandir,
});

/// A árvore sendo montada, com mapas por chave (sem reconstruir a
/// [ArvoreDoRepertorio] a cada lance).
class _Montagem {
  final lances = <_LanceEmMontagem>[];
  final avisos = <AvisoDoPgn>[];

  /// Lances que saem de cada chave, por uci, na ordem do texto.
  final _saem = <String, LinkedHashMap<String, _LanceEmMontagem>>{};

  /// Quantos lances diferentes chegam a cada chave.
  final _chegam = <String, int>{};

  /// Chaves guardadas (a inicial e todo destino).
  final _posicoes = <String>{chaveInicial};

  void avisar(TipoDeAviso tipo, int jogo, [String? lance]) =>
      avisos.add(AvisoDoPgn(tipo, jogo: jogo, lance: lance));

  /// Percorre as variantes em qualquer profundidade com uma pilha explícita,
  /// na ordem do texto: o lance principal, cada variante inteira, depois a
  /// continuação do principal.
  void lerJogo(PgnNode<PgnNodeData> raiz, Position inicial, int jogo) {
    final pilha = <_Passo>[
      (
        no: raiz,
        posicao: inicial,
        chave: chaveInicial,
        meioLance: 0,
        expandir: true,
      ),
    ];
    while (pilha.isNotEmpty) {
      final passo = pilha.removeLast();
      if (!passo.expandir) {
        pilha.add(_jogar(passo, passo.no as PgnChildNode<PgnNodeData>, jogo));
        continue;
      }
      final filhos = passo.no.children;
      if (filhos.isEmpty) continue;
      pilha.add(_jogar(passo, filhos.first, jogo));
      for (var k = filhos.length - 1; k >= 1; k--) {
        pilha.add((
          no: filhos[k],
          posicao: passo.posicao,
          chave: passo.chave,
          meioLance: passo.meioLance,
          expandir: false,
        ));
      }
    }
  }

  /// Joga [no] a partir de [de] e devolve o passo que expande os filhos dele.
  _Passo _jogar(_Passo de, PgnChildNode<PgnNodeData> no, int jogo) {
    final textoDoLance = no.data.san;
    final indice = de.meioLance;
    final lance = de.posicao.parseSan(textoDoLance);
    final normalizado = lance == null
        ? null
        : normalizarLance(de.posicao, lance);
    if (normalizado == null) {
      throw ErroDePgn(
        TipoDeErroDePgn.lanceIlegal,
        jogo: jogo,
        lance: lanceNumerado(indice, textoDoLance),
      );
    }
    final (:uci, :san, :destino, :chaveDeDestino) = normalizado;
    final numerado = lanceNumerado(indice, san);
    if (_textoDosComentarios(no.data.startingComments) != null) {
      avisar(TipoDeAviso.comentarioIgnorado, jogo, numerado);
    }
    final comentario = _textoDosComentarios(no.data.comments);
    final saemDaqui = _saem.putIfAbsent(de.chave, LinkedHashMap.new);
    final existente = saemDaqui[uci];
    if (existente != null) {
      if (comentario != null && existente.comentario == null) {
        existente.comentario = comentario;
      } else if (comentario != null && existente.comentario != comentario) {
        avisar(TipoDeAviso.comentarioDiferente, jogo, numerado);
      }
    } else if (_posicoes.contains(chaveDeDestino) &&
        _alcanca(chaveDeDestino, de.chave)) {
      avisar(TipoDeAviso.repete, jogo, numerado);
      if (comentario != null) {
        avisar(TipoDeAviso.comentarioIgnorado, jogo, numerado);
      }
    } else {
      if (lances.length == limiteDeLancesDoPgn) {
        throw const ErroDePgn(TipoDeErroDePgn.muitosLances);
      }
      final novo = _LanceEmMontagem(
        de.chave,
        chaveDeDestino,
        uci,
        san,
        saemDaqui.length + 1,
      )..comentario = comentario;
      saemDaqui[uci] = novo;
      lances.add(novo);
      _chegam.update(chaveDeDestino, (n) => n + 1, ifAbsent: () => 1);
      _posicoes.add(chaveDeDestino);
    }
    return (
      no: no,
      posicao: destino,
      chave: chaveDeDestino,
      meioLance: indice + 1,
      expandir: true,
    );
  }

  /// Se [alvo] se alcança a partir de [inicio] (ele incluído). Só roda quando
  /// o destino de um lance novo já está na árvore.
  bool _alcanca(String inicio, String alvo) {
    final visitados = <String>{inicio};
    final fila = Queue<String>.of([inicio]);
    while (fila.isNotEmpty) {
      final atual = fila.removeFirst();
      if (atual == alvo) return true;
      for (final l in _saem[atual]?.values ?? const <_LanceEmMontagem>[]) {
        if (visitados.add(l.para)) fila.add(l.para);
      }
    }
    return false;
  }

  PgnLido resultado(String? nome) {
    var brancas = 0;
    var pretas = 0;
    for (final MapEntry(:key, :value) in _saem.entries) {
      if (value.length < 2) continue;
      if (key.split(' ')[1] == 'w') {
        brancas++;
      } else {
        pretas++;
      }
    }
    return PgnLido(
      nome: nome,
      lances: List.unmodifiable([
        for (final l in lances)
          LanceLido(
            chaveDeOrigem: l.de,
            chaveDeDestino: l.para,
            uci: l.uci,
            san: l.san,
            ordem: l.ordem,
            comentario: l.comentario,
          ),
      ]),
      totalDePosicoes: _posicoes.length - 1,
      corSugerida: brancas < pretas
          ? CorDoRepertorio.brancas
          : pretas < brancas
          ? CorDoRepertorio.pretas
          : null,
      bifurcacoesDasBrancas: brancas,
      bifurcacoesDasPretas: pretas,
      posicoesComMaisDeUmCaminho: _chegam.values.where((n) => n >= 2).length,
      avisos: List.unmodifiable(avisos),
    );
  }
}
