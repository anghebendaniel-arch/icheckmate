// O serviço do Android que mantém a análise das partidas com o app fora da tela
// (C02b3), pelo canal do próprio app: o outro lado é o CanalDaAnalise.kt.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../dominio/erro_do_segundo_plano.dart';

/// Uma notificação que não é a do andamento: "pronta" ou "parou".
typedef AvisoDaAnalise = ({String titulo, String texto});

/// A notificação do andamento, com a que aparece se a análise parar sem o Dart.
typedef AndamentoDaAnalise = ({
  String titulo,
  String texto,
  int vistas,
  int total,
  String parar,
  AvisoDaAnalise parou,
});

/// Como os canais aparecem nas configurações do Android.
typedef CanaisDaAnalise = ({String andamento, String pronta});

/// No app, [ServicoDaAnaliseNoAndroid]; nos testes, um falso ou
/// [SemServicoDaAnalise]. Os métodos lançam [ErroDoSegundoPlano].
abstract interface class ServicoDaAnalise {
  /// Uma vez, antes dos outros. [aoParar]: o serviço já parou, pelo "Parar" da
  /// notificação ou pelo Android. [aoTocar]: há um toque numa notificação, que
  /// [usarToque] responde.
  void escutar({required VoidCallback aoParar, required VoidCallback aoTocar});

  /// Termina com o serviço em primeiro plano; falso se [desligar] chegou antes.
  Future<bool> ligar(AndamentoDaAnalise andamento);

  /// Com o serviço desligado, nada.
  Future<void> atualizar(AndamentoDaAnalise andamento);

  /// Tira só a notificação do andamento.
  Future<void> desligar();

  /// Com som.
  Future<void> mostrarPronta(AvisoDaAnalise aviso);

  /// Sem som.
  Future<void> mostrarParou(AvisoDaAnalise aviso);

  /// "Pronta" e "parou".
  Future<void> tirarAvisos();

  /// A pergunta do Android sobre as notificações, se couber. Não espera a
  /// resposta.
  Future<void> pedirPermissao();

  /// Verdadeiro uma vez por toque.
  Future<bool> usarToque();
}

/// Testes e cenários: a análise só anda com o app na tela.
class SemServicoDaAnalise implements ServicoDaAnalise {
  const SemServicoDaAnalise();

  @override
  void escutar({
    required VoidCallback aoParar,
    required VoidCallback aoTocar,
  }) {}
  @override
  Future<bool> ligar(AndamentoDaAnalise andamento) async => false;
  @override
  Future<void> atualizar(AndamentoDaAnalise andamento) async {}
  @override
  Future<void> desligar() async {}
  @override
  Future<void> mostrarPronta(AvisoDaAnalise aviso) async {}
  @override
  Future<void> mostrarParou(AvisoDaAnalise aviso) async {}
  @override
  Future<void> tirarAvisos() async {}
  @override
  Future<void> pedirPermissao() async {}
  @override
  Future<bool> usarToque() async => false;
}

class ServicoDaAnaliseNoAndroid implements ServicoDaAnalise {
  const ServicoDaAnaliseNoAndroid(this.canais);

  final CanaisDaAnalise canais;

  static const _canal = MethodChannel('app.icheckmate/analise');

  @override
  void escutar({
    required VoidCallback aoParar,
    required VoidCallback aoTocar,
  }) => _canal.setMethodCallHandler(
    (chamada) async => switch (chamada.method) {
      'parar' => aoParar(),
      'tocou' => aoTocar(),
      _ => throw MissingPluginException(),
    },
  );

  @override
  Future<bool> ligar(AndamentoDaAnalise andamento) async =>
      await _pedir<bool>('ligar', _doAndamento(andamento)) ?? false;

  @override
  Future<void> atualizar(AndamentoDaAnalise andamento) =>
      _pedir<void>('atualizar', _doAndamento(andamento));

  @override
  Future<void> desligar() => _pedir<void>('desligar');

  @override
  Future<void> mostrarPronta(AvisoDaAnalise aviso) =>
      _pedir<void>('mostrarPronta', _doAviso(aviso));

  @override
  Future<void> mostrarParou(AvisoDaAnalise aviso) =>
      _pedir<void>('mostrarParou', _doAviso(aviso));

  @override
  Future<void> tirarAvisos() => _pedir<void>('tirarAvisos');

  @override
  Future<void> pedirPermissao() => _pedir<void>('pedirPermissao');

  @override
  Future<bool> usarToque() async => await _pedir<bool>('usarToque') ?? false;

  /// O que o Android diz do serviço: "parado", "ligado" ou "em_primeiro_plano".
  /// Só para o cenário servico_de_verdade.
  @visibleForTesting
  Future<String?> situacao() => _pedir<String>('situacao');

  Map<String, Object> get _osCanais => {
    'canalDoAndamento': canais.andamento,
    'canalDaPronta': canais.pronta,
  };

  Map<String, Object> _doAviso(AvisoDaAnalise aviso) => {
    ..._osCanais,
    'titulo': aviso.titulo,
    'texto': aviso.texto,
  };

  Map<String, Object> _doAndamento(AndamentoDaAnalise andamento) => {
    ..._osCanais,
    'titulo': andamento.titulo,
    'texto': andamento.texto,
    'vistas': andamento.vistas,
    'total': andamento.total,
    'parar': andamento.parar,
    'parouTitulo': andamento.parou.titulo,
    'parouTexto': andamento.parou.texto,
  };

  Future<T?> _pedir<T>(String metodo, [Map<String, Object>? pedido]) async {
    try {
      return await _canal.invokeMethod<T>(metodo, pedido);
    } on PlatformException catch (erro, pilha) {
      Error.throwWithStackTrace(ErroDoSegundoPlano(erro.code), pilha);
    }
  }
}
