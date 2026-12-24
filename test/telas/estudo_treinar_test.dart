// O "Treinar" do estudo (T01b, T02), no app inteiro com banco em memória: a
// folha, o treino por cima do estudo e o estudo aberto pela lista. O treino
// em si: treino_test.dart.
import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/telas/treino.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/treino_no_app.dart';

/// O que a folha diz embaixo de cada opção.
String _embaixo(WidgetTester tester, String opcao) => tester
    .widgetList<Text>(
      find.descendant(of: chave(opcao), matching: find.byType(Text)),
    )
    .last
    .data!;

bool _treinarLigado(WidgetTester tester) =>
    tester.widget<ButtonStyleButton>(chave('treinar')).onPressed != null;

void main() {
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
    final (banco, _) = await abrirEstudo(tester, []);
    expect(_treinarLigado(tester), isFalse);
    await jogar(tester, 'e2e4', tabuleiro: 'estudo-tabuleiro');
    await esperar(tester);
    expect(find.text('DESFAZER'), findsOneWidget);
    expect(_treinarLigado(tester), isTrue);
    await tocar(tester, 'treinar');
    expect(find.text('DESFAZER'), findsNothing);
    for (final opcao in ['treinar-tudo', 'treinar-daqui']) {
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
