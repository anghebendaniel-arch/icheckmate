import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/diagnostico.dart';
import '../dominio/gravador_do_treino.dart';
import '../dominio/rodada_do_treino.dart';
import '../dominio/treino.dart';
import '../dominio/treino_antigo.dart';
import 'treino.dart';
import 'treino_controle.dart';

/// O que a tela do treino usa dos treinos guardados (T06, T17). Funções, para
/// a tela não conhecer o banco.
class TreinosDaTela {
  const TreinosDaTela({
    required this.agora,
    required this.comecar,
    required this.lerHistorico,
    required this.abrirAntigo,
  });

  /// O relógio da gravação.
  final DateTime Function() agora;

  /// Quem guarda as respostas de uma rodada.
  final GravadorDoTreino Function(RodadaDoTreino) comecar;

  /// Os dias seguidos e o gráfico do fim.
  final Future<HistoricoDoFim> Function() lerHistorico;

  /// Abre um treino do gráfico por cima e termina na volta.
  final Future<void> Function(TreinoGuardado) abrirAntigo;
}

/// A gravação das respostas (T06) e o que o fim mostra do banco (T17).
mixin GuardarOTreino on State<TelaDoTreino> {
  ControleDoTreino get controle;

  /// Cada rodada é um treino no banco: a volta a um treino em pausa ou a um
  /// fim anterior segue no dela.
  final _gravadores = <RodadaDoTreino, GravadorDoTreino>{};

  GravadorDoTreino get gravador =>
      _gravadores[controle.rodada] ??= widget.treinos.comecar(controle.rodada);

  /// O que o fim mostra do banco; nulo até chegar, ou se a leitura falhou.
  HistoricoDoFim? historico;
  bool naoGuardado = false;

  /// Muda a cada fim aberto: a leitura de um fim anterior não vale.
  int _fimAberto = 0;

  void gravar(LanceTreinado resposta) => unawaited(
    _esperarGravacao(
      gravador.responder(
        resposta,
        linhas: controle.sessao.totalDeLinhas,
        pedidos: controle.sessao.total,
      ),
    ),
  );

  /// Com falha, o treino segue, e a resposta espera a próxima gravação.
  Future<void> _esperarGravacao(Future<void> gravacao) async {
    try {
      await gravacao;
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.gravarTreino);
    }
  }

  /// O fim abriu: mais uma tentativa de gravar o que falta e, depois, os dias
  /// e o gráfico.
  Future<void> lerHistorico() async {
    final este = ++_fimAberto;
    historico = null;
    naoGuardado = false;
    final gravador = this.gravador;
    await _esperarGravacao(gravador.gravarOQueFalta());
    if (!mounted || este != _fimAberto) return;
    setState(() => naoGuardado = gravador.faltaGravar);
    await relerHistorico();
  }

  /// Também na volta de um treino do gráfico, que pode ter levado a um novo; a
  /// gravação dele pode ter levado junto o que faltava deste (T16b).
  Future<void> relerHistorico() async {
    final este = _fimAberto;
    try {
      final lido = await widget.treinos.lerHistorico();
      if (!mounted || este != _fimAberto) return;
      setState(() => historico = lido);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirTreinos);
    }
    if (!mounted || este != _fimAberto) return;
    setState(() => naoGuardado = gravador.faltaGravar);
  }
}
