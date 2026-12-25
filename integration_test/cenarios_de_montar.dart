// Cenários de "Montar posição" (E03): capturas 76 a 78, com um motor falso de
// números fixos. Chamados pelo main() de cenarios_test.dart. Do Android, usam
// o toque e a captura; nada é digitado.
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/apoio/motor_falso.dart';
import 'apoio_dos_cenarios.dart';

const _final = '8/5k2/r7/4KP2/8/8/8/7R w - -';
const _doFinal = <RespostaDoMotor>[
  (62, 'h1h7 f7g8 h7b7 a6a5 e5f6'),
  (48, 'h1c1 a6a5 e5d4'),
  (45, 'h1g1 a6a5'),
];

/// Do Tabuleiro livre, abre a tela e tira todas as peças.
Future<void> _abrirVazia(WidgetTester tester, {MotorFalso? motor}) async {
  await abrirApp(tester, motor: motor);
  await abrirTabuleiroLivre(tester);
  await tocar(tester, 'montar');
  await esperar(tester, chave('montar-tabuleiro'));
  await tocar(tester, 'montar-limpar');
  expect(find.text('Faltam os dois reis.'), findsOneWidget);
}

/// Escolhe a [peca] na faixa ("branca-rei") e a põe em [casa].
Future<void> _por(WidgetTester tester, String peca, String casa) async {
  await tocar(tester, 'montar-$peca');
  await tester.tapAt(centroDaCasa(tester, casa, tabuleiro: 'montar-tabuleiro'));
  await tester.pumpAndSettle();
}

Future<void> _porORestoDoFinal(WidgetTester tester) async {
  await _por(tester, 'preta-torre', 'a6');
  await _por(tester, 'branca-rei', 'e5');
  await _por(tester, 'branca-torre', 'h1');
  await _por(tester, 'branca-peao', 'f5');
}

String _pecas(WidgetTester tester) =>
    writeFen(tester.widget<ChessboardEditor>(chave('montar-tabuleiro')).pieces);

bool _abrirLigado(WidgetTester tester) =>
    tester.widget<FilledButton>(chave('montar-abrir')).onPressed != null;

void cenariosDeMontar() {
  testWidgets('76-montar-posicao e 78-posicao-montada', (tester) async {
    // CT-115.
    await _abrirVazia(tester, motor: MotorFalso(respostas: {_final: _doFinal}));
    await _por(tester, 'preta-rei', 'f7');
    await _porORestoDoFinal(tester);
    expect(_pecas(tester), _final.split(' ').first);
    expect(chave('montar-motivo'), findsNothing);
    expect(_abrirLigado(tester), isTrue);
    await capturar(tester, '76-montar-posicao');

    await tocar(tester, 'montar-abrir');
    await esperarNome(tester, 'Posição montada');
    expect(fichas(tester), isEmpty);
    expect(
      tester.widget<Chessboard>(chave('tabuleiro')).orientation,
      Side.white,
    );
    await tocar(tester, 'motor');
    await esperar(tester, chave('motor-linha-2'));
    expect(find.textContaining('1. Rh7+'), findsOneWidget);
    await capturar(tester, '78-posicao-montada');

    await tocar(tester, 'motor-linha-0');
    expect(fichas(tester), ['1. Rh7+']);
  });

  testWidgets('77-montar-nao-vale-escuro', (tester) async {
    // CT-116; depois da captura, CT-117.
    temaEscuro(tester);
    await _abrirVazia(tester);
    await _porORestoDoFinal(tester);
    await tocar(tester, 'montar-preta-rei');
    expect(find.text('Falta o rei das pretas.'), findsOneWidget);
    expect(_abrirLigado(tester), isFalse);
    await capturar(tester, '77-montar-nao-vale-escuro');

    await _por(tester, 'preta-rei', 'f7');
    expect(chave('montar-motivo'), findsNothing);
    expect(_abrirLigado(tester), isTrue);

    await tester.tap(find.byType(BackButton));
    await esperar(tester, find.text('Descartar a posição?'));
    await tester.tap(find.text('Continuar editando'));
    await esperarSumir(tester, find.text('Descartar a posição?'));
    expect(_pecas(tester), _final.split(' ').first);
    await tester.tap(find.byType(BackButton));
    await esperar(tester, chave('descartar-posicao'));
    await tocar(tester, 'descartar-posicao');
    await esperarSumir(tester, chave('montar-tabuleiro'));
    expect(nomeNaTela(tester), 'Posição inicial');
    expect(fichas(tester), isEmpty);
  });
}
