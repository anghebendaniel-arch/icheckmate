// Uma tabela por rating inventada (C02b1), no texto que a ferramenta escreve.
import 'package:icheckmate/dominio/medidas_da_partida.dart';
import 'package:icheckmate/dominio/regua_da_perda.dart';
import 'package:icheckmate/dominio/tabela_de_niveis.dart';

/// As taxas alisadas saem de [taxa]; o resto é igual em todas as linhas.
String tabelaDeTeste(
  double Function(MedidaDaPartida, RitmoDaTabela, int faixa) taxa, {
  int nos = nosPorPosicao,
  int versao = versaoDaTabela,
}) => [
  '#formato\t$versao',
  '#mes\t2026-11',
  '#nos\t$nos',
  '#rede\tnn-000000000000.nnue',
  '#partidas_por_celula\t1000',
  '#data\t2026-12-28',
  colunasDaTabela,
  for (final m in MedidaDaPartida.values)
    for (final r in RitmoDaTabela.values)
      for (var f = 0; f < faixasDaTabela; f++)
        '${m.texto}\t${r.texto}\t${inicioDaFaixa(f)}\t2000\t100\t1000\t'
            '0.010000\t${taxa(m, r, f).toStringAsFixed(6)}',
  '',
].join('\n');

/// A dos testes de tela e dos cenários da análise completa (C02b2). Com as
/// partidas de analise_de_teste.dart, a abertura e o final ficam melhores que o
/// normal, converter e o relógio, piores, e punir tem casos de menos.
final TabelaDeNiveis tabelaDaAnalise = TabelaDeNiveis.ler(
  textoDaTabelaDaAnalise,
);

final String textoDaTabelaDaAnalise = tabelaDeTeste((medida, _, faixa) {
  final (primeira, ultima) = _taxas[medida]!;
  return primeira + (ultima - primeira) * faixa / (faixasDaTabela - 1);
});

/// A taxa da faixa de 800 e a da de 2200, em linha reta entre elas.
const _taxas = {
  MedidaDaPartida.abertura: (0.27, 0.13),
  MedidaDaPartida.meioJogo: (0.16, 0.09),
  MedidaDaPartida.finalDaPartida: (0.16, 0.09),
  MedidaDaPartida.errosGraves: (0.10, 0.04),
  MedidaDaPartida.punir: (0.6, 0.9),
  MedidaDaPartida.converter: (0.6, 0.8),
  MedidaDaPartida.salvar: (0.7, 0.6),
  MedidaDaPartida.relogio: (0.01, 0.02),
};
