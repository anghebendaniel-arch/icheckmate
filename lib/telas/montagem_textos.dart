import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas_para_montar.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';

/// "45%", ou "<1%" para o que é raro ou a base não tem.
String textoDaParte(AppLocalizations textos, double parte) => parte < 0.01
    ? textos.menosDeUmPorCento
    : textos.porCento((parte * 100).round());

String nomeDaFaixa(AppLocalizations textos, FaixaDeRating faixa) =>
    switch (faixa) {
      FaixaDeRating.ate1399 => textos.ratingAte1400,
      FaixaDeRating.de1400a1699 => textos.ratingDe1400,
      FaixaDeRating.de1700a1999 => textos.ratingDe1700,
      FaixaDeRating.de2000 => textos.ratingDe2000,
    };

/// "entre adversários [de 1400 a 1700]".
String adversariosDaFaixa(AppLocalizations textos, FaixaDeRating faixa) =>
    switch (faixa) {
      FaixaDeRating.ate1399 => textos.adversariosAte1400,
      FaixaDeRating.de1400a1699 => textos.adversariosDe1400,
      FaixaDeRating.de1700a1999 => textos.adversariosDe1700,
      FaixaDeRating.de2000 => textos.adversariosDe2000,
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
