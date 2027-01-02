// Cenários de "Montar com ajuda" de outra posição e num repertório que já existe
// (R09c): 107 a 112, com o motor falso de cenarios_da_montagem.dart e a base de
// lances do app. Chamados pelo main() de cenarios_parte_2_test.dart. Do Android, usam o
// toque, o voltar e a captura; o nome do repertório não é digitado aqui.
import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:material_ui/material_ui.dart';

import '../test/apoio/arvore_com_planos.dart';
import 'apoio_dos_cenarios.dart';
import 'cenarios_da_montagem.dart';
import 'cenarios_do_motor.dart' show ate;

const _nome = 'Índia do Rei';

/// O exemplo da sprint: 1. d4 Nf6 e, dali, g6 contra 2. c4 e 2. Nf3.
Future<(AppDoCenario, int)> _comRepertorio(WidgetTester tester) async {
  final app = await abrirApp(
    tester,
    motor: motorDaMontagem(),
    preferencias: comRating(FaixaDeRating.de1400a1599),
  );
  final id = await app.repertorios.criar(
    nome: _nome,
    descricao: '',
    cor: CorDoRepertorio.pretas,
  );
  for (final linha in ['d4 Nf6 c4 g6', 'd4 Nf6 Nf3 g6']) {
    await gravarLinhaComPlano(app.arvores, id, linha);
  }
  await esperar(tester, find.text(_nome));
  return (app, id);
}

/// Onde o texto começa, de cima para baixo.
double _altura(WidgetTester tester, String texto) =>
    tester.getTopLeft(find.text(texto)).dy;

void cenariosDeContinuar() {
  testWidgets('107-outra-posicao', (tester) async {
    // CT-155 e CT-159.
    final app = await abrirApp(
      tester,
      motor: motorDaMontagem(),
      preferencias: comRating(FaixaDeRating.de1400a1599),
    );
    await tocar(tester, 'criar-repertorio');
    await tocar(tester, 'menu-montar-com-ajuda');
    await esperar(tester, chave('montagem-outra-posicao'));
    await tocar(tester, 'montagem-outra-posicao');
    for (final (de, para) in [('d2', 'd4'), ('g8', 'f6'), ('c1', 'f4')]) {
      await jogar(tester, de, para, tabuleiro: 'outra-tabuleiro');
    }
    await ate(
      tester,
      'o nome sugerido',
      () =>
          tester.widget<TextField>(chave('outra-nome')).controller!.text ==
          'Accelerated London System',
    );
    // Tem a quantidade em negrito.
    String partidas() =>
        tester.widget<Text>(chave('outra-partidas')).textSpan!.toPlainText();
    await ate(tester, 'a conta', () => partidas().contains('na sua faixa'));
    expect(partidas(), contains(' mil partidas '));
    await capturar(tester, '107-outra-posicao');

    await tocar(tester, 'outra-comecar');
    await esperar(tester, chave('montagem-pergunta'));
    await tocarNoPrimeiroMais(tester);
    await esperar(tester, chave('montagem-pergunta'));
    await tocar(tester, 'montagem-sair');
    await esperar(tester, find.text('Accelerated London System'));
    final id = (await app.repertorios.observarAtivos().first).single.id;
    await tocar(tester, 'menu-$id');
    await tocar(tester, 'montar-$id');
    await esperar(tester, chave('falta-comecar'));
    expect(find.text('Brancas, a partir de 1. d4 Nf6 2. Bf4'), findsOneWidget);
  });

  testWidgets('108-menu-do-cartao, 109-o-que-falta, 110-continuar e '
      '111-legenda', (tester) async {
    // CT-156, CT-157 e CT-161.
    final (app, id) = await _comRepertorio(tester);
    final antes = await app.arvores.lerArvore(id);
    await tocar(tester, 'menu-$id');
    await capturar(tester, '108-menu-do-cartao');
    await tocar(tester, 'montar-$id');
    await esperar(tester, chave('falta-comecar'));
    expect(find.text('Pretas, a partir de 1. d4 Nf6'), findsOneWidget);
    final alturas = [
      for (final lance in ['2… g6 3. Nc3', '2. Bf4', '2. Nc3', '2. e3'])
        _altura(tester, lance),
    ];
    expect(alturas, [...alturas]..sort());
    await capturar(tester, '109-o-que-falta');

    await tocar(tester, 'falta-comecar');
    await esperarPergunta(tester, '3. Nc3');
    await ate(
      tester,
      'as quatro sugestões',
      () => chave('montagem-reserva').evaluate().isEmpty,
    );
    await tester.pumpAndSettle();
    await capturar(tester, '110-continuar');

    await tocar(tester, 'montagem-ajuda');
    expect(find.text('O melhor lance do Stockfish.'), findsOneWidget);
    await capturar(tester, '111-legenda');
    await tocar(tester, 'montagem-entendi');

    for (var i = 0; i < 2; i++) {
      await tocarNoPrimeiroMais(tester);
    }
    await tocar(tester, 'montagem-parar');
    await esperar(tester, chave('estudo-tabuleiro'));
    final depois = await app.arvores.lerArvore(id);
    for (final lance in antes.lances) {
      expect(
        depois.lances.where(
          (l) =>
              l.id == lance.id && l.uci == lance.uci && l.ordem == lance.ordem,
        ),
        hasLength(1),
      );
    }
    expect(depois.lances.length, greaterThan(antes.lances.length));
  });

  testWidgets('112-menu-do-estudo', (tester) async {
    // CT-158.
    await _comRepertorio(tester);
    await tester.tap(find.text(_nome));
    await esperar(tester, chave('estudo-tabuleiro'));
    await tocar(tester, 'estudo-inicio');
    await tocar(tester, 'estudo-avancar');
    await tocar(tester, 'estudo-avancar');
    String posicao() =>
        tester.widget<Chessboard>(chave('estudo-tabuleiro')).controller.fen;
    final antes = posicao();
    await tocar(tester, 'estudo-menu');
    await capturar(tester, '112-menu-do-estudo');
    await tocar(tester, 'estudo-montar');
    await esperar(tester, chave('falta-comecar'));
    expect(find.text('Pretas, a partir de 1. d4 Nf6'), findsOneWidget);
    await tocar(tester, 'falta-comecar');
    await esperarPergunta(tester, '3. Nc3');
    await tocar(tester, 'montagem-sair');
    await esperar(tester, chave('estudo-tabuleiro'));
    expect(posicao(), antes);
  });
}
