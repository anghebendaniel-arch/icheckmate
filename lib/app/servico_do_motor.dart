import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../dominio/analise_guardada.dart';
import '../dominio/diagnostico.dart';
import '../dominio/erro_do_motor.dart';
import '../dominio/posicao_no_motor.dart';
import '../dominio/regua_da_perda.dart';
import '../dominio/saida_do_motor.dart';
import 'conversa_com_o_motor.dart';
import 'motor_de_analise.dart';
import 'relatar_erro.dart';

/// Quanto tempo sem pedido de tela até a análise das partidas voltar: a
/// conferência, a montagem e o treino pedem buscas curtas em série.
const folgaDasTelas = Duration(seconds: 1);

/// Quanto o processo espera aberto pelo próximo pedido (TEC-10). O app fora da
/// tela sem o serviço da análise não espera nada.
const prazoSemPedido = Duration(minutes: 1);

/// O motor real: abre, usa e fecha um processo por vez, num laço só
/// ([_trabalhar]). A busca nova só começa depois do "bestmove" da anterior, e
/// por isso as saídas delas nunca se misturam. Quem cria chama [fechar].
class ServicoDoMotor implements MotorDeAnalise, SituacaoDaConversa {
  ServicoDoMotor({
    required AbrirProcesso abrir,
    this._semPedido = prazoSemPedido,
  }) : _abrirProcesso = abrir {
    _ciclo = AppLifecycleListener(
      onHide: () => _mudarAcordado(() => _naTela = false),
      onShow: () => _mudarAcordado(() => _naTela = true),
    );
    _naTela = switch (WidgetsBinding.instance.lifecycleState) {
      AppLifecycleState.hidden ||
      AppLifecycleState.paused ||
      AppLifecycleState.detached => false,
      _ => true,
    };
  }

  final AbrirProcesso _abrirProcesso;
  final Duration _semPedido;
  late final AppLifecycleListener _ciclo;

  late bool _naTela;
  bool _segundoPlano = false;

  @override
  bool get acordado => _naTela || _segundoPlano;

  @override
  set segundoPlano(bool permitido) =>
      _mudarAcordado(() => _segundoPlano = permitido);

  /// Quantas vezes o app deixou de estar [acordado].
  int _cochilos = 0;

  /// As telas que escutam, da mais antiga à mais nova: só a última analisa.
  final List<_Pedido> _pedidos = [];

  /// A partida em curso ou à espera da vez.
  PedidoDePartida? _partida;

  /// A espera depois do último pedido de tela; nula quando já passou.
  Timer? _folga;
  bool get _vezDaPartida => _pedidos.isEmpty && _folga == null && acordado;

  MotorAberto? _aberto;

  /// O que não saiu ao fechar (TEC-10).
  ProcessoDoMotor? _preso;
  UsoDoMotor? _uso;

  /// Fecha o processo que ninguém usa; nulo com alguém pedindo ou sem processo.
  Timer? _fim;
  bool get _semNinguem => _pedidos.isEmpty && _partida == null;

  @override
  ValueListenable<EstadoDoMotor> get estado => _estado;
  final _estado = ValueNotifier<EstadoDoMotor>(motorFechado);

  void _mostrar() => _estado.value = (
    processo: switch ((_preso, _aberto)) {
      (null, null) => ProcessoAgora.fechado,
      (null, _) => ProcessoAgora.aberto,
      _ => ProcessoAgora.naoFechou,
    },
    uso: _uso,
  );

  @override
  void relerSeSaiu() {
    if (_preso?.saiu ?? false) {
      _preso = null;
      _mostrar();
    }
  }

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
    required UsoDoMotor uso,
  }) {
    late final _Pedido pedido;
    pedido = _Pedido(
      chave: chave,
      linhas: linhas,
      tempo: tempo,
      uso: uso,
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
  Future<void> desligarSemUso() => _semNinguem ? desligar() : Future.value();

  /// Fecha o motor de vez (fim do teste ou do cenário).
  Future<void> fechar() async {
    _ciclo.dispose();
    _partida?.cancelar();
    await desligar();
  }

  void _mudarAcordado(void Function() mudar) {
    final antes = acordado;
    mudar();
    if (acordado == antes) return;
    if (antes) _cochilos++;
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
      if (pedido == null && partida == null) {
        // Fora da tela, sem o serviço e sem ninguém pedindo: não espera. As telas
        // só cancelam as buscas delas depois do onHide daqui.
        if (_aberto == null || !_semNinguem || acordado) break;
        await _fecharOAberto();
        continue;
      }
      _fim?.cancel();
      _fim = null;
      try {
        // Morreu parado: fecha o que sobrou dele antes de abrir outro.
        if (_aberto?.morreu ?? false) await _fecharOAberto();
        final aberto = _aberto ?? await _abrir();
        // Enquanto abria, o pedido pode ter mudado.
        if (aberto == null) continue;
        if (pedido != null) {
          if (identical(_pedidos.lastOrNull, pedido)) {
            await _contando(pedido.uso, () => _buscar(aberto, pedido));
          }
        } else if (_valeAPartida(partida!)) {
          await _contando(UsoDoMotor.analise, () => _avaliar(aberto, partida));
        }
      } on ErroDoMotor catch (erro, pilha) {
        _falhar(erro, pilha, partida: pedido == null ? partida : null);
        // O próximo pedido abre outro.
        await _fecharOAberto();
      }
    }
    // Sem nenhum await depois da última conferência: nada fica para trás.
    _trabalhando = false;
    if (_aberto == null || !_semNinguem) {
      _fim?.cancel();
      _fim = null;
    } else {
      _fim ??= Timer(_semPedido, () => unawaited(desligarSemUso()));
    }
  }

  /// Do pedido à resposta, também a de um "stop".
  Future<void> _contando(
    UsoDoMotor uso,
    Future<void> Function() calcular,
  ) async {
    _uso = uso;
    _mostrar();
    try {
      await calcular();
    } finally {
      _uso = null;
      _mostrar();
    }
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
    final processo = _aberto?.processo;
    _aberto = null;
    if (processo == null) return;
    try {
      await processo.fechar();
    } catch (erro, pilha) {
      if (!processo.saiu) _preso = processo;
      relatarErro(erro, pilha, AcaoDoApp.analisarPosicao);
    }
    // Até aqui, o [estado] segue "aberto".
    _mostrar();
  }

  /// Abre um motor. O prazo da abertura é do pacote e corre também com o app
  /// congelado: se ela falha e o app não ficou [acordado], tenta de novo
  /// na volta, sem falha nenhuma. Nulo se ninguém mais o quer.
  Future<MotorAberto?> _abrir() async {
    while (true) {
      final cochilos = _cochilos;
      final estavaAcordado = acordado;
      final aberto = MotorAberto();
      try {
        aberto.processo = await _abrirProcesso(
          aoLer: aberto.ler,
          aoMorrer: () => _aoMorrer(aberto),
        );
        _aberto = aberto;
        // Só abre outro se o de antes saiu.
        _preso = null;
        _mostrar();
        if (aberto.morreu) throw const ErroDoMotor.morreu();
        return aberto;
      } catch (erro, pilha) {
        await _fecharOAberto();
        if (estavaAcordado && acordado && cochilos == _cochilos) {
          Error.throwWithStackTrace(
            erro is ErroDoMotor ? erro : ErroDoMotor.naoAbriu(erro.runtimeType),
            pilha,
          );
        }
        while (!acordado && !desligando) {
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
    required this.uso,
    required this.saida,
  });

  final String chave;
  final int linhas;
  final Duration tempo;
  final UsoDoMotor uso;
  final StreamController<ResultadoDoMotor> saida;

  void mandar(List<LinhaDoMotor> bloco, {required bool terminou}) => saida.add(
    ResultadoDoMotor(chave: chave, linhas: bloco, terminou: terminou),
  );
}
