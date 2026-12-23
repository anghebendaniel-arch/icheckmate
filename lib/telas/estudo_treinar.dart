import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../dominio/arvore.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../dominio/treino.dart';
import 'estudo.dart';
import 'treino.dart';
import 'treino_folha.dart';

/// O "Treinar" do estudo (T01b, T02): a folha com as 2 opções e o treino.
mixin TreinarDoEstudo on State<TelaDoEstudo> {
  /// A árvore na tela; nula enquanto não chega.
  ArvoreDoRepertorio? get arvore;
  Repertorio? get repertorio;
  LinhaDoEstudo get linha;

  /// Um lance grava, ou um apagar ou desfazer está em curso.
  bool get ocupado;
  void tirarAviso();

  /// Uma folha e um treino por vez (dois toques rápidos).
  bool _treinando = false;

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
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TelaDoTreino(
            repertorio: repertorio,
            sessao: sessao,
            preferencias: widget.preferencias,
            carregarAberturas: widget.carregarAberturas,
            lerArvore: () =>
                widget.arvores.observarArvore(widget.repertorioId).first,
            abrirEstudo: _abrirNaLinha,
          ),
        ),
      );
    } finally {
      _treinando = false;
    }
  }

  /// O estudo por cima do treino, na posição de [linha], sem "Treinar".
  Future<void> _abrirNaLinha(LinhaDoEstudo linha) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => TelaDoEstudo(
        repertorioId: widget.repertorioId,
        repertorios: widget.repertorios,
        arvores: widget.arvores,
        salvarArquivo: widget.salvarArquivo,
        preferencias: widget.preferencias,
        carregarAberturas: widget.carregarAberturas,
        linhaInicial: linha,
      ),
    ),
  );
}
