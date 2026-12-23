// As telas "Abrir" e "Salvar" do Android, pelo canal do próprio app (P01c,
// P04): o outro lado é o CanalDeArquivos.kt.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../dominio/erro_de_arquivo.dart';
import '../dominio/leitor_de_pgn.dart';

/// O arquivo que a pessoa escolheu, já lido.
typedef ArquivoEscolhido = ({String nome, Uint8List bytes});

/// Abre o seletor de arquivos; nulo quando a pessoa volta sem escolher. Mais
/// de 2 MB: [ErroDePgn]. No app, [escolherArquivoDoAparelho].
typedef EscolherArquivo = Future<ArquivoEscolhido?> Function();

/// Abre a tela "Salvar" com [nomeSugerido] e grava [bytes] onde a pessoa
/// escolher; falso quando ela volta sem salvar; lança se falhar. No app,
/// [salvarArquivoNoAparelho].
typedef SalvarArquivo = Future<bool> Function(
  String nomeSugerido,
  Uint8List bytes,
);

const _canal = MethodChannel('app.icheckmate/arquivos');

/// O "Abrir" do Android, com todos os arquivos (ele não conhece o .pgn). O
/// canal lê no máximo 2 MB + 1 byte e não deixa cópia no aparelho.
Future<ArquivoEscolhido?> escolherArquivoDoAparelho() =>
    _ler('abrir', const {});

/// O "Salvar" do Android.
Future<bool> salvarArquivoNoAparelho(String nomeSugerido, Uint8List bytes) =>
    _gravar('salvar', {'nome': nomeSugerido, 'bytes': bytes});

/// Lê de [endereco] sem o seletor: só para o cenário arquivos_reais.
@visibleForTesting
Future<ArquivoEscolhido?> lerDoEndereco(Uri endereco) =>
    _ler('lerDoEndereco', {'endereco': '$endereco'});

/// Grava em [endereco] sem o seletor: só para o cenário arquivos_reais.
@visibleForTesting
Future<bool> gravarNoEndereco(Uri endereco, Uint8List bytes) =>
    _gravar('gravarNoEndereco', {'endereco': '$endereco', 'bytes': bytes});

Future<ArquivoEscolhido?> _ler(String metodo, Map<String, Object> dados) async {
  final lido = await _chamar<Map<Object?, Object?>>(metodo, {
    ...dados,
    'limite': limiteDeBytesDoPgn,
  });
  if (lido == null) return null;
  return (nome: lido['nome']! as String, bytes: lido['bytes']! as Uint8List);
}

Future<bool> _gravar(String metodo, Map<String, Object> dados) async =>
    await _chamar<bool>(metodo, dados) ?? false;

Future<T?> _chamar<T>(String metodo, Map<String, Object> dados) async {
  try {
    return await _canal.invokeMethod<T>(metodo, dados);
  } on PlatformException catch (erro, pilha) {
    Error.throwWithStackTrace(
      erro.code == 'passou_do_limite'
          ? const ErroDePgn(TipoDeErroDePgn.arquivoGrande)
          : ErroDeArquivo(erro.code),
      pilha,
    );
  }
}
