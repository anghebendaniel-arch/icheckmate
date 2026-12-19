import 'package:flutter/foundation.dart';

/// Manda o erro ao capturador do app (FlutterError.reportError). O registro
/// em `<area>_ultimo_erro` e a tela de Diagnóstico vêm na TEC-03.
void relatarErro(Object erro, StackTrace pilha, String ao) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: erro,
      stack: pilha,
      library: 'iCheckmate',
      context: ErrorDescription(ao),
    ),
  );
}
