import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/repositorio_da_arvore.dart';
import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/plano.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'estudo.dart';
import 'estudo_gravar.dart';
import 'estudo_plano_painel.dart';
import 'estudo_vista.dart';

/// Um passo jogado no modo plano: a linha de antes dele e o que ele gravou, para
/// desfazer (vazio se nada foi gravado).
typedef _Passo = ({LinhaDoEstudo antes, List<int> criou});

/// O modo plano (R08a): o adversário espera, e a pessoa joga só os lances dela,
/// um atrás do outro, cada um gravado na hora com a espera de antes dele. O
/// estado, as assinaturas e os avisos continuam na tela.
mixin PlanoDoEstudo on State<TelaDoEstudo> {
  /// A árvore na tela; nula enquanto não chega.
  ArvoreDoRepertorio? get arvore;
  Repertorio? get repertorio;
  LinhaDoEstudo get linha;

  /// Um passo grava, ou um desfazer está em curso.
  bool get ocupado;
  void ocupar(bool ocupado);

  /// [acao] só vale sem nada em curso.
  VoidCallback seLivre(VoidCallback acao);
  void irPara(LinhaDoEstudo linha);
  void atualizarTabuleiro({bool animar = true});
  void avisar(String texto, {VoidCallback? desfazer});
  void tirarAviso();
  void falhaAoSalvar(Object erro, StackTrace pilha, AcaoDoApp ao);
  LancePendente? get pendente;
  void desistirDoPendente(LancePendente novo);
  Future<void> gravarComPendente(
    LancePendente novo,
    Future<({TipoDeJogada tipo, List<int>? ids})> Function() gravar,
  );

  /// Só termina com a árvore de agora na tela.
  Future<void> relerArvore();

  /// Onde se tocou "Anotar plano"; nula fora do modo.
  LinhaDoEstudo? _origem;
  bool get anotando => _origem != null;

  /// Os passos jogados neste modo, para o "Desfazer".
  final _passos = <_Passo>[];

  /// Pediram para sair com um passo gravando ou saindo: sai quando acabar.
  bool _sairDepois = false;

  /// O último passo que foi gravar.
  LancePendente? _gravando;

  /// O modo acabou de abrir ou de fechar: o painel mudou embaixo do dedo, e o
  /// 2º de dois toques rápidos não pode valer nele, nem no ← do estudo.
  bool get painelParado => _folga?.isActive ?? false;
  Timer? _folga;

  @override
  void dispose() {
    _folga?.cancel();
    super.dispose();
  }

  void _pararOPainel() {
    _folga?.cancel();
    _folga = Timer(const Duration(milliseconds: 300), () => setState(() {}));
  }

  void anotarPlano() {
    if (ocupado || anotando || arvore == null) return;
    // O DESFAZER do aviso valeria por cima do modo.
    tirarAviso();
    _origem = linha;
    _passos.clear();
    _sairDepois = false;
    _pararOPainel();
    irPara(linha);
  }

  /// "Concluir", o ← e o voltar do Android.
  void sairDoPlano() {
    final origem = _origem;
    if (origem == null) return;
    if (ocupado) {
      _sairDepois = true;
      return;
    }
    _origem = null;
    _pararOPainel();
    irPara(origem);
  }

  /// O passo acabou de gravar ou de sair.
  void _sairSePediram() {
    if (!_sairDepois) return;
    _sairDepois = false;
    sairDoPlano();
  }

  void jogarPasso(Move lance) {
    final arvore = this.arvore;
    if (arvore == null || ocupado || pendente != null) return;
    final antes = linha;
    final deChave = antes.chaveAtual(arvore);
    final passo = arvore.oQueAconteceNoPasso(deChave, lance);
    switch (passo.tipo) {
      case TipoDeJogada.jaExiste:
        _passos.add((antes: antes, criou: const []));
        irPara(antes.com(passo.espera!).com(passo.jogada.lanceExistente!));
      case TipoDeJogada.novo:
        unawaited(_gravarPasso(antes, deChave, passo.jogada));
      case TipoDeJogada.repete:
        avisar(AppLocalizations.of(context).lanceRepetePosicao);
        atualizarTabuleiro();
      case TipoDeJogada.ilegal:
        atualizarTabuleiro();
    }
  }

  Future<void> _gravarPasso(
    LinhaDoEstudo antes,
    String deChave,
    Jogada jogada,
  ) async {
    var criou = const <int>[];
    final novo = LancePendente(
      jogada.chaveDeDestino!,
      Move.parse(jogada.uci!)!,
      aoEntrar: (_) {
        _passos.add((antes: antes, criou: criou));
        _sairSePediram();
      },
    );
    _gravando = novo;
    await gravarComPendente(novo, () async {
      final gravado = await widget.arvores.gravarPasso(
        widget.repertorioId,
        deChave,
        jogada.uci!,
      );
      criou = gravado.criou;
      return (
        tipo: gravado.tipo,
        ids: switch (gravado) {
          ResultadoDoPasso(:final esperaId?, :final lanceId?) => [
            esperaId,
            lanceId,
          ],
          _ => null,
        },
      );
    });
    // Não gravou: o modo continua aberto, com o aviso.
    if (pendente == null) _sairDepois = false;
  }

  /// A leitura da árvore falhou (R08c): ela não vai chegar com o passo que está
  /// gravando, e sem isto a tela ficaria presa no modo. O passo que foi ao banco
  /// fica gravado.
  void soltarOPasso() {
    final passo = _gravando;
    if (passo == null || !identical(pendente, passo)) return;
    desistirDoPendente(passo);
    _sairSePediram();
  }

  Future<void> _desfazerPasso() async {
    if (_passos.isEmpty) return;
    final (:antes, :criou) = _passos.last;
    if (criou.isNotEmpty) {
      ocupar(true);
      try {
        await widget.arvores.apagarPasso(criou);
      } catch (erro, pilha) {
        _sairDepois = false;
        ocupar(false);
        falhaAoSalvar(erro, pilha, AcaoDoApp.desfazerLance);
        return;
      }
      if (!mounted) return;
    }
    _passos.removeLast();
    irPara(antes);
    if (criou.isEmpty) return;
    // Sem o passo na árvore da tela, ele pode ser jogado de novo.
    await relerArvore();
    ocupar(false);
    if (mounted) _sairSePediram();
  }

  /// A faixa do modo, no lugar da lista; nula fora dele.
  Widget? faixaDoPlano(PlanoAnotado? plano) {
    final cor = repertorio?.cor;
    if (plano == null || cor == null) return null;
    return FaixaDoPlano(
      quemEspera: cor == CorDoRepertorio.brancas
          ? CorDoRepertorio.pretas
          : CorDoRepertorio.brancas,
      plano: plano,
      aoDesfazer: _passos.isEmpty
          ? null
          : seLivre(() => unawaited(_desfazerPasso())),
      aoConcluir: sairDoPlano,
    );
  }
}
