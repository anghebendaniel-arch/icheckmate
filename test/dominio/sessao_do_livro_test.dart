// A sessão do Livro (R17): que perguntas ela faz e em que ordem, e o que o treino
// pede. E o que as ligações que o Livro grava não mudam: as medalhas e o treino do
// repertório inteiro.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas_para_montar.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/conta_dos_niveis.dart';
import 'package:icheckmate/dominio/lente_do_livro.dart';
import 'package:icheckmate/dominio/livro_da_abertura.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/dominio/pendentes_do_treino.dart';
import 'package:icheckmate/dominio/sessao_da_variante.dart';
import 'package:icheckmate/dominio/sessao_do_livro.dart';
import 'package:icheckmate/dominio/sugestoes_da_montagem.dart';
import 'package:icheckmate/dominio/treino.dart';
import 'package:icheckmate/telas/montagem_conta.dart';

import '../apoio/lances_de_teste.dart';
import '../apoio/livro_de_teste.dart';
import '../apoio/montagem_de_teste.dart';

void main() {
  final aberturas = baseDeAberturasDeVerdade();
  final base = baseDeLancesDeVerdade();
  final lente = lenteDe(base);

  LivroDaAbertura livro(AberturaParaMontar a, [ArvoreDoRepertorio? arvore]) =>
      livroDe(lente, aberturas, linha: a.lances, cor: a.cor, arvore: arvore);

  /// Uma sessão inteira, com a 1ª sugestão em cada pergunta; pula a pergunta
  /// [pulando], contada de 0.
  ({
    ArvoreDoRepertorio arvore,
    List<PosicaoDaMontagem> perguntas,
    SessaoDoLivro sessao,
  })
  sessaoInteira(
    LivroDaAbertura livro,
    VarianteDoLivro variante, {
    int? pulando,
  }) {
    var arvore = livro.arvore;
    final sessao = SessaoDoLivro(
      livro: livro,
      variante: variante,
      aberturas: aberturas,
      treinados: const {},
    );
    final conta = ContaDaMontagem(livro.montagem, presa: sessao)
      ..comecar(arvore);
    expect(
      conta.faltam,
      min(perguntasPorVez, porMontarNoLivro(livro, variante)),
    );
    final perguntas = <PosicaoDaMontagem>[];
    String? ultimo;
    while (true) {
      final pergunta = conta.proxima(depoisDe: ultimo);
      if (pergunta == null) break;
      // Nunca uma que não está entre as mais prováveis que ainda cabem.
      expect(sessao.aPerguntar(conta.guardados), contains(pergunta.chave));
      conta.caminho.add(pergunta.chave);
      perguntas.add(pergunta);
      if (perguntas.length - 1 == pulando) {
        conta.puladas.add(pergunta.chave);
        conta.refazer(arvore);
        continue;
      }
      final lance = sugestoesDaBase(
        lente,
        pergunta,
        arvore.comLances(pergunta.caminho),
        duracao: lente.duracao.doLance,
      ).aVista.first.lance;
      ultimo = lance.destino;
      arvore = conta.planejar(arvore, pergunta, lance).depois;
      conta.refazer(arvore, respondida: pergunta.chave);
    }
    expect(conta.faltam, 0);
    return (arvore: arvore, perguntas: perguntas, sessao: sessao);
  }

  group('as perguntas', () {
    final london = aberturaDeNome('London System');

    test('8, as mais prováveis entre mestres, com o caminho até elas', () {
      final antes = livro(london);
      final principal = antes.variantes.first;
      final feita = sessaoInteira(antes, principal);
      expect(feita.perguntas, hasLength(perguntasPorVez));
      // Todas as do Livro seguiam a 1ª sugestão: são as 8 primeiras de então.
      final provaveis = [for (final p in principal.posicoes) p.posicao.chance]
        ..sort((a, b) => b.compareTo(a));
      expect(
        feita.perguntas.map((p) => p.chance).reduce(min),
        greaterThanOrEqualTo(provaveis[perguntasPorVez - 1] - 1e-9),
      );
      final depois = livro(london, feita.arvore);
      final alvos = feita.sessao.alvos(depois);
      // As 8 e as 2 da linha de partida.
      expect(alvos, hasLength(10));
      expect(depois.treinadas(alvos), 8);
      expect(feita.sessao.guardadosEm(feita.arvore), 8);
    });

    test('a pulada conta entre as 8, e o que vem depois dela não é '
        'perguntado', () {
      final antes = livro(london);
      final feita = sessaoInteira(antes, antes.variantes.first, pulando: 1);
      final pulada = feita.perguntas[1];
      expect(feita.perguntas, hasLength(perguntasPorVez));
      expect(feita.sessao.guardadosEm(feita.arvore), 7);
      expect(
        feita.perguntas.skip(2).where((p) => p.passouPor(pulada.chave)),
        isEmpty,
      );
    });

    test('uma variante pequena acaba antes das 8, e outra não entra', () {
      final antes = livro(aberturaDeNome('Danish Gambit'));
      final aceita = antes.variantes[1];
      final feita = sessaoInteira(antes, aceita);
      expect(feita.perguntas, hasLength(2));
      final depois = livro(aberturaDeNome('Danish Gambit'), feita.arvore);
      final alvos = feita.sessao.alvos(depois);
      expect(depois.completas(alvos), 1);
      expect(depois.variante(aceita.nome)!.feita(alvos), isTrue);
    });

    test('até o fim da variante: termina, e ela fica completa', () {
      var arvore = livro(london).arvore;
      final nome = livro(london).variantes[2].nome;
      for (var vez = 0; vez < 20; vez++) {
        final agora = livro(london, arvore);
        final variante = agora.variante(nome);
        if (variante == null || porMontarNoLivro(agora, variante) == 0) break;
        arvore = sessaoInteira(agora, variante).arvore;
      }
      final fim = livro(london, arvore).variante(nome)!;
      expect(fim.semLance, 0);
      expect(fim.feita(todosDe(arvore, london.cor)), isTrue);
    });
  });

  group('o treino', () {
    final london = aberturaDeNome('London System');

    test('os guardados agora e, até 8, os que já tinham lance sem treino', () {
      // 3 lances escolhidos antes, sem treino.
      final inicio = livro(london);
      final nome = inicio.variantes.first.nome;
      var arvore = inicio.arvore;
      for (final p in inicio.variantes.first.posicoes.take(3)) {
        arvore = arvore.comLances([...p.posicao.caminho, p.sugerido!]);
      }
      final antes = livro(london, arvore);
      final variante = antes.variante(nome)!;
      final sessao = SessaoDoLivro(
        livro: antes,
        variante: variante,
        aberturas: aberturas,
        treinados: const {},
      );
      final novas = variante.posicoes.where((p) => p.semLance).take(6);
      var depois = arvore;
      for (final p in novas) {
        depois = depois.comLances([...p.posicao.caminho, p.sugerido!]);
      }
      final novos = sessao.ganhosEm(depois).length;
      expect(novos, 6);
      final pedidos = sessao.alvos(livro(london, depois));
      final semTreino = [
        for (final p in variante.posicoes.take(20))
          for (final l in p.guardados) l.id,
      ];
      // 6 novos e os 2 mais comuns dos 3 que esperavam treino, com o caminho.
      expect(semTreino, hasLength(3));
      expect(pedidos, containsAll(semTreino.take(2)));
      expect(pedidos, containsAll(sessao.ganhosEm(depois).map((l) => l.id)));
    });

    test('sem nada a escolher: os 8 primeiros que faltam; completa, todos', () {
      final inicio = livro(london);
      final segunda = inicio.variantes[1];
      final arvore = aprendendo(inicio, quais: (v) => v.nome == segunda.nome);
      final agora = livro(london, arvore);
      final variante = agora.variante(segunda.nome)!;
      expect(porMontarNoLivro(agora, variante), 0);
      final pedidos = alvosDoLivro(agora, variante, const {});
      final primeiros = {
        for (final p in variante.posicoes.take(lancesPorTreino))
          p.guardados.single.id,
      };
      expect(pedidos, containsAll(primeiros));
      expect(pedidos.length, lessThan(variante.posicoes.length));

      final todos = todosDe(arvore, london.cor);
      expect(
        alvosDoLivro(agora, variante, todos),
        containsAll([for (final p in variante.posicoes) p.guardados.single.id]),
      );
    });
  });

  test(
    'as ligações que o Livro grava não mudam as medalhas nem os lances que o '
    'treino do repertório inteiro pede',
    () {
      final consulta = ConsultaDaBase(base, FaixaDeRating.de1400a1599);
      var ligacoes = 0;
      for (final a in aberturasParaMontar) {
        // O mais comum do Livro, pela teoria mais jogada: a duração lê a teoria
        // inteira e não muda as ligações.
        final montagem = MontagemDoRepertorio(
          consulta: LenteDoLivro(consulta),
          linha: a.lances,
          cor: a.cor,
        );
        var com = ArvoreDoRepertorio.vazia.comLances(a.lances);
        var sem = com;
        final respostas = <(PosicaoDaMontagem, LanceDaMontagem)>[];
        montagem
            .andar(
              com,
              corte: 0.003,
              responder: (p) {
                final lance = primeiraSugestao(
                  montagem.consulta,
                  p,
                  com,
                )?.lance;
                if (lance != null) respostas.add((p, lance));
                return lance;
              },
            )
            .ateOFim();
        for (final (p, lance) in respostas.take(60)) {
          com = montagem.planejar(com, 0, p, lance).depois;
          sem = sem.comLances([...p.caminho, lance]);
        }
        ligacoes += com.lances.length - sem.lances.length;
        expect(
          _medalhas(a, consulta, com),
          _medalhas(a, consulta, sem),
          reason: a.nome,
        );
        expect(_pedidos(a, com), _pedidos(a, sem), reason: a.nome);
      }
      expect(ligacoes, greaterThan(20));
    },
  );
}

final _nomes = baseDeAberturasDeVerdade();

/// O que as medalhas mostram: nível, variante, posições e lances guardados.
List<String> _medalhas(
  AberturaParaMontar a,
  ConsultaDaBase consulta,
  ArvoreDoRepertorio arvore,
) {
  final mapa = ContaDosNiveis(
    MontagemDoRepertorio(consulta: consulta, linha: a.lances, cor: a.cor),
    arvore,
    aberturas: _nomes,
  ).deUmaVez();
  return [
    for (final VarianteDoNivel(:nivel, :nome, :chance, :posicoes) in mapa.todas)
      '${nivel.name} ${nome.curto} $chance ${[for (final p in posicoes) '${p.posicao.chave} ${p.guardados.map((l) => l.uci)}']}',
  ];
}

/// As posições e os lances que o treino de tudo pede.
Set<String> _pedidos(AberturaParaMontar a, ArvoreDoRepertorio arvore) {
  final pendentes = PendentesDoTreino(arvore, a.cor, arvore.raiz!);
  final pedidos = {
    for (final l in arvore.lances)
      if (pendentes.contem(l))
        '${arvore.posicaoPorId(l.dePosicaoId)!.chave} ${l.uci}',
  };
  expect(pedidos, hasLength(SessaoDeTreino(arvore, a.cor).total));
  return pedidos;
}
