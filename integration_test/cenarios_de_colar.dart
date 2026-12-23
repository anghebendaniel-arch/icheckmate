// Cenários da P05: "Colar" no Tabuleiro livre (capturas 40 a 44). Chamados
// pelo main() de cenarios_test.dart. A área de transferência é a do Android.
// O botão e os itens da janela são achados pela chave: o menu de seleção do
// campo também tem um "Colar".
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'apoio_dos_cenarios.dart';

const _pgn =
    '1. d4 Nf6 2. c4 g6 3. Nc3 Bg7 4. e4 d6 5. Nf3 O-O ( 5... c5 ) 6. Be2 e5';
const _fen = '8/8/8/4k3/8/8/4P3/4K3 b - - 0 40';

/// Abre o Tabuleiro livre e espera o botão "Colar".
Future<void> _abrir(WidgetTester tester) async {
  await abrirApp(tester);
  await abrirTabuleiroLivre(tester);
  await esperar(tester, chave('colar'));
}

/// Põe [copiado] na área de transferência, toca "Colar" e espera a janela.
Future<void> _abrirJanela(WidgetTester tester, String copiado) async {
  await Clipboard.setData(ClipboardData(text: copiado));
  await tester.tap(chave('colar'));
  await esperar(tester, chave('colar-campo'));
  expect(
    tester.widget<TextField>(chave('colar-campo')).controller!.text,
    copiado,
  );
}

Chessboard _tabuleiro(WidgetTester tester) =>
    tester.widget<Chessboard>(chave('tabuleiro'));

void cenariosDeColar() {
  testWidgets('40-tabuleiro-livre-colar', (tester) async {
    // CT-062.
    await _abrir(tester);
    await capturar(tester, '40-tabuleiro-livre-colar');
  });

  testWidgets('41-colar-janela e 42-colar-pgn', (tester) async {
    // CT-062 e CT-063. O 1. e4 espera a base carregar, para o nome já estar
    // na 42; a linha colada o troca.
    await _abrir(tester);
    await jogar(tester, 'e2', 'e4');
    await esperarNome(tester, "B00 King's Pawn Game");
    await _abrirJanela(tester, _pgn);
    expect(find.text('Veio da área de transferência'), findsOneWidget);
    await capturar(tester, '41-colar-janela');

    await tester.tap(chave('colar-abrir'));
    await esperar(
      tester,
      find.text('Linha aberta. As variantes ficaram de fora.'),
    );
    await capturar(tester, '42-colar-pgn'); // o aviso some em 4 s
    expect(chave('colar-campo'), findsNothing);
    expect(fichas(tester), hasLength(12));
    expect(fichas(tester).last, 'e5');
    expect(
      tester
          .widget<Text>(
            find.descendant(of: chave('ficha-11'), matching: find.byType(Text)),
          )
          .style
          ?.fontWeight,
      FontWeight.w600,
    );
    expect(nomeNaTela(tester), "E92 King's Indian Defense: Orthodox Variation");
  });

  testWidgets('43-colar-erro-escuro', (tester) async {
    // CT-065: com o teclado aberto.
    temaEscuro(tester);
    await _abrir(tester);
    await _abrirJanela(tester, '');
    expect(find.text('Veio da área de transferência'), findsNothing);
    await digitar(tester, chave('colar-campo'), '1. e4 e5 2. Nf3 Nc6 3. Bb4');
    await tester.tap(chave('colar-abrir'));
    await esperar(
      tester,
      find.text('Lance 3. Bb4: lance ilegal ou que não se entende.'),
    );
    await capturar(tester, '43-colar-erro-escuro');
  });

  testWidgets('44-colar-fen', (tester) async {
    // CT-064.
    await _abrir(tester);
    await _abrirJanela(tester, _fen);
    await tester.tap(chave('colar-abrir'));
    await esperarSumir(tester, chave('colar-campo'));
    expect(_tabuleiro(tester).orientation, Side.black);
    expect(fichas(tester), isEmpty);
    expect(nomeNaTela(tester), 'Posição colada');
    await capturar(tester, '44-colar-fen');

    await jogar(tester, 'e5', 'd4', pretasEmbaixo: true);
    expect(fichas(tester), ['40… Kd4']);
    await tester.tap(chave('estudo-inicio'));
    await tester.pumpAndSettle();
    expect(_tabuleiro(tester).controller.game.fen, _fen);
  });
}
