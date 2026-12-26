import 'dart:async';

import 'package:dartchess/dartchess.dart' show Move;
import 'package:flutter/widgets.dart';

import '../app/conferencias.dart';
import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../app/relatar_erro.dart';
import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/lances_a_conferir.dart';
import '../dominio/lances_conferidos.dart';
import '../dominio/posicao_no_motor.dart';
import '../dominio/regua_da_perda.dart';
import '../dominio/repertorio.dart';
import '../dominio/saida_do_motor.dart';

/// O que segura uma conferência que a pessoa mandou calcular. Somam: na volta
/// do segundo plano com o estudo por cima, ela continua parada.
enum PausaDaConferencia { estudo, segundoPlano }

/// Por posição: primeiro a curta; os lances suspeitos, de novo com a longa.
const tempoCurto = Duration(milliseconds: 200);
const tempoLongo = Duration(seconds: 3);

/// O andamento da conferência de um repertório (E06): confere os lances um por
/// um, guarda o resultado e diz à tela o que mostrar. Não depende de estar à
/// vista: a tela de um lance cobre a da lista, e a conferência segue.
///
/// O motor é um só. Aqui se pede uma busca por vez; se outra tela pede por cima,
/// a pilha do [MotorDeAnalise] refaz esta depois. Só vale o resultado final: uma
/// busca que acaba sem ele (alguém desligou o motor) é refeita na hora, e uma
/// pausa a joga fora. Nenhum lance é gravado pela metade.
class ControleDaConferencia extends ChangeNotifier {
  ControleDaConferencia({
    required this.repertorio,
    required this.motor,
    required this.preferencias,
    required this.conferencias,
    required this.lerArvore,
    required this.agora,
  }) {
    _ciclo = AppLifecycleListener(
      onHide: () => pausar(PausaDaConferencia.segundoPlano),
      onShow: () => despausar(PausaDaConferencia.segundoPlano),
    );
  }

  /// Entre uma gravação e a próxima, enquanto calcula.
  static const _entreGravacoes = Duration(seconds: 5);

  final Repertorio repertorio;
  final MotorDeAnalise motor;
  final Preferencias preferencias;
  final Conferencias conferencias;
  final Future<ArvoreDoRepertorio> Function() lerArvore;
  final DateTime Function() agora;

  late final AppLifecycleListener _ciclo;
  ConferenciaGuardada? _guardada;

  /// A árvore de agora; nula até chegar, ou se não abriu ([semArvore]).
  ArvoreDoRepertorio? get arvore => _arvore;
  ArvoreDoRepertorio? _arvore;
  bool get semArvore => _semArvore;
  bool _semArvore = false;

  /// Nulo sem a [arvore].
  RetratoDaConferencia? get retrato => _retrato;
  RetratoDaConferencia? _retrato;
  DateTime? get terminouEm => _guardada?.lances.terminouEm;

  /// A pessoa mandou conferir e ainda não acabou, também numa pausa.
  bool get ligada => _ligada;
  bool _ligada = false;
  bool get falhou => _falhou;
  bool _falhou = false;

  final Set<PausaDaConferencia> _pausas = {};

  /// Saiu da tela: nada mais recomeça.
  bool _saiu = false;
  bool _descartado = false;

  /// Só o último cálculo começado vale; nulo, nenhum em curso.
  Object? _calculo;
  StreamSubscription<ResultadoDoMotor>? _busca;

  /// As buscas da posição de onde sai o lance de agora, pelo tempo: ela pode
  /// ter outros lances guardados, que vêm logo depois.
  String? _origem;
  final Map<Duration, LinhaDoMotor> _daOrigem = {};

  final Stopwatch _gasto = Stopwatch();
  int _conferidosNaRodada = 0;
  Duration get tempoQueResta => tempoQueFalta(
    faltam: _retrato?.faltam.length ?? 0,
    conferidos: _conferidosNaRodada,
    gasto: _gasto.elapsed,
  );

  /// Há resultado que o arquivo ainda não tem.
  bool _porGravar = false;
  DateTime? _gravadoEm;

  bool _acesa = false;

  Future<void> abrir() async {
    _guardada = await conferencias.abrir(repertorio.id);
    await relerArvore();
  }

  /// Na abertura e na volta do estudo. Se os lances que faltavam saíram do
  /// repertório, a conferência terminou agora. Sem a árvore, fica parada.
  Future<void> relerArvore() async {
    ArvoreDoRepertorio? lida;
    try {
      lida = await lerArvore();
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirRepertorio);
    }
    if (_descartado) return;
    _arvore = lida;
    _semArvore = lida == null;
    _retrato = lida == null
        ? null
        : RetratoDaConferencia(lida, repertorio.cor, _guardada!.lances);
    if (lida == null) _ligada = false;
    if (_retrato case final retrato? when retrato.faltam.isEmpty) {
      _falhou = false;
      if (retrato.total > 0 && (_ligada || terminouEm == null)) _terminar();
      _ligada = false;
    }
    _atualizar();
  }

  /// "Começar", "Continuar", "Conferir" e "Tentar de novo".
  void comecar() {
    if (_ligada || (_retrato?.faltam.isEmpty ?? true)) return;
    _ligada = true;
    _falhou = false;
    _conferidosNaRodada = 0;
    _gasto.reset();
    _gravadoEm = agora();
    _atualizar();
  }

  void parar() {
    if (!_ligada) return;
    _ligada = false;
    _atualizar();
    _gravar();
  }

  void pausar(PausaDaConferencia motivo) {
    if (!_pausas.add(motivo)) return;
    _atualizar();
    _gravar();
  }

  void despausar(PausaDaConferencia motivo) {
    if (_pausas.remove(motivo)) _atualizar();
  }

  void manter(ChaveDoLance lance) =>
      _mudarOMantido((lances) => lances.manter(lance));
  void desfazerManter(ChaveDoLance lance) =>
      _mudarOMantido((lances) => lances.desfazerManter(lance));

  void _mudarOMantido(void Function(LancesConferidos) mudar) {
    mudar(_guardada!.lances);
    _porGravar = true;
    _gravar();
    _refazerRetrato();
    _avisar();
  }

  /// No começo da volta (a seta, o botão ou o gesto do Android): para, guarda e
  /// desliga o motor, se ele não é das outras telas. Aqui, e não no [dispose],
  /// que só chega no fim da animação: a tela de baixo já pode ter pedido uma
  /// análise, e desligar acabaria com ela.
  void sair() {
    if (_saiu) return;
    _pararDeVez();
    if (!preferencias.motorLigado) unawaited(motor.desligar());
  }

  void _pararDeVez() {
    _saiu = true;
    _ligada = false;
    _atualizar();
    _gravar();
  }

  /// Calcula, ou para de calcular, conforme o que vale agora.
  void _atualizar() {
    final deve = _ligada && _pausas.isEmpty && !_saiu && _retrato != null;
    if (deve && _calculo == null) {
      _gasto.start();
      unawaited(_calcular(_calculo = Object()));
    } else if (!deve && _calculo != null) {
      _interromper();
    }
    _manterAcesa(_calculo != null);
    _avisar();
  }

  void _interromper() {
    _calculo = null;
    _gasto.stop();
    unawaited(_busca?.cancel());
    _busca = null;
  }

  Future<void> _calcular(Object este) async {
    try {
      while (identical(este, _calculo)) {
        final lance = _retrato!.faltam.firstOrNull;
        if (lance == null) {
          _terminar();
          return _atualizar();
        }
        final avaliado = await _avaliar(lance.chave);
        if (!identical(este, _calculo)) return;
        // O motor foi desligado no meio: este lance, de novo.
        if (avaliado == null) continue;
        _guardada!.lances.marcar(lance.chave, avaliado.perda);
        _porGravar = true;
        _conferidosNaRodada++;
        if (_faltaGravar()) _gravar();
        _refazerRetrato();
        _avisar();
      }
    } catch (erro, pilha) {
      if (!identical(este, _calculo)) return;
      relatarErro(erro, pilha, AcaoDoApp.analisarPosicao);
      _ligada = false;
      _falhou = true;
      _atualizar();
      _gravar();
    }
  }

  void _terminar() {
    _guardada!.lances.terminouEm = agora();
    _ligada = false;
    _porGravar = true;
    _gravar();
  }

  /// A perda de [lance], nula se ele não aparece na lista; tudo nulo se uma
  /// busca foi interrompida.
  Future<({PerdaDoLance? perda})?> _avaliar(ChaveDoLance lance) async {
    const semPerda = (perda: null);
    if (posicaoNoMotor(lance.origem).situacao != SituacaoNoMotor.analisa) {
      return semPerda;
    }
    final jogado = normalizarLance(
      posicaoDaChave(lance.origem),
      Move.parse(lance.uci)!,
    );
    if (jogado == null) return semPerda;
    final depois = posicaoNoMotor(jogado.chaveDeDestino).situacao;
    if (depois == SituacaoNoMotor.xequeMate ||
        depois == SituacaoNoMotor.naoAceita) {
      return semPerda;
    }
    for (final tempo in const [tempoCurto, tempoLongo]) {
      final antes = await _buscarAOrigem(lance.origem, tempo);
      if (antes == null) return null;
      if (_ehOLance(antes, lance)) return semPerda;
      final Avaliacao? avaliacao;
      if (depois == SituacaoNoMotor.empate) {
        avaliacao = const Avaliacao.centipeoes(0);
      } else {
        avaliacao = (await _buscar(jogado.chaveDeDestino, tempo))?.avaliacao;
      }
      if (avaliacao == null) return null;
      final perda = PerdaDoLance(
        antes: antes.avaliacao,
        depois: avaliacao,
        linha: antes.lances,
      );
      if (tempo == tempoLongo) return (perda: perda);
      if (perda.pontos(lance) < corteDaSuspeita) return semPerda;
    }
    return semPerda;
  }

  /// O melhor lance do motor é o da pessoa.
  bool _ehOLance(LinhaDoMotor linha, ChaveDoLance lance) {
    final melhor = Move.parse(linha.lances.first);
    return melhor != null &&
        normalizarLance(posicaoDaChave(lance.origem), melhor)?.uci == lance.uci;
  }

  Future<LinhaDoMotor?> _buscarAOrigem(String chave, Duration tempo) async {
    if (chave != _origem) {
      _origem = chave;
      _daOrigem.clear();
    }
    if (_daOrigem[tempo] case final linha?) return linha;
    final linha = await _buscar(chave, tempo);
    if (linha != null && chave == _origem) _daOrigem[tempo] = linha;
    return linha;
  }

  /// O resultado final; nulo se a busca acabou sem ele. Cancelada, não volta: o
  /// cálculo que a pediu já não vale.
  Future<LinhaDoMotor?> _buscar(String chave, Duration tempo) {
    final fim = Completer<LinhaDoMotor?>();
    _busca = motor
        .analisar(chave, linhas: 1, tempo: tempo)
        .listen(
          (resultado) {
            if (resultado.terminou && !fim.isCompleted) {
              fim.complete(resultado.linhas.first);
            }
          },
          onError: (Object erro, StackTrace pilha) {
            if (!fim.isCompleted) fim.completeError(erro, pilha);
          },
          onDone: () {
            if (!fim.isCompleted) fim.complete(null);
          },
        );
    return fim.future;
  }

  void _refazerRetrato() => _retrato = RetratoDaConferencia.dosLances(
    _retrato!.lances,
    _guardada!.lances,
  );

  /// Conferido a cada resultado, sem Timer. O relógio do aparelho pode andar
  /// para trás.
  bool _faltaGravar() =>
      agora().difference(_gravadoEm!).abs() >= _entreGravacoes;

  void _gravar() {
    if (!_porGravar) return;
    _porGravar = false;
    _gravadoEm = agora();
    _guardada!.gravar();
  }

  void _manterAcesa(bool acesa) {
    if (acesa == _acesa) return;
    _acesa = acesa;
    unawaited(
      conferencias
          .manterTelaAcesa(acesa: acesa)
          .onError(
            (Object erro, pilha) =>
                relatarErro(erro, pilha, AcaoDoApp.manterTelaAcesa),
          ),
    );
  }

  void _avisar() {
    if (!_descartado) notifyListeners();
  }

  /// Quem fecha a tela sem passar pela volta (o app inteiro saindo): para e
  /// guarda, sem desligar o motor, que já pode ser de outra tela.
  @override
  void dispose() {
    _descartado = true;
    if (!_saiu) _pararDeVez();
    _ciclo.dispose();
    super.dispose();
  }
}
