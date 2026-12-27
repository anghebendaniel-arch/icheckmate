/// Dá para montar um repertório a partir daqui (R09c, C02a)? A conta de "Começar
/// de outra posição" e de "Montar com ajuda" numa abertura das partidas.
library;

import 'arvore.dart';
import 'consulta_da_base.dart';
import 'montagem_do_repertorio.dart';
import 'repertorio.dart';

/// O que a base tem da posição de partida. [pergunta]: a 1ª etapa com alguma, e
/// quantos lances até o fim dela; nula se não dá para começar daqui.
typedef ContaDoComeco = ({
  int partidas,
  ({EtapaDaMontagem etapa, int lances})? pergunta,
});

ContaDoComeco contarOComeco(
  ConsultaDaBase consulta,
  List<LanceDaMontagem> linha,
  CorDoRepertorio cor,
) {
  final montagem = MontagemDoRepertorio(
    consulta: consulta,
    linha: linha,
    cor: cor,
  );
  final etapa = montagem.semPartidas
      ? null
      : montagem.primeiraEtapa(ArvoreDoRepertorio.vazia);
  return (
    partidas: consulta.lugar(montagem.comeco.chave).partidas,
    pergunta: etapa == null
        ? null
        : (
            etapa: etapa,
            lances: montagem.faltam(ArvoreDoRepertorio.vazia, etapa),
          ),
  );
}
