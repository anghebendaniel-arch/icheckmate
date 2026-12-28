// Textos e cores das telas de "Minhas partidas" (C02a).
import 'package:material_ui/material_ui.dart';

import '../dominio/busca_de_partidas.dart';
import '../dominio/partida_online.dart';
import '../dominio/placar.dart';
import '../dominio/relogio_das_partidas.dart';
import '../dominio/repertorio.dart';
import '../dominio/saidas_do_repertorio.dart' show QuemSaiu;
import '../l10n/app_localizations.dart';

bool _claro(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light;

Color corDaVitoria(BuildContext context) =>
    _claro(context) ? const Color(0xFF2E7D32) : const Color(0xFF81C784);

/// Também a dos adversários, "eles".
Color corDoEmpate(BuildContext context) =>
    _claro(context) ? const Color(0xFFA8A2B0) : const Color(0xFF7C7784);

Color corDaDerrota(BuildContext context) =>
    _claro(context) ? const Color(0xFFC62828) : const Color(0xFFF2A09A);

/// Quem saiu do repertório, no cartão (C03).
Color corDeQuemSaiu(BuildContext context, QuemSaiu quem) => switch (quem) {
  QuemSaiu.voce =>
    _claro(context) ? const Color(0xFFB26A00) : const Color(0xFFFFB866),
  QuemSaiu.adversario => Theme.of(context).colorScheme.primary,
  QuemSaiu.ninguem => corDoEmpate(context),
};

Color contornoDaFaixa(BuildContext context) =>
    _claro(context) ? const Color(0xFFE1D9EA) : const Color(0xFF49454F);

String nomeDoSite(AppLocalizations textos, SiteDePartidas site) =>
    switch (site) {
      SiteDePartidas.chessCom => textos.chessCom,
      SiteDePartidas.lichess => textos.lichess,
    };

/// "51%"; "–" sem partidas.
String textoDosPontos(AppLocalizations textos, double? pontos) =>
    pontos == null ? textos.semPontos : textos.porCento((pontos * 100).round());

/// "4,9".
String umaCasa(double numero) => numero.toStringAsFixed(1).replaceAll('.', ',');

/// "16/12", na hora do aparelho; [comAno], "16/12/26".
String diaDaPartida(DateTime data, {required bool comAno}) {
  String dois(int n) => (n % 100).toString().padLeft(2, '0');
  final d = data.toLocal();
  return [dois(d.day), dois(d.month), if (comAno) dois(d.year)].join('/');
}

/// O dia da mais nova.
String diaDaMaisNova(List<PartidaOnline> partidas, DateTime agora) =>
    diaPerto(partidas.first.data, agora);

/// Com o ano, se não for o de [agora].
String diaPerto(DateTime data, DateTime agora) =>
    diaDaPartida(data, comAno: data.toLocal().year != agora.year);

/// Os dias da mais velha e da mais nova, com o ano, se não for o de [agora].
({String de, String ate}) _dias(List<PartidaOnline> partidas, DateTime agora) {
  final (nova, velha) = (partidas.first.data, partidas.last.data);
  final comAno = [nova, velha].any((d) => d.toLocal().year != agora.year);
  return (
    de: diaDaPartida(velha, comAno: comAno),
    ate: diaDaPartida(nova, comAno: comAno),
  );
}

/// "300 partidas · 01/10 a 16/12 · Chess.com".
String periodoDasPartidas(
  AppLocalizations textos,
  List<PartidaOnline> partidas,
  DateTime agora,
) {
  final (:de, :ate) = _dias(partidas, agora);
  final sites = [
    for (final site in SiteDePartidas.values)
      if (partidas.any((p) => p.site == site)) nomeDoSite(textos, site),
  ];
  return textos.periodoDasPartidas(
    textos.contagemDePartidas(partidas.length),
    de,
    ate,
    sites.length == 1 ? sites.single : textos.doisNomes(sites[0], sites[1]),
  );
}

/// "300 partidas · 15/10 a 27/12 · analisadas hoje, 10:40" (C02b2); [quando]
/// já em palavras.
String periodoAnalisado(
  AppLocalizations textos,
  List<PartidaOnline> partidas,
  DateTime agora,
  String quando,
) {
  final (:de, :ate) = _dias(partidas, agora);
  return textos.analisadas(
    textos.contagemDePartidas(partidas.length),
    de,
    ate,
    quando,
  );
}

/// "Novembro · 180 de 300 partidas"; nulo se não há o que dizer.
String? detalheDoAndamento(AppLocalizations textos, AndamentoDaBusca a) {
  final mes = switch (a.mes) {
    null => null,
    final mes => textos.mesPorExtenso('m$mes'),
  };
  final partidas = switch (a.partidas) {
    null => null,
    final n => textos.tantasDe(
      '${n > limiteDePartidas ? limiteDePartidas : n}',
      limiteDePartidas,
    ),
  };
  return mes != null && partidas != null
      ? textos.juntos(mes, partidas)
      : mes ?? partidas;
}

/// "na média".
String vereditoCurto(AppLocalizations textos, Veredito veredito) =>
    switch (veredito) {
      Veredito.poucas => textos.poucasPartidas,
      Veredito.naMedia => textos.naMedia,
      Veredito.acima => textos.acimaDaMedia,
      Veredito.abaixo => textos.abaixoDaMedia,
    };

/// "na sua média".
String vereditoDaPessoa(AppLocalizations textos, Veredito veredito) =>
    switch (veredito) {
      Veredito.poucas => textos.poucasPartidas,
      Veredito.naMedia => textos.naSuaMedia,
      Veredito.acima => textos.acimaDaSuaMedia,
      Veredito.abaixo => textos.abaixoDaSuaMedia,
    };

/// "na sua média de pretas (47%)".
String vereditoComAMedia(
  AppLocalizations textos,
  Veredito veredito,
  CorDoRepertorio cor,
  double? media,
) {
  final quanto = textoDosPontos(textos, media);
  return switch (veredito) {
    Veredito.poucas => textos.poucasPartidas,
    Veredito.naMedia => textos.naSuaMediaDe(cor.name, quanto),
    Veredito.acima => textos.acimaDaSuaMediaDe(cor.name, quanto),
    Veredito.abaixo => textos.abaixoDaSuaMediaDe(cor.name, quanto),
  };
}

String nomeDaCor(AppLocalizations textos, CorDoRepertorio cor) =>
    cor == CorDoRepertorio.brancas ? textos.brancas : textos.pretas;

/// "1 em cada 4 derrotas suas foi no tempo".
String fraseDoRelogio(AppLocalizations textos, RelogioDasPartidas relogio) {
  if (relogio.derrotasNoTempo == 0) return textos.nenhumaDerrotaNoTempo;
  if (relogio.derrotas == 1) return textos.unicaDerrotaNoTempo;
  return switch (relogio.umaEmCada) {
    final cada? => textos.umaEmCadaNoTempo(cada),
    null => textos.derrotasNoTempo(relogio.derrotasNoTempo, relogio.derrotas),
  };
}

String nomeDoFim(AppLocalizations textos, FimDaPartida fim) => switch (fim) {
  FimDaPartida.desistencia => textos.fimDesistiu,
  FimDaPartida.mate => textos.fimMate,
  FimDaPartida.tempo => textos.fimNoTempo,
  FimDaPartida.saiu => textos.fimSaiu,
  FimDaPartida.outro || FimDaPartida.empate => textos.fimOutro,
};
