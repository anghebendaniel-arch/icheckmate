import 'dart:async';

import 'package:flutter/widgets.dart';

import '../dominio/analise_guardada.dart';
import '../dominio/diagnostico.dart';
import '../dominio/erro_do_motor.dart';
import '../dominio/posicao_no_motor.dart';
import '../dominio/regua_da_perda.dart';
import '../dominio/saida_do_motor.dart';
import 'conversa_com_o_motor.dart';
import 'relatar_erro.dart';

export 'conversa_com_o_motor.dart' show AbrirProcesso, ProcessoDoMotor;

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

/// Uma partida avaliada inteira, e o tempo que o motor levou nela, sem as
/// esperas.
typedef PartidaAvaliada = ({List<PosicaoVista> posicoes, Duration gasto});

/// O pedido de uma partida ([MotorDeAnalise.avaliarPartida]).
class PedidoDePartida {
  PedidoDePartida(this.chaves, {required this._aoCancelar});

  /// As posições, da inicial à última.
  final List<String> chaves;
  final void Function(PedidoDePartida) _aoCancelar;
  final _saida = Completer<PartidaAvaliada?>();

  /// Nula se foi cancelado; acaba com um [ErroDoMotor] se o motor falhou.
  Future<PartidaAvaliada?> get avaliada => _saida.future;
  bool get acabou => _saida.isCompleted;

  void entregar(PartidaAvaliada avaliada) => _saida.complete(avaliada);
  void falhar(Object erro, StackTrace pilha) =>
      _saida.completeError(erro, pilha);

  void cancelar() {
    if (acabou) return;
    _saida.complete(null);
    _aoCancelar(this);
  }
}

/// O Stockfish para as telas (E01) e para a análise das partidas (C02b2). Um só
/// para o app inteiro: no app, o [ServicoDoMotor] criado no main.dart; nos
/// testes, um falso.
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

  /// Avalia as posições de uma partida, em ordem, com a mesma conversa da tabela
  /// por rating (ferramentas/niveis/). Espera a vez: qualquer pedido de tela
  /// passa na frente, e ela só volta depois de [folgaDasTelas] sem nenhum;
  /// interrompida, a partida recomeça do início. Em segundo plano, para. Uma por
  /// vez: a nova cancela a anterior. Partida com posição que o motor não aceita
  /// acaba com [ErroDoMotor.posicaoRecusada], sem chegar a ele.
  PedidoDePartida avaliarPartida(List<String> chaves);

  /// Acaba com os pedidos das telas e fecha o motor. Com uma partida em curso
  /// ([avaliarPartida]), também na espera da vez, ele segue aberto, e o Future
  /// termina na hora. Um pedido novo o abre de novo, depois de ele fechar.
  Future<void> desligar();

  /// Fecha o motor, se ninguém pede nada.
  Future<void> desligarSemUso();
}

/// Quanto tempo sem pedido de tela até a análise das partidas voltar: a
/// conferência, a montagem e o treino pedem buscas curtas em série.
const folgaDasTelas = Duration(seconds: 1);

/// O motor real: abre, usa e fecha um processo por vez, num laço só
/// ([_trabalhar]). A busca nova só começa depois do "bestmove" da anterior, e
/// por isso as saídas delas nunca se misturam. Quem cria chama [fechar].
class ServicoDoMotor implements MotorDeAnalise, SituacaoDaConversa {
  ServicoDoMotor({required AbrirProcesso abrir}) : _abrirProcesso = abrir {
    _ciclo = AppLifecycleListener(
      onHide: () => _mudarVisivel(false),
      onShow: () => _mudarVisivel(true),
    );
    visivel = switch (WidgetsBinding.instance.lifecycleState) {
      AppLifecycleState.hidden ||
      AppLifecycleState.paused ||
      AppLifecycleState.detached => false,
      _ => true,
    };
  }

  final AbrirProcesso _abrirProcesso;
  late final AppLifecycleListener _ciclo;

  @override
  late bool visivel;

  /// Quantas vezes o app foi para o segundo plano.
  int _saidas = 0;

  /// As telas que escutam, da mais antiga à mais nova: só a última analisa.
  final List<_Pedido> _pedidos = [];

  /// A partida em curso ou à espera da vez.
  PedidoDePartida? _partida;

  /// A espera depois do último pedido de tela; nula quando já passou.
  Timer? _folga;
  bool get _vezDaPartida => _pedidos.isEmpty && _folga == null && visivel;

  MotorAberto? _aberto;
  bool _trabalhando = false;

  /// Quem espera o motor fechar; nulo: nada a fechar.
  Completer<void>? _fechando;
  @override
  bool get desligando => _fechando != null;

  Completer<void> _mudanca = Completer<void>();
  @override
  Future<void> get mudou => _mudanca.future;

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
          _tirar(pedido);
          _avisar();
        },
      ),
    );
    return pedido.saida.stream;
  }

  @override
  PedidoDePartida avaliarPartida(List<String> chaves) {
    _partida?.cancelar();
    final partida = PedidoDePartida(
      chaves,
      aoCancelar: (partida) {
        if (identical(_partida, partida)) _partida = null;
        _avisar();
      },
    );
    if (chaves.any(
      (c) => posicaoNoMotor(c).situacao == SituacaoNoMotor.naoAceita,
    )) {
      partida.falhar(const ErroDoMotor.posicaoRecusada(), StackTrace.current);
      return partida;
    }
    _partida = partida;
    _avisar();
    return partida;
  }

  @override
  Future<void> desligar() {
    for (final pedido in [..._pedidos]) {
      _encerrar(pedido);
    }
    if (_partida != null) {
      _avisar();
      return Future.value();
    }
    _folga?.cancel();
    _folga = null;
    final fim = _fechando ??= Completer<void>();
    _avisar();
    return fim.future;
  }

  @override
  Future<void> desligarSemUso() =>
      _pedidos.isEmpty && _partida == null ? desligar() : Future.value();

  /// Fecha o motor de vez (fim do teste ou do cenário).
  Future<void> fechar() async {
    _ciclo.dispose();
    _partida?.cancelar();
    await desligar();
  }

  void _mudarVisivel(bool novo) {
    if (novo == visivel) return;
    visivel = novo;
    if (!novo) _saidas++;
    _avisar();
  }

  void _avisar() {
    _mudanca.complete();
    _mudanca = Completer<void>();
    if (!_trabalhando) unawaited(_trabalhar());
  }

  /// O último pedido de tela a sair começa a folga.
  void _tirar(_Pedido pedido) {
    if (!_pedidos.remove(pedido) || _pedidos.isNotEmpty) return;
    _folga?.cancel();
    _folga = Timer(folgaDasTelas, () {
      _folga = null;
      if (_partida != null) _avisar();
    });
  }

  void _encerrar(_Pedido pedido) {
    _tirar(pedido);
    unawaited(pedido.saida.close());
  }

  Future<void> _trabalhar() async {
    _trabalhando = true;
    while (true) {
      if (_fechando case final fim?) {
        await _fecharOAberto();
        _fechando = null;
        fim.complete();
        continue;
      }
      final pedido = _pedidos.lastOrNull;
      final partida = _vezDaPartida ? _partida : null;
      if (pedido == null && partida == null) break;
      try {
        // Morreu parado: fecha o que sobrou dele antes de abrir outro.
        if (_aberto?.morreu ?? false) await _fecharOAberto();
        final aberto = _aberto ?? await _abrir();
        // Enquanto abria, o pedido pode ter mudado.
        if (aberto == null) continue;
        if (pedido != null) {
          if (identical(_pedidos.lastOrNull, pedido)) {
            await _buscar(aberto, pedido);
          }
        } else if (_valeAPartida(partida!)) {
          await _avaliar(aberto, partida);
        }
      } on ErroDoMotor catch (erro, pilha) {
        _falhar(erro, pilha, partida: pedido == null ? partida : null);
        // O próximo pedido abre outro.
        await _fecharOAberto();
      }
    }
    // Sem nenhum await depois da última conferência: nada fica para trás.
    _trabalhando = false;
  }

  bool _valeAPartida(PedidoDePartida partida) =>
      identical(_partida, partida) && _vezDaPartida;

  /// O erro vai a quem espera, que o mostra e o relata; se ninguém espera, ao
  /// Diagnóstico daqui. Na vez da [partida], é dela; na de uma tela, a partida
  /// não cai: volta com o processo novo.
  void _falhar(
    ErroDoMotor erro,
    StackTrace pilha, {
    required PedidoDePartida? partida,
  }) {
    if (partida != null && !partida.acabou) {
      _partida = null;
      return partida.falhar(erro, pilha);
    }
    final pedido = partida == null ? _pedidos.lastOrNull : null;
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
  Future<MotorAberto?> _abrir() async {
    while (true) {
      final saidas = _saidas;
      final estavaVisivel = visivel;
      final aberto = MotorAberto();
      try {
        aberto.processo = await _abrirProcesso(
          aoLer: aberto.ler,
          aoMorrer: () => _aoMorrer(aberto),
        );
        _aberto = aberto;
        if (aberto.morreu) throw const ErroDoMotor.morreu();
        return aberto;
      } catch (erro, pilha) {
        await _fecharOAberto();
        if (estavaVisivel && visivel && saidas == _saidas) {
          Error.throwWithStackTrace(
            erro is ErroDoMotor ? erro : ErroDoMotor.naoAbriu(erro.runtimeType),
            pilha,
          );
        }
        while (!visivel && !desligando) {
          await mudou;
        }
        final ninguem =
            _pedidos.isEmpty && (_partida == null || !_vezDaPartida);
        if (desligando || ninguem) return null;
      }
    }
  }

  void _aoMorrer(MotorAberto aberto) {
    // Ainda abrindo ([_abrir] confere) ou com alguém à espera, que recebe o
    // erro. Parado: ninguém espera por ele, e o próximo pedido abre outro.
    if (aberto.morreu || aberto.morrer() || !identical(aberto, _aberto)) return;
    relatarErro(
      const ErroDoMotor.morreu(),
      StackTrace.current,
      AcaoDoApp.analisarPosicao,
    );
  }

  /// Uma busca de tela, do "go" ao "bestmove".
  Future<void> _buscar(MotorAberto aberto, _Pedido pedido) async {
    final (:situacao, :vez, :lancesLegais) = posicaoNoMotor(pedido.chave);
    if (situacao != SituacaoNoMotor.analisa) {
      throw const ErroDoMotor.posicaoRecusada();
    }
    final leitor = LeitorDeBlocos(
      vez: vez,
      quantas: pedido.linhas < lancesLegais ? pedido.linhas : lancesLegais,
    );
    List<LinhaDoMotor>? ultimo;
    aberto.porOpcoes(threads: 2, linhas: pedido.linhas);
    final serve = await aberto.pedir(
      PedidoAoMotor(
        comandos: [
          comandoDaPosicao(pedido.chave),
          'go movetime ${pedido.tempo.inMilliseconds}',
        ],
        acabou: ehFimDaBusca,
        prazo: pedido.tempo + prazoDoMotor,
        aoLer: (linha) {
          final bloco = leitor.ler(linha);
          if (bloco == null) return;
          ultimo = bloco;
          pedido.mandar(bloco, terminou: false);
        },
      ),
      vale: () => identical(_pedidos.lastOrNull, pedido),
      situacao: this,
    );
    if (!serve) return;
    final linhas = ultimo ?? leitor.noFim() ?? const [];
    if (linhas.isEmpty) throw const ErroDoMotor.semLinhas();
    pedido.mandar(linhas, terminou: true);
    _encerrar(pedido);
  }

  /// Uma partida inteira, com a conversa de ferramentas/niveis/motor_uci.dart:
  /// os números têm de ser os da tabela. Interrompida, volta do começo, e nada
  /// dela vale.
  Future<void> _avaliar(MotorAberto aberto, PedidoDePartida partida) async {
    final gasto = Stopwatch()..start();
    Future<bool> pedir(PedidoAoMotor pedido) => aberto.pedir(
      pedido,
      vale: () => _valeAPartida(partida),
      situacao: this,
    );
    aberto.porOpcoes(threads: 1, linhas: 1);
    if (!await pedir(
      PedidoAoMotor(
        comandos: const ['ucinewgame', 'isready'],
        acabou: (linha) => linha == 'readyok',
        prazo: prazoDaPosicao,
        comStop: false,
      ),
    )) {
      return;
    }
    final posicoes = <PosicaoVista>[];
    for (final chave in partida.chaves) {
      final (:situacao, :vez, lancesLegais: _) = posicaoNoMotor(chave);
      if (avaliacaoDoFim(situacao, vez) case final avaliacao?) {
        posicoes.add((avaliacao: avaliacao, linha: const []));
        continue;
      }
      final leitor = LeitorDeBlocos(vez: vez, quantas: 1);
      LinhaDoMotor? ultima;
      if (!await pedir(
        PedidoAoMotor(
          comandos: [comandoDaPosicao(chave), 'go nodes $nosPorPosicao'],
          acabou: ehFimDaBusca,
          prazo: prazoDaPosicao,
          aoLer: (linha) => ultima = leitor.ler(linha)?.first ?? ultima,
        ),
      )) {
        return;
      }
      final linha = ultima;
      if (linha == null) throw const ErroDoMotor.semLinhas();
      posicoes.add((
        avaliacao: linha.avaliacao,
        linha: linha.lances.take(lancesDaLinhaGuardada).toList(),
      ));
    }
    _partida = null;
    partida.entregar((posicoes: posicoes, gasto: gasto.elapsed));
  }
}

/// Quanto esperar por uma posição da análise das partidas: 30.000 nós levam
/// menos de meio segundo, e um celular quente ou ocupado demora mais.
const prazoDaPosicao = Duration(seconds: 20);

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
