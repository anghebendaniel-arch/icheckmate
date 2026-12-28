/// Onde está o Stockfish do app e qual é a rede dele (C02b1): tudo lido do
/// pacote que o pubspec.lock fixou, para a ferramenta nunca ficar com outro.
library;

import 'dart:convert';

import 'comum.dart';

const pacoteDoMotor = 'multistockfish_light';

typedef RedeDoMotor = ({String endereco, String nome, String sha256});

/// A pasta do pacote, pelo texto do .dart_tool/package_config.json, que está em
/// [de].
Uri pastaDoPacote(String configuracao, Uri de) {
  final dados = jsonDecode(configuracao) as Map<String, Object?>;
  for (final pacote in dados['packages']! as List<Object?>) {
    final {'name': nome, 'rootUri': raiz} = pacote! as Map<String, Object?>;
    if (nome == pacoteDoMotor) return de.resolve('$raiz/');
  }
  throw const ErroDosNiveis(
    'O $pacoteDoMotor não está no package_config.json: rode flutter pub get',
  );
}

/// A versão, pelo pubspec.yaml do pacote.
String versaoDoPacote(String pubspec) =>
    RegExp(r'^version:\s*(\S+)', multiLine: true).firstMatch(pubspec)?[1] ??
    (throw const ErroDosNiveis('O pacote do motor não diz a versão'));

/// A rede que o android/CMakeLists.txt do pacote baixa. Uma só: mais de uma, ou
/// nenhuma, é sinal de que o pacote mudou e a ferramenta tem de ser revista.
RedeDoMotor redeDoPacote(String cmake) {
  final achadas = RegExp(
    r'file\(\s*DOWNLOAD\s+(https://\S+/(nn-[0-9a-f]{12}\.nnue))\s[^)]*'
    r'EXPECTED_HASH\s+SHA256=([0-9a-f]{64})\s*\)',
  ).allMatches(cmake).toList();
  if (achadas.length != 1) {
    throw ErroDosNiveis(
      'Esperava uma rede no CMakeLists.txt do pacote; achei ${achadas.length}',
    );
  }
  return (
    endereco: achadas.single[1]!,
    nome: achadas.single[2]!,
    sha256: achadas.single[3]!,
  );
}
