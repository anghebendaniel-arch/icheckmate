/// Os cinco níveis de uma abertura em Aprender (R14): que variantes há em cada
/// um, da mais comum para a mais rara. Tudo sai da árvore gravada, da base, da
/// faixa e da posição de partida: nada disso é guardado.
library;

import 'dart:math' show max, min;

import 'package:dartchess/dartchess.dart' show Move, NormalMove, Role;

import 'arvore.dart';
import 'consulta_da_base.dart';
import 'montagem_do_repertorio.dart';
import 'nome_da_variante.dart';
import 'repertorio.dart';

/// Pela chance de a posição aparecer a partir da de partida: 1 em [umaEmCada].
/// Cada variante dele vai no mínimo até o lance [ateOLance] da pessoa, contado do
/// lance 1 da partida (R14b).
enum NivelDaAbertura {
  latao(10, 6),
  bronze(20, 7),
  prata(50, 8),
  ouro(100, 9),
  platina(200, 10);

  const NivelDaAbertura(this.umaEmCada, this.ateOLance);

  final int umaEmCada;
  final int ateOLance;
  double get corte => 1 / umaEmCada;

  /// O primeiro cujo corte a [chance] alcança; nulo se ela é mais rara que o
  /// último.
  static NivelDaAbertura? daChance(double chance) =>
      values.where((n) => chance >= n.corte).firstOrNull;
}

/// Uma posição em que a pessoa responde.
class PosicaoDaVariante {
  const PosicaoDaVariante(
    this.posicao, {
    required this.guardados,
    required this.sugerido,
    this.doTronco = false,
  });

  final PosicaoDaMontagem posicao;

  /// Os lances da pessoa que ela já tem.
  final List<LanceDaArvore> guardados;

  /// Sem nenhum guardado, a 1ª sugestão, por onde a conta seguiu.
  final LanceDaMontagem? sugerido;

  /// Não tem nome próprio: entrou por estar no caminho da variante.
  final bool doTronco;

  bool get semLance => guardados.isEmpty;

  /// Quantos lances há antes dela, dos dois lados.
  int get indice => posicao.caminho.length;

  /// O número do lance da pessoa nela.
  int get numero => indice ~/ 2 + 1;

  /// A peça do adversário que jogou o lance que chega aqui: o rei no roque, o
  /// peão na promoção. Nula na posição inicial.
  Role? get pecaQueChegou => switch (posicao.caminho.lastOrNull) {
    null => null,
    final l => posicaoDaChave(
      l.origem,
    ).board.roleAt((Move.parse(l.uci)! as NormalMove).from),
  };

  /// Tem lance, e todos os que ela tem estão entre os [treinados].
  bool treinada(Set<int> treinados) =>
      guardados.isNotEmpty && guardados.every((l) => treinados.contains(l.id));
}

/// Um lance da pessoa em [posicao].
typedef LanceDaVariante = ({
  PosicaoDaMontagem posicao,
  LanceDaMontagem lance,
  bool guardado,
});

/// Uma variante num nível: uma bolinha.
class VarianteDoNivel {
  VarianteDoNivel({
    required this.nivel,
    required this.cor,
    required this.nome,
    required this.nomeNaTela,
    required this.posicoes,
    required this.chance,
    required this.antes,
  });

  final NivelDaAbertura nivel;
  final CorDoRepertorio cor;
  final NomeDaVariante nome;

  /// Vazio em "Primeiro lance", que é texto da tela.
  final String nomeNaTela;

  /// O nome é o lance do adversário ("2. Nf3").
  bool get semNomeProprio => nome.familia.isEmpty && nome.curto.isNotEmpty;

  /// Da maior chance para a menor.
  final List<PosicaoDaVariante> posicoes;

  /// Em quantas partidas da abertura ela aparece, a mesma em todos os níveis
  /// (R14b): a da [maisProvavelDe] no 1º em que ela entra só pela chance.
  final double chance;

  /// A mesma nos níveis de antes.
  final List<VarianteDoNivel> antes;
  bool get jaApareceu => antes.isNotEmpty;

  late final PosicaoDaVariante maisProvavel = maisProvavelDe(posicoes);

  /// A de maior chance, sem as do tronco se houver outra.
  static PosicaoDaVariante maisProvavelDe(List<PosicaoDaVariante> posicoes) =>
      posicoes.where((p) => !p.doTronco).firstOrNull ?? posicoes.first;

  /// Do primeiro ao último lance da pessoa nela, neste nível.
  late final int primeiroLance = _numeros.reduce(min);
  late final int ultimoLance = _numeros.reduce(max);
  Iterable<int> get _numeros => posicoes.map((p) => p.numero);

  /// Quantas posições não têm lance.
  int get semLance => posicoes.where((p) => p.semLance).length;

  bool feita(Set<int> treinados) =>
      posicoes.every((p) => p.treinada(treinados));

  /// A pessoa a treinou nos níveis de antes.
  bool jaSabida(Set<int> treinados) =>
      jaApareceu && antes.every((v) => v.feita(treinados));

  /// Até que lance ela vai nos níveis de antes.
  int get ultimoDeAntes => antes.map((v) => v.ultimoLance).reduce(max);

  /// Os primeiros lances da pessoa numa linha dela, até [quantos]: a posição
  /// mais rasa e, dali em diante, a seguinte de maior chance.
  List<LanceDaVariante> primeirosLances(
    ConsultaDaBase consulta, {
    int quantos = 2,
  }) {
    final lances = <LanceDaVariante>[];
    // O sort do Dart não mantém a ordem no empate.
    final emOrdem = posicoes.indexed.toList()
      ..sort((a, b) {
        final indice = a.$2.indice.compareTo(b.$2.indice);
        return indice != 0 ? indice : a.$1.compareTo(b.$1);
      });
    PosicaoDaMontagem? ultima;
    for (final (_, p) in emOrdem) {
      if (lances.length == quantos) break;
      if (ultima != null && !p.posicao.passouPor(ultima.chave)) continue;
      final guardado = p.guardados.firstOrNull;
      final lance = guardado == null
          ? p.sugerido
          : consulta.lugar(p.posicao.chave).lance(guardado.uci);
      if (lance == null) continue;
      ultima = p.posicao;
      lances.add((
        posicao: p.posicao,
        lance: lance,
        guardado: guardado != null,
      ));
    }
    return lances;
  }
}

/// As variantes de uma abertura numa árvore e numa faixa.
class MapaDosNiveis {
  MapaDosNiveis(this.montagem, this.arvore, this.variantes);

  final MontagemDoRepertorio montagem;
  final ArvoreDoRepertorio arvore;

  /// Por nível, na ordem da tela. Nível sem nenhuma fica com a lista vazia.
  final Map<NivelDaAbertura, List<VarianteDoNivel>> variantes;

  Iterable<VarianteDoNivel> get todas => variantes.values.expand((v) => v);

  /// Os que têm alguma variante.
  List<NivelDaAbertura> get niveis => [
    for (final MapEntry(key: nivel, value: v) in variantes.entries)
      if (v.isNotEmpty) nivel,
  ];

  /// Quantos lances a pessoa joga da posição de partida até o mais fundo da
  /// [variante] no nível dela.
  int profundidade(VarianteDoNivel variante) =>
      (variante.posicoes.map((p) => p.indice).reduce(max) -
              montagem.comeco.caminho.length) ~/
          2 +
      1;

  VarianteDoNivel? variante(NivelDaAbertura nivel, NomeDaVariante nome) =>
      variantes[nivel]!.where((v) => v.nome == nome).firstOrNull;

  /// De que variante é cada posição, em qualquer nível.
  late final Map<String, NomeDaVariante> donas = {
    for (final v in todas)
      for (final p in v.posicoes) p.posicao.chave: v.nome,
  };

  /// Os lances dos caminhos até as posições dela: o que uma montagem presa segue
  /// também abaixo do corte (R14b).
  late final Set<LanceDeOnde> lances = {
    for (final v in todas)
      for (final p in v.posicoes)
        for (final l in p.posicao.caminho) (origem: l.origem, uci: l.uci),
  };
}

/// O [mapa] com o que a pessoa já treinou.
class AndamentoDaAbertura {
  AndamentoDaAbertura(this.mapa, this.treinados);

  final MapaDosNiveis mapa;

  /// Os ids dos lances treinados.
  final Set<int> treinados;

  bool feita(VarianteDoNivel v) => v.feita(treinados);

  late final int total = mapa.todas.length;
  late final int feitas = mapa.todas.where(feita).length;

  /// Arredondada para baixo.
  int get porCento => total == 0 ? 0 : feitas * 100 ~/ total;

  int feitasEm(NivelDaAbertura nivel) =>
      mapa.variantes[nivel]!.where(feita).length;

  /// Um nível sem nenhuma variante conta como completo.
  bool completo(NivelDaAbertura nivel) =>
      feitasEm(nivel) == mapa.variantes[nivel]!.length;

  /// O primeiro por completar; nulo com tudo feito.
  late final NivelDaAbertura? atual = NivelDaAbertura.values
      .where((n) => !completo(n))
      .firstOrNull;

  /// A primeira variante por fazer.
  VarianteDoNivel? get porFazer =>
      mapa.todas.where((v) => !feita(v)).firstOrNull;
}
