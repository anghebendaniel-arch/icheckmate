// A tabela por rating que vai no app (C02b2): a coluna alisada bate com a função
// da ferramenta, no sentido de cada medida, e o relógio é o corrigido em 28/12.
import 'dart:io';

import 'package:dartchess/dartchess.dart' show Move;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/analise_guardada.dart';
import 'package:icheckmate/dominio/leitura_de_partidas.dart';
import 'package:icheckmate/dominio/medidas_da_partida.dart';
import 'package:icheckmate/dominio/tabela_de_niveis.dart';

import '../../ferramentas/niveis/tabela.dart';
import '../apoio/esperado_do_stockfish.dart';
import '../apoio/partidas_do_stockfish.dart';

void main() {
  final arquivo = File('assets/niveis/niveis_por_rating.tsv');
  final tabela = TabelaDeNiveis.ler(arquivo.readAsStringSync());

  test('as 128 linhas batem com o alisamento, no sentido de cada medida', () {
    var linhas = 0;
    for (final medida in MedidaDaPartida.values) {
      for (final ritmo in RitmoDaTabela.values) {
        final daTabela = [
          for (var f = 0; f < faixasDaTabela; f++)
            tabela.linha(medida, ritmo, f),
        ];
        final alisadas = alisar([
          for (final l in daTabela)
            ContagemDaMedida(
              partidas: l.partidas,
              somaX: l.somaX,
              somaN: l.somaN,
              somaXX: 0,
              somaXN: 0,
              somaNN: 0,
            ),
        ], sobe: medida.sobeComORating)!;
        for (final (f, l) in daTabela.indexed) {
          linhas++;
          expect(
            l.alisada.toStringAsFixed(6),
            alisadas[f].toStringAsFixed(6),
            reason: '${medida.name}, ${ritmo.name}, faixa $f',
          );
        }
      }
    }
    expect(linhas, 128);
  });

  test('é a execução completa de 28/12, com o relógio corrigido', () {
    expect((tabela.mes, tabela.partidasPorCelula), ('2026-11', 1000));
    expect(
      [
        for (var f = 0; f < faixasDaTabela; f++)
          tabela.linha(MedidaDaPartida.relogio, RitmoDaTabela.blitz, f).alisada,
      ],
      [
        0.043289, 0.045310, 0.051751, 0.053468, //
        0.055923, 0.055923, 0.079595, 0.103318,
      ],
    );
  });

  test('o esperado do cenário analise_de_verdade é das partidas dele', () {
    expect(partidasDoStockfish.length, greaterThanOrEqualTo(20));
    expect(esperadoDoStockfish, hasLength(partidasDoStockfish.length));
    for (final (n, partida) in partidasDoStockfish.indexed) {
      final posicoes = posicoesDaPartida(partida.sans);
      final esperadas = posicoesDoTexto(esperadoDoStockfish[n]);
      expect(esperadas, hasLength(posicoes.length), reason: 'partida $n');
      for (final (i, vista) in esperadas.indexed) {
        // Só no fim do jogo não há melhor lance; nos outros, ele é legal.
        final posicao = posicoes[i];
        expect(vista.linha.isEmpty, posicao.isGameOver, reason: '$n, $i');
        if (vista.linha case [final uci]) {
          expect(posicao.isLegal(Move.parse(uci)!), isTrue, reason: '$n, $i');
        }
      }
    }
  });
}
