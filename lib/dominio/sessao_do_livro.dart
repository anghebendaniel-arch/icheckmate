/// O que o botão do Livro (R17) faz com uma variante: as perguntas da montagem
/// presa a ela e os lances que o treino pede.
library;

import 'dart:math';

import 'arvore.dart';
import 'livro_da_abertura.dart';
import 'montagem_do_repertorio.dart';
import 'niveis_da_abertura.dart';
import 'sessao_da_variante.dart';

/// Quantos lances o treino do Livro pede de cada vez, sem contar os do caminho.
const lancesPorTreino = perguntasPorVez;

/// Quantas perguntas faltam para a [variante], com as do caminho até ela.
int porMontarNoLivro(LivroDaAbertura livro, VarianteDoLivro variante) =>
    porMontarAte(
      variante.posicoes.where((p) => p.semLance).map((p) => p.posicao),
      arvore: livro.arvore,
      daPartida: livro.montagem.comeco.caminho.length,
      donas: livro.donas,
    ).length;

/// A montagem presa a uma [variante] do Livro: as perguntas mais prováveis entre
/// mestres, com as do caminho até elas.
class SessaoDoLivro extends SessaoDeAprender {
  SessaoDoLivro({
    required LivroDaAbertura livro,
    required this.variante,
    required super.aberturas,
    required super.treinados,
  }) : super(arvore: livro.arvore, aoAbrir: livro.donas);

  @override
  final VarianteDoLivro variante;

  /// Da mais provável à menos. No empate, a de antes no caminho.
  @override
  Set<String> get perguntas => _perguntas;
  Set<String> _perguntas = const {};

  /// Só as que cabem na sessão: entre elas, a montagem dá preferência à que vem
  /// depois do último lance.
  @override
  Set<String> aPerguntar(int feitas) => _perguntas.take(faltam(feitas)).toSet();

  /// O Livro não tem corte: o percurso já segue tudo.
  @override
  double get corte => 0;
  @override
  Set<LanceDeOnde> get lances => const {};

  @override
  void refazer(
    MontagemDoRepertorio montagem,
    ArvoreDoRepertorio arvore,
    Set<String> puladas,
  ) {
    final livro = ContaDoLivro(
      montagem,
      arvore,
      aberturas: aberturas,
      puladas: puladas,
    ).deUmaVez();
    final faltam = porMontarAte(
      [
        for (final v in livro.variantes)
          ...daSessao(v.nome, v.posicoes, arvore),
      ],
      arvore: arvore,
      daPartida: montagem.comeco.caminho.length,
      donas: livro.donas,
      puladas: puladas,
    );
    _perguntas = {
      for (final p in _daMaisProvavel(livro.variantes))
        if (faltam.contains(p.posicao.chave)) p.posicao.chave,
    };
  }

  /// O que o treino de depois da montagem pede: os guardados nela e, até
  /// [lancesPorTreino], os da variante que já tinham lance sem treino, do mais
  /// comum ao mais raro; com o caminho até eles.
  Set<int> alvos(LivroDaAbertura livro) {
    final novos = ganhosEm(livro.arvore).toList();
    final ids = {for (final l in novos) l.id};
    final antigos = [
      for (final l in _porTreinar(livro.variante(variante.nome), treinados))
        if (!ids.contains(l.id)) l,
    ];
    return _noLivro(livro, [
      ...novos,
      ...antigos.take(max(0, lancesPorTreino - novos.length)),
    ]);
  }
}

/// O que o treino pede quando não há lance a escolher na [variante]: por
/// completar, os primeiros que faltam; completa, todos os dela. Com o caminho até
/// eles.
Set<int> alvosDoLivro(
  LivroDaAbertura livro,
  VarianteDoLivro variante,
  Set<int> treinados,
) => _noLivro(
  livro,
  variante.feita(treinados)
      ? variante.posicoes.expand((p) => p.guardados)
      : _porTreinar(variante, treinados).take(lancesPorTreino),
);

Iterable<LanceDaArvore> _porTreinar(
  VarianteDoLivro? variante,
  Set<int> treinados,
) => [
  if (variante != null)
    for (final p in variante.posicoes)
      for (final l in p.guardados)
        if (!treinados.contains(l.id)) l,
];

Set<int> _noLivro(LivroDaAbertura livro, Iterable<LanceDaArvore> lances) =>
    comOCaminho(
      lances,
      arvore: livro.arvore,
      cor: livro.montagem.cor,
      posicoes: livro.variantes.expand((v) => v.posicoes),
    );

/// As posições de todas as [variantes], da maior chance para a menor e, no empate,
/// a mais rasa primeiro: a do caminho vem antes da que depende dela.
List<PosicaoDaVariante> _daMaisProvavel(Iterable<VarianteDoLivro> variantes) {
  final emOrdem = variantes.expand((v) => v.posicoes).indexed.toList()
    ..sort((a, b) {
      final chance = b.$2.posicao.chance.compareTo(a.$2.posicao.chance);
      if (chance != 0) return chance;
      final indice = a.$2.indice.compareTo(b.$2.indice);
      return indice != 0 ? indice : a.$1.compareTo(b.$1);
    });
  return [for (final (_, p) in emOrdem) p];
}
