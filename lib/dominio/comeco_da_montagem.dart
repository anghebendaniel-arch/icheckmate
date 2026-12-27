/// De onde a montagem com ajuda parte (R09c): uma abertura da lista, outra
/// posição ou um repertório que já existe.
library;

import 'aberturas.dart';
import 'aberturas_para_montar.dart';
import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'consulta_da_base.dart';
import 'linha_do_estudo.dart';
import 'linha_jogada.dart';
import 'repertorio.dart';

/// Um repertório que já existe, com a árvore de quando a montagem abre.
typedef RepertorioExistente = ({int id, ArvoreDoRepertorio arvore});

class ComecoDaMontagem {
  ComecoDaMontagem({
    required this.nome,
    required this.cor,
    required this.lances,
    this.existente,
  });

  ComecoDaMontagem.daLista(AberturaParaMontar abertura)
    : this(nome: abertura.nome, cor: abertura.cor, lances: abertura.lances);

  /// O do repertório.
  final String nome;
  final CorDoRepertorio cor;

  /// Da posição inicial até a de partida; vazia na inicial.
  final List<LanceDaMontagem> lances;

  /// Nulo: o repertório nasce com o 1º lance guardado.
  final RepertorioExistente? existente;

  /// A posição de partida.
  String get chave => lances.lastOrNull?.destino ?? chaveInicial;

  /// "1. d4 Nf6".
  late final String numerada = textoDosLances(lances.map((l) => l.san));
}

/// A linha de onde "Montar com ajuda", no cartão, continua a [arvore]:
/// 1) a [guardada] quando o repertório nasceu numa montagem (os UCI), se ainda
///    está inteira na árvore;
/// 2) a abertura mais longa da lista, da mesma [cor], que é o começo do tronco;
/// 3) o tronco.
/// O tronco sozinho não basta: quem parou depois de 2 ou 3 respostas deixou uma
/// linha só, e a montagem começaria no fim dela.
List<LanceDaMontagem> deOndeContinuar(
  ArvoreDoRepertorio arvore,
  CorDoRepertorio cor, {
  List<String>? guardada,
}) {
  if (guardada != null) {
    if (_naArvore(arvore, guardada) case final linha?) return linha;
  }
  final tronco = linhaDaArvore(arvore, arvore.tronco);
  bool comecaPor(AberturaParaMontar a) =>
      a.lances.length <= tronco.length &&
      a.lances.indexed.every((l) => l.$2.uci == tronco[l.$1].uci);
  var tamanho = 0;
  for (final a in aberturasParaMontar) {
    if (a.cor == cor && a.lances.length > tamanho && comecaPor(a)) {
      tamanho = a.lances.length;
    }
  }
  return tamanho == 0 ? tronco : tronco.sublist(0, tamanho);
}

/// Nula se algum dos [ucis] não está na árvore.
List<LanceDaMontagem>? _naArvore(ArvoreDoRepertorio arvore, List<String> ucis) {
  final lances = <LanceDaArvore>[];
  var chave = chaveInicial;
  for (final uci in ucis) {
    final lance = arvore.lanceGuardado(chave, uci);
    if (lance == null || lance.ehEspera) return null;
    lances.add(lance);
    chave = arvore.posicaoPorId(lance.paraPosicaoId)!.chave;
  }
  return linhaDaArvore(arvore, lances);
}

/// Os [lances] da árvore, como a montagem os usa.
List<LanceDaMontagem> linhaDaArvore(
  ArvoreDoRepertorio arvore,
  List<LanceDaArvore> lances,
) => [
  for (final l in lances)
    (
      origem: arvore.posicaoPorId(l.dePosicaoId)!.chave,
      uci: l.uci,
      san: l.san,
      destino: arvore.posicaoPorId(l.paraPosicaoId)!.chave,
    ),
];

/// Da posição inicial à mostrada na [linha]. O tabuleiro manda o roque com o
/// rei na torre: cada lance vai para a forma padrão.
List<LanceDaMontagem> linhaAteAMostrada(LinhaJogada linha) => [
  for (var i = 0; i < linha.indice; i++)
    lanceDaMontagem(
      chaveDaPosicao(linha.posicoes[i]),
      linha.lances[i],
      linha.posicoes[i],
    )!,
];

/// O nome sugerido para um repertório que parte de [sans]: a ramificação da
/// [abertura], se ela é um sistema ou um gambito; senão, o nome inteiro. Sem
/// abertura, a linha numerada. Vazio na posição inicial.
String nomeSugerido(Abertura? abertura, Iterable<String> sans) {
  if (abertura == null) return _ateOLimite(textoDosLances(sans));
  final ramo = abertura.ramificacao;
  final basta = ramo.endsWith('System') || ramo.endsWith('Gambit');
  return _ateOLimite(basta ? ramo : abertura.nome);
}

/// Corta na última vírgula que cabe em [limiteDoNome]; sem nenhuma, no último
/// espaço, e o número do lance que ficou sozinho no fim sai também.
String _ateOLimite(String nome) {
  if (nome.length <= limiteDoNome) return nome;
  final virgula = nome.lastIndexOf(',', limiteDoNome);
  if (virgula > 0) return nome.substring(0, virgula);
  final espaco = nome.lastIndexOf(' ', limiteDoNome);
  return nome
      .substring(0, espaco > 0 ? espaco : limiteDoNome)
      .replaceFirst(RegExp(r'\s\d+\.$'), '');
}
