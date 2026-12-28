import 'package:flutter/services.dart';

import '../dominio/tabela_de_niveis.dart';

/// A tabela por rating (C02b1), declarada no pubspec.yaml; origem em
/// assets/niveis/ORIGEM.md, que não vai no APK.
const arquivoDaTabelaDeNiveis = 'assets/niveis/niveis_por_rating.tsv';

/// Abre a tabela real dos assets: 128 linhas, sem sair da linha da tela.
Future<TabelaDeNiveis> carregarTabelaDeNiveisDosAssets([
  AssetBundle? bundle,
]) async {
  final dados = await (bundle ?? rootBundle).load(arquivoDaTabelaDeNiveis);
  return TabelaDeNiveis.ler(String.fromCharCodes(Uint8List.sublistView(dados)));
}
