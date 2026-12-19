import 'package:package_info_plus/package_info_plus.dart';

/// Versão do app instalado (ex.: 1.0.0, build 1).
class VersaoDoApp {
  const VersaoDoApp({required this.versao, required this.build});

  final String versao;
  final String build;
}

/// Lê a versão do app instalado; testes de tela passam um leitor falso.
typedef LeitorDeVersao = Future<VersaoDoApp> Function();

/// O leitor real (package_info_plus), que o main.dart passa ao app.
Future<VersaoDoApp> lerVersaoDoAparelho() async {
  final info = await PackageInfo.fromPlatform();
  return VersaoDoApp(versao: info.version, build: info.buildNumber);
}
