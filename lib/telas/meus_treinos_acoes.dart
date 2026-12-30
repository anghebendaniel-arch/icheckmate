import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/diagnostico.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'aprender_contas.dart';
import 'aprender_fluxo.dart';
import 'cartao_menu.dart';
import 'dialogo_de_repertorio.dart';
import 'exportar_fluxo.dart';
import 'meus_treinos_treinos.dart';

/// O que o "⋮" do cartão faz sem sair de Meus treinos (saiu de meus_treinos.dart
/// na R09c): editar, exportar e mover para a lixeira, com DESFAZER.
mixin AcoesDosCartoes on TreinosDosCartoes {
  /// Os itens do "⋮", os mesmos em Treinar e em Aprender (R14).
  AcoesDoCartao acoesDe(Repertorio r) => (
    verTreinos: () => unawaited(verTreinos(r)),
    montar: () => unawaited(continuarMontagem(r)),
    conferir: () => unawaited(conferir(r)),
    editar: () => unawaited(editar(r)),
    exportar: () => unawaited(exportar(r)),
    passar: () => unawaited(_passar(r)),
    moverParaALixeira: () => unawaited(moverParaALixeira(r)),
  );

  /// O que a aba Aprender mostra e abre: um só no app.
  late final FluxoDeAprender fluxoDeAprender = _fazerFluxoDeAprender();
  FluxoDeAprender _fazerFluxoDeAprender() {
    final contas = ContasDeAprender(
      repertorios: widget.repertorios,
      arvores: widget.arvores,
      treinos: widget.treinos,
      preferencias: widget.preferencias,
      carregarBaseDeLances: widget.carregarBaseDeLances,
      carregarAberturas: widget.carregarAberturas,
    );
    aoReler = () => unawaited(contas.atualizar());
    return FluxoDeAprender(
      contas: contas,
      montagem: montagem,
      gravacao: widget.gravacaoDaMontagem,
      abrirPorCima: abrirPorCima,
      rotaDoEstudo: rotaDoEstudo,
      fluxoDosTreinos: fluxoDosTreinos,
      acoesDe: acoesDe,
    );
  }

  /// Para a outra aba (R14): só muda a lista em que ele aparece. Para Aprender, a
  /// linha de partida é a de "Montar com ajuda", e é preciso ler a árvore.
  Future<void> _passar(Repertorio r) async {
    final preferencias = widget.preferencias;
    if (preferencias.aprendendo.value.containsKey(r.id)) {
      preferencias.deixarDeAprender(r.id);
      return _avisarQue((textos) => textos.agoraEmTreinar);
    }
    try {
      final arvore = await widget.arvores.lerArvore(r.id);
      final partida = deOndeContinuar(
        arvore,
        r.cor,
        guardada: preferencias.comecoDaMontagem(r.id),
      );
      preferencias.aprender(r.id, [for (final l in partida) l.uci]);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirRepertorio);
      return _avisarQue((textos) => textos.naoFoiPossivelAbrirORepertorio);
    }
    _avisarQue((textos) => textos.agoraEmAprender);
  }

  void _avisarQue(String Function(AppLocalizations) texto) {
    if (!mounted) return;
    _avisar(SnackBar(content: Text(texto(AppLocalizations.of(context)))));
  }

  void _avisar(SnackBar aviso) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(aviso);
  }

  void _avisarFalhaAoSalvar(Object erro, StackTrace pilha) {
    relatarErro(erro, pilha, AcaoDoApp.gravarRepertorio);
    if (!mounted) return;
    final textos = AppLocalizations.of(context);
    _avisar(SnackBar(content: Text(textos.naoFoiPossivelSalvar)));
  }

  Future<void> editar(Repertorio r) => mostrarDialogoDeRepertorio(
    context,
    editando: r,
    gravar: (nome, descricao, _) =>
        widget.repertorios.editar(r.id, nome: nome, descricao: descricao),
  );

  /// O cartão não tem a árvore: ela é lida uma vez.
  Future<void> exportar(Repertorio r) => exportarPgn(
    context,
    nome: r.nome,
    lerArvore: () => widget.arvores.observarArvore(r.id).first,
    salvar: widget.salvarArquivo,
    avisar: (texto) => _avisar(SnackBar(content: Text(texto))),
  );

  Future<void> moverParaALixeira(Repertorio r) async {
    final textos = AppLocalizations.of(context);
    try {
      await widget.repertorios.moverParaALixeira(r.id);
    } catch (erro, pilha) {
      _avisarFalhaAoSalvar(erro, pilha);
      return;
    }
    if (!mounted) return;
    _avisar(
      SnackBar(
        content: Text(textos.foiParaALixeira(r.nome)),
        duration: const Duration(seconds: 5),
        // Com ação, o padrão do material_ui é não sumir sozinho.
        persist: false,
        action: SnackBarAction(
          label: textos.desfazer,
          onPressed: () => unawaited(_desfazer(r)),
        ),
      ),
    );
  }

  Future<void> _desfazer(Repertorio r) async {
    try {
      await widget.repertorios.desfazerLixeira(r.id);
    } catch (erro, pilha) {
      _avisarFalhaAoSalvar(erro, pilha);
    }
  }
}
