import '../dominio/tipo_de_treino.dart';
import '../l10n/app_localizations.dart';

/// O tipo de um treino, em "Treinos anteriores" e embaixo do nome no treino
/// (T03b). [desde]: o lance de onde ele parte ou, no ramo mais fraco e numa
/// variante, o nome dela; numa prova, o nível.
String textoDoTipoDeTreino(
  AppLocalizations textos,
  TipoDeTreino tipo,
  String? desde,
) => switch (tipo) {
  TipoDeTreino.repertorioInteiro => textos.repertorioInteiro,
  TipoDeTreino.daquiParaAFrente =>
    desde == null ? textos.repertorioInteiro : textos.desdeOLance(desde),
  TipoDeTreino.repeticao => textos.repeticao,
  TipoDeTreino.aRever => textos.treinarARever,
  TipoDeTreino.novos => textos.treinarNovos,
  TipoDeTreino.ramoMaisFraco => textos.ramoDoTreino(desde ?? ''),
  TipoDeTreino.revisaoDoDia => textos.revisaoDoDia,
  TipoDeTreino.variante => textos.varianteDoTreino(desde ?? ''),
  TipoDeTreino.prova => textos.provaDoNivel(desde ?? ''),
};
