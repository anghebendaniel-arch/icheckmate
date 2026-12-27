import '../dominio/aberturas_para_montar.dart';
import '../dominio/base_de_lances.dart';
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
