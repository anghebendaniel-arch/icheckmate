// O serviço do Android da análise (C02b3), falso: o que estaria ligado e que
// notificações estariam à vista.
import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/servico_da_analise.dart';
import 'package:icheckmate/dominio/erro_do_segundo_plano.dart';

class ServicoDaAnaliseFalso implements ServicoDaAnalise {
  /// Liga e desliga, na ordem.
  final List<String> pedidos = [];
  bool ligado = false;

  /// Todos os andamentos, também o do [ligar].
  final List<AndamentoDaAnalise> andamentos = [];

  /// A notificação do andamento e a de "pronta" ou "parou"; nulas, sem ela.
  AndamentoDaAnalise? andamento;
  ({AvisoDaAnalise aviso, bool comSom})? aviso;
  int perguntas = 0;

  /// O Android não deixa ligar.
  bool falha = false;

  /// O Android ainda não respondeu ao [ligar].
  bool segurar = false;
  Completer<bool>? _ligando;

  late VoidCallback _aoParar;
  late VoidCallback _aoTocar;
  bool _toque = false;

  // O que acontece no celular.

  void soltar() {
    segurar = false;
    _responder(true);
  }

  /// "Parar" na notificação, ou o fim do limite de tempo ([comAviso]). O
  /// serviço para antes de o Dart saber.
  void pararPeloAndroid({bool comAviso = false}) {
    final ultimo = andamento;
    _parou();
    if (comAviso) aviso = (aviso: ultimo!.parou, comSom: false);
    _aoParar();
  }

  /// O toque numa notificação. [avisando] falso: o app abriu por ele.
  void tocar({bool avisando = true}) {
    _toque = true;
    if (avisando) _aoTocar();
  }

  void _parou() {
    ligado = false;
    andamento = null;
  }

  void _responder(bool ligou) {
    final ligando = _ligando;
    _ligando = null;
    if (ligando == null) return;
    ligado = ligou;
    andamento = ligou ? andamentos.last : null;
    ligando.complete(ligou);
  }

  // O que o app pede.

  @override
  void escutar({required VoidCallback aoParar, required VoidCallback aoTocar}) {
    _aoParar = aoParar;
    _aoTocar = aoTocar;
  }

  @override
  Future<bool> ligar(AndamentoDaAnalise andamento) async {
    pedidos.add('ligar');
    andamentos.add(andamento);
    if (falha) throw const ErroDoSegundoPlano('nao_ligou');
    final ligando = _ligando = Completer<bool>();
    if (!segurar) _responder(true);
    return ligando.future;
  }

  @override
  Future<void> atualizar(AndamentoDaAnalise andamento) async {
    if (!ligado) return;
    andamentos.add(this.andamento = andamento);
  }

  @override
  Future<void> desligar() async {
    pedidos.add('desligar');
    _responder(false);
    _parou();
  }

  @override
  Future<void> mostrarPronta(AvisoDaAnalise aviso) async =>
      this.aviso = (aviso: aviso, comSom: true);

  @override
  Future<void> mostrarParou(AvisoDaAnalise aviso) async =>
      this.aviso = (aviso: aviso, comSom: false);

  @override
  Future<void> tirarAvisos() async => aviso = null;

  @override
  Future<void> pedirPermissao() async => perguntas++;

  @override
  Future<bool> usarToque() async {
    final tocou = _toque;
    _toque = false;
    return tocou;
  }
}

/// O app sai da tela, como no Android.
void sairDoApp() {
  for (final estado in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(estado);
  }
}

void voltarAoApp() {
  for (final estado in [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(estado);
  }
}
