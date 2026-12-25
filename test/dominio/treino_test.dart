// Motor do treino (T01a): a ordem das perguntas nas amostras do Chess Prep,
// com os números contados pelo chat em 23/12 com um protótipo (python-chess),
// as regras da resposta, os casos de borda, o círculo e o custo.
import 'dart:io' as io;
import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/treino.dart';

import '../apoio/arvore_do_pgn.dart';
import '../apoio/caro_kann_do_treino.dart';

const brancas = CorDoRepertorio.brancas;
const pretas = CorDoRepertorio.pretas;

ArvoreDoRepertorio _amostra(String nome) => arvoreDoPgn(
  lerPgn(io.File('test/amostras/chess_prep/$nome').readAsStringSync()),
);
final italiana = _amostra('amostra-italiana-brancas.pgn');
final albin = _amostra('amostra-albin-pretas.pgn');

/// 1. Nf3 Nf6 2. Ng1 Ng8 (volta à inicial) e, no lugar de 2… Ng8, 2… d5 3. d4.
/// Montada à mão: o leitor de PGN não grava o lance que repete.
final circulo = () {
  final posicoes = <String, PosicaoDaArvore>{};
  final lances = <LanceDaArvore>[];
  void jogar(String sans) {
    Position p = Chess.initial;
    for (final san in sans.split(' ')) {
      final lance = normalizarLance(p, p.parseSan(san)!)!;
      final [de, para] = [
        for (final chave in [chaveDaPosicao(p), lance.chaveDeDestino])
          posicoes.putIfAbsent(
            chave,
            () => PosicaoDaArvore(id: posicoes.length + 1, chave: chave),
          ),
      ];
      p = lance.destino;
      if (lances.any((l) => l.dePosicaoId == de.id && l.uci == lance.uci)) {
        continue;
      }
      lances.add(
        LanceDaArvore(
          id: lances.length + 1,
          dePosicaoId: de.id,
          paraPosicaoId: para.id,
          uci: lance.uci,
          san: san,
          ordem: lances.length + 1,
        ),
      );
    }
  }

  jogar('Nf3 Nf6 Ng1 Ng8');
  jogar('Nf3 Nf6 Ng1 d5 d4');
  return ArvoreDoRepertorio(posicoes.values, lances);
}();

/// A linha guardada com estes lances, a partir da inicial.
LinhaDoEstudo linhaDe(ArvoreDoRepertorio arvore, String sans) {
  var linha = LinhaDoEstudo.inicial;
  for (final san in sans.split(' ')) {
    linha = linha.com(
      linha.lancesDaPosicao(arvore).singleWhere((l) => l.san == san),
    );
  }
  return linha;
}

int idDe(ArvoreDoRepertorio arvore, String sans) =>
    linhaDe(arvore, sans).lances.last.id;

/// Os lances guardados que saem de posições em que joga [cor].
Set<int> lancesDaCor(ArvoreDoRepertorio arvore, CorDoRepertorio cor) => {
  for (final l in arvore.lances)
    if (arvore.posicaoPorId(l.dePosicaoId)!.chave.split(' ')[1] ==
        (cor == brancas ? 'w' : 'b'))
      l.id,
};

/// O que se jogou numa linha: com quantos meios-lances ela começou, o que a
/// pessoa respondeu e quantos lances da cor dela o app jogou sozinho.
class Linha {
  Linha(this.comeco);
  final int comeco;
  final perguntas = <String>[];
  int seusPeloApp = 0;
}

typedef Escolha = LanceDaArvore Function(List<LanceDaArvore> pendentes);

/// Joga a sessão até o fim e confere, em toda sessão: nenhum lance pedido
/// duas vezes, nada faltando, as linhas contadas e as saídas em 0. Com
/// [conferirSaidas], a cada passo as saídas abertas são comparadas com uma
/// busca simples.
List<Linha> jogarTudo(
  SessaoDeTreino s, {
  Escolha? escolher,
  Set<int>? alvos,
  bool conferirSaidas = true,
}) {
  final seus = lancesDaCor(s.arvore, s.cor);
  final faltam = alvos == null ? seus : seus.intersection(alvos);
  final linhas = [Linha(s.linha.lances.length)];
  final linhasNoComeco = s.totalDeLinhas;
  final respondidos = <int>{};
  if (conferirSaidas) _conferirSaidas(s, faltam);
  var passos = 0;
  while (s.vez is! FimDoTreino) {
    expect(++passos, lessThan(20000), reason: 'a sessão não anda');
    switch (s.vez) {
      case VezDoApp():
        if (seus.contains(s.jogarDoApp().id)) linhas.last.seusPeloApp++;
      case SuaVez():
        final pendentes = [
          for (final l in s.linha.lancesDaPosicao(s.arvore))
            if (faltam.contains(l.id)) l,
        ];
        final lance = escolher == null ? pendentes.first : escolher(pendentes);
        final retorno = s.responder(Move.parse(lance.uci)!);
        expect((retorno as LanceRespondido).resposta.lance.id, lance.id);
        expect(respondidos.add(lance.id), isTrue);
        faltam.remove(lance.id);
        linhas.last.perguntas.add(lance.san);
        if (conferirSaidas) _conferirSaidas(s, faltam);
      case FimDaLinha(:final comecoDaProxima):
        s.proximaLinha();
        expect(s.linha.lances, hasLength(comecoDaProxima));
        linhas.add(Linha(comecoDaProxima));
        expect(s.linhaAtual, linhas.length);
      case FimDoTreino():
    }
  }
  expect(s.faltam, 0);
  expect(s.respostas.map((r) => r.lance.id).toSet(), respondidos);
  expect(respondidos, hasLength(s.total));
  expect(s.certos, s.total);
  expect(s.aRever, 0);
  expect(s.linhaAtual, linhas.length);
  expect(s.totalDeLinhas, linhas.length);
  if (escolher == null) expect(linhasNoComeco, linhas.length);
  expect(s.saidasAbertas.values, everyElement(0));
  return linhas;
}

/// Nenhuma saída negativa, e aberta é só a posição de onde uma busca simples
/// acha um lance de [faltam].
void _conferirSaidas(SessaoDeTreino s, Set<int> faltam) {
  final arvore = s.arvore;
  final saidas = s.saidasAbertas;
  final comPendente = <int>{};
  final fila = [
    for (final id in faltam)
      if (saidas.containsKey(arvore.lancePorId(id)!.dePosicaoId))
        arvore.lancePorId(id)!.dePosicaoId,
  ];
  while (fila.isNotEmpty) {
    final id = fila.removeLast();
    if (!comPendente.add(id)) continue;
    for (final l in arvore.lancesQueChegam(arvore.posicaoPorId(id)!)) {
      // Na árvore do círculo, só o 2… Ng8 volta.
      if (identical(arvore, circulo) && l.san == 'Ng8') continue;
      if (saidas.containsKey(l.dePosicaoId)) fila.add(l.dePosicaoId);
    }
  }
  expect(saidas.values, everyElement(isNonNegative));
  expect({
    for (final MapEntry(:key, :value) in saidas.entries)
      if (value > 0) key,
  }, comPendente);
}

List<int> comecos(List<Linha> linhas) => [for (final l in linhas) l.comeco];
List<String> perguntas(List<Linha> linhas) => [
  for (final l in linhas) l.perguntas.join(' '),
];

Matcher treinado(String san, ResultadoDoLance resultado, {String? no}) =>
    isA<LanceTreinado>()
        .having((r) => r.lance.san, 'san', san)
        .having((r) => r.resultado, 'resultado', resultado)
        .having((r) => r.jogadoNoLugar, 'jogadoNoLugar', no);

void main() {
  group('ordem das perguntas', () {
    test('Italiana, Brancas, do começo: 45 lances, 7 linhas', () {
      final s = SessaoDeTreino(italiana, brancas);
      expect((s.total, s.faltam), (45, 45));
      expect((s.linhaAtual, s.totalDeLinhas), (1, 7));
      final linhas = jogarTudo(s);
      expect(comecos(linhas), [0, 5, 5, 5, 3, 4, 1]);
      expect(
        perguntas(linhas).first,
        'e4 Nf3 Bc4 c3 d4 cxd4 Bd2 Nbxd2 exd5 Qb3 O-O Rfe1 a4',
      );
      expect(perguntas(linhas)[5], 'd4 Bd3 Nxe5');
    });

    test('Italiana desde 3. Bc4 (vez das pretas): 26 lances, 4 linhas', () {
      final comeco = linhaDe(italiana, 'e4 e5 Nf3 Nc6 Bc4');
      final s = SessaoDeTreino(italiana, brancas, comeco: comeco);
      expect(s.total, 26);
      expect(s.linha.lances, comeco.lances);
      expect(s.vez, isA<VezDoApp>());
      expect(comecos(jogarTudo(s, alvos: _adiante(s))), [5, 5, 5, 5]);
    });

    test('Albin, Pretas, do começo: 25 lances, 7 linhas; a 6ª pede só Nc6', () {
      final s = SessaoDeTreino(albin, pretas);
      expect(s.total, 25);
      final linhas = jogarTudo(s);
      expect(comecos(linhas), [0, 10, 8, 6, 7, 6, 6]);
      expect(perguntas(linhas)[5], 'Nc6');
    });

    test('Albin desde 4. e3: com Nc6 primeiro, a 2ª linha pede Bb4+', () {
      final comeco = linhaDe(albin, 'd4 d5 c4 e5 dxe5 d4 e3');
      SessaoDeTreino nova() => SessaoDeTreino(albin, pretas, comeco: comeco);
      final s = nova();
      expect((s.total, s.totalDeLinhas), (8, 2));
      expect(s.vez, isA<SuaVez>());
      expect(comecos(jogarTudo(s, alvos: _adiante(s))), [7, 7]);

      final outra = nova();
      expect(outra.dica().san, 'Bb4+');
      expect(
        (outra.responder(Move.parse('b8c6')!) as LanceRespondido).resposta,
        treinado('Nc6', ResultadoDoLance.comDica),
      );
      while (outra.vez is! FimDaLinha) {
        outra.vez is VezDoApp
            ? outra.jogarDoApp()
            : outra.responder(Move.parse(outra.dica().uci)!);
      }
      expect((outra.vez as FimDaLinha).comecoDaProxima, 7);
      outra.proximaLinha();
      expect(outra.linhaAtual, 2);
      final faltam = outra.faltam;
      expect(outra.responder(Move.parse('b8c6')!), isA<JaTreinado>());
      expect((outra.faltam, outra.aRever), (faltam, outra.respostas.length));
      expect(outra.linha.lances, hasLength(7));
      expect(outra.verResposta().san, 'Bb4+');
    });

    test('Italiana com 2 alvos: 2 linhas, e o app joga os outros 9', () {
      final alvos = {
        idDe(italiana, 'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d4 exd4 cxd4'),
        idDe(italiana, 'e4 c5 Nf3 d6 d4 cxd4 Nxd4 Nf6 Nc3 a6 Be3'),
      };
      final s = SessaoDeTreino(italiana, brancas, alvos: alvos);
      final linhas = jogarTudo(s, alvos: alvos);
      expect(comecos(linhas), [0, 1]);
      expect(perguntas(linhas), ['cxd4', 'Be3']);
      expect(linhas.fold(0, (n, l) => n + l.seusPeloApp), 9);
    });

    test('65.536 caminhos: 50 lances e 25 linhas de cada cor', () {
      final arvore = arvoreDoPgn(muitasTransposicoes());
      expect(arvore.lances, hasLength(100));
      for (final cor in CorDoRepertorio.values) {
        final s = SessaoDeTreino(arvore, cor);
        expect(s.total, 50);
        expect(jogarTudo(s), hasLength(25));
      }
    });
  });

  group('sorteio', () {
    Set<int> linhasDe(ArvoreDoRepertorio arvore, CorDoRepertorio cor) => {
      for (var i = 0; i < 200; i++)
        jogarTudo(
          SessaoDeTreino(arvore, cor, sorteio: Random(i)),
          conferirSaidas: false,
        ).length,
    };

    test('Italiana: 7 linhas em toda semente', () {
      expect(linhasDe(italiana, brancas), {7});
    });

    test('Albin: 6 ou 7 linhas', () {
      expect(linhasDe(albin, pretas), {6, 7});
    });

    test('Albin, com escolha ao acaso nas bifurcações da pessoa', () {
      for (var i = 0; i < 200; i++) {
        final acaso = Random(1000 + i);
        jogarTudo(
          SessaoDeTreino(albin, pretas, sorteio: Random(i)),
          escolher: (p) => p[acaso.nextInt(p.length)],
        );
      }
    });

    test('alvos parciais ao acaso: todos respondidos, saídas em 0', () {
      final transposicoes = arvoreDoPgn(muitasTransposicoes());
      for (final (arvore, cor) in [
        (italiana, brancas),
        (albin, pretas),
        (transposicoes, brancas),
        (transposicoes, pretas),
        (circulo, brancas),
        (circulo, pretas),
      ]) {
        for (var i = 0; i < 20; i++) {
          final acaso = Random(i);
          final alvos = {
            for (final l in arvore.lances)
              if (acaso.nextInt(4) == 0) l.id,
          };
          final s = SessaoDeTreino(arvore, cor, alvos: alvos, sorteio: acaso);
          if (s.total == 0) continue;
          jogarTudo(s, alvos: alvos);
        }
      }
    });
  });

  group('círculo', () {
    test('de Brancas: 1 linha', () {
      final linhas = jogarTudo(SessaoDeTreino(circulo, brancas));
      expect(comecos(linhas), [0]);
      expect(perguntas(linhas), ['Nf3 Ng1 d4']);
    });

    test('de Pretas: o lance que volta é pedido, e a linha acaba nele', () {
      final linhas = jogarTudo(SessaoDeTreino(circulo, pretas));
      expect(comecos(linhas), [0, 3]);
      expect(perguntas(linhas), ['Nf6 Ng8', 'd5']);
    });

    test('começo que dá a volta: vale o começo, e a repetição do fim não', () {
      final comeco = linhaDe(circulo, 'Nf3 Nf6 Ng1 Ng8');
      final deBrancas = jogarTudo(
        SessaoDeTreino(circulo, brancas, comeco: comeco),
      );
      expect(comecos(deBrancas), [4]);
      expect(perguntas(deBrancas), ['Nf3 Ng1 d4']);
      final dePretas = jogarTudo(
        SessaoDeTreino(circulo, pretas, comeco: comeco),
      );
      expect(comecos(dePretas), [4, 7]);
      expect(perguntas(dePretas), ['Nf6 Ng8', 'd5']);
    });

    test('começo cujo último lance é marcado: a 1ª pergunta sai', () {
      // Daqui, a volta só se fecha em 1… Nf6, o último lance do começo.
      final s = SessaoDeTreino(
        circulo,
        brancas,
        comeco: linhaDe(circulo, 'Nf3 Nf6'),
      );
      expect(s.vez, isA<SuaVez>());
      expect(s.total, 3);
      while (s.vez is! FimDoTreino) {
        switch (s.vez) {
          case VezDoApp():
            s.jogarDoApp();
          case SuaVez():
            s.responder(Move.parse(s.dica().uci)!);
          case FimDaLinha():
            s.proximaLinha();
          case FimDoTreino():
        }
      }
      expect(s.respostas.map((r) => r.lance.san), ['Ng1', 'Nf3', 'd4']);
      expect((s.linhaAtual, s.totalDeLinhas), (2, 2));
      expect(s.saidasAbertas.values, everyElement(0));
    });
  });

  group('regras da resposta', () {
    final e4 = Move.parse('e2e4')!;
    final d4 = Move.parse('d2d4')!;
    final c4 = Move.parse('c2c4')!;
    late SessaoDeTreino s;
    setUp(() => s = SessaoDeTreino(italiana, brancas));

    void termina(ResultadoDoLance resultado, {String? no}) {
      final r = s.responder(e4) as LanceRespondido;
      expect(r.resposta, treinado('e4', resultado, no: no));
      expect(r.resposta.indice, 0);
      expect(s.respostas, [r.resposta]);
      final certo = resultado == ResultadoDoLance.certo;
      expect((s.certos, s.aRever), certo ? (1, 0) : (0, 1));
      expect(s.faltam, 44);
      expect(s.linha.lances.single.san, 'e4');
    }

    test('certo de primeira', () => termina(ResultadoDoLance.certo));

    test('erro e depois certo: fora do repertório, com o SAN', () {
      final r = s.responder(d4);
      expect(r, isA<ForaDoRepertorio>().having((f) => f.san, 'san', 'd4'));
      expect(s.linha.naInicial, isTrue);
      termina(ResultadoDoLance.errado, no: 'd4');
    });

    test('dois erros na mesma pergunta contam um, com o 1º lance', () {
      s.responder(d4);
      s.responder(c4);
      expect(s.aRever, 1);
      termina(ResultadoDoLance.errado, no: 'd4');
    });

    test('dica e depois erro: com dica, guardando o lance', () {
      expect(s.dica().san, 'e4');
      expect(s.dica().san, 'e4');
      s.responder(d4);
      termina(ResultadoDoLance.comDica, no: 'd4');
    });

    test('erro e depois dica e resposta: errado', () {
      s.responder(d4);
      s.dica();
      s.verResposta();
      termina(ResultadoDoLance.errado, no: 'd4');
    });

    test('dica e depois resposta: resposta, mesmo com erro depois', () {
      s.dica();
      expect(s.verResposta().san, 'e4');
      s.responder(d4);
      s.dica();
      termina(ResultadoDoLance.resposta, no: 'd4');
    });

    test('dica, erro e depois resposta: com dica', () {
      s.dica();
      s.responder(d4);
      s.verResposta();
      termina(ResultadoDoLance.comDica, no: 'd4');
    });

    test('o motor (E01b) conta uma vez, como a dica, e a pergunta seguinte '
        'começa limpa', () {
      expect(s.abrirOMotor(), isTrue);
      expect(s.aRever, 1);
      expect(s.abrirOMotor(), isFalse);
      expect(s.aRever, 1);
      termina(ResultadoDoLance.comDica);
    });

    test('o motor não muda o que já foi decidido; a resposta vista depois '
        'dele, sim', () {
      s.responder(d4);
      expect(s.abrirOMotor(), isFalse);
      termina(ResultadoDoLance.errado, no: 'd4');
    });

    test('motor e depois resposta: resposta, mesmo com erro depois', () {
      s.abrirOMotor();
      s.verResposta();
      expect(s.abrirOMotor(), isFalse);
      s.responder(d4);
      termina(ResultadoDoLance.resposta, no: 'd4');
    });

    test('motor e depois erro: com dica, guardando o lance', () {
      s.abrirOMotor();
      s.responder(d4);
      termina(ResultadoDoLance.comDica, no: 'd4');
    });

    test('o motor fora da vez da pessoa: StateError', () {
      final pretas = SessaoDeTreino(s.arvore, CorDoRepertorio.pretas);
      expect(pretas.vez, isA<VezDoApp>());
      expect(pretas.abrirOMotor, throwsStateError);
    });

    test('lance ilegal não conta', () {
      expect(s.responder(Move.parse('e2e5')!), isA<LanceIlegal>());
      expect(s.aRever, 0);
      termina(ResultadoDoLance.certo);
    });

    test('lance que repete posição é fora do repertório', () {
      final arvore = arvoreDoPgn(lerPgn('1. Nf3 Nf6 2. Ng1 d5 *'));
      final sessao = SessaoDeTreino(
        arvore,
        pretas,
        comeco: linhaDe(arvore, 'Nf3 Nf6 Ng1'),
      );
      final r = sessao.responder(Move.parse('f6g8')!);
      expect(r, isA<ForaDoRepertorio>().having((f) => f.san, 'san', 'Ng8'));
    });

    test('guardado, mas fora dos alvos: não conta e a pergunta continua', () {
      final comeco = linhaDe(italiana, 'e4 e5 Nf3 Nf6');
      final sessao = SessaoDeTreino(
        italiana,
        brancas,
        comeco: comeco,
        alvos: {idDe(italiana, 'e4 e5 Nf3 Nf6 d4')},
      );
      final r = sessao.responder(Move.parse('f3e5')!);
      expect(r, isA<JaTreinado>().having((j) => j.lance.san, 'san', 'Nxe5'));
      expect((sessao.faltam, sessao.aRever), (1, 0));
      expect(sessao.linha.lances, hasLength(4));
      final certo = sessao.responder(d4) as LanceRespondido;
      expect(certo.resposta, treinado('d4', ResultadoDoLance.certo));
      expect(certo.resposta.indice, 4);
      // Depois do último, é o fim do treino, não o da linha.
      expect(sessao.vez, isA<FimDoTreino>());
      expect((sessao.linhaAtual, sessao.totalDeLinhas), (1, 1));
    });

    test('roque com o rei na casa final e na torre', () {
      final comeco = linhaDe(
        italiana,
        'e4 e5 Nf3 Nc6 Bc4 Bc5 c3 Nf6 d4 exd4 cxd4 Bb4+ Bd2 Bxd2+ Nbxd2 d5 '
        'exd5 Nxd5 Qb3 Nce7',
      );
      for (final uci in ['e1g1', 'e1h1']) {
        final sessao = SessaoDeTreino(italiana, brancas, comeco: comeco);
        final r = sessao.responder(Move.parse(uci)!) as LanceRespondido;
        expect(r.resposta, treinado('O-O', ResultadoDoLance.certo));
      }
    });

    test('promoção: sem peça, ilegal; dama, fora; cavalo, certo', () {
      final sessao = SessaoDeTreino(
        albin,
        pretas,
        comeco: linhaDe(
          albin,
          'd4 d5 c4 e5 dxe5 d4 e3 Bb4+ Bd2 dxe3 Bxb4 exf2+ Ke2',
        ),
      );
      expect(sessao.responder(Move.parse('f2g1')!), isA<LanceIlegal>());
      expect(sessao.aRever, 0);
      expect(
        sessao.responder(Move.parse('f2g1q')!),
        isA<ForaDoRepertorio>().having((f) => f.san, 'san', 'fxg1=Q'),
      );
      final r = sessao.responder(Move.parse('f2g1n')!) as LanceRespondido;
      expect(
        r.resposta,
        treinado('fxg1=N+', ResultadoDoLance.errado, no: 'fxg1=Q'),
      );
    });

    test('parar no meio: o placar já conta a pergunta aberta, e as '
        'respostas não', () {
      s.responder(e4);
      s.jogarDoApp();
      expect((s.certos, s.aRever, s.faltam), (1, 0, 44));
      s.dica();
      expect((s.certos, s.aRever, s.faltam), (1, 1, 44));
      expect(s.respostas.single.lance.san, 'e4');
      expect((s.linhaAtual, s.totalDeLinhas), (1, 7));
      expect(s.linha.lances.map((l) => l.san), ['e4', 'e5']);
    });

    test('fora da vez: StateError', () {
      expect(s.jogarDoApp, throwsStateError);
      expect(s.proximaLinha, throwsStateError);
      s.responder(e4);
      expect(() => s.responder(d4), throwsStateError);
      expect(s.dica, throwsStateError);
      expect(s.verResposta, throwsStateError);
      expect((s.aRever, s.linha.lances.length), (0, 1));
      jogarTudo(s = SessaoDeTreino(circulo, brancas));
      expect(s.jogarDoApp, throwsStateError);
      expect(s.proximaLinha, throwsStateError);
      expect(() => s.responder(e4), throwsStateError);
    });
  });

  group('casos de borda', () {
    test('nada a pedir: tudo 0 e fim do treino', () {
      final soE4 = arvoreDoPgn(lerPgn('1. e4 *'));
      for (final s in [
        SessaoDeTreino(ArvoreDoRepertorio.vazia, brancas),
        SessaoDeTreino(soE4, pretas),
        SessaoDeTreino(soE4, brancas, comeco: linhaDe(soE4, 'e4')),
        SessaoDeTreino(italiana, brancas, alvos: const {}),
      ]) {
        expect((s.total, s.faltam, s.certos, s.aRever), (0, 0, 0, 0));
        expect((s.linhaAtual, s.totalDeLinhas), (0, 0));
        expect(s.vez, isA<FimDoTreino>());
        expect(s.respostas, isEmpty);
      }
    });

    test('alvo que não existe, do adversário ou fora do alcance: ignorado', () {
      final s = SessaoDeTreino(
        italiana,
        brancas,
        comeco: linhaDe(italiana, 'e4 e5'),
        alvos: {
          -1,
          idDe(italiana, 'e4'),
          idDe(italiana, 'e4 c5 Nf3'),
          idDe(italiana, 'e4 e5 Nf3 Nc6'),
          idDe(italiana, 'e4 e5 Nf3 Nc6 Bc4'),
        },
      );
      expect((s.total, s.totalDeLinhas), (1, 1));
      expect((s.vez as VezDoApp).lance.san, 'Nf3');
    });

    test('começo com um lance que saiu da árvore: cortado', () {
      final comeco = linhaDe(italiana, 'e4 e5 Nf3 Nf6');
      final sem = ArvoreDoRepertorio(
        italiana.posicoes,
        italiana.lances.where((l) => l.id != comeco.lances[2].id),
      );
      final s = SessaoDeTreino(sem, pretas, comeco: comeco);
      expect(s.linha.lances.map((l) => l.san), ['e4', 'e5']);
      expect(s.total, 0); // Só o 2. Nf3 saía dali.
      expect(s.vez, isA<FimDoTreino>());
    });
  });

  group('tamanho (T16)', () {
    /// Joga até o fim; [primeiro]: a resposta da 1ª pergunta (as outras, sempre
    /// o 1º que falta). Confere, a cada passo, que faltam e linhas batem.
    void jogar(SessaoDeTreino s, {String? primeiro}) {
      while (s.vez is! FimDoTreino) {
        expect(s.faltam, s.total - s.respostas.length);
        expect(s.faltam, greaterThan(0));
        expect(s.paraDepois, isEmpty);
        switch (s.vez) {
          case VezDoApp():
            s.jogarDoApp();
          case FimDaLinha():
            s.proximaLinha();
          case SuaVez():
            final uci = s.respostas.isEmpty && primeiro != null
                ? primeiro
                : s.dica().uci;
            expect(s.responder(Move.parse(uci)!), isA<LanceRespondido>());
          case FimDoTreino():
        }
      }
      expect(s.faltam, 0);
      expect(s.linhaAtual, s.totalDeLinhas);
      expect(s.paraDepois, hasLength(s.pendentes));
    }

    test('acaba no fim da linha em que chega ao tamanho, e o que falta fica '
        'para depois', () {
      for (final (arvore, cor, tamanho, linhas, lances, restam) in [
        (italiana, brancas, 20, 2, 22, 23),
        (italiana, brancas, 45, 7, 45, 0),
        (italiana, brancas, 50, 7, 45, 0),
        (italiana, brancas, null, 7, 45, 0),
        (albin, pretas, 20, 4, 20, 5),
        (albin, pretas, 10, 1, 10, 15),
        (defesasDoTreino(), pretas, 20, 3, 21, 5),
      ]) {
        final s = SessaoDeTreino(arvore, cor, tamanho: tamanho);
        final reason = '${arvore.lances.length} lances, $tamanho';
        expect((s.totalDeLinhas, s.total), (linhas, lances), reason: reason);
        jogar(s);
        expect(
          (s.linhaAtual, s.respostas.length, s.pendentes),
          (linhas, lances, restam),
          reason: reason,
        );
      }
    });

    test('a pessoa escolhe outro lance: o total é recontado com as '
        'linhas', () {
      final s = SessaoDeTreino(defesasDoTreino(), pretas, tamanho: 20)
        ..jogarDoApp();
      expect((s.totalDeLinhas, s.total, s.faltam), (3, 21, 21));
      s.responder(Move.parse('e7e6')!);
      expect((s.totalDeLinhas, s.total, s.faltam), (4, 26, 25));
      jogar(s);
      expect((s.respostas.length, s.pendentes), (26, 0));
    });

    test('o tamanho atingido no meio não corta a linha, nem com alvos', () {
      final s = SessaoDeTreino(
        italiana,
        brancas,
        tamanho: 1,
        alvos: {
          idDe(italiana, 'e4'),
          idDe(italiana, 'e4 e5 Nf3'),
          idDe(italiana, 'e4 c5 Nf3'),
        },
      );
      expect((s.totalDeLinhas, s.total), (1, 2));
      jogar(s);
      expect(s.paraDepois, {idDe(italiana, 'e4 c5 Nf3')});
    });

    test('blocos seguidos pedem cada lance uma vez só e acabam, com escolhas '
        'e sorteios ao acaso, também com círculo', () {
      for (var semente = 0; semente < 60; semente++) {
        final acaso = Random(semente);
        final (arvore, cor) = [
          (italiana, brancas),
          (albin, pretas),
          (circulo, brancas),
          (circulo, pretas),
          (defesasDoTreino(), pretas),
        ][semente % 5];
        final faltam = lancesDaCor(arvore, cor);
        final tamanho = 1 + acaso.nextInt(12);
        Set<int>? alvos;
        for (var bloco = 0; faltam.isNotEmpty; bloco++) {
          expect(bloco, lessThan(60), reason: 'os blocos não acabam');
          final s = SessaoDeTreino(
            arvore,
            cor,
            alvos: alvos,
            tamanho: tamanho,
            sorteio: acaso,
          );
          final dosBlocos = {...faltam};
          var antesDaLinha = 0;
          while (s.vez is! FimDoTreino) {
            switch (s.vez) {
              case VezDoApp():
                s.jogarDoApp();
              case FimDaLinha():
                expect(s.respostas.length, lessThan(tamanho));
                antesDaLinha = s.respostas.length;
                s.proximaLinha();
              case SuaVez():
                final pedidos = [
                  for (final l in s.linha.lancesDaPosicao(arvore))
                    if (faltam.contains(l.id)) l,
                ];
                final lance = pedidos[acaso.nextInt(pedidos.length)];
                expect(
                  s.responder(Move.parse(lance.uci)!),
                  isA<LanceRespondido>(),
                );
                expect(faltam.remove(lance.id), isTrue);
                expect(s.faltam, s.total - s.respostas.length);
              case FimDoTreino():
            }
          }
          expect(s.faltam, 0);
          expect(s.linhaAtual, s.totalDeLinhas);
          expect(antesDaLinha, lessThan(tamanho));
          expect(s.paraDepois, faltam);
          expect(dosBlocos.length, greaterThan(faltam.length));
          alvos = s.paraDepois;
        }
      }
    });

    test('custo: 3.000 lances em blocos de 50, tudo em menos de 5 s', () {
      final arvore = arvoreDoPgn(lerPgn(pgnDe3000Lances.texto));
      final seus = lancesDaCor(arvore, brancas).length;
      final relogio = Stopwatch()..start();
      Set<int>? alvos;
      var respondidos = 0;
      var maior = Duration.zero;
      do {
        final antes = relogio.elapsed;
        final s = SessaoDeTreino(arvore, brancas, alvos: alvos, tamanho: 50);
        jogar(s);
        respondidos += s.respostas.length;
        alvos = s.paraDepois;
        final este = relogio.elapsed - antes;
        if (este > maior) maior = este;
      } while (alvos.isNotEmpty);
      printOnFailure('${relogio.elapsed}; o maior bloco, $maior');
      expect(respondidos, seus);
      expect(maior, lessThan(const Duration(seconds: 2)));
      expect(relogio.elapsed, lessThan(const Duration(seconds: 5)));
    });
  });

  test('custo: 3.000 lances, cada sessão inteira em menos de 2 s', () {
    final arvore = arvoreDoPgn(lerPgn(pgnDe3000Lances.texto));
    final seus = lancesDaCor(arvore, brancas).toList();
    final espalhados = {
      for (var i = 0; i < 10; i++) seus[i * (seus.length ~/ 10)],
    };
    for (final (nome, alvos, Escolha? escolher) in [
      ('o 1º pendente', null, null),
      ('o último pendente', null, (List<LanceDaArvore> p) => p.last),
      ('10 alvos', espalhados, null),
    ]) {
      final relogio = Stopwatch()..start();
      final s = SessaoDeTreino(arvore, brancas, alvos: alvos);
      final linhas = jogarTudo(
        s,
        alvos: alvos,
        escolher: escolher,
        conferirSaidas: false,
      );
      relogio.stop();
      printOnFailure('$nome: ${linhas.length} linhas, ${relogio.elapsed}');
      expect(s.total, alvos?.length ?? seus.length);
      expect(relogio.elapsed, lessThan(const Duration(seconds: 2)));
    }
  });
}

/// Os lances da cor que se alcançam do começo da sessão.
Set<int> _adiante(SessaoDeTreino s) => {
  for (final id in lancesDaCor(s.arvore, s.cor))
    if (s.saidasAbertas.containsKey(s.arvore.lancePorId(id)!.dePosicaoId)) id,
};
