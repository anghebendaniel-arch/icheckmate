import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'dialogo_de_repertorio.dart';
import 'estudo.dart';
import 'estudo_comentario.dart';
import 'exportar_fluxo.dart';

/// O que o "⋮" do estudo faz (saiu de estudo.dart na P04): capa, editar,
/// comentar (também pelo painel) e exportar. O estado, as assinaturas e os
/// avisos continuam na tela.
mixin MenuDoEstudo on State<TelaDoEstudo> {
  /// A árvore na tela; nula enquanto não chega.
  ArvoreDoRepertorio? get arvore;

  /// A chave da posição na tela.
  String chaveNaTela(ArvoreDoRepertorio arvore);

  /// Um lance grava, ou um apagar ou desfazer está em curso.
  bool get ocupado;
  void avisar(String texto, {VoidCallback? desfazer});
  void tirarAviso();
  void falhaAoSalvar(Object erro, StackTrace pilha, AcaoDoApp ao);
  void falhaAoAbrir(Object erro, StackTrace pilha);
  void aoChegarArvore(ArvoreDoRepertorio arvore);

  Future<void> usarComoCapa() async {
    final arvore = this.arvore;
    if (arvore == null) return;
    final textos = AppLocalizations.of(context);
    try {
      await widget.arvores.escolherCapa(
        widget.repertorioId,
        chaveNaTela(arvore),
      );
    } catch (erro, pilha) {
      falhaAoSalvar(erro, pilha, AcaoDoApp.escolherCapa);
      return;
    }
    if (mounted) avisar(textos.posicaoVirouACapa);
  }

  Future<void> editar(Repertorio r) => mostrarDialogoDeRepertorio(
    context,
    editando: r,
    gravar: (nome, descricao, _) =>
        widget.repertorios.editar(r.id, nome: nome, descricao: descricao),
  );

  /// O lance pode ter saído com o "⋮" aberto (DESFAZER): aí nada acontece.
  void comentar(LanceAComentar lance) {
    final (:id, :numerado, comentario: _) = lance;
    final atual = arvore?.lancePorId(id);
    if (ocupado || atual == null) return;
    tirarAviso();
    unawaited(
      mostrarJanelaDoComentario(
        context,
        lance: (id: id, numerado: numerado, comentario: atual.comentario),
        gravar: (texto) => _gravarComentario(id, texto),
      ),
    );
  }

  /// Só termina com o texto novo na tela, para reabrir a janela com ele. Se só
  /// a releitura falhar, o texto já está salvo.
  Future<void> _gravarComentario(int lanceId, String texto) async {
    await widget.arvores.gravarComentario(lanceId, texto);
    await relerArvore();
  }

  /// Põe na tela a árvore de agora. Lê, em vez de esperar a próxima: se nada
  /// mudou no banco, nenhuma chegaria.
  Future<void> relerArvore() async {
    try {
      aoChegarArvore(
        await widget.arvores.observarArvore(widget.repertorioId).first,
      );
    } catch (erro, pilha) {
      falhaAoAbrir(erro, pilha);
    }
  }

  Future<void> exportar(Repertorio r) async {
    final arvore = this.arvore;
    if (arvore == null) return;
    await exportarPgn(
      context,
      nome: r.nome,
      lerArvore: () async => arvore,
      salvar: widget.salvarArquivo,
      avisar: avisar,
    );
  }
}
