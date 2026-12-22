import 'package:flutter/foundation.dart';

import '../dominio/diagnostico.dart';
import 'registro_de_erros.dart';

/// Os detalhes de um erro relatado pelo app, com a ação que ele fazia: o
/// capturador (instalarCapturadorDeErros) põe o erro na área da ação.
class DetalhesDoErroDoApp extends FlutterErrorDetails {
  DetalhesDoErroDoApp({
    required Object erro,
    required StackTrace pilha,
    required this.acao,
  }) : super(
         exception: erro,
         stack: pilha,
         library: 'iCheckmate',
         context: ErrorDescription('AcaoDoApp.${acao.name}'),
       );

  final AcaoDoApp acao;
}

/// Manda o erro ao capturador do app (FlutterError.reportError), que o
/// guarda no Diagnóstico, na área de [acao], e o manda ao log do sistema.
void relatarErro(Object erro, StackTrace pilha, AcaoDoApp acao) {
  FlutterError.reportError(
    DetalhesDoErroDoApp(erro: erro, pilha: pilha, acao: acao),
  );
}

/// Liga [registro] aos dois tratadores globais (FlutterError.onError e
/// PlatformDispatcher.onError), mantendo o que havia antes: o erro vai ao
/// Diagnóstico e depois ao tratador anterior (o log do sistema continua).
/// Erro sem ação (não previsto) vai a "Durante o uso do app". Devolve a
/// função que põe os tratadores anteriores de volta (testes e cenários).
VoidCallback instalarCapturadorDeErros(RegistroDeErros registro) {
  final anterior = FlutterError.onError;
  final anteriorDaPlataforma = PlatformDispatcher.instance.onError;
  FlutterError.onError = (detalhes) {
    final acao = detalhes is DetalhesDoErroDoApp
        ? detalhes.acao
        : AcaoDoApp.usoDoApp;
    _registrarSemFalhar(registro, acao, detalhes.exception);
    anterior?.call(detalhes);
  };
  PlatformDispatcher.instance.onError = (erro, pilha) {
    _registrarSemFalhar(registro, AcaoDoApp.usoDoApp, erro);
    // Sem tratador anterior, false: o motor mostra o erro no log, como antes.
    return anteriorDaPlataforma?.call(erro, pilha) ?? false;
  };
  return () {
    FlutterError.onError = anterior;
    PlatformDispatcher.instance.onError = anteriorDaPlataforma;
  };
}

/// O tratador anterior roda sempre: uma falha ao registrar só vai ao log.
void _registrarSemFalhar(
  RegistroDeErros registro,
  AcaoDoApp acao,
  Object erro,
) {
  try {
    registro.registrar(acao, erro);
  } catch (falha) {
    debugPrint('iCheckmate: não deu para registrar o erro: $falha');
  }
}
