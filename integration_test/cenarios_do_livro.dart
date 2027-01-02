// Cenários da aba Livro (R17), 179 a 182, com a base de lances do app e o motor
// falso; "O Livro abriu" está no 167 (cenarios_da_prova.dart). O que já foi
// aprendido entra pelo banco. Do Android, usam só o toque, a rolagem e a captura.
// Chamados pelo main() de cenarios_parte_2_test.dart.
import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';

import '../test/apoio/aprender_de_teste.dart';
import 'apoio_dos_cenarios.dart';
import 'cenarios_de_aprender.dart';
import 'cenarios_do_motor.dart' show ate;

const _london = 'London System';
const _danish = 'Danish Gambit';

/// Abre a abertura [id] na aba Livro e espera [oQue], que só vem com a conta.
Future<void> _abrirOLivro(WidgetTester tester, int id, String oQue) async {
  await tocar(tester, 'aprender-$id');
  await esperarOsNiveis(tester);
  await tocar(tester, 'aba-livro');
  await ate(
    tester,
    'a conta do Livro',
    () => chave(oQue).evaluate().isNotEmpty,
  );
  await tester.pumpAndSettle();
}

/// De brancas, do lance 1 até a faixa do lance novo: pede o lance e o joga.
Future<void> _relembrar(WidgetTester tester) async {
  Chessboard tabuleiro() =>
      tester.widget<Chessboard>(chave('montagem-tabuleiro'));
  while (chave('montagem-lance-novo').evaluate().isEmpty) {
    await ate(
      tester,
      'a vez',
      () =>
          chave('montagem-lance-novo').evaluate().isNotEmpty ||
          tabuleiro().controller.game.playerSide != PlayerSide.none,
    );
    if (chave('montagem-lance-novo').evaluate().isNotEmpty) return;
    if (tabuleiro().shapes.isEmpty) await tocar(tester, 'relembrar-mostrar');
    final seta = tabuleiro().shapes.single as Arrow;
    await jogar(
      tester,
      seta.orig.name,
      seta.dest.name,
      tabuleiro: 'montagem-tabuleiro',
    );
  }
}

void cenariosDoLivro() {
  testWidgets('179-livro-antes-do-bronze', (tester) async {
    // CT-260.
    final ids = await comAberturas(tester, {_london: (_) => 1});
    await _abrirOLivro(tester, ids.single, 'livro-fechado');
    expect(textoDe(tester, 'livro-abre-com'), 'O Livro abre com o Bronze');
    await esperarAsMedalhas(tester);
    await capturar(tester, '179-livro-antes-do-bronze');
    await tocar(tester, 'livro-abrir');
    await esperar(tester, chave('livro-alto'));
    expect(chave('livro-aprender'), findsOneWidget);
  });

  testWidgets('180-livro e 181-livro-lance-novo', (tester) async {
    // CT-261 e CT-262.
    final ids = await comAberturas(
      tester,
      {_london: asDoBronze},
      provas: {
        _london: {NivelDaAbertura.bronze},
      },
    );
    await _abrirOLivro(tester, ids.single, 'livro-alto');
    expect(chave('livro-lista'), findsOneWidget);
    await capturar(tester, '180-livro');

    await tocar(tester, 'livro-aprender');
    await esperar(tester, chave('montagem-tabuleiro'));
    await ate(
      tester,
      'a montagem',
      () =>
          chave('relembrar-frase').evaluate().isNotEmpty ||
          chave('montagem-lance-novo').evaluate().isNotEmpty,
    );
    await _relembrar(tester);
    await ate(
      tester,
      'a parte dos mestres',
      () => find.text('dos mestres').evaluate().isNotEmpty,
    );
    await capturar(tester, '181-livro-lance-novo');
    await tocar(tester, 'montagem-parar');
    await esperar(tester, chave('livro-alto'));
  });

  testWidgets('182-livro-completa-escuro', (tester) async {
    // CT-264.
    temaEscuro(tester);
    final ids = await comAberturas(
      tester,
      {_danish: (_) => 1},
      provas: {
        _danish: {NivelDaAbertura.bronze},
      },
    );
    await _abrirOLivro(tester, ids.single, 'livro-alto');
    expect(find.textContaining('Completa · '), findsOneWidget);
    await capturar(tester, '182-livro-completa-escuro');
  });
}
