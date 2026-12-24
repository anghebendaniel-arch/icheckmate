import 'package:chessground/chessground.dart';
import 'package:flutter/foundation.dart';

import '../dominio/linha_do_estudo.dart';
import '../dominio/treino.dart';
import '../dominio/velocidade_do_treino.dart';
import 'treino_controle.dart';

/// "Rever a linha", do [ControleDoTreino] (saiu de treino_controle.dart na
/// T06): repete os lances da linha no tabuleiro, sem mudar a sessão.
mixin ReverALinha {
  SessaoDeTreino get sessao;
  FaseDoTreino get fase;
  VelocidadeDoTreino get velocidade;
  ChessboardController get tabuleiro;

  /// A espera do treino: uma por vez.
  void esperar(Duration tempo, VoidCallback acao);
  void pararEspera();
  void mostrar({bool animar = true});

  /// Quantos lances da linha estão no tabuleiro; nulo fora do rever.
  int? _revistos;
  bool get revendo => _revistos != null;

  LinhaDoEstudo get linhaMostrada => switch (_revistos) {
    final n? => sessao.linha.ateAFicha(n - 1),
    null => sessao.linha,
  };

  bool get podeRever =>
      revendo ||
      (!sessao.linha.naInicial &&
          switch (fase) {
            FaseDoTreino.suaVez ||
            FaseDoTreino.comentario ||
            FaseDoTreino.fimDaLinha => true,
            FaseDoTreino.vezDoApp || FaseDoTreino.fim => false,
          });

  /// Repete os lances da posição inicial até a atual; revendo, para na hora.
  /// No fim, tudo volta como estava: a dica, o erro e a mensagem não mudam.
  void reverOuParar() {
    if (!podeRever) return;
    if (revendo) return _pararDeRever();
    _revistos = 0;
    tabuleiro.pendingPromotion = null;
    esperar(velocidade.passoDoRever, _reverMaisUm);
    mostrar(animar: false);
  }

  void _reverMaisUm() {
    final lances = sessao.linha.lances;
    var n = _revistos!;
    // A espera não mexe no tabuleiro: não gasta um passo do relógio (R08a).
    if (n < lances.length && lances[n].ehEspera) n++;
    if (n == lances.length) return _pararDeRever();
    _revistos = n + 1;
    esperar(velocidade.passoDoRever, _reverMaisUm);
    mostrar();
  }

  void _pararDeRever() {
    pararEspera();
    _revistos = null;
    mostrar(animar: false);
  }

  /// Sai do rever sem mexer na tela, que vai mudar.
  void esquecerORever() => _revistos = null;
}
