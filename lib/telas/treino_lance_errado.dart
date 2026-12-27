import 'package:dartchess/dartchess.dart' show Move;
import 'package:flutter/foundation.dart';

import '../dominio/consulta_da_base.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/plano.dart';
import '../dominio/rodada_do_treino.dart';
import 'treino_ajuda.dart';
import 'treino_mensagem.dart';
import 'treino_rever.dart';

/// O lance fora do repertório, do [ControleDoTreino] (T22): a peça vai até a
/// casa com o ✗, espera e volta, e a pessoa pode marcá-lo para o fim. A pergunta
/// continua aberta: a fase não muda, só o tabuleiro não aceita lance enquanto
/// ela está fora.
mixin LanceErradoNoTreino on ChangeNotifier, ReverALinha, AjudaNoTreino {
  RodadaDoTreino get rodada;

  LanceDaMontagem? _fora;

  /// O lance errado que está no tabuleiro; nulo com a peça no lugar dela.
  LanceDaMontagem? get fora => _fora;

  /// [arrastada]: a peça já está na casa.
  void errar(LanceDaMontagem jogado, {required bool arrastada}) {
    marca = (casa: Move.parse(jogado.uci)!.to, certo: false);
    mensagem = NaoEstaNoRepertorio(
      lanceNumerado(sessao.linha.lances.length, jogado.san),
      // Um passo de plano não se mede pela avaliação.
      avaliado: sessao.linha.naEspera ? null : jogado,
    );
    _fora = jogado;
    final chegada = arrastada ? Duration.zero : animacao;
    esperar(chegada + velocidade.esperaDoErro, () => _devolver(animar: true));
    mostrar();
  }

  /// Antes de outra ação: a peça volta na hora.
  @override
  void recolherAPeca() {
    if (_fora == null) return;
    pararEspera();
    _devolver(animar: false);
  }

  void _devolver({required bool animar}) {
    _fora = null;
    marca = null;
    mostrar(animar: animar);
  }

  /// O lance do aviso na tela, que o Stockfish avalia; nulo sem aviso e num
  /// passo de plano.
  LanceDaMontagem? get _doAviso => switch (mensagem) {
    NaoEstaNoRepertorio(:final avaliado) => avaliado,
    _ => null,
  };

  bool get marcado => _doAviso != null && rodada.marcaAberta == _doAviso;

  /// "Rever no fim".
  void marcarOuDesmarcar() {
    final lance = _doAviso;
    if (lance == null || revendo) return;
    rodada.marcarOuDesmarcar(lance);
    notifyListeners();
  }
}
