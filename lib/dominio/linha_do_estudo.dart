/// A linha atual do estudo do repertório (R02b, R03): os lances guardados
/// da posição inicial até a posição na tela. Imutável: cada navegação
/// devolve uma linha nova. A árvore é sempre a que está na tela.
library;

import 'package:dartchess/dartchess.dart';

import 'aberturas.dart';
import 'arvore.dart';

class LinhaDoEstudo {
  const LinhaDoEstudo(this.lances);

  /// Na posição inicial.
  static const inicial = LinhaDoEstudo([]);

  final List<LanceDaArvore> lances;

  bool get naInicial => lances.isEmpty;

  /// A posição atual na árvore; nula na inicial de uma árvore vazia.
  PosicaoDaArvore? posicaoAtual(ArvoreDoRepertorio arvore) =>
      naInicial ? arvore.raiz : arvore.posicaoPorId(lances.last.paraPosicaoId);

  /// A chave da posição atual.
  String chaveAtual(ArvoreDoRepertorio arvore) =>
      posicaoAtual(arvore)?.chave ?? chaveInicial;

  /// As chaves de todas as posições, da inicial à atual.
  List<String> chaves(ArvoreDoRepertorio arvore) => [
    chaveInicial,
    for (final l in lances)
      arvore.posicaoPorId(l.paraPosicaoId)?.chave ?? chaveInicial,
  ];

  /// Os lances guardados a partir da posição atual, na ordem de gravação.
  List<LanceDaArvore> lancesDaPosicao(ArvoreDoRepertorio arvore) {
    final posicao = posicaoAtual(arvore);
    return posicao == null ? const [] : arvore.lancesDe(posicao);
  }

  /// Um lance atrás (na inicial, ela mesma).
  LinhaDoEstudo voltar() =>
      naInicial ? this : LinhaDoEstudo(lances.sublist(0, lances.length - 1));

  /// A posição depois do lance de índice [i] (a ficha i); -1 = inicial.
  LinhaDoEstudo ateAFicha(int i) =>
      LinhaDoEstudo(lances.sublist(0, (i + 1).clamp(0, lances.length)));

  /// Com [lance] jogado a partir da posição atual.
  LinhaDoEstudo com(LanceDaArvore lance) => LinhaDoEstudo([...lances, lance]);

  /// Segue o 1º lance gravado da posição (ordem, depois id); sem lances, ela
  /// mesma.
  LinhaDoEstudo avancar(ArvoreDoRepertorio arvore) {
    final saem = lancesDaPosicao(arvore);
    return saem.isEmpty ? this : com(saem.first);
  }

  /// Repete [avancar] até a posição sem lances. Não passa duas vezes pela
  /// mesma posição (a árvore não anda em círculo, mas a busca não confia).
  LinhaDoEstudo ateOFim(ArvoreDoRepertorio arvore) {
    var linha = this;
    final visitadas = <String>{...chaves(arvore)};
    while (true) {
      final saem = linha.lancesDaPosicao(arvore);
      if (saem.isEmpty) return linha;
      final destino = arvore.posicaoPorId(saem.first.paraPosicaoId);
      if (destino == null || !visitadas.add(destino.chave)) return linha;
      linha = linha.com(saem.first);
    }
  }

  /// Bifurcação: posição com 2 ou mais lances guardados (R07).
  static bool _bifurca(LinhaDoEstudo linha, ArvoreDoRepertorio arvore) =>
      linha.lancesDaPosicao(arvore).length >= 2;

  /// A bifurcação mais próxima antes da posição atual, na linha (o « ); nula
  /// se não há. A posição atual nunca conta.
  LinhaDoEstudo? bifurcacaoAnterior(ArvoreDoRepertorio arvore) {
    for (var n = lances.length - 1; n >= 0; n--) {
      final linha = LinhaDoEstudo(lances.sublist(0, n));
      if (_bifurca(linha, arvore)) return linha;
    }
    return null;
  }

  /// A 1ª bifurcação depois da posição atual pelo 1º lance de cada posição
  /// (o » ); nula se o caminho acaba antes. Como o [ateOFim], não passa duas
  /// vezes pela mesma posição.
  LinhaDoEstudo? proximaBifurcacao(ArvoreDoRepertorio arvore) {
    var linha = this;
    final visitadas = <String>{...chaves(arvore)};
    while (true) {
      final saem = linha.lancesDaPosicao(arvore);
      if (saem.isEmpty) return null;
      final destino = arvore.posicaoPorId(saem.first.paraPosicaoId);
      if (destino == null || !visitadas.add(destino.chave)) return null;
      linha = linha.com(saem.first);
      if (_bifurca(linha, arvore)) return linha;
    }
  }

  /// O outro caminho até a posição atual, para o "↔"; nulo se não há.
  List<LanceDaArvore>? outroCaminho(ArvoreDoRepertorio arvore) {
    final posicao = posicaoAtual(arvore);
    if (naInicial || posicao == null) return null;
    return arvore.outroCaminho(posicao, lances.last);
  }

  /// A linha cortada antes do 1º lance que saiu da árvore ou que não sai
  /// mais da posição anterior; os lances que ficam são os da [arvore].
  LinhaDoEstudo cortada(ArvoreDoRepertorio arvore) {
    final ficam = <LanceDaArvore>[];
    var deId = arvore.raiz?.id;
    for (final l in lances) {
      final atual = arvore.lancePorId(l.id);
      if (atual == null || deId == null || atual.dePosicaoId != deId) break;
      ficam.add(atual);
      deId = atual.paraPosicaoId;
    }
    return LinhaDoEstudo(List.unmodifiable(ficam));
  }

  /// Ao desfazer um lance novo, que tirou os lances [ids] (ele e, se era o
  /// único depois de uma espera, ela): se a linha passa por algum, volta à
  /// posição de antes do 1º; se não, fica onde está.
  LinhaDoEstudo semOsDesfeitos(Set<int> ids) {
    final i = lances.indexWhere((l) => ids.contains(l.id));
    return i < 0 ? this : LinhaDoEstudo(lances.sublist(0, i));
  }
}

/// O lance de índice [indice] numa linha que sai da inicial, numerado:
/// "4. c3" (vez das brancas), "5… exf6" (vez das pretas, com …).
String lanceNumerado(int indice, String san) {
  final numero = indice ~/ 2 + 1;
  return indice.isEven ? '$numero. $san' : '$numero… $san';
}

/// O texto de uma ficha da linha: "1. e4", "e5", "2. Nf3".
String textoDaFicha(int indice, String san) =>
    indice.isEven ? '${indice ~/ 2 + 1}. $san' : san;

/// Um caminho a partir da inicial em texto: "1. e4 c6 2. Nc3 d5 3. d4".
String textoDoCaminho(List<LanceDaArvore> caminho) =>
    textoDosLances(caminho.map((l) => l.san));

/// O mesmo, dos lances em SAN.
String textoDosLances(Iterable<String> sans) =>
    [for (final (i, san) in sans.indexed) textoDaFicha(i, san)].join(' ');

/// As posições (dartchess) das [chaves], para a base de aberturas.
List<Position> posicoesDasChaves(List<String> chaves) => [
  for (final c in chaves) posicaoDaChave(c),
];

/// Para a confirmação do 🗑, pelo R de `planoDeApagar`: nulo quando R = 0
/// (só o lance sai; a posição continua por outro caminho); senão, quantas
/// posições saem depois do destino do lance (R − 1).
int? posicoesDepoisDoLanceApagado(int quantidadeDePosicoes) =>
    quantidadeDePosicoes <= 0 ? null : quantidadeDePosicoes - 1;

/// O nome da abertura em 2 linhas (A01).
extension NomeEmDuasLinhas on Abertura {
  /// O nome antes do 1º ":" (o nome todo se não há ":").
  String get familia {
    final i = nome.indexOf(':');
    return (i < 0 ? nome : nome.substring(0, i)).trim();
  }

  /// O que vem depois do 1º ":", sem espaços nas pontas; '' sem ":".
  String get ramificacao {
    final i = nome.indexOf(':');
    return i < 0 ? '' : nome.substring(i + 1).trim();
  }
}
