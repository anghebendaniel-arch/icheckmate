import '../dominio/revisao_do_dia.dart';
import '../l10n/app_localizations.dart';

/// "14 lances voltam amanhã", "1 lance volta em 3 dias" (T07): os do dia mais
/// próximo.
String lancesQueVoltam(AppLocalizations textos, RevisaoDoDia revisao) =>
    revisao.emDias == 1
    ? textos.lancesVoltamAmanha(revisao.voltam)
    : textos.lancesVoltamEmDias(revisao.voltam, revisao.emDias);

/// "9 voltam amanhã", no cartão.
String quantosVoltam(AppLocalizations textos, RevisaoDoDia revisao) =>
    revisao.emDias == 1
    ? textos.voltamAmanha(revisao.voltam)
    : textos.voltamEmDias(revisao.voltam, revisao.emDias);

/// "hoje", "amanhã", "em 3 dias" ou "em 14 dias ou mais".
String diaDaVolta(AppLocalizations textos, ColunaDaVolta coluna) =>
    switch (coluna) {
      (:final dias, quantos: _, ouMais: true) => textos.voltaEmDiasOuMais(dias),
      (dias: 0, quantos: _, ouMais: _) => textos.voltaHoje,
      (dias: 1, quantos: _, ouMais: _) => textos.voltaAmanha,
      (:final dias, quantos: _, ouMais: _) => textos.voltaEmDias(dias),
    };
