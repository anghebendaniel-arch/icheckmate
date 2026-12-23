import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';

import '../dominio/diagnostico.dart';
import '../dominio/leitor_de_pgn.dart';
import 'relatar_erro.dart';

/// O arquivo que a pessoa escolheu, já lido.
typedef ArquivoEscolhido = ({String nome, Uint8List bytes});

/// Abre o seletor de arquivos; nulo quando a pessoa volta sem escolher. Mais
/// de 2 MB: [ErroDePgn]. No app, [escolherArquivoDoAparelho].
typedef EscolherArquivo = Future<ArquivoEscolhido?> Function();

/// O seletor do Android, com todos os arquivos (ele não conhece o .pgn).
/// O file_selector lê o arquivo inteiro e deixa uma cópia no cache do app
/// antes de responder; a cópia é apagada aqui, e uma falha nisso só vai ao
/// Diagnóstico. Fora do Android ([caminhoEhCopia] falso), o caminho é o do
/// arquivo da pessoa: nunca é apagado.
Future<ArquivoEscolhido?> escolherArquivoDoAparelho({
  Future<XFile?> Function() abrir = openFile,
  bool? caminhoEhCopia,
}) async {
  final arquivo = await abrir();
  if (arquivo == null) return null;
  try {
    if (await arquivo.length() > limiteDeBytesDoPgn) {
      throw const ErroDePgn(TipoDeErroDePgn.arquivoGrande);
    }
    return (nome: arquivo.name, bytes: await arquivo.readAsBytes());
  } finally {
    if (caminhoEhCopia ?? Platform.isAndroid) {
      await _apagarCopia(arquivo.path);
    }
  }
}

Future<void> _apagarCopia(String caminho) async {
  try {
    await File(caminho).delete();
  } catch (erro, pilha) {
    relatarErro(erro, pilha, AcaoDoApp.abrirArquivo);
  }
}
