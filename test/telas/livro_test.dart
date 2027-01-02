// A aba Livro (R17) no app inteiro, com motor falso e as bases de verdade: antes do
// Bronze, aprender uma parte, a prova que o abre e quando a conta anda. O que entra
// na conta: dominio/livro_da_abertura_test.dart; o que cabe na tela:
// aprender_layout_test.dart.
import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/livro_da_abertura.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/telas/aprender_abertura.dart';
import 'package:icheckmate/telas/aprender_contas.dart';
import 'package:icheckmate/telas/livro_linha.dart';
import 'package:icheckmate/telas/montagem_tela.dart';
import 'package:icheckmate/telas/prova_controle.dart';
import 'package:icheckmate/telas/prova_corpo.dart';
import 'package:icheckmate/telas/treino.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/aprender_de_teste.dart';
import '../apoio/aprender_no_app.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/treino_no_app.dart' show chave, esperar, jogar, texto, tocar;

final _lances = baseDeLancesDeVerdade();
final _nomes = baseDeAberturasDeVerdade();

const _bronze = {NivelDaAbertura.bronze};

/// A abertura [nome] em Aprender, na tela dela.
Future<AprenderNoApp> _abrir(
  WidgetTester tester,
  String nome, {
  required int Function(MapaDosNiveis) feitas,
  Set<NivelDaAbertura> provas = const {},
  Iterable<PosicaoDaVariante> Function(LivroDaAbertura)? doLivro,
}) async {
  final app = await abrirEmAprender(
    tester,
    base: () async => _lances,
    nomes: _nomes,
    preparar: (banco, preferencias) => prepararEmAprender(
      banco,
      preferencias,
      nome,
      base: _lances,
      aberturas: _nomes,
      feitas: feitas,
      provas: provas,
      doLivro: doLivro,
    ),
  );
  await tocar(tester, 'aba-aprender');
  await tocar(tester, 'aprender-1');
  return app;
}

ContasDeAprender _contas(WidgetTester tester) => tester
    .widget<TelaDaAbertura>(find.byType(TelaDaAbertura, skipOffstage: false))
    .fluxo
    .contas;

/// Abre a aba e espera a conta.
Future<void> _irAoLivro(WidgetTester tester) async {
  await tocar(tester, 'aba-livro');
  for (
    var i = 0;
    i < 600 && find.text('Contando a teoria…').evaluate().isNotEmpty;
    i++
  ) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  await esperar(tester);
}

/// As linhas da lista: nome, treinados, total e "<" na escolhida.
List<String> _linhas(WidgetTester tester) => [
  for (final l in tester.widgetList<LinhaDoLivro>(find.byType(LinhaDoLivro)))
    '${l.variante.nomeNaTela} ${l.variante.treinadas(l.treinados)}/'
        '${l.variante.posicoes.length}${l.escolhida ? ' <' : ''}',
];

/// Do lance 1 até a faixa do lance novo, com "Mostrar o lance".
Future<void> _ateOLanceNovo(WidgetTester tester) async {
  for (
    var i = 0;
    i < 20 && chave('relembrar-frase').evaluate().isNotEmpty;
    i++
  ) {
    final mostrar = chave('relembrar-mostrar');
    if (mostrar.evaluate().isNotEmpty) await tester.tap(mostrar);
    await tester.pump();
    final seta =
        tester.widget<Chessboard>(chave('montagem-tabuleiro')).shapes.single
            as Arrow;
    await relembrar(tester, ['${seta.orig.name}${seta.dest.name}']);
  }
}

Future<void> _passarNaProva(WidgetTester tester) async {
  while (find.byType(CorpoDaProva).evaluate().isNotEmpty) {
    final controle = tester
        .widget<CorpoDaProva>(find.byType(CorpoDaProva))
        .controle;
    while (controle.fase == FaseDaProva.adversario) {
      await tester.pump(antesDoAdversario);
    }
    await jogar(
      tester,
      controle.pergunta.guardados.first.uci,
      tabuleiro: 'prova-tabuleiro',
    );
    await tester.pump(const Duration(seconds: 2));
    await esperar(tester);
  }
}

void main() {
  testWidgets('antes do Bronze: o que falta; "Continuar o Bronze" volta às '
      'medalhas, e "Abrir mesmo assim" vale até fechar o app', (tester) async {
    final app = await _abrir(tester, 'London System', feitas: (_) => 1);
    expect(chave('aprender-nome'), findsOneWidget);
    expect(_contas(tester).livro.livro(1), isNull);
    await _irAoLivro(tester);
    expect(texto(tester, 'livro-abre-com'), 'O Livro abre com o Bronze');
    expect(
      texto(tester, 'livro-teoria-inteira'),
      matches(
        RegExp(
          r'O Livro tem a teoria inteira: \d+ lances, e você já sabe 4\.$',
        ),
      ),
    );
    expect(texto(tester, 'livro-falta'), 'Faltam 3 variantes e a prova');
    expect(find.byType(LinhaDoLivro), findsNWidgets(2));
    expect(chave('livro-alto'), findsNothing);

    await tocar(tester, 'livro-continuar');
    expect(chave('nivel-bronze'), findsOneWidget);
    // Fechado, o cartão da variante não fala dele.
    expect(chave('aprender-no-livro'), findsNothing);

    await tocar(tester, 'aba-livro');
    await tocar(tester, 'livro-abrir');
    expect(chave('livro-alto'), findsOneWidget);
    await tocar(tester, 'aba-medalhas');
    expect(
      texto(tester, 'aprender-no-livro'),
      matches(RegExp(r'^No livro: \d+ lances? a aprender$')),
    );

    await voltar(tester);
    await tocar(tester, 'aprender-1');
    // Sempre em Medalhas.
    expect(chave('nivel-bronze'), findsOneWidget);
    await tocar(tester, 'aba-livro');
    expect(chave('livro-alto'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('com a medalha: escolher, aprender uma variante inteira, o treino '
      'diz "Treino completo", e a volta é na aba Livro', (tester) async {
    final app = await _abrir(
      tester,
      'Danish Gambit',
      feitas: (_) => 1,
      provas: _bronze,
    );
    await _irAoLivro(tester);
    expect(_linhas(tester), [
      'Sörensen Defense 0/1 <',
      'Danish Gambit Accepted 2/2',
    ]);
    expect(texto(tester, 'livro-andamento'), '2 de 3 lances');
    expect(texto(tester, 'livro-por-cento'), '66%');
    expect(
      find.bySemanticsLabel(
        'Sörensen Defense, 0 de 1 lance · até o lance 4, em 61% das partidas de '
        'mestres',
      ),
      findsOneWidget,
    );
    expect(texto(tester, 'livro-faltam'), 'Falta 1 lance.');
    expect(find.text('Aprender mais 1 lance'), findsOneWidget);

    // Parar sem guardar nada volta à aba, com a mesma escolhida.
    await tocar(tester, 'livro-aprender');
    await _ateOLanceNovo(tester);
    expect(
      texto(tester, 'montagem-pergunta'),
      matches(
        RegExp(
          r'^Lance novo\. As pretas jogaram 3… d5 \(\d+% dos mestres\)\.$',
        ),
      ),
    );
    await tocar(tester, 'montagem-ajuda');
    expect(
      find.textContaining('De cada 100 partidas de mestres que seguem'),
      findsOneWidget,
    );
    expect(
      find.text(
        'O lance mais comum aqui na sua faixa de rating, e não entre mestres.',
      ),
      findsOneWidget,
    );
    await tocar(tester, 'montagem-entendi');
    await tocar(tester, 'montagem-parar');
    expect(_linhas(tester).first, 'Sörensen Defense 0/1 <');

    await tocar(tester, 'livro-aprender');
    await _ateOLanceNovo(tester);
    expect(await guardarTudo(tester), 1);
    expect(find.byType(TelaDoTreino), findsOneWidget);
    await comecarOTeste(tester);
    for (final uci in ['e2e4', 'd2d4', 'c2c3', 'e4d5']) {
      await responderNoTreino(tester, uci);
    }
    expect(find.text('Variante completa'), findsNothing);
    await voltar(tester);
    expect(_linhas(tester), [
      'Sörensen Defense 1/1 <',
      'Danish Gambit Accepted 2/2',
    ]);
    expect(texto(tester, 'livro-andamento'), '3 de 3 lances');
    expect(
      texto(tester, 'livro-frases'),
      'Livro completo. Você fica nele uns 4 lances.',
    );
    expect(find.text('Completa · 1 lance'), findsOneWidget);
    // Completa: a variante inteira, sem montagem.
    await tocar(tester, 'livro-Danish Gambit Accepted');
    await tocar(tester, 'livro-aprender');
    expect(find.byType(TelaDaMontagem), findsNothing);
    expect(find.byType(TelaDoTreino), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets(
    'a prova que dá a 1ª medalha: "O Livro abriu", com a conta, leva à '
    'aba; quem já o abriu não vê o cartão',
    (tester) async {
      final app = await _abrir(tester, 'Danish Gambit', feitas: asDoBronze);
      await tocar(tester, 'aprender-fazer-prova');
      expect(_contas(tester).livro.livro(1), isNull);
      await _passarNaProva(tester);
      expect(find.text('Você já começa com 2 de 3 lances.'), findsOneWidget);
      await verETocar(tester, chave('prova-livro-abriu'));
      expect(find.byType(TelaDaAbertura), findsOneWidget);
      expect(chave('livro-alto'), findsOneWidget);

      // A 2ª medalha, ou a mesma prova de novo, não o abre outra vez.
      await tocar(tester, 'aba-medalhas');
      await verETocar(tester, chave('prova-bronze'));
      await tocar(tester, 'aprender-fazer-prova');
      await _passarNaProva(tester);
      expect(find.text('Parabéns!'), findsOneWidget);
      expect(chave('prova-livro-abriu'), findsNothing);
      await fecharApp(tester, app.banco);
    },
  );

  testWidgets('aberto sem a medalha, a prova não diz que ele abriu', (
    tester,
  ) async {
    final app = await _abrir(tester, 'Danish Gambit', feitas: asDoBronze);
    await _irAoLivro(tester);
    expect(texto(tester, 'livro-falta'), 'Falta só a prova');
    await tocar(tester, 'livro-abrir');
    await tocar(tester, 'aba-medalhas');
    await tocar(tester, 'aprender-fazer-prova');
    await _passarNaProva(tester);
    expect(chave('prova-livro-abriu'), findsNothing);
    await fecharApp(tester, app.banco);
  });

  testWidgets('a conta anda em fatias, não para na outra aba, para com a tela '
      'fora e continua na volta; mudar a faixa não a refaz', (tester) async {
    final app = await _abrir(
      tester,
      'Caro-Kann Defense',
      feitas: asDoBronze,
      provas: _bronze,
    );
    final livro = _contas(tester).livro;
    await tester.tap(chave('aba-livro'));
    await tester.pump();
    expect(find.text('Contando a teoria…'), findsOneWidget);
    await tester.tap(chave('aba-medalhas'));
    await tester.pump(const Duration(milliseconds: 16));
    // O estudo por cima: dali em diante ela não anda.
    await tester.tap(chave('aprender-estudo'));
    await esperar(tester);
    for (var i = 0; i < 400; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(livro.livro(1), isNull);
    await voltar(tester);
    for (var i = 0; i < 2000 && livro.livro(1) == null; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final contado = livro.livro(1);
    expect(contado, isNotNull);

    app.preferencias.ratingDosAdversarios = FaixaDeRating.de2200;
    await esperar(tester);
    await _irAoLivro(tester);
    expect(identical(livro.livro(1), contado), isTrue);
    await fecharApp(tester, app.banco);
  });

  testWidgets(
    'partida fora da teoria: a aba diz, com ou sem medalha; sem nível '
    'nenhum, Medalhas mostra o aviso dela',
    (tester) async {
      final app = await abrirEmAprender(
        tester,
        linhas: ['a4 a5 b4 h5'],
        emAprender: ['a2a4', 'a7a5', 'b2b4', 'h7h5'],
        base: () async => _lances,
        nomes: _nomes,
      );
      await tocar(tester, 'aba-aprender');
      await tocar(tester, 'aprender-1');
      expect(
        find.textContaining('Poucas partidas desta posição'),
        findsOneWidget,
      );
      await _irAoLivro(tester);
      expect(
        find.text('A teoria da base não passa desta posição.'),
        findsOneWidget,
      );
      await fecharApp(tester, app.banco);
    },
  );

  testWidgets('um lance que sai do livro: o cartão do alto o diz', (
    tester,
  ) async {
    final app = await abrirEmAprender(
      tester,
      linhas: ['e4 c6 d4 h5'],
      emAprender: partidaDaCaroKann,
      base: () async => _lances,
      nomes: _nomes,
    );
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-1');
    await _irAoLivro(tester);
    await tocar(tester, 'livro-abrir');
    expect(
      texto(tester, 'livro-frases'),
      endsWith(
        'Um lance seu sai do livro: 2… h5. A teoria dali em diante não entra.',
      ),
    );
    await fecharApp(tester, app.banco);
  });
}
