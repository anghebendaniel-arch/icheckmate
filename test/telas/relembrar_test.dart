// Uma variante com lance por escolher, do lance 1 (R14b): a passagem, de memória
// ou ensinada (R14e), a faixa do lance novo e nada gravado do que se errou. As regras da passagem:
// relembrar_test.dart de test/dominio.
import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/etapas_da_sessao.dart';
import 'package:icheckmate/telas/aprender_abertura.dart';
import 'package:icheckmate/telas/barra_de_pedacos.dart';
import 'package:icheckmate/telas/etapas_trilho.dart';
import 'package:icheckmate/telas/montagem_espera.dart';
import 'package:icheckmate/telas/montagem_tela.dart';
import 'package:icheckmate/telas/treino.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/aprender_no_app.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/ritmo_da_montagem.dart';
import '../apoio/treino_no_app.dart' show chave, esperar, jogar, texto, tocar;

const _tabuleiro = 'montagem-tabuleiro';

Set<Shape> _setas(WidgetTester tester) =>
    tester.widget<Chessboard>(chave(_tabuleiro)).shapes;

String _pecas(WidgetTester tester) => tester
    .widget<Chessboard>(chave(_tabuleiro))
    .controller
    .fen
    .split(' ')
    .first;

int _pedacos(WidgetTester tester) =>
    tester.widget<BarraDePedacos>(find.byType(BarraDePedacos)).cores.length;

(List<EtapaDaSessao>, EtapaDaSessao) _etapas(WidgetTester tester) {
  final trilho = tester.widget<TrilhoDasEtapas>(find.byType(TrilhoDasEtapas));
  return (trilho.etapas, trilho.atual);
}

Future<AprenderNoApp> _naAdvance(
  WidgetTester tester,
  List<String> linhas, {
  String? treinados,
  RitmoDaMontagem? ritmo,
}) async {
  final app = await abrirEmAprender(
    tester,
    linhas: linhas,
    treinados: treinados,
    emAprender: partidaDaCaroKann,
  );
  if (ritmo != null) montarNoRitmo(ritmo);
  await tocar(tester, 'aba-aprender');
  await tocar(tester, 'aprender-1');
  await verETocar(tester, chave('variante-bronze-0'));
  expect(texto(tester, 'aprender-nome'), 'Advance Variation');
  await tocar(tester, 'aprender-treinar');
  return app;
}

void main() {
  testWidgets('1… c6 já treinado, de memória; errar e "Mostrar o lance" só '
      'mostram a seta, e nada vai para o banco', (tester) async {
    final app = await _naAdvance(tester, ['e4 c6'], treinados: 'c6');
    expect(find.text('Advance Variation · relembrando'), findsOneWidget);
    expect(
      texto(tester, 'relembrar-frase'),
      'Relembre. As brancas jogaram 1. e4. Jogue o lance que você já sabe.',
    );
    expect(texto(tester, 'relembrar-lance'), 'Lance 1 de 2');
    expect(texto(tester, 'relembrar-novo'), 'o novo é o 2');
    expect(_etapas(tester).$1, [
      EtapaDaSessao.relembrar,
      EtapaDaSessao.aprender,
      EtapaDaSessao.testar,
      EtapaDaSessao.corrigir,
    ]);
    expect(_etapas(tester).$2, EtapaDaSessao.relembrar);
    final lugar = tester.getRect(chave(_tabuleiro));
    expect(_pedacos(tester), 2);
    expect(_setas(tester), isEmpty);
    expect(find.byType(SnackBar), findsNothing);

    // Errado: a peça volta, a seta mostra, e o botão já não serve.
    final antes = _pecas(tester);
    await jogar(tester, 'e7e5', tabuleiro: _tabuleiro);
    await esperar(tester);
    expect(_pecas(tester), antes);
    expect(_setas(tester), hasLength(1));
    expect(
      texto(tester, 'relembrar-frase'),
      'Relembre. Nesta linha, jogue 1… c6.',
    );
    expect(
      tester
          .widget<ButtonStyleButton>(
            find.descendant(
              of: chave('relembrar-mostrar'),
              matching: find.bySubtype<ButtonStyleButton>(),
              matchRoot: true,
            ),
          )
          .onPressed,
      isNull,
    );

    await relembrar(tester, ['c7c6']);
    expect(find.text('Advance Variation · faltam uns 2'), findsOneWidget);
    expect(
      texto(tester, 'montagem-pergunta'),
      'Lance novo. As brancas jogaram 2. d4 (50%).',
    );
    // O trilho anda, e o tabuleiro fica onde estava.
    expect(find.byType(BarraDePedacos), findsNothing);
    expect(_etapas(tester).$2, EtapaDaSessao.aprender);
    expect(tester.getRect(chave(_tabuleiro)), lugar);
    expect(find.byIcon(Icons.school), findsNWidgets(2));
    expect(await app.treinos(tester), hasLength(1), reason: 'o de antes');
    await fecharApp(tester, app.banco);
  });

  testWidgets('com a conta da duração em passos, o relembrar começa quando ela '
      'acaba (R14c)', (tester) async {
    final app = await _naAdvance(
      tester,
      ['e4 c6 d4 d5'],
      treinados: 'c6 d5',
      ritmo: const RitmoDaMontagem(
        andar: Duration.zero,
        guardado: Duration.zero,
        mudanca: Duration.zero,
        fatia: Duration.zero,
      ),
    );
    expect(find.text('Advance Variation · relembrando'), findsOneWidget);
    await relembrar(tester, ['c7c6', 'd7d5']);
    expect(chave('montagem-lance-novo'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('variante que volta: "Mostrar o lance", outro guardado na mesma '
      'posição, e a pergunta no 3º; sair no meio não grava', (tester) async {
    final app = await _naAdvance(tester, [
      'e4 c6 d4 d5',
      'e4 c6 d4 g6',
    ], treinados: 'c6 d5');
    expect(_pedacos(tester), 3);
    expect(texto(tester, 'relembrar-novo'), 'o novo é o 3');
    await tocar(tester, 'relembrar-mostrar');
    expect(_setas(tester), hasLength(1));
    await relembrar(tester, ['c7c6']);
    expect(_setas(tester), isEmpty);
    await jogar(tester, 'g7g6', tabuleiro: _tabuleiro);
    await esperar(tester);
    expect(
      texto(tester, 'relembrar-frase'),
      'Relembre. Também está no seu repertório. Nesta linha, jogue 2… d5.',
    );
    await voltar(tester);
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(await app.treinos(tester), hasLength(1), reason: 'o de antes');

    await verETocar(tester, chave('variante-bronze-0'));
    await tocar(tester, 'aprender-treinar');
    await relembrar(tester, ['c7c6', 'd7d5']);
    expect(
      texto(tester, 'montagem-pergunta'),
      'Lance novo. As brancas jogaram 3. e5 (40%).',
    );
    expect(await guardarTudo(tester), 1);
    expect(find.byType(TelaDoTreino), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('no ritmo do app, o adversário anda antes de a pessoa poder '
      'jogar; sair no meio não deixa espera para trás', (tester) async {
    final app = await abrirEmAprender(
      tester,
      linhas: ['e4 c6'],
      treinados: 'c6',
      emAprender: partidaDaCaroKann,
    );
    montarNoRitmo(const RitmoDaMontagem());
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-1');
    await tester.tap(chave('aprender-treinar'));
    for (var i = 0; i < 8 && find.byType(TelaDaMontagem).evaluate().isEmpty;) {
      await tester.pump(const Duration(milliseconds: 10));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      i++;
    }
    await tester.pump(const Duration(milliseconds: 50));
    expect(texto(tester, 'relembrar-frase'), 'Relembre. As brancas jogam…');
    await tester.pump(const Duration(milliseconds: 600));
    expect(texto(tester, 'relembrar-frase'), contains('1. e4'));
    await jogar(tester, 'c7c6', tabuleiro: _tabuleiro);
    expect(texto(tester, 'relembrar-frase'), 'Relembre. As brancas jogam…');
    await voltar(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('abertura nova de pretas: ensina do lance 1, com a seta, sem '
      'Relembrar; errar não muda a seta nem grava; o tabuleiro não anda', (
    tester,
  ) async {
    final app = await _naAdvance(tester, ['e4 c6']);
    expect(find.text('Advance Variation · faltam uns 2'), findsOneWidget);
    expect(
      texto(tester, 'relembrar-frase'),
      'Lance novo. As brancas jogaram 1. e4. Caro-Kann Defense começa assim. '
      'Jogue 1… c6.',
    );
    expect(texto(tester, 'relembrar-lance'), 'Lance 1 de 2');
    expect(texto(tester, 'relembrar-novo'), 'o 2 você escolhe');
    expect(_etapas(tester).$1, [
      EtapaDaSessao.aprender,
      EtapaDaSessao.testar,
      EtapaDaSessao.corrigir,
    ]);
    expect(_etapas(tester).$2, EtapaDaSessao.aprender);
    expect(find.bySemanticsLabel(RegExp('1 de 3.*Aprender')), findsOneWidget);
    expect(chave('faixa-aprender'), findsOneWidget);
    expect(chave('relembrar-mostrar'), findsNothing);
    expect(find.text('Mostrar o lance').hitTestable(), findsNothing);
    final seta = _setas(tester).single;
    final lugar = tester.getRect(chave(_tabuleiro));

    final antes = _pecas(tester);
    await jogar(tester, 'e7e5', tabuleiro: _tabuleiro);
    await esperar(tester);
    expect(_pecas(tester), antes);
    expect(_setas(tester).single, seta);
    expect(
      texto(tester, 'relembrar-frase'),
      'Lance novo. Nesta linha, jogue 1… c6.',
    );

    await relembrar(tester, ['c7c6']);
    expect(chave('montagem-lance-novo'), findsOneWidget);
    expect(_etapas(tester).$2, EtapaDaSessao.aprender);
    expect(tester.getRect(chave(_tabuleiro)), lugar);
    expect(await app.treinos(tester), isEmpty);

    // Saiu antes do teste: ensina de novo, e o 2… d5 guardado também.
    await tocar(tester, 'guardar-d7d5');
    await voltar(tester);
    await tocar(tester, 'aprender-treinar');
    expect(texto(tester, 'relembrar-frase'), endsWith('Jogue 1… c6.'));
    await relembrar(tester, ['c7c6']);
    expect(
      texto(tester, 'relembrar-frase'),
      'Lance novo. As brancas jogaram 2. d4. Jogue 2… d5.',
    );
    await fecharApp(tester, app.banco);
  });

  testWidgets('abertura nova de brancas: "London System começa assim." no 1º '
      'lance, e os seguintes sem a frase', (tester) async {
    final app = await abrirEmAprender(
      tester,
      base: () async => baseDeLancesPequena(const {
        'd4 d5 Bf4': {'Nf6': 600, 'Nc6': 400},
        'd4 d5 Bf4 Nf6': {'e3': 600},
        'd4 d5 Bf4 Nf6 e3': {'e6': 600},
        'd4 d5 Bf4 Nc6': {'e3': 400},
      }),
    );
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-nova');
    await tester.scrollUntilVisible(
      chave('abertura-d4 d5 Bf4'),
      200,
      scrollable: find.byType(Scrollable).hitTestable().last,
    );
    await tester.pumpAndSettle();
    await tocar(tester, 'abertura-d4 d5 Bf4');
    expect(texto(tester, 'aprender-nome'), 'Linha principal');
    expect(texto(tester, 'aprender-sem-nome'), '2… Nf6 · nome dado pelo app');
    // As esperas do app, para ver a vez do adversário.
    montarNoRitmo(const RitmoDaMontagem());
    await tester.tap(chave('aprender-treinar'));
    for (
      var i = 0;
      i < 30 && chave('relembrar-frase').evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    }
    expect(
      texto(tester, 'relembrar-frase'),
      'Lance novo. London System começa assim. Jogue 1. d4.',
    );
    expect(texto(tester, 'relembrar-lance'), 'Lance 1 de 3');
    expect(texto(tester, 'relembrar-novo'), 'o 3 você escolhe');
    expect(
      texto(tester, 'montagem-etapa'),
      startsWith('Linha principal · falta'),
    );
    expect(_setas(tester), hasLength(1));
    await tester.pumpAndSettle();
    await jogar(tester, 'd2d4', tabuleiro: _tabuleiro);
    expect(texto(tester, 'relembrar-frase'), 'Lance novo. As pretas jogam…');
    expect(_setas(tester), isEmpty);
    await tester.pump(const Duration(seconds: 1));
    expect(
      texto(tester, 'relembrar-frase'),
      'Lance novo. As pretas jogaram 1… d5. Jogue 2. Bf4.',
    );
    await voltar(tester);
    await tester.pump(const Duration(seconds: 2));
    await fecharApp(tester, app.banco);
  });

  testWidgets('1… c6 treinado e 2… d5 não: de Relembrar para Aprender já no '
      'lance do adversário, sem "começa assim" e com o tabuleiro no lugar', (
    tester,
  ) async {
    final app = await _naAdvance(tester, ['e4 c6 d4 d5'], treinados: 'c6');
    expect(_etapas(tester).$2, EtapaDaSessao.relembrar);
    expect(texto(tester, 'relembrar-novo'), 'o novo é o 3');
    final lugar = tester.getRect(chave(_tabuleiro));
    await relembrar(tester, ['c7c6']);
    expect(_etapas(tester).$1.first, EtapaDaSessao.relembrar);
    expect(_etapas(tester).$2, EtapaDaSessao.aprender);
    expect(
      texto(tester, 'relembrar-frase'),
      'Lance novo. As brancas jogaram 2. d4. Jogue 2… d5.',
    );
    expect(texto(tester, 'relembrar-novo'), 'o 3 você escolhe');
    expect(find.text('Advance Variation · falta 1'), findsOneWidget);
    expect(_setas(tester), hasLength(1));
    expect(tester.getRect(chave(_tabuleiro)), lugar);
    await relembrar(tester, ['d7d5']);
    expect(chave('montagem-lance-novo'), findsOneWidget);
    expect(tester.getRect(chave(_tabuleiro)), lugar);
    await fecharApp(tester, app.banco);
  });
}
