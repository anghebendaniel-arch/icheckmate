import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dados/repositorio_da_arvore.dart';
import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../l10n/app_localizations.dart';
import 'estudo.dart';
import 'estudo_painel.dart';

/// Apagar um ramo do repertório e o DESFAZER dele (saiu de estudo.dart na
/// P03). O estado, as assinaturas e os avisos continuam na tela.
mixin RamosDoEstudo on State<TelaDoEstudo> {
  /// A árvore na tela; nula enquanto não chega.
  ArvoreDoRepertorio? get arvore;

  /// Um lance grava, ou um apagar ou desfazer está em curso.
  bool get ocupado;
  void ocupar(bool ocupado);

  /// [acao] só vale sem nada em curso.
  VoidCallback seLivre(VoidCallback acao);
  void avisar(String texto, {VoidCallback? desfazer});
  void falhaAoSalvar(Object erro, StackTrace pilha, AcaoDoApp ao);

  Future<void> apagar(ItemDoLance item) async {
    final arvore = this.arvore;
    if (arvore == null) return;
    final textos = AppLocalizations.of(context);
    final r = arvore.planoDeApagar(item.lance).quantidadeDePosicoes;
    await _apagar(
      item.lance,
      pergunta: perguntaDoApagar(textos, item.numerado, r),
      aviso: textos.saiuDoRepertorio(item.numerado),
    );
  }

  /// O plano que começa em [espera], com tudo o que vem depois (R08a).
  Future<void> apagarPlano(LanceDaArvore espera) {
    final textos = AppLocalizations.of(context);
    return _apagar(
      espera,
      pergunta: textos.apagarOPlano,
      aviso: textos.planoSaiuDoRepertorio,
    );
  }

  Future<void> _apagar(
    LanceDaArvore lance, {
    required String pergunta,
    required String aviso,
  }) async {
    if (!await confirmarApagar(context, pergunta) || !mounted || ocupado) {
      return;
    }
    ocupar(true);
    final RamoApagado ramo;
    try {
      ramo = await widget.arvores.apagarRamo(lance.id);
    } catch (erro, pilha) {
      falhaAoSalvar(erro, pilha, AcaoDoApp.apagarLance);
      return;
    } finally {
      ocupar(false);
    }
    if (!mounted) return;
    avisar(aviso, desfazer: seLivre(() => unawaited(_restaurar(ramo))));
  }

  Future<void> _restaurar(RamoApagado ramo) async {
    ocupar(true);
    try {
      await widget.arvores.restaurarRamo(ramo);
    } on StateError {
      // O restaurarRamo recusa: o repertório mudou depois do apagar.
      if (mounted) avisar(AppLocalizations.of(context).naoDeuParaDesfazer);
    } catch (erro, pilha) {
      falhaAoSalvar(erro, pilha, AcaoDoApp.desfazerApagar);
    } finally {
      ocupar(false);
    }
  }
}
