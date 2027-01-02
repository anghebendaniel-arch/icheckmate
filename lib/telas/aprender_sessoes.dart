import 'package:material_ui/material_ui.dart';

import '../dominio/arvore.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/conta_dos_niveis.dart';
import '../dominio/etapas_da_sessao.dart';
import '../dominio/montagem_do_repertorio.dart';
import '../dominio/niveis_da_abertura.dart';
import '../dominio/repertorio.dart';
import '../dominio/rodada_do_treino.dart';
import '../dominio/sessao_da_variante.dart';
import '../dominio/tipo_de_treino.dart';
import '../dominio/treino.dart';
import '../l10n/app_localizations.dart';
import 'aprender_contas.dart';
import 'montagem_fluxo.dart';
import 'montagem_textos.dart';
import 'treinos_fluxo.dart';

/// As telas de uma sessão de variante em Aprender, das medalhas (R14) ou do Livro
/// (R17): a montagem presa a ela e o treino.
class SessoesDeAprender {
  SessoesDeAprender({
    required this.contas,
    required this.montagem,
    required this.fluxoDosTreinos,
  });

  final ContasDeAprender contas;
  final FluxoDaMontagem montagem;
  final FluxoDosTreinos Function(Repertorio) fluxoDosTreinos;

  /// O treino dos [alvos] da [variante]; nulo se não há nada a pedir. [rotulo]: o
  /// nome que a tela mostra agora, que o treino pode mudar.
  static RodadaDoTreino? _rodada(
    ArvoreDoRepertorio arvore,
    Repertorio r,
    Set<int> alvos,
    String rotulo,
  ) {
    if (alvos.isEmpty) return null;
    final sessao = SessaoDeTreino(arvore, r.cor, alvos: alvos);
    return sessao.total == 0
        ? null
        : RodadaDoTreino(sessao, tipo: TipoDeTreino.variante, rotulo: rotulo);
  }

  Future<void> soTreinar(
    BuildContext context,
    Repertorio r,
    ArvoreDoRepertorio arvore,
    VarianteDeAprender variante,
    Set<int> alvos, {
    bool doLivro = false,
  }) async {
    final rotulo = nomeDaVariante(AppLocalizations.of(context), variante);
    final rodada = _rodada(arvore, r, alvos, rotulo);
    if (rodada == null) return;
    await fluxoDosTreinos(r).abrirTreino(
      rodada,
      deAprender: TreinoDeAprender(
        etapas: EtapaDaSessao.daSessao(escolhe: false),
        doLivro: doLivro,
      ),
    );
  }

  /// A montagem presa à [sessao] e, no lugar dela, o treino dos [alvos], com o
  /// mapa da árvore que ela deixou.
  Future<void> montarETreinar(
    BuildContext context,
    Repertorio r,
    MapaDosNiveis mapa,
    BasesDeAprender bases,
    SessaoDeAprender sessao, {
    required ConsultaDaBase consulta,
    required Set<int> Function(MapaDosNiveis) alvos,
    bool doLivro = false,
  }) {
    final rotulo = nomeDaVariante(
      AppLocalizations.of(context),
      sessao.variante,
    );
    final treinos = fluxoDosTreinos(r);
    final partida = mapa.montagem.comeco.caminho;
    return montagem.daVariante(
      context,
      ComecoDaMontagem(
        nome: r.nome,
        cor: r.cor,
        lances: partida,
        existente: (id: r.id, arvore: mapa.arvore),
      ),
      sessao,
      base: bases.lances,
      consulta: consulta,
      treinar: (arvore, etapas) {
        final depois = ContaDosNiveis(
          MontagemDoRepertorio(
            consulta: bases.consulta,
            linha: partida,
            cor: r.cor,
            antes: arvore,
          ),
          arvore,
          aberturas: bases.aberturas,
        ).deUmaVez();
        contas.guardar(r.id, depois);
        final rodada = _rodada(arvore, r, alvos(depois), rotulo);
        return rodada == null
            ? null
            : treinos.abrirTreino(
                rodada,
                noLugar: true,
                deAprender: TreinoDeAprender(
                  etapas: etapas,
                  guardados: sessao.guardadosEm(arvore),
                  doLivro: doLivro,
                ),
              );
      },
    );
  }
}
