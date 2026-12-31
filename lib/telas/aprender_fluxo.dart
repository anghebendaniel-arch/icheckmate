import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dados/gravacao_da_montagem.dart';
import '../dominio/arvore.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/conta_dos_niveis.dart';
import '../dominio/diagnostico.dart';
import '../dominio/etapas_da_sessao.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/montagem_do_repertorio.dart';
import '../dominio/niveis_da_abertura.dart';
import '../dominio/prova.dart';
import '../dominio/repertorio.dart';
import '../dominio/rodada_do_treino.dart';
import '../dominio/sessao_da_variante.dart';
import '../dominio/tipo_de_treino.dart';
import '../dominio/treino.dart';
import '../l10n/app_localizations.dart';
import 'aprender_abertura.dart';
import 'aprender_contas.dart';
import 'caminho_de_telas.dart';
import 'cartao_menu.dart';
import 'montagem_fluxo.dart';
import 'montagem_textos.dart';
import 'prova_tela.dart';
import 'tela_bloqueada.dart';
import 'treinos_fluxo.dart';

/// O que a aba Aprender abre (R14). A lista de aberturas, outra posição, o rating
/// e a tela da abertura são um caminho só, por cima da aba ([abrirPorCima]); de
/// dentro da tela da abertura, a montagem, o treino e o estudo abrem direto, e
/// na volta de cada um a conta é refeita.
class FluxoDeAprender {
  FluxoDeAprender({
    required this.contas,
    required this.montagem,
    required this.gravacao,
    required this.abrirPorCima,
    required this.rotaDoEstudo,
    required this.fluxoDosTreinos,
    required this.acoesDe,
  });

  final ContasDeAprender contas;
  final FluxoDaMontagem montagem;
  final GravacaoDaMontagem gravacao;
  final Future<void> Function(Future<void> Function()) abrirPorCima;
  final Route<void> Function(int id) rotaDoEstudo;
  final FluxoDosTreinos Function(Repertorio) fluxoDosTreinos;
  final AcoesDoCartao Function(Repertorio) acoesDe;

  /// "＋ Abertura": o repertório nasce na escolha, com a linha de partida.
  Future<void> nova(BuildContext context) => abrirPorCima(() async {
    final caminho = CaminhoDeTelas(context);
    montagem.escolher(
      caminho,
      (comeco, _) => montagem.comRating(
        caminho,
        comeco,
        () => unawaited(_nascer(context, caminho, comeco)),
        paraAprender: true,
      ),
      paraAprender: true,
    );
    await caminho.fim;
    contas.emFoco = null;
  });

  Future<void> abrir(BuildContext context, AberturaEmAprender abertura) =>
      abrirPorCima(() async {
        final caminho = CaminhoDeTelas(context);
        final r = abertura.repertorio;
        montagem.comRating(
          caminho,
          ComecoDaMontagem(nome: r.nome, cor: r.cor, lances: abertura.partida),
          () => _tela(caminho, r.id),
          paraAprender: true,
        );
        await caminho.fim;
        contas.emFoco = null;
      });

  void _tela(CaminhoDeTelas caminho, int id) {
    contas.emFoco = id;
    unawaited(contas.atualizar());
    caminho.noLugar(TelaDaAbertura(id: id, fluxo: this));
  }

  /// Com a mesma cor e a mesma linha de partida, abre a que já está em Aprender.
  Future<void> _nascer(
    BuildContext context,
    CaminhoDeTelas caminho,
    ComecoDaMontagem comeco,
  ) async {
    final ucis = [for (final l in comeco.lances) l.uci];
    final jaTem = contas.aberturas
        ?.where(
          (a) =>
              a.repertorio.cor == comeco.cor &&
              listEquals([for (final l in a.partida) l.uci], ucis),
        )
        .firstOrNull;
    if (jaTem != null) return _tela(caminho, jaTem.repertorio.id);
    final int id;
    try {
      id = (await comTelaBloqueada(
        context,
        (_) => gravacao.comecar(
          nome: comeco.nome,
          cor: comeco.cor,
          lances: comeco.lances,
        ),
      )).id;
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.gravarRepertorio);
      if (!context.mounted) return;
      final falhou = AppLocalizations.of(context).naoFoiPossivelSalvar;
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(falhou)));
      return;
    }
    contas.preferencias
      ..guardarComecoDaMontagem(id, ucis)
      ..aprender(id, ucis);
    _tela(caminho, id);
  }

  Future<void> abrirEstudo(BuildContext context, int id) async {
    await Navigator.of(context).push(rotaDoEstudo(id));
    await contas.atualizar();
  }

  /// "Treinar" numa variante: a montagem presa a ela, se falta escolher algum
  /// lance, e o treino no lugar da montagem; senão, só o treino. Termina de volta
  /// à tela da abertura.
  Future<void> treinar(
    BuildContext context,
    int id,
    VarianteDoNivel escolhida,
  ) async {
    // O estudo pode ter mudado a árvore há um instante.
    await contas.atualizar();
    final abertura = contas.abertura(id);
    final bases = contas.bases;
    final andamento = abertura?.andamento;
    if (abertura == null || andamento == null || bases == null) return;
    final mapa = andamento.mapa;
    final variante = mapa.variante(escolhida.nivel, escolhida.nome);
    if (variante == null || !context.mounted) return;
    final r = abertura.repertorio;
    final treinados = andamento.treinados;
    final treinos = fluxoDosTreinos(r);
    // O nome que a tela mostra agora: o treino pode mudar o da variante.
    final rotulo = nomeDaVariante(AppLocalizations.of(context), variante);

    RodadaDoTreino? rodada(ArvoreDoRepertorio arvore, Set<int> alvos) {
      if (alvos.isEmpty) return null;
      final sessao = SessaoDeTreino(arvore, r.cor, alvos: alvos);
      return sessao.total == 0
          ? null
          : RodadaDoTreino(sessao, tipo: TipoDeTreino.variante, rotulo: rotulo);
    }

    if (andamento.feita(variante) || porMontar(mapa, variante) == 0) {
      final daVariante = rodada(
        mapa.arvore,
        alvosDoTreino(mapa, variante, treinados),
      );
      if (daVariante != null) {
        await treinos.abrirTreino(
          daVariante,
          deAprender: TreinoDeAprender(
            etapas: EtapaDaSessao.daSessao(escolhe: false),
          ),
        );
      }
    } else {
      final sessao = SessaoDaVariante(
        mapa: mapa,
        variante: variante,
        aberturas: bases.aberturas,
        treinados: treinados,
      );
      await montagem.daVariante(
        context,
        ComecoDaMontagem(
          nome: r.nome,
          cor: r.cor,
          lances: mapa.montagem.comeco.caminho,
          existente: (id: id, arvore: mapa.arvore),
        ),
        sessao,
        base: bases.lances,
        consulta: bases.consulta,
        treinar: (arvore, etapas) {
          final depois = ContaDosNiveis(
            MontagemDoRepertorio(
              consulta: bases.consulta,
              linha: mapa.montagem.comeco.caminho,
              cor: r.cor,
              antes: arvore,
            ),
            arvore,
            aberturas: bases.aberturas,
          ).deUmaVez();
          contas.guardar(id, depois);
          final daVariante = rodada(arvore, sessao.alvos(depois));
          return daVariante == null
              ? null
              : treinos.abrirTreino(
                  daVariante,
                  noLugar: true,
                  deAprender: TreinoDeAprender(
                    etapas: etapas,
                    guardados: sessao.guardadosEm(arvore),
                  ),
                );
        },
      );
    }
    await contas.atualizar();
  }

  /// A prova de um nível completo (R12b). "Repetir os N" põe o treino deles no
  /// lugar dela, e o fim dele volta à tela da abertura.
  Future<void> fazerAProva(
    BuildContext context,
    int id,
    NivelDaAbertura nivel,
  ) async {
    // O estudo pode ter mudado a árvore há um instante.
    await contas.atualizar();
    final abertura = contas.abertura(id);
    final andamento = abertura?.andamento;
    if (abertura == null || andamento == null || !context.mounted) return;
    if (!andamento.completo(nivel) || quantasNaProva(andamento, nivel) == 0) {
      return;
    }
    final r = abertura.repertorio;
    final treinos = fluxoDosTreinos(r);
    Future<void>? repeticao;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TelaDaProva(
          repertorio: r,
          andamento: andamento,
          nivel: nivel,
          velocidade: contas.preferencias.velocidadeDeAprender,
          comecar: () => contas.treinos.comecar(
            id,
            tipo: TipoDeTreino.prova,
            comeco: LinhaDoEstudo.inicial,
            rotulo: nivel.chaveGravada,
          ),
          repetir: (errados) => repeticao = treinos.abrirTreino(
            RodadaDoTreino(
              SessaoDeTreino(
                andamento.mapa.arvore,
                r.cor,
                alvos: errados,
                sorteio: Random(),
              ),
              tipo: TipoDeTreino.repeticao,
            ),
            noLugar: true,
            deAprender: const TreinoDeAprender(),
          ),
        ),
      ),
    );
    await repeticao;
    await contas.atualizar();
  }
}
