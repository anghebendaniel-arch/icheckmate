import 'package:flutter/services.dart';

import '../dominio/base_de_lances.dart';

/// A base de lances (R09a), declarada no pubspec.yaml: 1 em 50.000; origem em
/// assets/lances/ORIGEM.md.
const arquivoDaBaseDeLances = 'assets/lances/base_de_lances.bin';

/// Abre a base real dos assets. Só os bytes ficam em memória, e abrir confere o
/// cabeçalho: não precisa sair da linha da tela.
Future<BaseDeLances> carregarBaseDeLancesDosAssets([
  AssetBundle? bundle,
]) async {
  final dados = await (bundle ?? rootBundle).load(arquivoDaBaseDeLances);
  return BaseDeLances.abrir(Uint8List.sublistView(dados));
}
