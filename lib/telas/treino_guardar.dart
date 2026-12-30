import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/diagnostico.dart';
import '../dominio/gravador_do_treino.dart';
import '../dominio/repertorio.dart';
import '../dominio/revisao_do_dia.dart';
import '../dominio/rodada_do_treino.dart';
import '../dominio/situacao_dos_lances.dart';
import '../dominio/tipo_de_treino.dart';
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
    required this.lerSituacao,
    required this.lerProxima,
    required this.abrirProxima,
  });

  /// O relógio da gravação.
  final DateTime Function() agora;

  /// Quem guarda as respostas de uma rodada.
  final GravadorDoTreino Function(RodadaDoTreino) comecar;

  /// Os dias seguidos e o gráfico do fim.
  final Future<HistoricoDoFim> Function() lerHistorico;

  /// Abre um treino do gráfico por cima e termina na volta.
  final Future<void> Function(TreinoGuardado) abrirAntigo;

  /// Quando volta cada lance do repertório, para o fim da revisão (T07).
  final Future<SituacaoDosLances> Function() lerSituacao;

  /// O próximo repertório com lances na revisão de hoje; nulo se não há.
  final Future<ParaRevisar?> Function() lerProxima;

  /// Põe a revisão de outro repertório no lugar desta tela. Falso se nada
  /// abriu: ele ficou sem lances a pedir, ou a pessoa já saiu daqui.
  final Future<bool> Function(Repertorio) abrirProxima;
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

  /// Só nos fins da revisão e do que saiu dela (T07); nulos como o [historico].
  SituacaoDosLances? situacao;
  ParaRevisar? proxima;
  bool naoGuardado = false;

  /// Muda a cada treino que acaba: a leitura de um fim anterior não vale.
  int _fimLido = 0;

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

  /// O treino acabou, antes da parada (R14b): mais uma tentativa de gravar o que
  /// falta e, depois, os dias e o gráfico.
  Future<void> lerHistorico() async {
    final este = ++_fimLido;
    historico = null;
    situacao = null;
    proxima = null;
    naoGuardado = false;
    final gravador = this.gravador;
    await _esperarGravacao(gravador.gravarOQueFalta());
    if (!mounted || este != _fimLido) return;
    setState(() => naoGuardado = gravador.faltaGravar);
    await relerHistorico();
  }

  /// Também na volta de um treino do gráfico, que pode ter levado a um novo; a
  /// gravação dele pode ter levado junto o que faltava deste (T16b).
  /// Tudo aparece de uma vez, e a falha de uma leitura não derruba as outras.
  Future<void> relerHistorico() async {
    final este = _fimLido;
    final rodada = controle.rodada;
    final (historico, situacao, proxima) = await (
      _ler(widget.treinos.lerHistorico),
      _ler(
        rodada.tipo == TipoDeTreino.revisaoDoDia
            ? widget.treinos.lerSituacao
            : null,
      ),
      _ler(rodada.saiuDaRevisao ? widget.treinos.lerProxima : null),
    ).wait;
    if (!mounted || este != _fimLido) return;
    setState(() {
      // Relido com falha, o gráfico que já estava na tela fica.
      this.historico = historico ?? this.historico;
      this.situacao = situacao;
      this.proxima = proxima;
      naoGuardado = gravador.faltaGravar;
    });
  }

  /// Nulo sem o que [ler], ou com falha.
  Future<T?> _ler<T extends Object>(Future<T?> Function()? ler) async {
    try {
      return await ler?.call();
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirTreinos);
      return null;
    }
  }
}
