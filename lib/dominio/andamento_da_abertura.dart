/// Quanto de uma abertura de Aprender a pessoa já fez (R14), com as medalhas dos
/// níveis (R12b).
library;

import 'dart:math' show max;

import 'niveis_da_abertura.dart';

/// O que o cartão de baixo mostra: uma variante ou a prova de um nível.
sealed class EscolhaDaAbertura {
  const EscolhaDaAbertura();

  NivelDaAbertura get nivel;
}

class VarianteEscolhida extends EscolhaDaAbertura {
  const VarianteEscolhida(this.variante);

  final VarianteDoNivel variante;

  @override
  NivelDaAbertura get nivel => variante.nivel;
}

class ProvaEscolhida extends EscolhaDaAbertura {
  const ProvaEscolhida(this.nivel);

  @override
  final NivelDaAbertura nivel;
}

/// O [mapa] com o que a pessoa já treinou e as medalhas que ganhou.
class AndamentoDaAbertura {
  AndamentoDaAbertura(this.mapa, this.treinados, {this.medalhas = const {}});

  final MapaDosNiveis mapa;

  /// Os ids dos lances treinados.
  final Set<int> treinados;

  /// Não se perdem: um nível com medalha pode voltar a ter variante por fazer.
  final Set<NivelDaAbertura> medalhas;

  AndamentoDaAbertura comMedalha(NivelDaAbertura nivel) =>
      AndamentoDaAbertura(mapa, treinados, medalhas: {...medalhas, nivel});

  bool feita(VarianteDoNivel v) => v.feita(treinados);

  late final int total = mapa.todas.length;
  late final int feitas = mapa.todas.where(feita).length;

  /// Arredondada para baixo.
  int get porCento => total == 0 ? 0 : feitas * 100 ~/ total;

  int feitasEm(NivelDaAbertura nivel) =>
      mapa.variantes[nivel]!.where(feita).length;

  /// Todas as variantes dele estão feitas: a prova abre.
  bool completo(NivelDaAbertura nivel) =>
      feitasEm(nivel) == mapa.variantes[nivel]!.length;

  bool temMedalha(NivelDaAbertura nivel) => medalhas.contains(nivel);

  /// O primeiro com variantes e sem medalha; nulo com todas ganhas.
  late final NivelDaAbertura? atual = mapa.niveis
      .where((n) => !temMedalha(n))
      .firstOrNull;

  /// Sem nenhum toque, a escolhida: a primeira variante por fazer do nível
  /// [atual] ou, com todas feitas, a prova dele. Com todas as medalhas, a
  /// primeira por fazer de qualquer nível ou, sem nenhuma, a última. Nula sem
  /// nenhuma variante.
  late final EscolhaDaAbertura? aVez = switch (atual) {
    final nivel? => switch (_porFazer(mapa.variantes[nivel]!)) {
      final v? => VarianteEscolhida(v),
      null => ProvaEscolhida(nivel),
    },
    null => switch (_porFazer(mapa.todas) ?? mapa.todas.lastOrNull) {
      final v? => VarianteEscolhida(v),
      null => null,
    },
  };

  VarianteDoNivel? _porFazer(Iterable<VarianteDoNivel> variantes) =>
      variantes.where((v) => !feita(v)).firstOrNull;

  /// Quantas respostas do [nivel] ainda falta treinar.
  int lancesNovos(NivelDaAbertura nivel) => mapa.variantes[nivel]!
      .expand((v) => v.posicoes)
      .where((p) => !p.treinada(treinados))
      .length;

  /// Até que lance da pessoa ele vai.
  int ultimoLance(NivelDaAbertura nivel) =>
      mapa.variantes[nivel]!.map((v) => v.ultimoLance).reduce(max);
}
