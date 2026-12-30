// O "Treinar" do estudo (T01b, T02, T08, T16, T20), no app inteiro com banco em
// memória: a folha, o treino por cima do estudo e o estudo aberto pela lista. O treino
// em si: treino_test.dart.
import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/proxima_linha.dart';
import 'package:icheckmate/dominio/tamanho_do_treino.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';
import 'package:icheckmate/telas/treino.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/ritmo_do_resultado.dart';
import '../apoio/roboto.dart';
import '../apoio/treino_no_app.dart';
import '../apoio/treinos_de_teste.dart';

/// O que a folha diz embaixo de cada opção.
String _embaixo(WidgetTester tester, String opcao) => tester
    .widgetList<Text>(
      find.descendant(of: chave(opcao), matching: find.byType(Text)),
    )
    .last
    .data!;

bool _treinarLigado(WidgetTester tester) =>
    tester.widget<ButtonStyleButton>(chave('treinar')).onPressed != null;

/// As fichas do tamanho com ✓.
List<String> _marcados(WidgetTester tester) => [
  for (final t in ['20', '50', 'tudo'])
    if (find
        .descendant(of: chave('tamanho-$t'), matching: find.byIcon(Icons.check))
        .evaluate()
        .isNotEmpty)
      t,
];

/// O estudo do "Caro-Kann" com um treino de ontem: 4 lances, 2 a rever, ou os
/// 8, todos certos.
Future<(BancoDoApp, Preferencias)> _abrirTreinado(
  WidgetTester tester, {
  bool tudoCerto = false,
}) async {
  telaDeCelular(tester);
  final (banco, id, arvore) = await bancoComCaroKann(tester);
  await tester.runAsync(
    () => gravarTreino(
      RepositorioDeTreinos(
        banco,
        agora: () => DateTime.now().subtract(const Duration(days: 1)),
      ),
      id,
      arvore,
      tudoCerto ? 'c6 d5 dxe4 Nf6 exf6 Bd6 gxf6 Bf5' : 'c6 d5 dxe4 Nf6',
      errados: tudoCerto ? const {} : {'d5': 'e5'},
      comDica: tudoCerto ? const {} : {'c6'},
    ),
  );
  final preferencias = Preferencias.emMemoria()
    ..velocidade = VelocidadeDoTreino.duasVezes;
  await abrirAppDeTeste(tester, banco: banco, preferencias: preferencias);
  await esperar(tester);
  await tester.tap(find.text('Caro-Kann'));
  await esperar(tester);
  return (banco, preferencias);
}

void main() {
  setUp(resultadoSemEspera);
  testWidgets('a folha: números das 2 opções, apagadas quando não há o que '
      'treinar; dois toques abrem um treino só e não fecham o estudo', (
    tester,
  ) async {
    final (banco, _) = await abrirEstudo(tester);
    // Dois toques em "Treinar" abrem uma folha só.
    await tester.tap(chave('treinar'));
    await tester.tap(chave('treinar'), warnIfMissed: false);
    await esperar(tester);
    expect(chave('folha-titulo'), findsOneWidget);
    expect(_embaixo(tester, 'treinar-tudo'), '2 linhas · 8 lances seus');
    expect(
      _embaixo(tester, 'treinar-daqui'),
      'Ande até uma posição no estudo para treinar a partir dela.',
    );
    await tocar(tester, 'treinar-daqui'); // apagada
    expect(chave('folha-titulo'), findsOneWidget);
    await tester.tapAt(const Offset(200, 100)); // fora: fecha
    await esperar(tester);

    await tocar(tester, 'estudo-bifurcacao-proxima');
    await tocar(tester, 'treinar');
    expect(
      _embaixo(tester, 'treinar-daqui'),
      'De 5. Nxf6+ · 2 linhas · 4 lances',
    );
    await tester.tap(chave('treinar-daqui'));
    await tester.tap(chave('treinar-daqui'), warnIfMissed: false);
    await esperar(tester);
    expect(find.byType(TelaDoTreino), findsOneWidget);
    expect(texto(tester, 'treino-linha'), 'Linha 1 de 2');
    expect(texto(tester, 'treino-faltam'), 'faltam 4 lances');
    // Volta ao estudo, na posição em que ele estava.
    await tocar(tester, 'treino-fechar');
    expect(chave('ficha-8'), findsOneWidget);
    expect(chave('ficha-9'), findsNothing);
    expect(find.byType(TelaDoTreino), findsNothing);

    // No fim da linha, nada a pedir dali.
    await tocar(tester, 'estudo-fim');
    await tocar(tester, 'treinar');
    expect(_embaixo(tester, 'treinar-daqui'), 'Nenhum lance seu para treinar.');
    await tester.tapAt(const Offset(200, 100));
    await esperar(tester);
    await fecharApp(tester, banco);
  });

  testWidgets('sem lances, "Treinar" apagado; com 1 lance do adversário, liga '
      'e nada há a treinar; abrir a folha tira o DESFAZER', (tester) async {
    final (banco, _) = await abrirEstudo(tester, linhas: []);
    expect(_treinarLigado(tester), isFalse);
    await jogar(tester, 'e2e4', tabuleiro: 'estudo-tabuleiro');
    await esperar(tester);
    expect(find.text('DESFAZER'), findsOneWidget);
    expect(_treinarLigado(tester), isTrue);
    await tocar(tester, 'treinar');
    expect(find.text('DESFAZER'), findsNothing);
    for (final opcao in [
      'treinar-tudo',
      'treinar-daqui',
      'treinar-revisao',
      'treinar-novos',
    ]) {
      expect(_embaixo(tester, opcao), 'Nenhum lance seu para treinar.');
    }
    await tester.tapAt(const Offset(200, 100));
    await esperar(tester);
    await jogar(tester, 'c7c6', tabuleiro: 'estudo-tabuleiro');
    await esperar(tester);
    await tocar(tester, 'estudo-voltar');
    await tocar(tester, 'treinar');
    expect(_embaixo(tester, 'treinar-tudo'), '1 linha · 1 lance seu');
    expect(_embaixo(tester, 'treinar-daqui'), 'De 1. e4 · 1 linha · 1 lance');
    await fecharApp(tester, banco);
  });

  testWidgets(
    'a revisão, com os dois grupos, e "Novos" com os totais e o tamanho 50; a '
    'revisão joga e, acertando tudo, fica apagada; o tamanho e a '
    'velocidade ficam guardados',
    (tester) async {
      final (banco, preferencias) = await _abrirTreinado(tester);
      await tocar(tester, 'treinar');
      expect(_embaixo(tester, 'treinar-tudo'), '2 linhas · 8 lances seus');
      expect(
        _embaixo(tester, 'treinar-revisao'),
        '4 lances: 2 com erro ou ajuda e 2 para não esquecer',
      );
      expect(
        _embaixo(tester, 'treinar-novos'),
        '4 lances que você ainda não treinou',
      );
      expect(_marcados(tester), ['50']);
      await tocar(tester, 'tamanho-20');
      expect(_marcados(tester), ['20']);
      expect(preferencias.tamanho, TamanhoDoTreino.vinte);
      await tester.tapAt(const Offset(200, 60));
      await esperar(tester);
      await tocar(tester, 'treinar');
      expect(_marcados(tester), ['20']);

      // Dois toques abrem um treino só.
      await tester.tap(chave('treinar-revisao'));
      await tester.tap(chave('treinar-revisao'), warnIfMissed: false);
      await esperar(tester);
      expect(find.byType(TelaDoTreino), findsOneWidget);
      expect(texto(tester, 'treino-faltam'), 'faltam 4 lances');
      await tester.pump(const Duration(milliseconds: 600));
      for (final uci in ['c7c6', 'd7d5', 'd5e4', 'g8f6']) {
        await jogar(tester, uci);
        await tester.pump(const Duration(milliseconds: 600));
      }
      await esperar(tester);
      expect(texto(tester, 'fim-titulo'), 'Perfeito!');
      await tocar(tester, 'fim-concluir');
      await tocar(tester, 'treinar');
      expect(
        _embaixo(tester, 'treinar-revisao'),
        'Nada para revisar hoje. 2 lances voltam amanhã.',
      );
      await tocar(tester, 'treinar-revisao'); // apagada
      expect(chave('folha-titulo'), findsOneWidget);
      // O "?" não: ele abre a explicação, uma só com dois toques.
      await tester.tap(chave('treinar-revisao-ajuda'));
      await tester.tap(chave('treinar-revisao-ajuda'), warnIfMissed: false);
      await esperar(tester);
      await tester.ensureVisible(chave('revisao-entendi'));
      await tocar(tester, 'revisao-entendi');
      expect(chave('revisao-entendi'), findsNothing);
      expect(chave('folha-titulo'), findsOneWidget);

      // "Novos": o app joga até o 5. Nxf6+, sem pedir os 4 já respondidos.
      await tocar(tester, 'treinar-novos');
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 600));
      }
      expect(
        texto(tester, 'treino-mensagem'),
        startsWith('As brancas jogaram 5. Nxf6+.'),
      );
      expect(texto(tester, 'treino-faltam'), 'faltam 4 lances');
      await tocar(tester, 'treino-fechar');

      await tester.tap(find.byType(BackButton));
      await esperar(tester);
      await tester.tap(find.byKey(const Key('menu-1')));
      await esperar(tester);
      await tocar(tester, 'treinos-1');
      expect(find.text('Revisão do dia'), findsOneWidget);
      expect(find.text('Repertório inteiro'), findsOneWidget);
      await fecharApp(tester, banco);
    },
  );

  testWidgets('tudo treinado e certo; leitura que falha: a folha abre assim '
      'mesmo, e o erro é relatado', (tester) async {
    final tratador = FlutterError.onError;
    addTearDown(() => FlutterError.onError = tratador);
    final (banco, _) = await _abrirTreinado(tester, tudoCerto: true);
    await tocar(tester, 'treinar');
    expect(_embaixo(tester, 'treinar-revisao'), '8 lances para não esquecer');
    expect(
      _embaixo(tester, 'treinar-novos'),
      'Você já treinou todos os seus lances.',
    );
    await tester.tapAt(const Offset(200, 60));
    await esperar(tester);

    final acoes = <AcaoDoApp>[];
    FlutterError.onError = (d) => acoes.add((d as DetalhesDoErroDoApp).acao);
    await tester.runAsync(
      () => banco.customStatement('ALTER TABLE respostas RENAME TO fora'),
    );
    await tocar(tester, 'treinar');
    for (final opcao in ['treinar-revisao', 'treinar-novos']) {
      expect(_embaixo(tester, opcao), 'Não foi possível abrir os treinos.');
      await tocar(tester, opcao);
    }
    expect(acoes, [AcaoDoApp.abrirTreinos]);
    expect(_embaixo(tester, 'treinar-tudo'), '2 linhas · 8 lances seus');
    FlutterError.onError = tratador;
    await fecharApp(tester, banco);
  });

  testWidgets('durante a leitura o estudo continua livre: vale a posição de '
      'depois dela, e a folha não abre por cima de um menu', (tester) async {
    final (banco, _) = await _abrirTreinado(tester);
    // Uma transação aberta segura a leitura até o `soltar`.
    Future<void> comALeituraPresa(Future<void> Function() enquanto) async {
      final soltar = Completer<void>();
      unawaited(
        banco.transaction(() async {
          await banco.customSelect('SELECT 1').get();
          await soltar.future;
        }),
      );
      await tester.pump();
      await tocar(tester, 'treinar');
      expect(chave('folha-titulo'), findsNothing);
      await enquanto();
      soltar.complete();
      await esperar(tester);
    }

    await comALeituraPresa(() => tocar(tester, 'estudo-bifurcacao-proxima'));
    expect(
      _embaixo(tester, 'treinar-daqui'),
      'De 5. Nxf6+ · 2 linhas · 4 lances',
    );
    await tester.tapAt(const Offset(200, 60));
    await esperar(tester);
    await comALeituraPresa(() => tocar(tester, 'estudo-menu'));
    expect(chave('estudo-treinos'), findsOneWidget);
    expect(chave('folha-titulo'), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('360 × 640 dp com a fonte a 1,3: a folha rola até o tamanho e '
      'a próxima linha, sem estouro; a escolha fica guardada (T20)', (
    tester,
  ) async {
    await carregarRoboto(tester);
    final (banco, preferencias) = await _abrirTreinado(tester);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await esperar(tester);
    await tocar(tester, 'estudo-bifurcacao-proxima');
    await tocar(tester, 'treinar');
    await tester.ensureVisible(chave('tamanho-tudo'));
    await tester.pumpAndSettle();
    await tocar(tester, 'tamanho-tudo');
    expect(preferencias.tamanho, TamanhoDoTreino.tudo);
    expect(tester.getRect(chave('tamanho-tudo')).bottomRight.dy, lessThan(640));

    expect(find.text('Próxima linha'), findsOneWidget);
    bool marcada(String c) => find
        .descendant(of: chave(c), matching: find.byIcon(Icons.check))
        .evaluate()
        .isNotEmpty;
    expect(marcada('proxima-bifurcacao'), isTrue);
    await tester.ensureVisible(chave('proxima-comeco'));
    await tester.pumpAndSettle();
    await tocar(tester, 'proxima-comeco');
    expect(preferencias.proximaLinha, ProximaLinha.comeco);
    expect(marcada('proxima-bifurcacao'), isFalse);
    expect(marcada('proxima-comeco'), isTrue);
    expect(marcada('tamanho-tudo'), isTrue);
    final ficha = tester.getRect(chave('proxima-comeco'));
    expect(ficha.top, greaterThan(tester.getRect(chave('tamanho-tudo')).top));
    expect(ficha.bottom, lessThan(640));
    expect(ficha.right, lessThan(360));
    await fecharApp(tester, banco);
  });

  testWidgets('a lista abre o estudo na pergunta, sem "Treinar"; lance '
      'apagado lá sai da lista, e o estudo de baixo continua', (tester) async {
    final (banco, _) = await abrirEstudo(tester);
    await tocar(tester, 'estudo-bifurcacao-proxima');
    await tocar(tester, 'treinar');
    await tocar(tester, 'treinar-daqui');
    await tocar(tester, 'treino-dica');
    await jogar(tester, 'e7f6');
    await tester.pump(const Duration(milliseconds: 600));
    await tocar(tester, 'treino-dica');
    await jogar(tester, 'f8d6');
    await tocar(tester, 'treino-fechar');
    expect(texto(tester, 'fim-resumo'), 'Parou em 2 de 4 lances seus');
    await tocar(tester, 'fim-lista');

    // Aberto na pergunta do 6… Bd6, com o lance dela ainda por jogar.
    final bd6 = await idDe(tester, banco, 'Bd6');
    final exf6 = await idDe(tester, banco, 'exf6');
    await tocar(tester, 'rever-$bd6');
    await tocar(tester, 'posicao-estudo');
    expect(chave('treinar'), findsNothing);
    expect(chave('ficha-10'), findsOneWidget);
    expect(chave('ficha-11'), findsNothing);
    final tabuleiro = tester.widget<Chessboard>(chave('estudo-tabuleiro'));
    expect(tabuleiro.shapes, hasLength(1), reason: 'a seta do guardado');
    await tocar(tester, 'apagar-$bd6');
    await tocar(tester, 'confirmar-apagar');
    await tester.tap(find.byType(BackButton));
    await esperar(tester);
    expect(chave('rever-$bd6'), findsNothing);
    expect(chave('rever-$exf6'), findsOneWidget);
    expect(find.text('Repetir o lance'), findsOneWidget);

    await tocar(tester, 'rever-voltar');
    expect(texto(tester, 'fim-dica'), '2', reason: 'os números não mudam');
    await tocar(tester, 'fim-concluir');
    // O estudo de baixo, onde estava, e com "Treinar".
    expect(chave('ficha-8'), findsOneWidget);
    expect(chave('ficha-9'), findsNothing);
    expect(_treinarLigado(tester), isTrue);
    await fecharApp(tester, banco);
  });
}
