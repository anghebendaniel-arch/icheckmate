// O navegador do aparelho, pelo canal do próprio app (POL-04): o outro lado é
// o CanalDePaginas.kt.
import 'package:flutter/services.dart';

import '../dominio/erro_de_pagina.dart';

/// A política de privacidade: site/privacidade.html, publicada no GitHub Pages
/// por .github/workflows/site.yml.
final Uri enderecoDaPolitica = Uri.parse(
  'https://anghebendaniel-arch.github.io/icheckmate/privacidade.html',
);

/// Abre [endereco] fora do app; lança se não abrir. No app,
/// [abrirPaginaNoNavegador].
typedef AbrirPagina = Future<void> Function(Uri endereco);

const _canal = MethodChannel('app.icheckmate/paginas');

/// O navegador do Android. Só aceita https; não testa a conexão.
Future<void> abrirPaginaNoNavegador(Uri endereco) async {
  try {
    await _canal.invokeMethod<void>('abrir', {'endereco': '$endereco'});
  } on PlatformException catch (erro, pilha) {
    Error.throwWithStackTrace(ErroDePagina(erro.code), pilha);
  }
}
