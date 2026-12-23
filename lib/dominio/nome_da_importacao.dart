/// O nome com que a tela de importar começa (P01b).
library;

import 'package:characters/characters.dart';

import 'repertorio.dart';

final _extensao = RegExp(r'(?<=.)\.[A-Za-z0-9]{1,8}$');

/// O [evento] do arquivo (PgnLido.nome); sem ele, [nomeDoArquivo] sem a
/// extensão. Cortado no [limiteDoNome], contado como a pessoa vê.
String nomeInicialDaImportacao({
  required String? evento,
  required String nomeDoArquivo,
}) {
  final nome = limparNome(evento ?? '').isNotEmpty
      ? evento!
      : nomeDoArquivo.replaceFirst(_extensao, '');
  return limparNome(limparNome(nome).characters.take(limiteDoNome).string);
}
