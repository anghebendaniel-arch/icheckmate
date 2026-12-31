// A montagem presa a uma variante (R14b) com a base do app: as perguntas abaixo
// do corte do nível, o "Voltar" depois de uma troca e o que cada lance grava.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/dominio/sessao_da_variante.dart';
import 'package:icheckmate/dominio/sugestoes_da_montagem.dart';
import 'package:icheckmate/telas/montagem_conta.dart';

import '../apoio/lances_de_teste.dart';
import '../apoio/niveis_de_teste.dart';

void main() {
  final aberturas = baseDeAberturasDeVerdade();
  final base = baseDeLancesDeVerdade();
  final consulta = ConsultaDaBase(base, FaixaDeRating.de1400a1599);

  /// Responde com a 1ª sugestão até o fim da sessão.
  ({ArvoreDoRepertorio arvore, List<PosicaoDaMontagem> perguntas}) responder(
    ArvoreDoRepertorio arvore,
    NivelDaAbertura nivel,
    String nome,
  ) {
    final mapa = mapaDe(
      base,
      aberturas,
      partida: 'e4 c6',
      arvore: arvore,
      consulta: consulta,
    );
    final variante = mapa.variantes[nivel]!.firstWhere(
      (v) => v.nomeNaTela == nome,
    );
    final conta = ContaDaMontagem(
      mapa.montagem,
      presa: SessaoDaVariante(
        treinados: const {},
        mapa: mapa,
        variante: variante,
        aberturas: aberturas,
      ),
    )..comecar(arvore);
    final perguntas = <PosicaoDaMontagem>[];
    expect(conta.faltam, porMontar(mapa, variante));
    var pergunta = conta.proxima();
    while (pergunta != null) {
      conta.caminho.add(pergunta.chave);
      perguntas.add(pergunta);
      final lance = primeiraSugestao(consulta, pergunta, arvore)!.lance;
      arvore = conta.planejar(arvore, pergunta, lance).depois;
      conta.refazer(arvore, respondida: pergunta.chave);
      // Dá para voltar a todas.
      for (final p in perguntas) {
        expect(conta.posicao(p.chave).chave, p.chave);
      }
      pergunta = conta.proxima(depoisDe: lance.destino);
    }
    expect(conta.faltam, 0);
    return (arvore: arvore, perguntas: perguntas);
  }

  test('o Bronze e, na Prata, a Main Line até o lance 7 e a Advance só no 7, '
      'com perguntas abaixo do corte', () {
    var arvore = arvoreCom(['e4 c6']);
    for (final nome in ['2. Nf3', 'Advance Variation', 'Exchange Variation']) {
      arvore = responder(arvore, NivelDaAbertura.bronze, nome).arvore;
    }
    final main = responder(arvore, NivelDaAbertura.prata, 'Main Line');
    List<int> numeros(List<PosicaoDaMontagem> perguntas) => [
      for (final p in perguntas) p.caminho.length ~/ 2 + 1,
    ];
    expect(numeros(main.perguntas), [3, 4, 5, 6, 7]);
    expect(main.perguntas.last.chance, lessThan(NivelDaAbertura.prata.corte));
    final advance = responder(
      main.arvore,
      NivelDaAbertura.prata,
      'Advance Variation',
    );
    expect(numeros(advance.perguntas), [7]);
    // O caminho inteiro até ela está gravado.
    for (final l in advance.perguntas.single.caminho) {
      expect(advance.arvore.lanceGuardado(l.origem, l.uci), isNotNull);
    }
  });

  test('trocar um lance no meio: a linha segue pelo novo, e as respondidas '
      'continuam ao alcance', () {
    var arvore = arvoreCom(['e4 c6']);
    final mapa = mapaDe(
      base,
      aberturas,
      partida: 'e4 c6',
      arvore: arvore,
      consulta: consulta,
    );
    final sessao = SessaoDaVariante(
      treinados: const {},
      mapa: mapa,
      variante: mapa.variantes[NivelDaAbertura.bronze]!.firstWhere(
        (v) => v.nomeNaTela == 'Advance Variation',
      ),
      aberturas: aberturas,
    );
    final conta = ContaDaMontagem(mapa.montagem, presa: sessao)
      ..comecar(arvore);
    // 2… d5, 3… Bf5 e, em vez do 4… e6 da sugestão, 4… h6.
    for (final linha in ['e4 c6 d4 d5', 'e4 c6 d4 d5 e5 Bf5']) {
      final lance = linhaDe(linha).last;
      conta.caminho.add(lance.origem);
      arvore = conta
          .planejar(arvore, conta.posicao(lance.origem), lance)
          .depois;
      conta.refazer(arvore, respondida: lance.origem);
    }
    final quarta = conta.proxima(
      depoisDe: linhaDe('e4 c6 d4 d5 e5 Bf5').last.destino,
    )!;
    expect(quarta.caminho.length ~/ 2 + 1, 4);
    expect(quarta.chance, lessThan(NivelDaAbertura.bronze.corte));
    final h6 = consulta.lugar(quarta.chave).lance('h7h6')!;
    conta.caminho.add(quarta.chave);
    arvore = conta.planejar(arvore, quarta, h6).depois;
    conta.refazer(arvore, respondida: quarta.chave);
    final quinta = conta.proxima(depoisDe: h6.destino)!;
    expect(quinta.passouPor(h6.destino), isTrue);
    for (final chave in conta.caminho) {
      expect(conta.posicao(chave).chave, chave);
    }
  });
}
