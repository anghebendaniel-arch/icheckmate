import '../dominio/leitura_da_analise.dart' show minimoParaAnalisar;

/// Em que pé está a análise completa: um por vez no quadro do alto.
enum SituacaoDaAnalise {
  /// O arquivo ainda é lido.
  abrindo,

  /// Menos de [minimoParaAnalisar] partidas.
  poucas,
  antes,
  rodando,
  parada,

  /// Já terminou uma vez, e chegaram outras.
  novas,
  pronta,
  falhou,
}
