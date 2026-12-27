import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/diagnostico.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'dialogo_de_repertorio.dart';
import 'exportar_fluxo.dart';
import 'meus_treinos.dart';

/// O que o "⋮" do cartão faz sem sair de Meus treinos (saiu de meus_treinos.dart
/// na R09c): editar, exportar e mover para a lixeira, com DESFAZER.
mixin AcoesDosCartoes on State<TelaMeusTreinos> {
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
