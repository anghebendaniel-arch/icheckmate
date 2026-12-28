// O arquivo da análise completa (C02b2): o que o Stockfish viu vai e volta
// inteiro, com a linha, e o que não serve não entra nas contas.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/analise_guardada.dart';
import 'package:icheckmate/dominio/medidas_da_partida.dart';
import 'package:icheckmate/dominio/regua_da_perda.dart';
import 'package:icheckmate/dominio/saida_do_motor.dart';

import '../apoio/partidas_online_de_teste.dart';

const _posicoes = <PosicaoVista>[
  (avaliacao: Avaliacao.centipeoes(35), linha: ['e2e4', 'e7e5', 'g1f3']),
  (avaliacao: Avaliacao.centipeoes(-120), linha: ['e7e8q']),
  (avaliacao: Avaliacao.mate(-3), linha: ['d8h4']),
  (avaliacao: Avaliacao.mate(-1), linha: []),
];

void main() {
  test('uma partida vai e volta, com a linha', () {
    final texto = textoDaVista(_posicoes);
    expect(texto, '35 e2e4 e7e5 g1f3|-120 e7e8q|#-3 d8h4|#-1');
    final lidas = posicoesDoTexto(texto);
    for (final (i, (:avaliacao, :linha)) in _posicoes.indexed) {
      expect(lidas[i].avaliacao, avaliacao);
      expect(lidas[i].linha, linha);
    }
    for (final ruim in ['x e2e4', '35 e2e4||12', '#', '3.5']) {
      expect(() => posicoesDoTexto(ruim), throwsFormatException, reason: ruim);
    }
  });

  test('o arquivo vai e volta, com a data do fim', () {
    final AnaliseGuardada guardada = (
      vistas: {'a': textoDaVista(_posicoes), 'b': deFora},
      terminouEm: DateTime(2026, 12, 27, 10, 40),
    );
    final texto = jsonDaAnalise(guardada);
    expect(texto, contains('"versao":1,"nos":$nosPorPosicao'));
    final lida = analiseDoJson(texto);
    expect(lida.vistas, guardada.vistas);
    expect(lida.terminouEm, guardada.terminouEm);
    final vazia = analiseDoJson(jsonDaAnalise(nenhumaAnalise));
    expect(vazia.vistas, isEmpty);
    expect(vazia.terminouEm, isNull);
  });

  test('outra versão ou outros nós: do zero; cortado ou com um campo errado: '
      'estragado', () {
    final texto = jsonDaAnalise((
      vistas: {'a': '0'},
      terminouEm: DateTime(2026),
    ));
    for (final outro in [
      texto.replaceFirst('"versao":1', '"versao":2'),
      texto.replaceFirst('"nos":$nosPorPosicao', '"nos":10000'),
      '{}',
    ]) {
      expect(analiseDoJson(outro), nenhumaAnalise, reason: outro);
    }
    for (final ruim in [
      texto.substring(0, texto.length - 4),
      '[]',
      texto.replaceFirst('{"a":"0"}', '["a"]'),
      texto.replaceFirst('"a":"0"', '"a":0'),
      texto.replaceFirst(RegExp(r'"terminou":\d+'), '"terminou":"ontem"'),
    ]) {
      expect(() => analiseDoJson(ruim), throwsFormatException, reason: ruim);
    }
  });

  test(
    'as medidas saem do texto: o 1º lance da linha é o melhor; a que não é da '
    'partida não vale, e a de fora vale nada',
    () {
      // 1. e4 e5: o 1º lance perde 17 pontos, a não ser que o motor também o
      // escolhesse.
      final jogo = partida(lances: 'e4 e5');
      (int, int) graves(String texto) {
        final m = medidasDaVista(jogo, texto)![MedidaDaPartida.errosGraves]!;
        return (m.somaX, m.somaN);
      }

      expect(graves('0 d2d4 e7e5|-200 e7e5|-200 g1f3'), (1, 1));
      expect(graves('0 e2e4 e7e5|-200 e7e5|-200 g1f3'), (0, 1));
      expect(medidasDaVista(jogo, '0 d2d4|0 e7e5'), isNull);
      expect(medidasDaVista(jogo, '0 d2d4|x|0'), isNull);
      expect(medidasDaVista(jogo, deFora), nenhumaMedida);

      final outra = partida(lances: 'd4 d5');
      final contadas = medirVistas((
        partidas: [jogo, outra, partida()],
        vistas: {jogo.endereco: '0|0|0', outra.endereco: '0'},
      ));
      expect(contadas.keys, [jogo.endereco]);
    },
  );
}
