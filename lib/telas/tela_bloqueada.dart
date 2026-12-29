// A tela coberta enquanto um arquivo é escolhido, lido ou gravado (P01b,
// P01c): do toque ao fim, nenhum toque nem o voltar do Android valem.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'campos_do_repertorio.dart' show fecharRota;

/// Quantas telas não podem ser cobertas agora. O toque numa notificação da
/// análise (C02b3) espera chegar a 0.
final telasOcupadas = ValueNotifier<int>(0);

/// Roda [gravar] sem que outra tela entre por cima da que o chamou: ela se fecha
/// no fim, e coberta não se fecharia ([fecharRota]).
Future<T> semSerCoberta<T>(Future<T> Function() gravar) async {
  telasOcupadas.value++;
  try {
    return await gravar();
  } finally {
    telasOcupadas.value--;
  }
}

/// Roda [fazer] com a tela coberta por uma rota transparente. Uma janela
/// aberta em [fazer] fica por cima dela.
///
/// [textoDaDemora]: aparece 1 s depois de a pessoa voltar do seletor do
/// sistema (o app volta a ficar ativo) ou de [fazer] chamar `contar`, o que
/// vier antes. Nulo: a tela fica só coberta.
Future<T> comTelaBloqueada<T>(
  BuildContext context,
  Future<T> Function(VoidCallback contar) fazer, {
  String? textoDaDemora,
}) async {
  final navegador = Navigator.of(context);
  final contando = ValueNotifier(false);
  final rota = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    builder: (_) => _Coberta(contando: contando, texto: textoDaDemora),
  );
  unawaited(navegador.push(rota));
  try {
    return await semSerCoberta(() => fazer(() => contando.value = true));
  } finally {
    if (rota.isActive) navegador.removeRoute(rota);
  }
}

class _Coberta extends StatefulWidget {
  const _Coberta({required this.contando, required this.texto});

  final ValueListenable<bool> contando;
  final String? texto;

  @override
  State<_Coberta> createState() => _EstadoDaCoberta();
}

class _EstadoDaCoberta extends State<_Coberta> with WidgetsBindingObserver {
  bool _demorou = false;
  Timer? _relogio;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.contando.addListener(_contar);
    if (widget.contando.value) _contar();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) {
      _contar();
    } else {
      // O seletor cobre o app: o tempo nele não conta.
      _relogio?.cancel();
      _relogio = null;
    }
  }

  void _contar() {
    if (widget.texto == null) return;
    _relogio ??= Timer(
      const Duration(seconds: 1),
      () => setState(() => _demorou = true),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.contando.removeListener(_contar);
    _relogio?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: !_demorou
        ? const SizedBox.shrink()
        : ColoredBox(
            color: Colors.black54,
            child: AlertDialog(
              content: Row(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(width: 24),
                  Expanded(child: Text(widget.texto!)),
                ],
              ),
            ),
          ),
  );
}
