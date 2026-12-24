/// O ramo mais fraco de um treino (T19): a variante com mais lances para
/// rever, pelo nome da abertura de cada um.
library;

import 'dart:math';

import 'aberturas.dart';
import 'arvore.dart';
import 'linha_do_estudo.dart';
import 'rodada_do_treino.dart';
import 'tipo_de_treino.dart';
import 'treino.dart';
import 'treino_feito.dart';

/// A família e a ramificação até a 1ª vírgula: "Advance Variation" e "Advance
/// Variation, Short Variation" são o mesmo ramo.
typedef _Grupo = ({String familia, String ramificacao});

_Grupo? _grupoDe(BaseDeAberturas base, List<String> chaves) =>
    switch (base.daLinhaDeChaves(chaves)) {
      final a? => (
        familia: a.familia,
        ramificacao: a.ramificacao.split(',').first.trim(),
      ),
      null => null,
    };

class RamoMaisFraco {
  const RamoMaisFraco._(this._grupo, this.quantos);

  /// O de uma lista [paraRever], na ordem dela; no empate, o que aparece
  /// primeiro. Nulo se nenhum tem 2 lances para rever; lance sem nome não
  /// entra.
  static RamoMaisFraco? de(
    List<RespostaNaLinha> paraRever,
    BaseDeAberturas base,
  ) {
    // Um mapa de literal guarda a ordem de entrada.
    final quantos = <_Grupo, int>{};
    for (final item in paraRever) {
      final grupo = _grupoDe(base, item.chaves);
      if (grupo != null) quantos[grupo] = (quantos[grupo] ?? 0) + 1;
    }
    RamoMaisFraco? pior;
    for (final MapEntry(:key, :value) in quantos.entries) {
      if (value > (pior?.quantos ?? 1)) pior = RamoMaisFraco._(key, value);
    }
    return pior;
  }

  final _Grupo _grupo;

  /// Quantos dos lances para rever são dele.
  final int quantos;

  /// O pedaço da ramificação; sem ela, a família.
  String get nome =>
      _grupo.ramificacao.isEmpty ? _grupo.familia : _grupo.ramificacao;

  /// O treino do ramo, da posição inicial: todos os lances da pessoa que são
  /// dele na [arvore], com o nome pelo caminho mais curto, mais os de
  /// [treino] para rever. [anterior]: a rodada de cujo fim ele sai. Nulo se não
  /// há o que pedir.
  RodadaDoTreino? treinar(
    ArvoreDoRepertorio arvore,
    TreinoFeito treino,
    BaseDeAberturas base, {
    RodadaDoTreino? anterior,
    int? tamanho,
    Random? sorteio,
  }) {
    final sessao = SessaoDeTreino(
      arvore,
      treino.cor,
      alvos: _lances(arvore, treino, base),
      tamanho: tamanho,
      sorteio: sorteio,
    );
    if (sessao.total == 0) return null;
    return RodadaDoTreino(
      sessao,
      tipo: TipoDeTreino.ramoMaisFraco,
      rotulo: nome,
      anterior: anterior,
    );
  }

  /// Vão junto os do adversário, que a sessão ignora.
  Set<int> _lances(
    ArvoreDoRepertorio arvore,
    TreinoFeito treino,
    BaseDeAberturas base,
  ) => {
    for (final item in treino.paraRever(arvore))
      if (_grupoDe(base, item.chaves) == _grupo) item.resposta.lance.id,
    for (final posicao in arvore.posicoes)
      if (arvore.caminhoMaisCurto(posicao) case final caminho?)
        for (final lance in arvore.lancesDe(posicao))
          if (_grupoDe(
                base,
                LinhaDoEstudo([...caminho, lance]).chaves(arvore),
              ) ==
              _grupo)
            lance.id,
  };
}
