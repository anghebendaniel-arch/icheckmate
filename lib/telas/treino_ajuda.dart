import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/widgets.dart';

import '../dominio/arvore.dart';
import '../dominio/linha_do_estudo.dart';
import 'avaliacoes_do_treino.dart';
import 'estudo_vista.dart';
import 'motor_controle.dart';
import 'treino_controle.dart';
import 'treino_mensagem.dart';
import 'treino_rever.dart';

/// A ajuda já pedida na pergunta aberta.
enum AjudaDoTreino { nenhuma, dica, resposta }

/// A ajuda na pergunta, do [ControleDoTreino] (saiu de treino_controle.dart na
/// E01b): "Dica", "Ver resposta" e o motor, com a mensagem e as marcas no
/// tabuleiro.
mixin AjudaNoTreino on ChangeNotifier, ReverALinha {
  /// O do treino: só abre pelo toque e se fecha sozinho antes da pergunta
  /// seguinte.
  ControleDoMotor get motor;

  AvaliacoesDoTreino get avaliacoes;

  /// O lance errado é avaliado enquanto a mensagem dele está na tela (T22).
  MensagemDoTreino get mensagem => _mensagem;
  MensagemDoTreino _mensagem = const SemMensagem();
  set mensagem(MensagemDoTreino mensagem) {
    _mensagem = mensagem;
    avaliacoes.pedir([
      if (mensagem case NaoEstaNoRepertorio(:final avaliado?))
        (origem: avaliado.origem, uci: avaliado.uci),
    ]);
  }

  /// O comentário do lance que a pessoa acabou de acertar (T14).
  String? comentario;

  AjudaDoTreino _ajuda = AjudaDoTreino.nenhuma;
  AjudaDoTreino get ajuda => _ajuda;
  Move? _lanceDaAjuda;

  /// ✓ ou ✗ numa casa.
  ({Square casa, bool certo})? _marca;
  ({Square casa, bool certo})? get marca => revendo ? null : _marca;
  set marca(({Square casa, bool certo})? marca) => _marca = marca;

  /// Correndo, a tela acabou de sair de um fim: a "Dica" e o motor ficam onde
  /// estava o "Continuar", e o 2º de dois toques rápidos não pode pedi-los
  /// (T16b).
  Timer? _folga;
  bool get _naFolga => _folga?.isActive ?? false;

  void comecarFolga() =>
      _folga = Timer(const Duration(milliseconds: 300), () {});
  void pararFolga() => _folga?.cancel();

  /// A dica: um círculo na casa da peça; a resposta: a seta.
  Set<Shape> get formas {
    final lance = _lanceDaAjuda;
    if (lance is! NormalMove || revendo) return const {};
    return switch (_ajuda) {
      AjudaDoTreino.nenhuma => const {},
      AjudaDoTreino.dica => {Circle(color: _corDaDica, orig: lance.from)},
      AjudaDoTreino.resposta => {
        Arrow(color: corDasSetas, orig: lance.from, dest: lance.to),
      },
    };
  }

  bool get podePedirAjuda =>
      fase == FaseDoTreino.suaVez &&
      !revendo &&
      _ajuda != AjudaDoTreino.resposta;

  /// O 1º toque dá a dica; o 2º, a resposta. A pessoa ainda joga o lance.
  void pedirAjuda() {
    if (!podePedirAjuda || _naFolga) return;
    recolherAPeca();
    final LanceDaArvore lance;
    if (_ajuda == AjudaDoTreino.nenhuma) {
      lance = sessao.dica();
      _ajuda = AjudaDoTreino.dica;
      mensagem = const DicaPedida();
    } else {
      lance = sessao.verResposta();
      _ajuda = AjudaDoTreino.resposta;
      mensagem = RespostaVista(
        lanceNumerado(sessao.linha.lances.length, lance.san),
      );
    }
    _lanceDaAjuda = Move.parse(lance.uci);
    _marca = null;
    notifyListeners();
  }

  /// No cartão "Agora, testar" (R14c), o ícone do motor fica apagado.
  bool get motorNoTreino => fase != FaseDoTreino.cartao;

  /// O toque no ícone do motor. Abrir na pergunta conta como a dica, mesmo que
  /// ele falhe; depois de responder, não conta nada.
  void ligarOuDesligarOMotor() {
    if (!motorNoTreino || !motor.disponivel || _naFolga) return;
    recolherAPeca();
    if (!motor.ligado && fase == FaseDoTreino.suaVez && sessao.abrirOMotor()) {
      mensagem = const ComOMotorAberto();
    }
    motor.ligarOuDesligar();
    notifyListeners();
  }

  /// O motor acompanha a posição da sessão enquanto o treino espera a pessoa;
  /// na vez do app, no fim e revendo a linha, ele não vale.
  void mostrarNoMotor() => motor.mostrar(
    revendo ||
            fase == FaseDoTreino.cartao ||
            fase == FaseDoTreino.vezDoApp ||
            fase == FaseDoTreino.parada ||
            fase == FaseDoTreino.fim
        ? null
        : (
            chave: sessao.linha.chaveAtual(sessao.arvore),
            antes: sessao.linha.lances.length,
          ),
  );

  void limparPergunta() {
    _ajuda = AjudaDoTreino.nenhuma;
    _lanceDaAjuda = null;
    _marca = null;
    comentario = null;
    mensagem = const SemMensagem();
  }
}

const _corDaDica = Color(0xFF216FDB);
