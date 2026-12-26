import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/repertorio.dart';
import '../dominio/revisao_do_dia.dart';
import '../dominio/tipo_de_treino.dart';
import '../l10n/app_localizations.dart';
import 'revisao_voltas.dart';
import 'treino.dart';
import 'treino_guardar.dart';

/// O que o fim da Revisão do dia tem a mais (T07): quando os lances voltam e o
/// próximo repertório.
mixin RevisaoNoFim on State<TelaDoTreino>, GuardarOTreino {
  /// A lista está aberta, a árvore é relida para começar outra rodada ou outro
  /// repertório entra no lugar deste.
  bool ocupado = false;

  /// Os lances respondidos nesta rodada que ainda estão na [arvore]; nulo fora
  /// da revisão, sem a leitura ou com alguma resposta por gravar.
  Widget? voltas(ArvoreDoRepertorio arvore) {
    final rodada = controle.rodada;
    final situacao = this.situacao;
    if (rodada.tipo != TipoDeTreino.revisaoDoDia ||
        situacao == null ||
        naoGuardado) {
      return null;
    }
    final colunas = colunasDasVoltas([
      for (final r in rodada.respostasEm(arvore))
        ?situacao.prazos[r.resposta.lance.id],
    ], widget.treinos.agora());
    return colunas.isEmpty ? null : QuadroDasVoltas(colunas: colunas);
  }

  /// "Próximo: …", no fim completo da revisão ou do que saiu dela.
  ({String nome, int lances, VoidCallback aoTocar})? get opcaoDaProxima {
    final proxima = this.proxima;
    final rodada = controle.rodada;
    if (proxima == null ||
        !rodada.saiuDaRevisao ||
        rodada.numeros.interrompido) {
      return null;
    }
    return (
      nome: proxima.repertorio.nome,
      lances: proxima.lances,
      aoTocar: () => unawaited(_abrirProxima(proxima.repertorio)),
    );
  }

  /// Só continua [ocupado], até a tela sair, se o outro treino entrou no lugar
  /// deste; sem lance a pedir ou com falha, o fim segue como estava.
  Future<void> _abrirProxima(Repertorio repertorio) async {
    if (ocupado) return;
    ocupado = true;
    final mensageiro = ScaffoldMessenger.of(context)..removeCurrentSnackBar();
    final falhou = AppLocalizations.of(context).naoFoiPossivelAbrirOsTreinos;
    var trocou = false;
    try {
      trocou = await widget.treinos.abrirProxima(repertorio);
      if (!trocou && mounted) setState(() => proxima = null);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirTreinos);
      if (mounted) mensageiro.showSnackBar(SnackBar(content: Text(falhou)));
    }
    ocupado = trocou;
  }
}
