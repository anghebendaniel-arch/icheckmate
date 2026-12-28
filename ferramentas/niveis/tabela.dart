/// A tabela por rating (C02b1): o alisamento e o texto, que o
/// lib/dominio/tabela_de_niveis.dart lê.
library;

import 'package:icheckmate/dominio/medidas_da_partida.dart';
import 'package:icheckmate/dominio/regua_da_perda.dart';
import 'package:icheckmate/dominio/tabela_de_niveis.dart';

import 'analise.dart';
import 'comum.dart';

/// As taxas de [contagens] (faixas vizinhas, do menor rating ao maior) sem
/// nenhuma fora de ordem: as que saem dela viram uma só, com peso Σn. Faixa sem
/// caso fica com a da vizinha de baixo ou, sem ela, a de cima; nula se nenhuma
/// tem caso.
List<double>? alisar(List<ContagemDaMedida> contagens, {required bool sobe}) {
  final blocos = <({int x, int n, int faixas})>[];
  for (final contagem in contagens) {
    if (contagem.somaN == 0 && blocos.isNotEmpty) {
      final (:x, :n, :faixas) = blocos.removeLast();
      blocos.add((x: x, n: n, faixas: faixas + 1));
      continue;
    }
    var bloco = (x: contagem.somaX, n: contagem.somaN, faixas: 1);
    while (blocos.isNotEmpty && _foraDeOrdem(blocos.last, bloco, sobe: sobe)) {
      final antes = blocos.removeLast();
      bloco = (
        x: antes.x + bloco.x,
        n: antes.n + bloco.n,
        faixas: antes.faixas + bloco.faixas,
      );
    }
    blocos.add(bloco);
  }
  if (blocos.last.n == 0) return null;
  return [
    for (final (:x, :n, :faixas) in blocos)
      for (var i = 0; i < faixas; i++) x / n,
  ];
}

/// Compara em inteiros (x₁/n₁ com x₂/n₂), sem arredondar. Bloco vazio, só o
/// primeiro, sempre se junta ao seguinte.
bool _foraDeOrdem(
  ({int x, int n, int faixas}) a,
  ({int x, int n, int faixas}) b, {
  required bool sobe,
}) {
  if (a.n == 0) return true;
  final diferenca = b.x * a.n - a.x * b.n;
  return sobe ? diferenca < 0 : diferenca > 0;
}

/// O texto da tabela. A mesma entrada dá sempre os mesmos bytes, fora a data.
String escreverTabela(
  List<SomaDaCelula> somas, {
  required String mes,
  required String rede,
  required int porCelula,
  required String data,
}) {
  exigirTodasAsCelulas([for (final s in somas) s.partidas], 'analisada');
  final texto = StringBuffer()
    ..write('#formato\t$versaoDaTabela\n')
    ..write('#mes\t$mes\n')
    ..write('#nos\t$nosPorPosicao\n')
    ..write('#rede\t$rede\n')
    ..write('#partidas_por_celula\t$porCelula\n')
    ..write('#data\t$data\n')
    ..write('$colunasDaTabela\n');
  for (final medida in MedidaDaPartida.values) {
    for (final ritmo in RitmoDaTabela.values) {
      final contagens = contagensDoRitmo(somas, medida, ritmo);
      final alisadas = alisar(contagens, sobe: medida.sobeComORating);
      if (alisadas == null) {
        throw ErroDosNiveis(
          'Nenhum caso de "${medida.texto}" em ${nomeDoRitmo(ritmo)}, em faixa '
          'nenhuma: faltam partidas',
        );
      }
      for (final (faixa, c) in contagens.indexed) {
        texto.writeAll([
          medida.texto,
          ritmo.texto,
          inicioDaFaixa(faixa),
          c.partidas,
          c.somaX,
          c.somaN,
          c.margem?.toStringAsFixed(6) ?? '-',
          alisadas[faixa].toStringAsFixed(6),
        ], '\t');
        texto.write('\n');
      }
    }
  }
  return texto.toString();
}

/// As contagens de [medida], da menor faixa à maior.
List<ContagemDaMedida> contagensDoRitmo(
  List<SomaDaCelula> somas,
  MedidaDaPartida medida,
  RitmoDaTabela ritmo,
) => [
  for (var faixa = 0; faixa < faixasDaTabela; faixa++)
    somas[celulas.indexOf((ritmo: ritmo, faixa: faixa))].medidas[medida]!,
];
