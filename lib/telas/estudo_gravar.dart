import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/linha_do_estudo.dart';
import '../l10n/app_localizations.dart';
import 'estudo.dart';

/// Lance novo gravando: o tabuleiro já mostra o destino. Os [ids] chegam de
/// quem grava; os lances (no modo plano, a espera e o passo) entram na linha
/// quando a árvore com eles chegar, e [aoEntrar] recebe o último.
class LancePendente {
  LancePendente(this.chave, this.lance, {required this.aoEntrar});

  final String chave;
  final Move lance;
  final ValueChanged<LanceDaArvore> aoEntrar;
  List<int>? ids;
}

/// Gravar um lance novo e o DESFAZER dele (saiu de estudo.dart na R08a). O
/// estado, as assinaturas e os avisos continuam na tela.
mixin GravarNoEstudo on State<TelaDoEstudo> {
  /// A árvore na tela; nula enquanto não chega.
  ArvoreDoRepertorio? get arvore;
  LinhaDoEstudo get linha;

  /// Um lance grava, ou um apagar ou desfazer está em curso.
  bool get ocupado;
  set ocupado(bool ocupado);
  void ocupar(bool ocupado);

  /// [acao] só vale sem nada em curso.
  VoidCallback seLivre(VoidCallback acao);
  void irPara(LinhaDoEstudo linha);
  void atualizarTabuleiro({bool animar = true});
  void avisar(String texto, {VoidCallback? desfazer});
  void falhaAoSalvar(Object erro, StackTrace pilha, AcaoDoApp ao);

  LancePendente? get pendente => _pendente;
  LancePendente? _pendente;

  /// A pessoa jogou [lance] no tabuleiro, fora do modo plano.
  void jogar(Move lance) {
    final arvore = this.arvore;
    if (arvore == null || ocupado || _pendente != null) return;
    final deChave = linha.chaveAtual(arvore);
    final jogada = arvore.oQueAconteceAoJogar(deChave, lance);
    switch (jogada.tipo) {
      case TipoDeJogada.jaExiste:
        irPara(linha.com(jogada.lanceExistente!));
      case TipoDeJogada.novo:
        unawaited(_gravar(deChave, jogada));
      case TipoDeJogada.repete:
        avisar(AppLocalizations.of(context).lanceRepetePosicao);
        atualizarTabuleiro();
      case TipoDeJogada.ilegal:
        atualizarTabuleiro();
    }
  }

  Future<void> _gravar(String deChave, Jogada jogada) {
    final indice = linha.lances.length;
    return gravarComPendente(
      LancePendente(
        jogada.chaveDeDestino!,
        Move.parse(jogada.uci!)!,
        aoEntrar: (lance) => avisar(
          AppLocalizations.of(context)
              .entrouNoRepertorio(lanceNumerado(indice, lance.san)),
          desfazer: seLivre(() => unawaited(_desfazerLanceNovo(lance.id))),
        ),
      ),
      () async {
        final resultado = await widget.arvores.gravarLance(
          widget.repertorioId,
          deChave,
          jogada.uci!,
        );
        return (
          tipo: resultado.tipo,
          ids: switch (resultado.lanceId) {
            final id? => [id],
            null => null,
          },
        );
      },
    );
  }

  /// Mostra [novo] no tabuleiro e grava com [gravar], que devolve os ids dos
  /// lances que entram na linha; nulo se nada entra.
  Future<void> gravarComPendente(
    LancePendente novo,
    Future<({TipoDeJogada tipo, List<int>? ids})> Function() gravar,
  ) async {
    setState(() {
      _pendente = novo;
      ocupado = true;
    });
    atualizarTabuleiro();
    final ({TipoDeJogada tipo, List<int>? ids}) resultado;
    try {
      resultado = await gravar();
    } catch (erro, pilha) {
      desistirDoPendente(novo);
      falhaAoSalvar(erro, pilha, AcaoDoApp.gravarLance);
      return;
    }
    if (!mounted) return;
    if (resultado.ids == null) {
      // O banco viu outra árvore (o lance já existe ou repete): nada gravou.
      desistirDoPendente(novo);
      if (resultado.tipo == TipoDeJogada.repete) {
        avisar(AppLocalizations.of(context).lanceRepetePosicao);
      }
      return;
    }
    novo.ids = resultado.ids;
    concluirPendente();
  }

  /// [novo] não entra na linha; sem efeito se ele já não prende a tela.
  void desistirDoPendente(LancePendente novo) {
    if (!mounted || !identical(_pendente, novo)) return;
    setState(() {
      _pendente = null;
      ocupado = false;
    });
    atualizarTabuleiro();
  }

  /// Anda para o lance novo quando a árvore com ele já chegou (o gravarLance
  /// e a árvore chegam em qualquer ordem); até lá, o tabuleiro fica no
  /// destino, sem piscar de volta.
  void concluirPendente() {
    final pendente = _pendente;
    final arvore = this.arvore;
    final ids = pendente?.ids;
    if (pendente == null || arvore == null || ids == null) return;
    final lances = [for (final id in ids) ?arvore.lancePorId(id)];
    if (lances.length < ids.length) return;
    var linha = this.linha.cortada(arvore);
    for (final lance in lances) {
      if (linha.posicaoAtual(arvore)?.id == lance.dePosicaoId) {
        linha = linha.com(lance);
      }
    }
    _pendente = null;
    ocupado = false;
    irPara(linha);
    pendente.aoEntrar(lances.last);
  }

  Future<void> _desfazerLanceNovo(int lanceId) async {
    ocupar(true);
    try {
      final saiu = await widget.arvores.apagarRamo(lanceId);
      if (!mounted) return;
      irPara(linha.semOsDesfeitos({for (final l in saiu.lances) l.id}));
    } on StateError {
      // O lance já não existe: o repertório mudou depois.
      if (mounted) avisar(AppLocalizations.of(context).naoDeuParaDesfazer);
    } catch (erro, pilha) {
      falhaAoSalvar(erro, pilha, AcaoDoApp.desfazerLance);
    } finally {
      ocupar(false);
    }
  }
}
