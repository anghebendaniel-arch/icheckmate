import 'package:flutter/foundation.dart';

import '../dominio/arvore.dart';
import '../dominio/treino.dart';
import '../dominio/velocidade_do_treino.dart';
import 'treino_ajuda.dart';
import 'treino_mensagem.dart';
import 'treino_rever.dart';

/// O app indo até a próxima pergunta (R14c), do ControleDoTreino: os lances
/// dele e os da pessoa que não são pedidos andam um a um, e um toque no
/// tabuleiro põe todos de uma vez, também em "Repetindo até…" (T20).
mixin CorridaAteAPergunta on ChangeNotifier, ReverALinha, AjudaNoTreino {
  /// A pergunta chegou: decide o próximo passo.
  void decidir({required bool pausa, bool animar = true});

  /// Dois ou mais lances do app até a pergunta, desde a pausa antes do 1º.
  bool _correndo = false;
  bool get correndo => _correndo;

  /// Um toque no tabuleiro pula o que falta.
  bool get podePular => repetindo || _correndo;

  /// O movimento do próximo lance do app: o último da corrida, e o que vem
  /// sozinho, é o da velocidade escolhida.
  @override
  Duration get animacao =>
      !repetindo && _correndo && sessao.lancesAteAPergunta > 1
      ? velocidade.animacaoDaCorrida
      : super.animacao;

  void comecarACorrida() {
    _correndo = sessao.lancesAteAPergunta > 1;
    mensagem = _correndo ? const IndoAteAPergunta() : const SemMensagem();
  }

  void pararACorrida() => _correndo = false;

  /// O próximo passo. Com mais de [lancesDaCorrida], vai de uma vez até
  /// faltarem estes.
  void jogarDoApp() {
    final pula = sessao.lancesAteAPergunta > lancesDaCorrida;
    pula ? _jogarAteFaltarem(lancesDaCorrida) : _jogarUm();
    marca = null;
    comentario = null;
    if (sessao.vez is! VezDoApp) {
      _correndo = false;
      return decidir(pausa: true);
    }
    esperar(velocidade.passoDaCorrida, jogarDoApp);
    mostrar(animar: !pula);
  }

  /// A espera de um plano não mexe no tabuleiro: não gasta um passo.
  void _jogarUm() {
    LanceDaArvore lance;
    do {
      lance = sessao.jogarDoApp();
    } while (lance.ehEspera && sessao.vez is VezDoApp);
  }

  void _jogarAteFaltarem(int quantos) {
    while (sessao.vez is VezDoApp && sessao.lancesAteAPergunta > quantos) {
      sessao.jogarDoApp();
    }
  }

  void pular() {
    if (!podePular) return;
    pararEspera();
    esquecerORever();
    while (sessao.vez is VezDoApp) {
      sessao.jogarDoApp();
    }
    _correndo = false;
    marca = null;
    comentario = null;
    decidir(pausa: true, animar: false);
  }
}
