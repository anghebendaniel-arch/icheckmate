import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// As rotas por cima da tela que abriu "Montar com ajuda" (Meus treinos ou um
/// estudo, R09b) ou da aba Aprender (R14), que nunca sai. Como em
/// prontos_fluxo.dart, a tela nova entra por cima, e as de baixo só saem depois
/// de cobertas.
class CaminhoDeTelas {
  CaminhoDeTelas(BuildContext context)
    : _navegador = Navigator.of(context),
      _base = ModalRoute.of(context);

  final NavigatorState _navegador;
  final Route<Object?>? _base;
  final Completer<void> _fim = Completer<void>();

  /// A rota mais de baixo do caminho: quando ela sai, ele termina. As trocadas
  /// saem sem um pop.
  Route<void>? _primeira;

  /// Uma vez só, quando a pessoa está de volta à tela que abriu.
  Future<void> get fim => _fim.future;

  void noLugar(Widget tela) =>
      rotaNoLugar(MaterialPageRoute<void>(builder: (_) => tela));

  void rotaNoLugar(Route<void> rota) {
    _primeira = rota;
    _vigiar(
      rota,
      _navegador.pushAndRemoveUntil(
        rota,
        (r) => _base == null ? r.isFirst : identical(r, _base),
      ),
    );
  }

  void porCima(Widget tela) {
    final rota = MaterialPageRoute<void>(builder: (_) => tela);
    _primeira ??= rota;
    _vigiar(rota, _navegador.push(rota));
  }

  void _vigiar(Route<void> rota, Future<void> saida) => unawaited(
    saida.then((_) {
      if (identical(rota, _primeira)) _fim.complete();
    }),
  );

  void voltar() => _navegador.pop();
}
