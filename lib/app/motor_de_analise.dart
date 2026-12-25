import 'dart:async';

import 'package:flutter/widgets.dart';

import '../dominio/diagnostico.dart';
import '../dominio/erro_do_motor.dart';
import '../dominio/posicao_no_motor.dart';
import '../dominio/saida_do_motor.dart';
import 'relatar_erro.dart';

/// Um resultado de [MotorDeAnalise.analisar], sempre com a posição pedida.
class ResultadoDoMotor {
  const ResultadoDoMotor({
    required this.chave,
    required this.linhas,
    required this.terminou,
  });

  final String chave;

  /// Um bloco completo (LeitorDeBlocos), da melhor para a pior.
  final List<LinhaDoMotor> linhas;

  /// O cálculo acabou: é o último resultado.
  final bool terminou;
}

/// O Stockfish para as telas (E01). Um só para o app inteiro: no app, o
/// [ServicoDoMotor] criado no main.dart; nos testes, um falso.
abstract interface class MotorDeAnalise {
  /// Analisa a posição de [chave] (chaveDaPosicao, nunca o FEN colado) por
  /// [tempo], com os [linhas] melhores lances. Começa ao escutar a Stream, que
  /// acaba com o resultado final ou com um [ErroDoMotor]; cancelar a
  /// assinatura para o motor. Quem pede por último tira o anterior, que volta
  /// do começo se ainda escutar quando o último acabar ou cancelar.
  Stream<ResultadoDoMotor> analisar(
    String chave, {
    required int linhas,
    required Duration tempo,
  });

  /// Fecha o motor e acaba com os pedidos. Um pedido novo o abre de novo,
  /// depois de ele fechar.
  Future<void> desligar();
}

/// Um Stockfish aberto, que recebe comandos.
abstract interface class ProcessoDoMotor {
  /// Lança se o motor não recebe mais comandos.
  void escrever(String comando);
  Future<void> fechar();
}

/// Abre um Stockfish, pronto para comandos: [aoLer] recebe cada linha que ele
/// escreve, e [aoMorrer] diz que ele acabou ou falhou sozinho.
typedef AbrirProcesso = Future<ProcessoDoMotor> Function({
  required void Function(String linha) aoLer,
  required VoidCallback aoMorrer,
});

/// Quanto se espera pelo fim de uma busca depois do "stop" ou do tempo dela.
const prazoDoMotor = Duration(seconds: 5);

/// O motor real: abre, usa e fecha um processo por vez, num laço só
/// ([_trabalhar]). A busca nova só começa depois do "bestmove" da anterior, e
/// por isso as saídas delas nunca se misturam. Quem cria chama [fechar].
class ServicoDoMotor implements MotorDeAnalise {
  ServicoDoMotor({required AbrirProcesso abrir}) : _abrirProcesso = abrir {
    _ciclo = AppLifecycleListener(
      onHide: () => _mudarVisivel(false),
      onShow: () => _mudarVisivel(true),
    );
    _visivel = switch (WidgetsBinding.instance.lifecycleState) {
      AppLifecycleState.hidden ||
      AppLifecycleState.paused ||
      AppLifecycleState.detached => false,
      _ => true,
    };
  }

  final AbrirProcesso _abrirProcesso;
  late final AppLifecycleListener _ciclo;
  late bool _visivel;

  /// Quantas vezes o app foi para o segundo plano.
  int _saidas = 0;

  /// Quem escuta, do mais antigo ao mais novo: só o último analisa.
  final List<_Pedido> _pedidos = [];
  _Aberto? _aberto;
  bool _trabalhando = false;

  /// Quem espera o motor fechar ([desligar]); nulo: nada a fechar.
  Completer<void>? _desligando;

  /// Completa quando algo muda (pedido, desligar, segundo plano).
  Completer<void> _mudanca = Completer<void>();

  @override
  Stream<ResultadoDoMotor> analisar(
    String chave, {
    required int linhas,
    required Duration tempo,
  }) {
    late final _Pedido pedido;
    pedido = _Pedido(
      chave: chave,
      linhas: linhas,
      tempo: tempo,
      saida: StreamController<ResultadoDoMotor>(
        onListen: () {
          _pedidos.add(pedido);
          _avisar();
        },
        onCancel: () {
          _pedidos.remove(pedido);
          _avisar();
        },
      ),
    );
    return pedido.saida.stream;
  }

  @override
  Future<void> desligar() {
    for (final pedido in [..._pedidos]) {
      _encerrar(pedido);
    }
    final fim = _desligando ??= Completer<void>();
    _avisar();
    return fim.future;
  }

  /// Fecha o motor de vez (fim do teste ou do cenário).
  Future<void> fechar() async {
    _ciclo.dispose();
    await desligar();
  }

  void _mudarVisivel(bool visivel) {
    if (visivel == _visivel) return;
    _visivel = visivel;
    if (!visivel) _saidas++;
    _avisar();
  }

  void _avisar() {
    _mudanca.complete();
    _mudanca = Completer<void>();
    if (!_trabalhando) unawaited(_trabalhar());
  }

  void _encerrar(_Pedido pedido) {
    _pedidos.remove(pedido);
    unawaited(pedido.saida.close());
  }

  Future<void> _trabalhar() async {
    _trabalhando = true;
    while (true) {
      if (_desligando case final fim?) {
        await _fecharOAberto();
        _desligando = null;
        fim.complete();
        continue;
      }
      final pedido = _pedidos.lastOrNull;
      if (pedido == null) break;
      try {
        // Morreu parado: fecha o que sobrou dele antes de abrir outro.
        if (_aberto?.morreu ?? false) await _fecharOAberto();
        final aberto = _aberto ?? await _abrir();
        // Enquanto abria, o pedido pode ter mudado.
        if (aberto == null || !identical(_pedidos.lastOrNull, pedido)) continue;
        await _buscar(aberto, pedido);
      } on ErroDoMotor catch (erro, pilha) {
        _falhar(erro, pilha);
        // O próximo pedido abre outro.
        await _fecharOAberto();
      }
    }
    // Sem nenhum await depois da última conferência: nada fica para trás.
    _trabalhando = false;
  }

  /// O erro vai a quem espera, que o mostra e o relata; se ninguém espera, ao
  /// Diagnóstico daqui.
  void _falhar(ErroDoMotor erro, StackTrace pilha) {
    final pedido = _pedidos.lastOrNull;
    if (pedido == null) {
      return relatarErro(erro, pilha, AcaoDoApp.analisarPosicao);
    }
    pedido.saida.addError(erro, pilha);
    _encerrar(pedido);
  }

  Future<void> _fecharOAberto() async {
    final aberto = _aberto;
    _aberto = null;
    if (aberto == null) return;
    try {
      await aberto.processo.fechar();
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.analisarPosicao);
    }
  }

  /// Abre um motor. O prazo da abertura é do pacote e corre também com o app
  /// congelado: se ela falha e o app passou pelo segundo plano, tenta de novo
  /// na volta, sem falha nenhuma. Nulo se ninguém mais o quer.
  Future<_Aberto?> _abrir() async {
    while (true) {
      final saidas = _saidas;
      final estavaVisivel = _visivel;
      final aberto = _Aberto();
      try {
        aberto.processo = await _abrirProcesso(
          aoLer: (linha) => aberto.aoLer?.call(linha),
          aoMorrer: () => _aoMorrer(aberto),
        );
        _aberto = aberto;
        if (aberto.morreu) throw const ErroDoMotor.morreu();
        _escrever(aberto, 'setoption name Threads value 2');
        _escrever(aberto, 'setoption name Hash value 16');
        return aberto;
      } catch (erro, pilha) {
        await _fecharOAberto();
        if (estavaVisivel && _visivel && saidas == _saidas) {
          Error.throwWithStackTrace(
            erro is ErroDoMotor ? erro : ErroDoMotor.naoAbriu(erro.runtimeType),
            pilha,
          );
        }
        while (!_visivel && _desligando == null) {
          await _mudanca.future;
        }
        if (_desligando != null || _pedidos.isEmpty) return null;
      }
    }
  }

  void _aoMorrer(_Aberto aberto) {
    if (aberto.morreu) return;
    aberto.morreu = true;
    if (aberto.aoFalhar case final falhar?) {
      return falhar(const ErroDoMotor.morreu());
    }
    // Ainda abrindo: quem abre confere.
    if (!identical(aberto, _aberto)) return;
    // Parado: ninguém espera por ele, e o próximo pedido abre outro.
    relatarErro(
      const ErroDoMotor.morreu(),
      StackTrace.current,
      AcaoDoApp.analisarPosicao,
    );
  }

  void _escrever(_Aberto aberto, String comando) {
    try {
      aberto.processo.escrever(comando);
    } catch (erro, pilha) {
      Error.throwWithStackTrace(
        ErroDoMotor.naoRecebeu(erro.runtimeType),
        pilha,
      );
    }
  }

  /// Uma busca, do "go" ao "bestmove". Se [pedido] deixa de ser o último da
  /// pilha, manda "stop" e espera o "bestmove" do mesmo jeito; ao desligar,
  /// sai na hora (o motor vai fechar).
  Future<void> _buscar(_Aberto aberto, _Pedido pedido) async {
    final (:situacao, :vez, :lancesLegais) = posicaoNoMotor(pedido.chave);
    if (situacao != SituacaoNoMotor.analisa) {
      throw const ErroDoMotor.posicaoRecusada();
    }
    final leitor = LeitorDeBlocos(
      vez: vez,
      quantas: pedido.linhas < lancesLegais ? pedido.linhas : lancesLegais,
    );
    final fim = Completer<void>();
    List<LinhaDoMotor>? ultimo;
    var parando = false;
    bool vale() => !parando && identical(_pedidos.lastOrNull, pedido);
    void falhar(ErroDoMotor erro) {
      if (!fim.isCompleted) fim.completeError(erro, StackTrace.current);
    }

    aberto
      ..aoFalhar = falhar
      ..aoLer = (linha) {
        if (fim.isCompleted) return;
        if (ehFimDaBusca(linha)) return fim.complete();
        final bloco = leitor.ler(linha);
        if (bloco == null || !vale()) return;
        ultimo = bloco;
        pedido.mandar(bloco, terminou: false);
      };
    Timer? prazo;
    // Em segundo plano o Android pode congelar o app: o prazo só corre com ele
    // na tela, e recomeça inteiro na volta.
    void contar(Duration quanto) {
      prazo?.cancel();
      prazo = !_visivel
          ? null
          : Timer(quanto, () => falhar(const ErroDoMotor.naoRespondeu()));
    }

    try {
      if (aberto.linhas != pedido.linhas) {
        _escrever(aberto, 'setoption name MultiPV value ${pedido.linhas}');
        aberto.linhas = pedido.linhas;
      }
      _escrever(aberto, comandoDaPosicao(pedido.chave));
      _escrever(aberto, 'go movetime ${pedido.tempo.inMilliseconds}');
      contar(pedido.tempo + prazoDoMotor);
      var visivel = _visivel;
      while (!fim.isCompleted) {
        await Future.any([fim.future, _mudanca.future]);
        if (fim.isCompleted) break;
        if (_desligando != null) return;
        if (!parando && !vale()) {
          parando = true;
          _escrever(aberto, 'stop');
          contar(prazoDoMotor);
        } else if (visivel != _visivel) {
          contar(parando ? prazoDoMotor : pedido.tempo + prazoDoMotor);
        }
        visivel = _visivel;
      }
      await fim.future;
    } finally {
      prazo?.cancel();
      aberto
        ..aoFalhar = null
        ..aoLer = null;
    }
    if (!vale()) return;
    final linhas = ultimo ?? leitor.noFim() ?? const [];
    if (linhas.isEmpty) throw const ErroDoMotor.semLinhas();
    pedido.mandar(linhas, terminou: true);
    _encerrar(pedido);
  }
}

class _Pedido {
  _Pedido({
    required this.chave,
    required this.linhas,
    required this.tempo,
    required this.saida,
  });

  final String chave;
  final int linhas;
  final Duration tempo;
  final StreamController<ResultadoDoMotor> saida;

  void mandar(List<LinhaDoMotor> bloco, {required bool terminou}) => saida.add(
    ResultadoDoMotor(chave: chave, linhas: bloco, terminou: terminou),
  );
}

class _Aberto {
  late final ProcessoDoMotor processo;

  /// O MultiPV em vigor.
  int? linhas;
  bool morreu = false;

  /// De quem busca; nulos sem busca.
  void Function(String linha)? aoLer;
  void Function(ErroDoMotor erro)? aoFalhar;
}
