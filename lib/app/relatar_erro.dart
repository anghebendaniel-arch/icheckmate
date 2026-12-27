import 'dart:async' show TimeoutException;
import 'dart:io' show HttpException, SocketException, TlsException;

import 'package:flutter/foundation.dart';

import 'package:sqlite3/common.dart' show SqliteException;

import '../dados/erros_do_banco.dart';
import '../dados/mensagem_tecnica.dart';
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
/// guarda no Diagnóstico, na área de [acao], e manda a mensagem técnica dele
/// ao log do sistema.
void relatarErro(Object erro, StackTrace pilha, AcaoDoApp acao) {
  FlutterError.reportError(
    DetalhesDoErroDoApp(erro: erro, pilha: pilha, acao: acao),
  );
}

/// Liga [registro] aos dois tratadores globais (FlutterError.onError e
/// PlatformDispatcher.onError), mantendo o que havia antes: o erro vai ao
/// Diagnóstico e depois ao tratador anterior (o log do sistema continua).
/// O log nunca recebe dados do repertório (P03c) nem o nome de usuário (C02a):
/// erro relatado com ação, do banco ou da rede chega ao tratador anterior só com
/// a mensagem técnica e a pilha.
/// Erro de outro tipo sem ação (de layout, por exemplo) segue inteiro.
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
    anterior?.call(_paraOLog(detalhes));
  };
  PlatformDispatcher.instance.onError = (erro, pilha) {
    _registrarSemFalhar(registro, AcaoDoApp.usoDoApp, erro);
    if (anteriorDaPlataforma != null) return anteriorDaPlataforma(erro, pilha);
    // Com false, o motor mostra o erro inteiro no log: serve para os outros
    // erros, mas não para o que traz dados da pessoa.
    if (!_levaDados(erro)) return false;
    debugPrint('iCheckmate: ${_mensagemParaOLog(erro)}\n$pilha');
    return true;
  };
  return () {
    FlutterError.onError = anterior;
    PlatformDispatcher.instance.onError = anteriorDaPlataforma;
  };
}

/// O do banco traz o comando SQL com os dados; o da rede, o endereço, e nele vai
/// o nome de usuário (C02a).
bool _levaDados(Object erro) => switch (erroOriginal(erro)) {
  SqliteException() ||
  HttpException() ||
  SocketException() ||
  TlsException() ||
  TimeoutException() => true,
  _ => false,
};

FlutterErrorDetails _paraOLog(FlutterErrorDetails detalhes) {
  final erro = detalhes.exception;
  if (detalhes is DetalhesDoErroDoApp) {
    return DetalhesDoErroDoApp(
      erro: _mensagemParaOLog(erro),
      pilha: detalhes.stack ?? StackTrace.empty,
      acao: detalhes.acao,
    );
  }
  return _levaDados(erro)
      ? detalhes.copyWith(exception: _mensagemParaOLog(erro))
      : detalhes;
}

/// A mensagem do Diagnóstico; se ela falhar, só o tipo do erro.
String _mensagemParaOLog(Object erro) {
  try {
    return mensagemTecnica(erro);
  } catch (_) {
    return '${erro.runtimeType}';
  }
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
