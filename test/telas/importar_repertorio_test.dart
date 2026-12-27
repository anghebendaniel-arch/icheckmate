// Importar arquivo PGN (P01b, P02), no app inteiro com o seletor trocado: o
// menu do "Criar", a tela com e sem sugestão, os erros e a gravação.
import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/arquivos_do_aparelho.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/estudo.dart';
import 'package:icheckmate/telas/importar_repertorio.dart';
import 'package:material_ui/material_ui.dart';

import '../../integration_test/amostras_de_pgn.dart';
import '../apoio/app_de_teste.dart';

Finder _chave(String chave) => find.byKey(Key(chave));

String _arquivo(String nome) =>
    io.File('test/amostras/chess_prep/$nome').readAsStringSync();

/// Dá pumps até [alvo] aparecer (o isolate da leitura e o banco).
Future<void> _ate(WidgetTester tester, Finder alvo) async {
  for (var i = 0; i < 500 && alvo.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 10));
  }
  expect(alvo, findsWidgets);
  await tester.pumpAndSettle();
}

Future<void> _escolherImportar(WidgetTester tester) async {
  await tester.tap(_chave('criar-repertorio'));
  await tester.pumpAndSettle();
  await tester.tap(_chave('menu-importar-pgn'));
}

/// Abre o app e a tela de importar com [pgn].
Future<BancoDoApp> _abrirTela(
  WidgetTester tester,
  String pgn, {
  String nome = 'amostra.pgn',
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  final banco = await abrirAppDeTeste(
    tester,
    escolherArquivo: () async => (nome: nome, bytes: utf8.encode(pgn)),
  );
  await _escolherImportar(tester);
  await _ate(tester, find.byType(TelaDeImportar));
  return banco;
}

bool _importarLigado(WidgetTester tester) =>
    tester.widget<FilledButton>(_chave('importar')).enabled;

Set<Object?> _coresMarcadas(WidgetTester tester) => tester
    .widget<SegmentedButton<Object?>>(
      find.byWidgetPredicate((w) => w is SegmentedButton),
    )
    .selected;

Future<int> _quantos(WidgetTester tester, BancoDoApp banco) async =>
    (await tester.runAsync(() => banco.select(banco.repertorios).get()))!
        .length;

const _naoDeu = 'Não foi possível importar';

void main() {
  late FlutterExceptionHandler? tratadorOriginal;
  setUp(() => tratadorOriginal = FlutterError.onError);
  tearDown(() => FlutterError.onError = tratadorOriginal);

  test('as amostras do cenário são as de test/amostras/', () {
    expect(amostraAlbin, _arquivo('amostra-albin-pretas.pgn'));
    expect(amostraEmpateComAvisos, _arquivo('amostra-empate-com-avisos.pgn'));
  });

  testWidgets('menu do "Criar" logo abaixo do botão; voltar do seletor sem '
      'escolher não avisa nada', (tester) async {
    final banco = await abrirAppDeTeste(tester);
    await tester.tap(_chave('criar-repertorio'));
    await tester.pumpAndSettle();
    final botao = tester.getRect(_chave('criar-repertorio'));
    final novo = tester.getRect(_chave('menu-novo-repertorio'));
    final montar = tester.getRect(_chave('menu-montar-com-ajuda'));
    final prontos = tester.getRect(_chave('menu-prontos'));
    final importar = tester.getRect(_chave('menu-importar-pgn'));
    expect(novo.height, 56);
    // A fonte do teste é mais larga: aqui a ajuda quebra em duas linhas.
    expect(importar.height, greaterThanOrEqualTo(56));
    expect(novo.top, closeTo(botao.bottom + 8, 1));
    expect(montar.top, novo.bottom);
    expect(prontos.top, montar.bottom);
    expect(importar.top, prontos.bottom);
    expect(find.text('Novo repertório'), findsOneWidget);
    expect(find.text('Montar com ajuda'), findsOneWidget);
    expect(find.text('O app sugere os lances'), findsOneWidget);
    expect(find.text('Repertórios prontos'), findsOneWidget);
    expect(find.text('10 aberturas, com planos'), findsOneWidget);
    expect(find.text('Importar arquivo PGN'), findsOneWidget);
    expect(find.text('Do Chess Prep ou de outro app'), findsOneWidget);

    await tester.tap(_chave('menu-importar-pgn'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum repertório ainda'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('com sugestão: resumo, nome do Event e Pretas marcada; trocar a '
      'cor não muda a linha; Cancelar não grava', (tester) async {
    final banco = await _abrirTela(tester, amostraAlbin);
    expect(find.text('Importar repertório'), findsOneWidget);
    expect(find.text('amostra.pgn'), findsOneWidget);
    expect(find.text('49 posições'), findsOneWidget);
    expect(find.text('Nenhum comentário'), findsOneWidget);
    expect(find.text('1 transposição juntada'), findsOneWidget);
    expect(_chave('avisos'), findsNothing);
    expect(find.text('Amostra Contragambito Albin Pretas'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    const sugestao =
        'Sugestão: pretas. No arquivo, as brancas têm mais de um lance em 3 '
        'posições, e as pretas em 1. O lado do repertório costuma ramificar '
        'menos.';
    expect(find.text(sugestao), findsOneWidget);
    expect('${_coresMarcadas(tester)}', contains('pretas'));
    expect(_importarLigado(tester), isTrue);

    await tester.tap(_chave('cor-brancas'));
    await tester.pumpAndSettle();
    expect('${_coresMarcadas(tester)}', contains('brancas'));
    expect(find.text(sugestao), findsOneWidget);

    await tester.enterText(_chave('campo-nome'), '  ');
    await tester.pump();
    expect(_importarLigado(tester), isFalse);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum repertório ainda'), findsOneWidget);
    expect(await _quantos(tester, banco), 0);
    await fecharApp(tester, banco);
  });

  testWidgets('empate: nenhuma cor, Importar desligado até escolher; avisos '
      'fechados, na ordem do leitor', (tester) async {
    final banco = await _abrirTela(tester, amostraEmpateComAvisos);
    expect(find.text('9 posições'), findsOneWidget);
    expect(find.text('3 comentários'), findsOneWidget);
    expect(find.textContaining('transposiç'), findsNothing);
    expect(
      find.text(
        'Escolha a cor: no arquivo, brancas e pretas têm mais de um lance no '
        'mesmo número de posições (1).',
      ),
      findsOneWidget,
    );
    expect(_coresMarcadas(tester), isEmpty);
    expect(_importarLigado(tester), isFalse);

    const repete =
        'Jogo 1, 3… Nb8: voltaria a uma posição anterior e não entrou.';
    const outra = 'Jogo 2: começa em outra posição e ficou de fora.';
    expect(find.text('2 avisos'), findsOneWidget);
    expect(find.text(repete), findsNothing);
    await tester.tap(_chave('avisos'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text(repete)).dy,
      lessThan(tester.getTopLeft(find.text(outra)).dy),
    );
    await tester.tap(_chave('avisos'));
    await tester.pumpAndSettle();
    expect(find.text(repete), findsNothing);

    await tester.tap(_chave('cor-brancas'));
    await tester.pumpAndSettle();
    expect(_importarLigado(tester), isTrue);
    // Tocar na cor marcada não a desmarca.
    await tester.tap(_chave('cor-brancas'));
    await tester.pumpAndSettle();
    expect(_coresMarcadas(tester), hasLength(1));
    await fecharApp(tester, banco);
  });

  testWidgets('sem Event: o nome do arquivo sem a extensão; dois toques em '
      '"Importar" no mesmo quadro: um repertório e um estudo; ← mostra o '
      'cartão', (tester) async {
    final banco = await _abrirTela(
      tester,
      _arquivo('amostra-albin-pretas-texto.txt'),
      nome: 'Texto export albin.txt',
    );
    expect(find.text('Texto export albin'), findsOneWidget);
    await tester.tap(_chave('importar'));
    await tester.tap(_chave('importar'));
    await _ate(tester, _chave('estudo-tabuleiro'));
    expect(await _quantos(tester, banco), 1);
    expect(find.byType(TelaDoEstudo, skipOffstage: false), findsOneWidget);
    expect(find.byType(TelaDeImportar, skipOffstage: false), findsNothing);
    expect(find.text('Texto export albin'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await _ate(tester, find.text('Pretas · 49 posições'));
    expect(_chave('criar-repertorio'), findsOneWidget);
    await fecharApp(tester, banco);
  });

  testWidgets('falha ao gravar: linha de erro acima dos botões, erro no '
      'Diagnóstico, nada gravado; tentar de novo funciona', (tester) async {
    final banco = await _abrirTela(tester, amostraAlbin);
    await tester.runAsync(
      () => banco.customStatement(
        'CREATE TRIGGER recusa BEFORE INSERT ON lances '
        "BEGIN SELECT RAISE(ABORT, 'recusado'); END",
      ),
    );
    final relatados = <FlutterErrorDetails>[];
    final doTeste = FlutterError.onError;
    FlutterError.onError = relatados.add;
    await tester.enterText(_chave('campo-nome'), 'Albin');
    await tester.pump();
    await tester.tap(_chave('importar'));
    await _ate(tester, _chave('erro-ao-salvar'));
    FlutterError.onError = doTeste;
    expect(
      tester.getRect(_chave('erro-ao-salvar')).bottom,
      lessThanOrEqualTo(tester.getRect(_chave('importar')).top),
    );
    final relatado = relatados.single as DetalhesDoErroDoApp;
    expect(relatado.acao, AcaoDoApp.importarRepertorio);
    expect(find.text('Albin'), findsOneWidget);
    expect(await _quantos(tester, banco), 0);

    await tester.runAsync(() => banco.customStatement('DROP TRIGGER recusa'));
    await tester.tap(_chave('importar'));
    await _ate(tester, _chave('estudo-tabuleiro'));
    expect(await _quantos(tester, banco), 1);
    await fecharApp(tester, banco);
  });

  testWidgets('durante a gravação: "Importando…", campos só de leitura e não '
      'dá para sair', (tester) async {
    final banco = await _abrirTela(tester, amostraAlbin);
    // Uma transação aberta segura a gravação do app.
    final segurar = Stopwatch()..start();
    var solto = false;
    final trava = banco.transaction(() async {
      while (!solto && segurar.elapsed < const Duration(seconds: 20)) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    });
    await tester.pump();
    await tester.tap(_chave('importar'));
    await tester.pump();
    expect(find.text('Importando…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<TextField>(_chave('campo-nome')).readOnly, isTrue);
    await tester.binding.handlePopRoute();
    await tester.tap(find.byType(BackButton));
    await tester.tap(find.text('Cancelar'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Importando…'), findsOneWidget);
    solto = true;
    await tester.pump(const Duration(milliseconds: 10));
    await trava;
    await _ate(tester, _chave('estudo-tabuleiro'));
    await fecharApp(tester, banco);
  });

  testWidgets('erros do arquivo: aviso sobre Meus treinos, com o motivo, e '
      'nada vai ao Diagnóstico', (tester) async {
    final relatados = <FlutterErrorDetails>[];
    late EscolherArquivo escolher;
    final banco = await abrirAppDeTeste(
      tester,
      escolherArquivo: () => escolher(),
    );
    EscolherArquivo com(List<int> bytes) =>
        () async => (nome: 'x.pgn', bytes: Uint8List.fromList(bytes));
    final doTeste = FlutterError.onError;
    FlutterError.onError = relatados.add;
    // Conferidos só depois de devolver o tratador do teste: um expect que
    // falha com ele trocado trava o executor.
    final achados = <bool>[];
    for (final (seletor, motivo) in <(EscolherArquivo, String)>[
      (
        com(utf8.encode(amostraComErro)),
        'Jogo 1, lance 3. Cf3: lance ilegal ou que não se entende.',
      ),
      (
        com(utf8.encode('[Event "Vazio"]\n\n*')),
        'O arquivo não tem nenhum lance que comece na posição inicial.',
      ),
      (
        () async => throw const ErroDePgn(TipoDeErroDePgn.arquivoGrande),
        'O arquivo passa de 2 MB. O iCheckmate importa repertórios, não bases '
            'de partidas.',
      ),
      (
        () async => throw const ErroDePgn(TipoDeErroDePgn.muitosLances),
        'O arquivo passa de 10.000 lances. O iCheckmate importa repertórios, '
            'não bases de partidas.',
      ),
    ]) {
      escolher = seletor;
      await _escolherImportar(tester);
      await _ate(tester, find.text(_naoDeu));
      achados.add(
        find.text(motivo).evaluate().length == 1 &&
            find.text('Nada foi importado.').evaluate().length == 1,
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      achados.add(find.text('Nenhum repertório ainda').evaluate().isNotEmpty);
    }
    // Uma "foto": cai num dos erros, sem travar.
    escolher = com([0xFF, 0xD8, 0xFF, 0xE0, for (var i = 0; i < 5000; i++) i]);
    await _escolherImportar(tester);
    await _ate(tester, find.text(_naoDeu));
    FlutterError.onError = doTeste;
    expect(achados, List.filled(8, true));
    expect(relatados, isEmpty);
    expect(await _quantos(tester, banco), 0);
    await fecharApp(tester, banco);
  });

  testWidgets('o sistema não entrega o arquivo: aviso e erro no '
      'Diagnóstico', (tester) async {
    final banco = await abrirAppDeTeste(
      tester,
      escolherArquivo: () async => throw StateError('sem acesso'),
    );
    final relatados = <FlutterErrorDetails>[];
    final doTeste = FlutterError.onError;
    FlutterError.onError = relatados.add;
    await _escolherImportar(tester);
    await _ate(tester, find.text(_naoDeu));
    FlutterError.onError = doTeste;
    expect(find.text('Não foi possível abrir o arquivo.'), findsOneWidget);
    expect(find.text('Nada foi importado.'), findsOneWidget);
    expect(
      (relatados.single as DetalhesDoErroDoApp).acao,
      AcaoDoApp.abrirArquivo,
    );
    await fecharApp(tester, banco);
  });

  testWidgets('"Lendo o arquivo…" só depois de 1 s, e não fecha ao tocar '
      'fora', (tester) async {
    final banco = await abrirAppDeTeste(
      tester,
      escolherArquivo: () async =>
          (nome: 'x.pgn', bytes: utf8.encode(amostraAlbin)),
    );
    await _escolherImportar(tester);
    // Sem runAsync, o isolate não responde: a leitura "demora".
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('Lendo o arquivo…'), findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Lendo o arquivo…'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Lendo o arquivo…'), findsOneWidget);
    await _ate(tester, find.byType(TelaDeImportar));
    expect(find.text('Lendo o arquivo…'), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('com o seletor aberto, um toque num cartão e o voltar não fazem '
      'nada; o 1 s do "Lendo o arquivo…" conta da volta (P01c)', (
    tester,
  ) async {
    final resposta = Completer<ArquivoEscolhido?>();
    final banco = await abrirAppDeTeste(
      tester,
      escolherArquivo: () => resposta.future,
    );
    unawaited(
      RepositorioDeRepertorios(banco)
          .criar(nome: 'Inglesa', descricao: '', cor: CorDoRepertorio.brancas),
    );
    await _ate(tester, find.text('Inglesa'));
    await tester.tap(_chave('criar-repertorio'));
    await tester.pumpAndSettle();
    await tester.tap(_chave('menu-importar-pgn'));
    // Antes e depois do 1º quadro, com o seletor ainda por abrir.
    await tester.tap(find.text('Inglesa'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Inglesa'), warnIfMissed: false);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(TelaDoEstudo), findsNothing);
    expect(find.text('Lendo o arquivo…'), findsNothing);

    // O seletor cobre o app por um bom tempo, e a pessoa volta.
    for (final estado in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(estado);
    }
    await tester.pump(const Duration(seconds: 5));
    for (final estado in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(estado);
    }
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('Lendo o arquivo…'), findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(find.text('Lendo o arquivo…'), findsOneWidget);

    resposta.complete(null);
    await tester.pumpAndSettle();
    expect(find.text('Lendo o arquivo…'), findsNothing);
    await tester.tap(find.text('Inglesa'));
    await _ate(tester, find.byType(TelaDoEstudo));
    await fecharApp(tester, banco);
  });
}
