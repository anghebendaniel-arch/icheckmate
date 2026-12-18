import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../dominio/aberturas.dart';

/// Os 5 arquivos da base de aberturas, declarados no pubspec.yaml.
const arquivosDaBase = [
  'assets/aberturas/a.tsv',
  'assets/aberturas/b.tsv',
  'assets/aberturas/c.tsv',
  'assets/aberturas/d.tsv',
  'assets/aberturas/e.tsv',
];

/// Carrega a base real dos assets (UTF-8) e monta o mapa fora da linha da
/// tela (compute): são 3.865 linhas de PGN jogadas uma a uma.
Future<BaseDeAberturas> carregarAberturasDosAssets([
  AssetBundle? bundle,
]) async {
  final origem = bundle ?? rootBundle;
  final conteudos = [
    for (final caminho in arquivosDaBase) await origem.loadString(caminho),
  ];
  return compute(_montarBase, conteudos);
}

BaseDeAberturas _montarBase(List<String> conteudos) =>
    BaseDeAberturas.deTsv(conteudos);
