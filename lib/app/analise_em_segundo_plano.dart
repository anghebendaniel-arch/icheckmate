import 'dart:async';

import 'package:flutter/widgets.dart';

import '../dominio/diagnostico.dart';
import '../l10n/app_localizations.dart';
import '../telas/analise_avisos.dart';
import 'analise_completa.dart';
import 'relatar_erro.dart';
import 'servico_da_analise.dart';

/// A análise com o app fora da tela (C02b3): quando ligar o serviço do Android,
/// o que as notificações dizem e o toque numa delas. Quem analisa e guarda é a
/// [AnaliseCompleta].
class AnaliseEmSegundoPlano {
  /// [aoMudar]: o serviço ligou ou não, ou chegou um toque.
  AnaliseEmSegundoPlano(
    this._analise,
    this._servico, {
    required this._aoMudar,
  }) {
    _servico.escutar(aoParar: _analise.parar, aoTocar: _buscarToque);
    _ciclo = AppLifecycleListener(onShow: _conferirAvisos);
    // O toque que abriu o app.
    _buscarToque();
  }

  final AnaliseCompleta _analise;
  final ServicoDaAnalise _servico;
  final VoidCallback _aoMudar;
  late final AppLifecycleListener _ciclo;
  final _textos = lookupAppLocalizations(const Locale('pt'));

  /// O pedido de ligar que vale; nulo com a análise parada.
  Object? _vez;

  /// Nulo até o Android responder.
  bool? _ligou;

  /// O serviço está ligado: o app pode sair da tela.
  bool get ligado => _vez != null && (_ligou ?? false);

  /// A análise só anda com o app na tela. Falso também enquanto o Android não
  /// responde, para a tela não acender e apagar logo depois.
  bool get soNaTela => _vez == null || _ligou == false;

  /// O que a notificação mostra.
  (int, int, bool)? _mostrado;
  bool _haviaVistas = false;

  /// Uma vez por análise: com o serviço ruim, cada partida daria o mesmo erro.
  bool _relatado = false;

  /// A cada mudança da análise.
  void conferir() {
    final AnaliseCompleta(:situacao, :vistas) = _analise;
    final rodando = situacao == SituacaoDaAnalise.rodando;
    if (rodando != (_vez != null)) {
      rodando ? unawaited(_ligar()) : _desligar(situacao);
    } else if (ligado) {
      _atualizar();
    }
    // Contas apagadas ou trocadas: o que os avisos dizem não vale mais.
    if (vistas == 0 && _haviaVistas) tirarAvisos();
    _haviaVistas = vistas > 0;
  }

  Future<void> _ligar() async {
    final esta = _vez = Object();
    _ligou = null;
    _relatado = false;
    tirarAvisos();
    final ligando = _servico.ligar(_andamento());
    // Sem esperar: dada a permissão, a próxima atualização mostra a notificação.
    _tentar(_servico.pedirPermissao);
    var ligou = false;
    try {
      ligou = await ligando;
    } catch (erro, pilha) {
      _relatar(erro, pilha);
    }
    // Já parou, e o desligar foi junto.
    if (!identical(esta, _vez)) return;
    _ligou = ligou;
    _analise.motor.segundoPlano = ligou;
    if (ligou) _atualizar();
    _aoMudar();
  }

  void _desligar(SituacaoDaAnalise situacao) {
    _vez = null;
    _analise.motor.segundoPlano = false;
    if (_foraDaTela) {
      // Antes de desligar: depois, o Android pode congelar o app.
      switch (situacao) {
        case SituacaoDaAnalise.pronta:
          final aviso = avisoDePronta(_textos, _analise.leitura);
          _tentar(() => _servico.mostrarPronta(aviso));
        case SituacaoDaAnalise.falhou:
          final AnaliseCompleta(:vistas, :total) = _analise;
          final aviso = avisoDeParou(_textos, vistas: vistas, total: total);
          _tentar(() => _servico.mostrarParou(aviso));
        case _:
      }
    }
    _tentar(_servico.desligar);
  }

  void _atualizar() {
    final AnaliseCompleta(:vistas, :total, :pausadaPorCalor) = _analise;
    if (_mostrado == (vistas, total, pausadaPorCalor)) return;
    final andamento = _andamento();
    _tentar(() => _servico.atualizar(andamento));
  }

  AndamentoDaAnalise _andamento() {
    final AnaliseCompleta(:vistas, :total, :tempoQueResta, :pausadaPorCalor) =
        _analise;
    _mostrado = (vistas, total, pausadaPorCalor);
    return andamentoDaAnalise(
      _textos,
      vistas: vistas,
      total: total,
      tempoQueResta: tempoQueResta,
      pausada: pausadaPorCalor,
    );
  }

  // Os avisos "pronta" e "parou".

  /// A pergunta da permissão e a cortina de notificações (inactive) não tiram o
  /// app da tela.
  static bool get _foraDaTela =>
      switch (WidgetsBinding.instance.lifecycleState) {
        AppLifecycleState.hidden || AppLifecycleState.paused => true,
        _ => false,
      };

  bool _naFrente = false;

  /// Uma tela da análise está na frente das outras do app.
  set naFrente(bool naFrente) {
    if (naFrente == _naFrente) return;
    _naFrente = naFrente;
    _conferirAvisos();
  }

  /// A pessoa está vendo a análise. O onShow vem antes de o estado mudar.
  void _conferirAvisos() {
    if (_naFrente) tirarAvisos();
  }

  void tirarAvisos() => _tentar(_servico.tirarAvisos);

  // O toque numa notificação.

  /// Pede a análise na frente; quem atende é Meus treinos.
  bool get toquePorAtender => _toque;
  bool _toque = false;

  void atenderToque() => _toque = false;

  void _buscarToque() => _tentar(() async {
    if (!await _servico.usarToque()) return;
    _toque = true;
    _aoMudar();
  });

  /// Termina quando o Android recebeu tudo o que foi pedido (TEC-10).
  Future<void> get avisado => _pedidos;
  Future<void> _pedidos = Future.value();

  void _tentar(Future<void> Function() fazer) =>
      _pedidos = Future.wait([_pedidos, fazer().onError(_relatar)]);

  void _relatar(Object erro, StackTrace pilha) {
    if (_relatado) return;
    _relatado = true;
    relatarErro(erro, pilha, AcaoDoApp.analisarEmSegundoPlano);
  }

  void fechar() => _ciclo.dispose();
}
