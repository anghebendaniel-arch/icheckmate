import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../dominio/tipo_de_treino.dart';
import '../dominio/treino.dart';
import 'estudo.dart';
import 'treino_folha.dart';
import 'treinos_fluxo.dart';

/// O "Treinar" do estudo (T01b, T02): a folha com as 2 opções e o treino. E
/// "Treinos anteriores", no "⋮" (T18).
mixin TreinarDoEstudo on State<TelaDoEstudo> {
  /// A árvore na tela; nula enquanto não chega.
  ArvoreDoRepertorio? get arvore;
  Repertorio? get repertorio;
  LinhaDoEstudo get linha;

  /// Um lance grava, ou um apagar ou desfazer está em curso.
  bool get ocupado;
  void tirarAviso();

  /// Uma folha, um treino ou uma lista de treinos por vez (dois toques
  /// rápidos).
  bool _treinando = false;

  /// O repertório tem treinos: liga o "Treinos anteriores". Falso até a
  /// leitura chegar, ou se ela falhou.
  bool temTreinos = false;

  /// Ao abrir o estudo, com a 1ª árvore (se o banco não abre, o erro que vale
  /// é o do repertório), e na volta do treino.
  Future<void> lerSeHaTreinos() async {
    if (widget.linhaInicial != null) return;
    var tem = false;
    try {
      tem = await widget.treinos.temTreinos(widget.repertorioId);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirTreinos);
    }
    if (mounted) setState(() => temTreinos = tem);
  }

  FluxoDosTreinos _fluxo(Repertorio repertorio) => FluxoDosTreinos(
    context,
    repertorio: repertorio,
    repertorios: widget.repertorios,
    arvores: widget.arvores,
    treinos: widget.treinos,
    salvarArquivo: widget.salvarArquivo,
    preferencias: widget.preferencias,
    carregarAberturas: widget.carregarAberturas,
  );

  Future<void> verTreinosAnteriores() async {
    final repertorio = this.repertorio;
    if (ocupado || _treinando || repertorio == null) return;
    _treinando = true;
    try {
      // O DESFAZER do aviso valeria por cima da lista.
      tirarAviso();
      await _fluxo(repertorio).abrirAnteriores();
    } finally {
      _treinando = false;
    }
  }

  Future<void> treinar() async {
    final arvore = this.arvore;
    final repertorio = this.repertorio;
    if (ocupado || _treinando || arvore == null || repertorio == null) return;
    _treinando = true;
    try {
      // O DESFAZER do aviso valeria por cima do treino.
      tirarAviso();
      SessaoDeTreino sessaoDe(LinhaDoEstudo comeco) => SessaoDeTreino(
        arvore,
        repertorio.cor,
        comeco: comeco,
        sorteio: Random(),
      );
      final sessao = await mostrarFolhaDeTreinar(
        context,
        tudo: sessaoDe(LinhaDoEstudo.inicial),
        daqui: linha.naInicial ? null : sessaoDe(linha),
      );
      if (sessao == null || !mounted) return;
      await _fluxo(repertorio).abrirTreino(
        sessao,
        // A folha só oferece "Daqui para a frente" fora da posição inicial.
        sessao.linha.naInicial
            ? TipoDeTreino.repertorioInteiro
            : TipoDeTreino.daquiParaAFrente,
      );
      unawaited(lerSeHaTreinos());
    } finally {
      _treinando = false;
    }
  }
}
