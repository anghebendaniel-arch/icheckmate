import 'dart:async';

import 'package:flutter/widgets.dart';

import '../app/conferencias.dart';
import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../app/relatar_erro.dart';
import '../dominio/arvore.dart';
import '../dominio/calor_do_celular.dart';
import '../dominio/diagnostico.dart';
import '../dominio/lances_a_conferir.dart';
import '../dominio/lances_conferidos.dart';
import '../dominio/repertorio.dart';
import 'avaliar_lance.dart';

/// O que segura uma conferência que a pessoa mandou calcular. Somam: na volta
/// do segundo plano com o estudo por cima, ela continua parada.
enum PausaDaConferencia { estudo, segundoPlano, calor }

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
    conferencias.calor.addListener(_aoMudarOCalor);
    if (_quente) _pausas.add(PausaDaConferencia.calor);
  }

  bool get _quente => conferencias.calor.value == CalorDoCelular.quente;

  void _aoMudarOCalor() => _quente
      ? pausar(PausaDaConferencia.calor)
      : despausar(PausaDaConferencia.calor);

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

  /// Ligada, à espera de o celular esfriar: volta sozinha (TEC-10).
  bool get pausadaPorCalor =>
      _ligada && _pausas.contains(PausaDaConferencia.calor);

  /// Saiu da tela: nada mais recomeça.
  bool _saiu = false;
  bool _descartado = false;

  /// Só o último cálculo começado vale; nulo, nenhum em curso.
  Object? _calculo;
  late final AvaliadorDeLances _avaliador = AvaliadorDeLances(
    motor,
    uso: UsoDoMotor.conferir,
    curto: tempoCurto,
    longo: tempoLongo,
  );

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
    _avaliador.interromper();
  }

  Future<void> _calcular(Object este) async {
    try {
      while (identical(este, _calculo)) {
        final lance = _retrato!.faltam.firstOrNull;
        if (lance == null) {
          _terminar();
          return _atualizar();
        }
        final avaliado = await _avaliador.avaliar(lance.chave);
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
    conferencias.calor.removeListener(_aoMudarOCalor);
    super.dispose();
  }
}
