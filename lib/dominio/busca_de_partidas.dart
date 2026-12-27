/// Regras da busca das partidas online (C02a): o que pedir, até quando, como
/// juntar com o que já estava guardado e o que dizer à pessoa.
library;

import 'partida_online.dart';
import 'partidas_do_chess_com.dart';

/// No máximo, quantos meses do Chess.com se leem.
const limiteDeMeses = 24;

/// O que a pessoa lê quando algo não deu certo. [nomeNaoExiste] vai no campo.
enum TipoDeAviso {
  nomeNaoExiste,
  semInternet,
  esperar,
  nenhumaNova,
  nenhumaServe,
  falhou,
}

/// Um aviso da última busca. [site] nulo: vale para a busca inteira. [conta]: o
/// nome procurado.
typedef AvisoDaBusca = ({
  TipoDeAviso tipo,
  SiteDePartidas? site,
  String? conta,
});

/// O andamento de uma busca. [mes]: 1 a 12, só no Chess.com. [partidas]: quantas
/// já vieram; nulo ao atualizar. [parte]: de 0 a 1, para a barra.
typedef AndamentoDaBusca = ({
  SiteDePartidas site,
  int? mes,
  int? partidas,
  double parte,
});

/// Ao atualizar, um mês é lido até este número, inclusive: o da partida mais
/// nova guardada. Um dia a menos, porque o fuso do site pode ser outro.
int ultimoMesAAtualizar(PartidaOnline maisNova) {
  final data = maisNova.data.toUtc().subtract(const Duration(days: 1));
  return numeroDoMes(data.year, data.month);
}

/// Os meses que uma busca pode ler, do mais novo para o mais velho; ela para
/// antes se chegar a [limiteDePartidas]. [ate]: ver [ultimoMesAAtualizar]; nulo
/// na busca inteira.
List<MesDoChessCom> mesesALer(List<MesDoChessCom> meses, {int? ate}) => [
  for (final (i, m) in meses.take(limiteDeMeses).indexed)
    if (ate == null || i < 2 || numeroDoMes(m.ano, m.mes) >= ate) m,
];

/// O `since` do Lichess ao atualizar.
DateTime desdeQuando(PartidaOnline maisNova) =>
    maisNova.data.subtract(const Duration(days: 1));

/// As guardadas de um site com as que chegaram, e quantas são novas.
({List<PartidaOnline> partidas, int novas}) juntarPartidas(
  List<PartidaOnline> guardadas,
  List<PartidaOnline> chegaram,
) {
  final ja = {for (final p in guardadas) p.endereco};
  return (
    partidas: asMaisNovas([...guardadas, ...chegaram]),
    novas: {
      for (final p in chegaram)
        if (!ja.contains(p.endereco)) p.endereco,
    }.length,
  );
}

/// O que fica guardado no fim de uma busca de [pedidas] em que só [certas]
/// deram certo: o site que falhou fica como estava, e o de campo esvaziado sai,
/// se algum outro deu certo.
PartidasGuardadas depoisDaBusca(
  PartidasGuardadas antes, {
  required Set<SiteDePartidas> pedidas,
  required PartidasGuardadas certas,
}) => certas.isEmpty
    ? antes
    : {
        for (final site in SiteDePartidas.values)
          if (certas[site] case final conta?)
            site: conta
          else if (pedidas.contains(site))
            site: ?antes[site],
      };
