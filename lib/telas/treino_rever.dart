import 'package:chessground/chessground.dart';
import 'package:flutter/foundation.dart';

import '../app/preferencias.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/proxima_linha.dart';
import '../dominio/treino.dart';
import '../dominio/velocidade_do_treino.dart';
import 'treino_controle.dart';

/// "Rever a linha", do [ControleDoTreino] (saiu de treino_controle.dart na
/// T06): repete os lances da linha no tabuleiro, sem mudar a sessão. Também o
/// que o app joga sozinho antes da próxima linha, com "Do começo" (T20).
mixin ReverALinha {
  SessaoDeTreino get sessao;
  FaseDoTreino get fase;
  Preferencias get preferencias;
  ChessboardController get tabuleiro;

  /// A espera do treino: uma por vez.
  void esperar(Duration tempo, VoidCallback acao);
  void pararEspera();
  void mostrar({bool animar = true});

  /// O lance errado sai do tabuleiro na hora (T22).
  void recolherAPeca();

  /// A de Treinar ou, num treino de Aprender, a de lá (R14c).
  VelocidadeDoTreino get velocidade;

  /// De onde sai a próxima linha (T20). Nulo fora do fim da linha, ou se ela já
  /// sairia do começo do treino: não há o que escolher.
  ProximaLinha? get proximaLinhaSai => switch (sessao.vez) {
    FimDaLinha(:final comecoDaProxima)
        when fase == FaseDoTreino.fimDaLinha &&
            comecoDaProxima > sessao.tamanhoDoComeco =>
      preferencias.proximaLinha,
    _ => null,
  };

  /// Quantos lances da linha estão no tabuleiro; nulo fora do rever.
  int? _revistos;
  bool get revendo => _revistos != null;

  /// O que fazer no fim de [repetirDoComeco]; nulo no "Rever a linha".
  VoidCallback? _depoisDeRepetir;

  /// O app repete a linha do começo do treino até a próxima (T20).
  bool get repetindo => _depoisDeRepetir != null;

  Duration get _passo =>
      repetindo ? velocidade.passoDaRepeticao : velocidade.passoDoRever;

  /// O movimento da peça no tabuleiro.
  Duration get animacao =>
      repetindo ? velocidade.animacaoDaRepeticao : velocidade.animacao;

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
            FaseDoTreino.cartao ||
            FaseDoTreino.vezDoApp ||
            FaseDoTreino.parada ||
            FaseDoTreino.fim => false,
          });

  /// Repete os lances da posição inicial até a atual; revendo, para na hora.
  /// No fim, tudo volta como estava: a dica, o erro e a mensagem não mudam.
  void reverOuParar() {
    if (!podeRever) return;
    if (revendo) return _pararDeRever();
    recolherAPeca();
    tabuleiro.pendingPromotion = null;
    _comecarDe(0);
  }

  /// Joga sozinho do começo do treino até a posição da sessão e, no fim ou no
  /// ↺, chama [depois].
  void repetirDoComeco(VoidCallback depois) {
    _depoisDeRepetir = depois;
    _comecarDe(sessao.tamanhoDoComeco);
  }

  void _comecarDe(int lances) {
    _revistos = lances;
    esperar(_passo, _reverMaisUm);
    mostrar(animar: false);
  }

  void _reverMaisUm() {
    final lances = sessao.linha.lances;
    var n = _revistos!;
    // A espera não mexe no tabuleiro: não gasta um passo do relógio (R08a).
    if (n < lances.length && lances[n].ehEspera) n++;
    if (n == lances.length) return _pararDeRever();
    _revistos = n + 1;
    esperar(_passo, _reverMaisUm);
    mostrar();
  }

  void _pararDeRever() {
    pararEspera();
    final depois = _depoisDeRepetir;
    esquecerORever();
    depois == null ? mostrar(animar: false) : depois();
  }

  /// Sai do rever sem mexer na tela, que vai mudar.
  void esquecerORever() {
    _revistos = null;
    _depoisDeRepetir = null;
  }
}
