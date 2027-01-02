/// As etapas de uma sessão de variante em Aprender (R14c): o relembrar do
/// lance 1, a escolha dos lances novos, o treino de memória e a repetição dos
/// errados.
library;

import 'tipo_de_treino.dart';

enum EtapaDaSessao {
  relembrar,
  aprender,
  testar,
  corrigir;

  /// Só as que a sessão tem, na ordem. [escolhe]: há lance a escolher;
  /// [relembra]: antes da 1ª pergunta, há lance da pessoa que ela já treinou; os
  /// outros são ensinados em Aprender (R14e). Testar e Corrigir há sempre, mesmo que depois não haja o que corrigir.
  static List<EtapaDaSessao> daSessao({
    required bool escolhe,
    bool relembra = false,
  }) => [
    if (escolhe && relembra) relembrar,
    if (escolhe) aprender,
    testar,
    corrigir,
  ];

  /// Em qual está um treino da sessão: o da variante ou a repetição dele.
  static EtapaDaSessao doTreino(TipoDeTreino tipo) =>
      tipo == TipoDeTreino.repeticao ? corrigir : testar;

  /// A que vem depois desta em [etapas]; nula na última.
  EtapaDaSessao? depoisEm(List<EtapaDaSessao> etapas) =>
      etapas.elementAtOrNull(etapas.indexOf(this) + 1);
}

/// O que um treino aberto por Aprender leva (R14c): as [etapas] da sessão,
/// vazias na repetição de uma prova, e, se ele veio da escolha dos lances,
/// quantos a pessoa guardou nela, que o cartão "Agora, testar" mostra. Só de
/// existir, a velocidade é a de Aprender.
class TreinoDeAprender {
  const TreinoDeAprender({
    this.etapas = const [],
    this.guardados,
    this.doLivro = false,
  });

  final List<EtapaDaSessao> etapas;
  final int? guardados;

  /// Uma parte de uma variante do Livro (R17): o fim não a dá por completa.
  final bool doLivro;
}
