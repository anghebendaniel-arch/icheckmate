import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../dominio/diagnostico.dart';
import '../dominio/vigia_do_processador.dart';
import 'arquivo_do_medidor.dart';
import 'canal_do_processador.dart';
import 'medidor.dart';
import 'motor_de_analise.dart';
import 'relatar_erro.dart';

/// O [Medidor] do main.dart. Depois do [comecar], olha o processador a cada 30 s,
/// também com o app fora da tela; em 2 minutos sem ninguém pedir nada, muito
/// processador é trabalho sem motivo, e o Stockfish é fechado se ainda estiver
/// aberto. O próprio olhar custa uma chamada ao Android.
class MedidorDoAparelho implements Medidor {
  MedidorDoAparelho({
    required this._motor,
    required this._canal,
    ArquivoDoMedidor? arquivo,
    this._dataEHora = DateTime.now,
    Duration Function()? relogio,
  }) : arquivo = arquivo ?? ArquivoDoMedidor(),
       _relogio = relogio ?? _doAparelho();

  /// Só anda para a frente, e para com o celular dormindo.
  static Duration Function() _doAparelho() {
    final relogio = Stopwatch()..start();
    return () => relogio.elapsed;
  }

  static const entreOlhadas = Duration(seconds: 30);
  static const _entreGravacoes = Duration(minutes: 1);
  static const _entreMedidas = Duration(seconds: 2);

  final MotorDeAnalise _motor;
  final CanalDoProcessador _canal;
  final ArquivoDoMedidor arquivo;
  final DateTime Function() _dataEHora;
  final Duration Function() _relogio;

  @override
  ValueListenable<CalorDoCelular> get calor => _calor;
  final _calor = ValueNotifier(CalorDoCelular.naoInforma);

  @override
  ValueListenable<UsoDoDia> get hoje => _hoje;
  late final _hoje = ValueNotifier(UsoDoDia(_dataEHora()));

  @override
  ValueListenable<TrabalhoSemMotivo?> get semMotivo => _semMotivo;
  final _semMotivo = ValueNotifier<TrabalhoSemMotivo?>(null);

  @override
  ValueListenable<AppAgora> get agora => _agora;
  final _agora = ValueNotifier(medindo);

  String? _aba;
  @override
  set aba(String aba) => _aba = aba;

  late bool Function() _buscandoPartidas;
  AppLifecycleListener? _ciclo;
  bool _escondido = false;

  /// Lê o que está guardado e começa a olhar. [buscandoPartidas]: há uma busca de
  /// partidas na internet em curso.
  void comecar({required bool Function() buscandoPartidas}) {
    _buscandoPartidas = buscandoPartidas;
    _ciclo = AppLifecycleListener(onHide: _aoSair, onShow: _aoVoltar);
    _motor.estado.addListener(_aoMudarOMotor);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_aoTocar);
    _aoMudarOMotor();
    unawaited(_ler());
    unawaited(_lerOCalor());
    unawaited(_olhar());
    _olhadas = Timer.periodic(entreOlhadas, (_) => unawaited(_olhar()));
  }

  /// O do cenário e dos testes; o do app dura até o app fechar.
  void fechar() {
    olhando = false;
    _olhadas?.cancel();
    _ciclo?.dispose();
    _motor.estado.removeListener(_aoMudarOMotor);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_aoTocar);
  }

  void _aoSair() {
    _escondido = true;
    _gravar();
  }

  void _aoVoltar() {
    _escondido = false;
    // Uma mudança enquanto o app estava congelado.
    unawaited(_lerOCalor());
  }

  // O calor.

  Future<void> _lerOCalor() async {
    try {
      _calor.value = await _canal.calor(aoMudar: (c) => _calor.value = c);
    } catch (erro, pilha) {
      _calor.value = CalorDoCelular.naoInforma;
      _relatar(erro, pilha);
    }
  }

  /// Uma vez só: com o canal ruim, toda leitura daria o mesmo erro.
  bool _relatado = false;
  void _relatar(Object erro, StackTrace pilha) {
    if (_relatado) return;
    _relatado = true;
    relatarErro(erro, pilha, AcaoDoApp.medirProcessador);
  }

  // O Stockfish de hoje.

  UsoDoMotor? _uso;
  Duration _desde = Duration.zero;

  void _aoMudarOMotor() {
    final uso = _motor.estado.value.uso;
    if (uso == _uso) return;
    final agora = _relogio();
    if (_uso case final antes?) {
      _hoje.value = _hoje.value.somar(antes, agora - _desde, _dataEHora());
      _guardarLogo();
    }
    _uso = uso;
    _desde = agora;
    _comMotivo = true;
  }

  // O vigia.

  Timer? _olhadas;
  final _vigia = VigiaDoProcessador();
  bool _olhandoAgora = false;

  /// Desde a última olhada, alguém pediu trabalho ao app.
  bool _comMotivo = true;

  void _aoTocar(PointerEvent _) => _comMotivo = true;

  bool get _trabalhoPedido => _uso != null || _buscandoPartidas();

  Future<void> _olhar() async {
    if (_olhandoAgora) return;
    _olhandoAgora = true;
    try {
      _motor.relerSeSaiu();
      _hoje.value = _hoje.value.em(_dataEHora());
      if (_porGravar) _guardarLogo();
      final comMotivo = _comMotivo || _trabalhoPedido;
      // O que segue em curso vale também para a próxima.
      _comMotivo = _trabalhoPedido;
      final porcento = _vigia.receber(
        await _canal.medir(),
        comMotivo: comMotivo,
      );
      if (porcento != null) await _anotar(porcento);
    } catch (erro, pilha) {
      _comMotivo = true;
      _relatar(erro, pilha);
    } finally {
      _olhandoAgora = false;
    }
  }

  Future<void> _anotar(int porcento) async {
    final quando = _dataEHora();
    final aba = _escondido ? null : _aba;
    final antes = _motor.estado.value.processo;
    // A segunda tranca: sem pedido, ele já deveria estar fechado.
    if (antes == ProcessoAgora.aberto) await _motor.desligarSemUso();
    final depois = _motor.estado.value.processo;
    _semMotivo.value = TrabalhoSemMotivo(
      quando: quando,
      porcento: porcento,
      aba: aba,
      stockfish: switch ((antes, depois)) {
        (_, ProcessoAgora.naoFechou) => StockfishNoTrabalho.naoFechou,
        (ProcessoAgora.aberto, _) => StockfishNoTrabalho.fechadoAgora,
        _ => StockfishNoTrabalho.parado,
      },
    );
    _porGravar = true;
    _gravar();
  }

  @override
  void limpar() {
    if (_semMotivo.value == null) return;
    _semMotivo.value = null;
    _porGravar = true;
    _gravar();
  }

  // O app inteiro, agora.

  Timer? _medidas;
  LeituraDoProcessador? _anterior;

  @override
  set olhando(bool olhando) {
    if (olhando == (_medidas != null)) return;
    _medidas?.cancel();
    _medidas = null;
    if (!olhando) return;
    _anterior = null;
    _agora.value = medindo;
    _hoje.value = _hoje.value.em(_dataEHora());
    _medidas = Timer.periodic(_entreMedidas, (_) => unawaited(_medir()));
    unawaited(_medir());
  }

  Future<void> _medir() async {
    final esta = _medidas;
    try {
      final leitura = await _canal.medir();
      if (!identical(esta, _medidas)) return;
      final antes = _anterior;
      _anterior = leitura;
      final porcento = antes == null ? null : porcentoEntre(antes, leitura);
      if (porcento == null) return;
      _agora.value = (porcento: porcento, falhou: false);
    } catch (erro, pilha) {
      _relatar(erro, pilha);
      if (identical(esta, _medidas)) {
        _agora.value = (porcento: null, falhou: true);
      }
    }
  }

  // O arquivo.

  /// Só grava depois de ler: o que estava lá não se perde.
  bool _lido = false;
  bool _porGravar = false;
  Duration? _gravadoEm;

  Future<void> _ler() async {
    final (:hoje, :semMotivo) = await arquivo.ler();
    _lido = true;
    if (hoje != null) {
      _hoje.value = _hoje.value.em(_dataEHora()).com(hoje);
    }
    _semMotivo.value ??= semMotivo;
    if (_porGravar) _guardarLogo();
  }

  /// No máximo uma gravação por minuto; fora da tela, na hora, porque o Android
  /// pode acabar com o app.
  void _guardarLogo() {
    _porGravar = true;
    final ultima = _gravadoEm;
    if (_escondido ||
        ultima == null ||
        _relogio() - ultima >= _entreGravacoes) {
      _gravar();
    }
  }

  void _gravar() {
    if (!_porGravar || !_lido) return;
    _porGravar = false;
    _gravadoEm = _relogio();
    unawaited(arquivo.gravar((hoje: _hoje.value, semMotivo: _semMotivo.value)));
  }
}
