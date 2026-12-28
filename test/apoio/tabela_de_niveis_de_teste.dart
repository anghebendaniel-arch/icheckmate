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
