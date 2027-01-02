import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas_para_montar.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/niveis_da_abertura.dart';
import '../dominio/partida_online.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';

/// "45%", ou "<1%" para o que é raro ou a base não tem.
String textoDaParte(AppLocalizations textos, double parte) => parte < 0.01
    ? textos.menosDeUmPorCento
    : textos.porCento((parte * 100).round());

/// Onde a [faixa] começa e acaba na escala de [site].
PontasDaFaixa pontasDaFaixa(FaixaDeRating faixa, SiteDePartidas site) =>
    switch (site) {
      SiteDePartidas.lichess => faixa.noLichess,
      SiteDePartidas.chessCom => faixa.noChessCom,
    };

/// "1400–1600"; sem [site], na escala do Lichess, que é a da base de lances.
String nomeDaFaixa(
  AppLocalizations textos,
  FaixaDeRating faixa, [
  SiteDePartidas site = SiteDePartidas.lichess,
]) => switch (pontasDaFaixa(faixa, site)) {
  (de: null, :final ate) => textos.ratingAte(ate!),
  (:final de?, ate: null) => textos.ratingOuMais(de),
  (:final de?, :final ate?) => textos.ratingEntre(de, ate),
};

/// "entre adversários [de 1400 a 1600]".
String adversariosDaFaixa(AppLocalizations textos, FaixaDeRating faixa) =>
    switch (faixa.noLichess) {
      (de: null, :final ate) => textos.ratingAte(ate!),
      (:final de?, ate: null) => textos.adversariosOuMais(de),
      (:final de?, :final ate?) => textos.adversariosEntre(de, ate),
    };

String nomeDoEstilo(AppLocalizations textos, EstiloDaAbertura estilo) =>
    switch (estilo) {
      EstiloDaAbertura.solida => textos.estiloSolida,
      EstiloDaAbertura.equilibrada => textos.estiloEquilibrada,
      EstiloDaAbertura.agressiva => textos.estiloAgressiva,
    };

String nomeDoGrupo(AppLocalizations textos, GrupoDeAberturas grupo) =>
    switch (grupo) {
      GrupoDeAberturas.comE4 => textos.maisJogadasComE4,
      GrupoDeAberturas.comD4 => textos.maisJogadasComD4,
      GrupoDeAberturas.outras => textos.outrasAberturas,
      GrupoDeAberturas.contraE4 => textos.maisJogadasContraE4,
      GrupoDeAberturas.contraD4 => textos.maisJogadasContraD4,
    };

/// "850", "27 mil", "1,2 milhão" ou "3,7 milhões".
String quantasPartidas(AppLocalizations textos, int partidas) {
  if (partidas < 1000) return '$partidas';
  final mil = (partidas / 1000).round();
  if (mil < 1000) return textos.quantosMil('$mil');
  final decimos = (partidas / 100000).round();
  final milhoes = decimos % 10 == 0
      ? '${decimos ~/ 10}'
      : '${decimos ~/ 10},${decimos % 10}';
  return decimos < 20
      ? textos.quantosMilhao(milhoes)
      : textos.quantosMilhoes(milhoes);
}

/// "Pretas, da posição inicial"; fora dela, o texto do lado com a linha.
String ladoEPartida(
  AppLocalizations textos,
  ComecoDaMontagem comeco, {
  required String Function(String) brancas,
  required String Function(String) pretas,
}) {
  final deBrancas = comeco.cor == CorDoRepertorio.brancas;
  if (comeco.lances.isEmpty) {
    return deBrancas
        ? textos.brancasDaPosicaoInicial
        : textos.pretasDaPosicaoInicial;
  }
  return (deBrancas ? brancas : pretas)(comeco.numerada);
}

/// A [frase] com a primeira vez de [negrito] em negrito.
TextSpan comNegrito(String frase, String negrito, TextStyle estilo) {
  final onde = frase.indexOf(negrito);
  return TextSpan(
    style: estilo,
    children: [
      TextSpan(text: frase.substring(0, onde)),
      TextSpan(
        text: negrito,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      TextSpan(text: frase.substring(onde + negrito.length)),
    ],
  );
}

/// "Advance Variation"; sem nome próprio, o que o app dá, "Cavalo em f3" ou
/// "Cavalo em d2 (Nbd2)" (R14e); na própria posição de partida, "Primeiro lance"
/// (R14).
String nomeDaVariante(AppLocalizations textos, VarianteDeAprender variante) {
  final doApp = variante.nomeDoApp;
  if (doApp == null) {
    return variante.nomeNaTela.isEmpty
        ? textos.primeiroLance
        : variante.nomeNaTela;
  }
  final nome = textos.nomeDadoPeloApp(doApp.tipo.name, doApp.casa);
  return switch (doApp.lance) {
    null => nome,
    final lance => textos.nomeComOLance(nome, lance),
  };
}
