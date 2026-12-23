// O "Treinar" do estudo (T01b, T02), no app inteiro com banco em memória: a
// folha, o treino por cima do estudo e o estudo aberto pela lista. O treino
// em si: treino_test.dart.
import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/treino.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/arvore_de_teste.dart';

const _caroKann = [
  'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ exf6 c3 Bd6',
  'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ gxf6 Nf3 Bf5',
];

Finder _chave(String chave) => find.byKey(Key(chave));

/// Dá tempo ao banco e termina as animações. O pumpAndSettle volta antes das
/// esperas do treino.
Future<void> _esperar(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pumpAndSettle();
}

Future<void> _tocar(WidgetTester tester, String chave) async {
  await tester.tap(_chave(chave));
  await _esperar(tester);
}

String _texto(WidgetTester tester, String chave) {
  final t = tester.widget<Text>(_chave(chave));
  return t.data ?? t.textSpan!.toPlainText();
}

/// O que a folha diz embaixo de cada opção.
String _embaixo(WidgetTester tester, String opcao) => tester
    .widgetList<Text>(
      find.descendant(of: _chave(opcao), matching: find.byType(Text)),
    )
    .last
    .data!;

bool _treinarLigado(WidgetTester tester) =>
    tester.widget<ButtonStyleButton>(_chave('treinar')).onPressed != null;

Future<void> _jogar(
  WidgetTester tester,
  String uci, {
  String tabuleiro = 'treino-tabuleiro',
}) async {
  final r = tester.getRect(_chave(tabuleiro));
  final lado = r.width / 8;
  for (final casa in [uci.substring(0, 2), uci.substring(2, 4)]) {
    await tester.tapAt(
      r.topLeft +
          Offset(
            (7 - (casa.codeUnitAt(0) - 97) + 0.5) * lado,
            (int.parse(casa[1]) - 0.5) * lado,
          ),
    );
    await tester.pump();
  }
}

/// Abre o app com o repertório "Caro-Kann" (pretas) e entra no estudo.
Future<(BancoDoApp, int)> _abrirEstudo(
  WidgetTester tester, [
  List<String> linhas = _caroKann,
]) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  final banco = await abrirAppDeTeste(tester);
  late int id;
  await tester.runAsync(() async {
    final criado = RepositorioDeRepertorios(banco)
        .criar(nome: 'Caro-Kann', descricao: '', cor: CorDoRepertorio.pretas);
    id = await criado;
  });
  await _esperar(tester);
  for (final linha in linhas) {
    var feito = false;
    unawaited(
      gravarLinha(
        RepositorioDaArvore(banco),
        id,
        linha,
      ).then((_) => feito = true),
    );
    for (var i = 0; i < 400 && !feito; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2)),
      );
    }
    expect(feito, isTrue);
  }
  await _esperar(tester);
  await tester.tap(find.text('Caro-Kann'));
  await _esperar(tester);
  return (banco, id);
}

void main() {
  testWidgets('a folha: números das 2 opções, apagadas quando não há o que '
      'treinar; dois toques abrem um treino só e não fecham o estudo', (
    tester,
  ) async {
    final (banco, _) = await _abrirEstudo(tester);
    // Dois toques em "Treinar" abrem uma folha só.
    await tester.tap(_chave('treinar'));
    await tester.tap(_chave('treinar'), warnIfMissed: false);
    await _esperar(tester);
    expect(_chave('folha-titulo'), findsOneWidget);
    expect(_embaixo(tester, 'treinar-tudo'), '2 linhas · 8 lances seus');
    expect(
      _embaixo(tester, 'treinar-daqui'),
      'Ande até uma posição no estudo para treinar a partir dela.',
    );
    await _tocar(tester, 'treinar-daqui'); // apagada
    expect(_chave('folha-titulo'), findsOneWidget);
    await tester.tapAt(const Offset(200, 100)); // fora: fecha
    await _esperar(tester);

    await _tocar(tester, 'estudo-bifurcacao-proxima');
    await _tocar(tester, 'treinar');
    expect(
      _embaixo(tester, 'treinar-daqui'),
      'De 5. Nxf6+ · 2 linhas · 4 lances',
    );
    await tester.tap(_chave('treinar-daqui'));
    await tester.tap(_chave('treinar-daqui'), warnIfMissed: false);
    await _esperar(tester);
    expect(find.byType(TelaDoTreino), findsOneWidget);
    expect(_texto(tester, 'treino-linha'), 'Linha 1 de 2');
    expect(_texto(tester, 'treino-faltam'), 'faltam 4 lances');
    // Volta ao estudo, na posição em que ele estava.
    await _tocar(tester, 'treino-fechar');
    expect(_chave('ficha-8'), findsOneWidget);
    expect(_chave('ficha-9'), findsNothing);
    expect(find.byType(TelaDoTreino), findsNothing);

    // No fim da linha, nada a pedir dali.
    await _tocar(tester, 'estudo-fim');
    await _tocar(tester, 'treinar');
    expect(_embaixo(tester, 'treinar-daqui'), 'Nenhum lance seu para treinar.');
    await tester.tapAt(const Offset(200, 100));
    await _esperar(tester);
    await fecharApp(tester, banco);
  });

  testWidgets('sem lances, "Treinar" apagado; com 1 lance do adversário, liga '
      'e nada há a treinar; abrir a folha tira o DESFAZER', (tester) async {
    final (banco, _) = await _abrirEstudo(tester, []);
    expect(_treinarLigado(tester), isFalse);
    await _jogar(tester, 'e2e4', tabuleiro: 'estudo-tabuleiro');
    await _esperar(tester);
    expect(find.text('DESFAZER'), findsOneWidget);
    expect(_treinarLigado(tester), isTrue);
    await _tocar(tester, 'treinar');
    expect(find.text('DESFAZER'), findsNothing);
    for (final opcao in ['treinar-tudo', 'treinar-daqui']) {
      expect(_embaixo(tester, opcao), 'Nenhum lance seu para treinar.');
    }
    await tester.tapAt(const Offset(200, 100));
    await _esperar(tester);
    await _jogar(tester, 'c7c6', tabuleiro: 'estudo-tabuleiro');
    await _esperar(tester);
    await _tocar(tester, 'estudo-voltar');
    await _tocar(tester, 'treinar');
    expect(_embaixo(tester, 'treinar-tudo'), '1 linha · 1 lance seu');
    expect(_embaixo(tester, 'treinar-daqui'), 'De 1. e4 · 1 linha · 1 lance');
    await fecharApp(tester, banco);
  });

  testWidgets('a lista abre o estudo na pergunta, sem "Treinar"; lance '
      'apagado lá sai da lista, e o estudo de baixo continua', (tester) async {
    final (banco, _) = await _abrirEstudo(tester);
    await _tocar(tester, 'estudo-bifurcacao-proxima');
    await _tocar(tester, 'treinar');
    await _tocar(tester, 'treinar-daqui');
    await _tocar(tester, 'treino-dica');
    await _jogar(tester, 'e7f6');
    await tester.pump(const Duration(milliseconds: 600));
    await _tocar(tester, 'treino-dica');
    await _jogar(tester, 'f8d6');
    await _tocar(tester, 'treino-fechar');
    expect(_texto(tester, 'fim-resumo'), 'Parou em 2 de 4 lances seus');
    await _tocar(tester, 'fim-lista');

    // Aberto na pergunta do 6… Bd6, com o lance dela ainda por jogar.
    final bd6 = await _idDe(tester, banco, 'Bd6');
    final exf6 = await _idDe(tester, banco, 'exf6');
    await _tocar(tester, 'rever-$bd6');
    expect(_chave('treinar'), findsNothing);
    expect(_chave('ficha-10'), findsOneWidget);
    expect(_chave('ficha-11'), findsNothing);
    final tabuleiro = tester.widget<Chessboard>(_chave('estudo-tabuleiro'));
    expect(tabuleiro.shapes, hasLength(1), reason: 'a seta do guardado');
    await _tocar(tester, 'apagar-$bd6');
    await _tocar(tester, 'confirmar-apagar');
    await tester.tap(find.byType(BackButton));
    await _esperar(tester);
    expect(_chave('rever-$bd6'), findsNothing);
    expect(_chave('rever-$exf6'), findsOneWidget);
    expect(find.text('Repetir o lance'), findsOneWidget);

    await _tocar(tester, 'rever-voltar');
    expect(_texto(tester, 'fim-dica'), '2', reason: 'os números não mudam');
    await _tocar(tester, 'fim-concluir');
    // O estudo de baixo, onde estava, e com "Treinar".
    expect(_chave('ficha-8'), findsOneWidget);
    expect(_chave('ficha-9'), findsNothing);
    expect(_treinarLigado(tester), isTrue);
    await fecharApp(tester, banco);
  });
}

Future<int> _idDe(WidgetTester tester, BancoDoApp banco, String san) async =>
    (await tester.runAsync(
      () async => (await banco.select(banco.lances).get())
          .singleWhere((l) => l.san == san)
          .id,
    ))!;
