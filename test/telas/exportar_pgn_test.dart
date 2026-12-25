// Exportar PGN (P04) no app inteiro, com a tela "Salvar" trocada: o item do
// cartão e o do estudo, a janela dos comentários, os avisos e a tela coberta.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/arquivos_do_aparelho.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/erro_de_arquivo.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/estudo.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/arvore_com_planos.dart';
import '../apoio/arvore_de_teste.dart';

Finder _chave(String chave) => find.byKey(Key(chave));

final _janela = _chave('exportar-confirmar');
const _salvo = 'PGN salvo.';
const _falhou = 'Não foi possível exportar. Tente de novo.';

/// Dá pumps até [pronto] valer (o banco e o isolate da escrita).
Future<void> _ateQue(WidgetTester tester, bool Function() pronto) async {
  for (var i = 0; i < 500 && !pronto(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 10));
  }
  expect(pronto(), isTrue);
}

Future<void> _ate(WidgetTester tester, Finder alvo) =>
    _ateQue(tester, () => alvo.evaluate().isNotEmpty);

/// A tela "Salvar" trocada: guarda o que recebeu e responde com [resposta].
class _Salvar {
  final pedidos = <(String, String)>[];
  Future<bool> Function() resposta = () async => true;

  Future<bool> chamar(String nome, Uint8List bytes) {
    pedidos.add((nome, utf8.decode(bytes)));
    return resposta();
  }
}

typedef _App = ({BancoDoApp banco, _Salvar salvar, int id});

/// O app com um repertório: com [lances], a linha 1. e4 e5 2. Nf3; com
/// [comentario], no 1… e5.
Future<_App> _abrir(
  WidgetTester tester, {
  bool lances = true,
  String? comentario,
  String nome = 'Índia do Rei',
  List<String> planos = const [],
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  final salvar = _Salvar();
  final SalvarArquivo trocado = salvar.chamar;
  final banco = await abrirAppDeTeste(tester, salvarArquivo: trocado);
  var id = 0;
  var feito = false;
  unawaited(() async {
    id = await RepositorioDeRepertorios(banco)
        .criar(nome: nome, descricao: '', cor: CorDoRepertorio.pretas);
    final arvores = RepositorioDaArvore(banco);
    if (lances) await gravarLinha(arvores, id, 'e4 e5 Nf3');
    for (final linha in planos) {
      await gravarLinhaComPlano(arvores, id, linha);
    }
    if (comentario != null) {
      final arvore = await arvores.observarArvore(id).first;
      final e5 = arvore.lances.singleWhere((l) => l.san == 'e5');
      await arvores.gravarComentario(e5.id, comentario);
    }
    feito = true;
  }());
  await _ateQue(tester, () => feito);
  await _ate(
    tester,
    find.textContaining(
      !lances
          ? 'Pretas · nenhum lance ainda'
          : planos.isEmpty
          ? 'Pretas · 3 posições'
          : RegExp(r'^Pretas · \d+ posições$'),
    ),
  );
  await tester.pumpAndSettle();
  return (banco: banco, salvar: salvar, id: id);
}

Future<void> _menuDoCartao(WidgetTester tester, int id) async {
  await tester.tap(_chave('menu-$id'));
  await tester.pumpAndSettle();
}

Future<void> _exportarPeloCartao(WidgetTester tester, int id) async {
  await _menuDoCartao(tester, id);
  await tester.tap(_chave('exportar-$id'));
}

Future<void> _menuDoEstudo(WidgetTester tester, int id) async {
  await tester.tap(_chave('cartao-$id'));
  await _ate(tester, _chave('estudo-menu'));
  await tester.pumpAndSettle();
  await tester.tap(_chave('estudo-menu'));
  await tester.pumpAndSettle();
}

/// Tempo de sobra para um aviso ou um "Salvar" que não devia vir.
Future<void> _esperar(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

void main() {
  late FlutterExceptionHandler? tratadorOriginal;
  setUp(() => tratadorOriginal = FlutterError.onError);
  tearDown(() => FlutterError.onError = tratadorOriginal);

  testWidgets('com planos (R08b): entram como idas e voltas do rei; o que não '
      'cabe fica fora, e o aviso diz quantos; sem escolher onde salvar, nenhum '
      'aviso', (tester) async {
    const naoCabe = 'Nf3 Nf6 — g6 — Bg7'; // o rei branco não tem lance
    for (final (planos, aviso, trecho) in [
      (['e4 e5 Nf3 d6 — a6 — h6'], _salvo, '3. Ke2 a6 4. Ke1 h6'),
      (['e4 e5 Nf3 d6 — a6'], _salvo, '3. Ke2 a6 4. Ke1 *'),
      (
        ['d4 Nf6 c4 g6 Nc3 Bg7 e4 d6', 'd4 Nf6 c4 g6 — Bg7 — d6'],
        _salvo,
        '3. Kd2 Bg7 4. Ke1 d6',
      ),
      ([naoCabe], 'PGN salvo. 1 plano ficou de fora.', 'Nf3 Nf6'),
      (
        [naoCabe, 'Nf3 d5 — c6'],
        'PGN salvo. 2 planos ficaram de fora.',
        'Nf3 Nf6',
      ),
    ]) {
      final (:banco, :salvar, :id) = await _abrir(tester, planos: planos);
      await _exportarPeloCartao(tester, id);
      await _ate(tester, find.text(aviso));
      final texto = salvar.pedidos.single.$2;
      expect(texto, contains(trecho));
      expect(texto, isNot(contains('—')));
      expect(texto, isNot(contains('--')));
      expect(texto, isNot(contains('1. Nf3 Nf6 2.')));
      salvar.resposta = () async => false;
      await _ateQue(tester, () => find.text(aviso).evaluate().isEmpty);
      await _exportarPeloCartao(tester, id);
      await _ateQue(tester, () => salvar.pedidos.length == 2);
      await _esperar(tester);
      expect(find.textContaining('PGN salvo.'), findsNothing);
      await fecharApp(tester, banco);
    }
  });

  testWidgets(
    'a janela conta as posições da árvore que vai ao arquivo (R08b)',
    (tester) async {
      final (:banco, :salvar, :id) = await _abrir(
        tester,
        comentario: 'Centro',
        planos: ['e4 e5 Nf3 d6 — a6'],
      );
      await _exportarPeloCartao(tester, id);
      await _ate(tester, _janela);
      // e4 e5 Nf3 d6 Ke2 a6 Ke1; no app, a espera não conta como posição.
      expect(find.textContaining('Índia do Rei · 7 posições.'), findsOneWidget);
      await tester.tap(_janela);
      await _ate(tester, find.text(_salvo));
      expect(salvar.pedidos.single.$2, contains('{Centro}'));
      await fecharApp(tester, banco);
    },
  );

  testWidgets('cartão: o item no meio do menu; sem comentários, direto ao '
      '"Salvar", e o aviso some em 4 s', (tester) async {
    final (:banco, :salvar, :id) = await _abrir(tester);
    await _menuDoCartao(tester, id);
    final alturas = [
      for (final texto in [
        'Editar nome e descrição',
        'Exportar PGN',
        'Mover para a lixeira',
      ])
        tester.getTopLeft(find.text(texto)).dy,
    ];
    expect(alturas, [...alturas]..sort());
    await tester.tap(_chave('exportar-$id'));
    await _ate(tester, find.text(_salvo));
    expect(_janela, findsNothing);
    final (nome, texto) = salvar.pedidos.single;
    expect(nome, 'Índia do Rei.pgn');
    expect(texto, startsWith('[Event "Índia do Rei"]\n[Site "iCheckmate"]\n'));
    expect(texto, endsWith('\n\n1. e4 e5 2. Nf3 *\n'));
    await tester.pumpAndSettle(); // os 4 s contam do fim da entrada
    expect(find.text(_salvo), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text(_salvo), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('cartão sem lances: só o aviso', (tester) async {
    final (:banco, :salvar, :id) = await _abrir(tester, lances: false);
    await _exportarPeloCartao(tester, id);
    await _ate(tester, find.text('Este repertório ainda não tem lances.'));
    expect(_janela, findsNothing);
    expect(salvar.pedidos, isEmpty);
    await fecharApp(tester, banco);
  });

  testWidgets('cartão com a árvore que não abre: aviso e Diagnóstico, em '
      'Repertórios', (tester) async {
    final (:banco, :salvar, :id) = await _abrir(tester);
    await _menuDoCartao(tester, id);
    final relatados = <FlutterErrorDetails>[];
    final doTeste = FlutterError.onError;
    FlutterError.onError = relatados.add;
    var feito = false;
    unawaited(
      banco
          .customStatement('ALTER TABLE lances RENAME TO sumiu')
          .then((_) => feito = true),
    );
    await _ateQue(tester, () => feito);
    await tester.tap(_chave('exportar-$id'));
    await _esperar(tester);
    FlutterError.onError = doTeste;
    expect(find.text('Não foi possível abrir o repertório.'), findsOneWidget);
    final acao = (relatados.single as DetalhesDoErroDoApp).acao;
    expect(acao, AcaoDoApp.abrirRepertorio);
    expect(acao.area, AreaDoDiagnostico.repertorios);
    expect(salvar.pedidos, isEmpty);
    await fecharApp(tester, banco);
  });

  testWidgets('estudo: apagado sem lances', (tester) async {
    final (:banco, :salvar, :id) = await _abrir(tester, lances: false);
    await _menuDoEstudo(tester, id);
    final item = tester.widget<PopupMenuItem<VoidCallback>>(
      _chave('estudo-exportar'),
    );
    expect(item.enabled, isFalse);
    await tester.tap(_chave('estudo-exportar'), warnIfMissed: false);
    await _esperar(tester);
    expect(salvar.pedidos, isEmpty);
    await fecharApp(tester, banco);
  });

  testWidgets('estudo com 1 comentário: a janela, com a chave ligada; '
      'exportar leva o comentário', (tester) async {
    final (:banco, :salvar, :id) = await _abrir(tester, comentario: 'Centro');
    await _menuDoEstudo(tester, id);
    await tester.tap(_chave('estudo-exportar'));
    await _ate(tester, _janela);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Índia do Rei · 3 posições. O arquivo sai no formato do Chess Prep, '
        'que outros apps de xadrez também leem.',
      ),
      findsOneWidget,
    );
    expect(find.text('Incluir comentários'), findsOneWidget);
    expect(find.text('1 comentário'), findsOneWidget);
    expect(
      tester.widget<SwitchListTile>(_chave('exportar-comentarios')).value,
      isTrue,
    );
    await tester.tap(_janela);
    await _ate(tester, find.text(_salvo));
    expect(
      salvar.pedidos.single.$2,
      endsWith('\n1. e4 e5 {Centro} 2. Nf3 *\n'),
    );
    expect(find.byType(TelaDoEstudo), findsOneWidget);
    await fecharApp(tester, banco);
  });

  testWidgets('chave desligada: o arquivo sai sem nenhuma "{"', (tester) async {
    final (:banco, :salvar, :id) = await _abrir(tester, comentario: 'Centro');
    await _exportarPeloCartao(tester, id);
    await _ate(tester, _janela);
    await tester.pumpAndSettle();
    await tester.tap(_chave('exportar-comentarios'));
    await tester.pumpAndSettle();
    await tester.tap(_janela);
    await _ate(tester, find.text(_salvo));
    expect(salvar.pedidos.single.$2, isNot(contains('{')));
    expect(salvar.pedidos.single.$2, endsWith('\n1. e4 e5 2. Nf3 *\n'));
    await fecharApp(tester, banco);
  });

  testWidgets('Cancelar, tocar fora e voltar fecham a janela sem salvar nem '
      'avisar, e soltam a tela', (tester) async {
    final (:banco, :salvar, :id) = await _abrir(tester, comentario: 'Centro');
    for (final sair in <Future<void> Function()>[
      () => tester.tap(_chave('exportar-cancelar')),
      () => tester.tapAt(const Offset(5, 5)),
      () => tester.binding.handlePopRoute(),
    ]) {
      await _exportarPeloCartao(tester, id);
      await _ate(tester, _janela);
      await tester.pumpAndSettle();
      await sair();
      await _esperar(tester);
      expect(_janela, findsNothing);
    }
    expect(salvar.pedidos, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('falha ao gravar: aviso, e o erro no Diagnóstico, em Outros; '
      'voltar sem salvar: nada', (tester) async {
    final (:banco, :salvar, :id) = await _abrir(tester);
    salvar.resposta = () async => false;
    await _exportarPeloCartao(tester, id);
    await _ateQue(tester, () => salvar.pedidos.length == 1);
    await _esperar(tester);
    expect(find.byType(SnackBar), findsNothing);

    salvar.resposta = () async => throw const ErroDeArquivo('nao_gravou');
    final relatados = <FlutterErrorDetails>[];
    final doTeste = FlutterError.onError;
    FlutterError.onError = relatados.add;
    await _exportarPeloCartao(tester, id);
    await _esperar(tester);
    FlutterError.onError = doTeste;
    expect(find.text(_falhou), findsOneWidget);
    final acao = (relatados.single as DetalhesDoErroDoApp).acao;
    expect(acao, AcaoDoApp.exportarPgn);
    expect(acao.area, AreaDoDiagnostico.outros);
    await fecharApp(tester, banco);
  });

  testWidgets('dois toques no item e em "Exportar": um "Salvar" só; até ele '
      'responder, nem toque nem voltar valem', (tester) async {
    final (:banco, :salvar, :id) = await _abrir(tester, comentario: 'Centro');
    final resposta = Completer<bool>();
    salvar.resposta = () => resposta.future;
    await _menuDoCartao(tester, id);
    await tester.tap(_chave('exportar-$id'));
    await tester.tap(_chave('exportar-$id'), warnIfMissed: false);
    await _ate(tester, _janela);
    await tester.pumpAndSettle();
    expect(_janela, findsOneWidget);
    await tester.tap(_janela);
    await tester.tap(_janela, warnIfMissed: false);
    await tester.tap(_chave('cartao-$id'), warnIfMissed: false);
    await _ateQue(tester, () => salvar.pedidos.isNotEmpty);
    await tester.tap(_chave('cartao-$id'), warnIfMissed: false);
    await tester.binding.handlePopRoute();
    await _esperar(tester);
    expect(find.byType(TelaDoEstudo), findsNothing);
    expect(find.byType(SnackBar), findsNothing);

    resposta.complete(true);
    await _ate(tester, find.text(_salvo));
    await _esperar(tester);
    expect(salvar.pedidos, hasLength(1));
    // A tela volta a aceitar toques.
    await tester.tap(_chave('cartao-$id'));
    await _ate(tester, find.byType(TelaDoEstudo));
    await fecharApp(tester, banco);
  });
}
