// Correções da revisão do comentário (P03c) dentro do estudo: reabrir a
// janela logo depois de salvar, dois toques no "Salvar" e o lance que já
// saiu. A árvore observada pode ser segurada, para a tela ficar com a antiga.
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/conferencias.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/estudo.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/arvore_de_teste.dart';
import '../apoio/motor_falso.dart';

Finder _chave(String chave) => find.byKey(Key(chave));

/// O Stream que o estudo observa só entrega árvores depois da 1ª quando
/// [soltar] termina; as outras leituras não esperam.
class _ArvoresQueDemoram extends RepositorioDaArvore {
  _ArvoresQueDemoram(super.banco);

  final soltar = Completer<void>();
  bool _doEstudo = true;
  Object? erroAoReler;
  int gravacoes = 0;

  @override
  Stream<ArvoreDoRepertorio> observarArvore(int repertorioId) {
    if (!_doEstudo) {
      return switch (erroAoReler) {
        final erro? => Stream.error(erro),
        null => super.observarArvore(repertorioId),
      };
    }
    _doEstudo = false;
    var primeira = true;
    return super.observarArvore(repertorioId).asyncMap((arvore) async {
      if (!primeira) await soltar.future;
      primeira = false;
      return arvore;
    });
  }

  @override
  Future<void> gravarComentario(int lanceId, String? comentario) {
    gravacoes++;
    return super.gravarComentario(lanceId, comentario);
  }
}

Future<void> _esperarBanco(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pumpAndSettle();
}

Future<void> _tocar(WidgetTester tester, Finder alvo) async {
  await tester.tap(alvo);
  await _esperarBanco(tester);
}

String _noCampo(WidgetTester tester) =>
    tester.widget<TextField>(_chave('campo-comentario')).controller!.text;

void main() {
  late FlutterExceptionHandler? tratadorOriginal;
  setUp(() => tratadorOriginal = FlutterError.onError);
  tearDown(() => FlutterError.onError = tratadorOriginal);

  late BancoDoApp banco;
  late _ArvoresQueDemoram arvores;
  late int id;

  /// O estudo por cima de outra tela, em 1… e5, comentado com "Antigo".
  Future<void> abrir(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    banco = BancoDoApp(NativeDatabase.memory());
    arvores = _ArvoresQueDemoram(banco);
    addTearDown(() {
      if (!arvores.soltar.isCompleted) arvores.soltar.complete();
    });
    final repertorios = RepositorioDeRepertorios(banco);
    await tester.runAsync(() async {
      id = await repertorios.criar(
        nome: 'Italiana',
        descricao: '',
        cor: CorDoRepertorio.brancas,
      );
      final direto = RepositorioDaArvore(banco);
      await gravarLinha(direto, id, 'e4 e5');
      final arvore = await direto.observarArvore(id).first;
      await direto.gravarComentario(
        arvore.lances.singleWhere((l) => l.san == 'e5').id,
        'Antigo',
      );
    });
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt', 'BR'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TelaDoEstudo(
                  repertorioId: id,
                  repertorios: repertorios,
                  arvores: arvores,
                  treinos: RepositorioDeTreinos(banco),
                  salvarArquivo: (_, _) async => false,
                  preferencias: Preferencias.emMemoria(),
                  motor: MotorFalso(),
                  conferencias: Conferencias.emMemoria(),
                  carregarAberturas: () async => baseDeTeste,
                ),
              ),
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await _tocar(tester, find.text('abrir'));
    await _tocar(tester, _chave('estudo-fim'));
    expect(find.text('Antigo'), findsOneWidget);
  }

  testWidgets('salvar e reabrir na hora mostra o texto novo, mesmo com a '
      'árvore observada atrasada', (tester) async {
    await abrir(tester);
    await _tocar(tester, _chave('comentario'));
    expect(_noCampo(tester), 'Antigo');
    await tester.enterText(_chave('campo-comentario'), 'Novo');
    await _tocar(tester, _chave('salvar-comentario'));
    expect(_chave('campo-comentario'), findsNothing);

    await _tocar(tester, _chave('comentario'));
    expect(_noCampo(tester), 'Novo');

    // Sem mudar nada, "Salvar" fecha, sem esperar árvore nenhuma.
    await _tocar(tester, _chave('salvar-comentario'));
    expect(_chave('campo-comentario'), findsNothing);
    arvores.soltar.complete();
    await _esperarBanco(tester);
    expect(find.text('Novo'), findsOneWidget);
    await fecharApp(tester, banco);
  });

  testWidgets('dois toques em "Salvar" no mesmo quadro: grava uma vez, e o '
      'estudo continua aberto', (tester) async {
    await abrir(tester);
    arvores.soltar.complete();
    await _tocar(tester, _chave('comentario'));
    await tester.enterText(_chave('campo-comentario'), 'Novo');
    await tester.pump();
    await tester.tap(_chave('salvar-comentario'));
    await tester.tap(_chave('salvar-comentario'));
    await _esperarBanco(tester);
    expect(arvores.gravacoes, 1);
    expect(_chave('campo-comentario'), findsNothing);
    expect(_chave('estudo-tabuleiro'), findsOneWidget);
    expect(find.text('Novo'), findsOneWidget);
    await fecharApp(tester, banco);
  });

  testWidgets('a releitura falha: a janela fecha (o texto está salvo) e o '
      'estudo mostra que a árvore não abriu', (tester) async {
    await abrir(tester);
    await _tocar(tester, _chave('comentario'));
    await tester.enterText(_chave('campo-comentario'), 'Novo');
    final relatados = <FlutterErrorDetails>[];
    final doTeste = FlutterError.onError;
    FlutterError.onError = relatados.add;
    arvores.erroAoReler = StateError('não leu');
    await _tocar(tester, _chave('salvar-comentario'));
    FlutterError.onError = doTeste;
    expect(_chave('campo-comentario'), findsNothing);
    expect(find.text('Não foi possível salvar. Tente de novo.'), findsNothing);
    expect(find.text('Não foi possível abrir o repertório.'), findsOneWidget);
    expect(
      (relatados.single as DetalhesDoErroDoApp).acao,
      AcaoDoApp.abrirRepertorio,
    );
    final linhas = await tester.runAsync(
      () => banco.select(banco.lances).get(),
    );
    expect(linhas!.map((l) => l.comentario), contains('Novo'));
    arvores.soltar.complete();
    await _esperarBanco(tester);
    await fecharApp(tester, banco);
  });

  testWidgets('o lance saiu com o ⋮ aberto: tocar em "Editar comentário" não '
      'abre a janela', (tester) async {
    await abrir(tester);
    arvores.soltar.complete();
    await _tocar(tester, _chave('estudo-menu'));
    expect(find.text('Editar comentário de 1… e5'), findsOneWidget);
    // Como o DESFAZER do lance novo.
    await tester.runAsync(() async {
      final linhas = await banco.select(banco.lances).get();
      await RepositorioDaArvore(banco)
          .apagarRamo(linhas.singleWhere((l) => l.san == 'e5').id);
    });
    await _esperarBanco(tester);
    await _tocar(tester, _chave('estudo-comentar'));
    expect(_chave('campo-comentario'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(_chave('estudo-tabuleiro'), findsOneWidget);
    await fecharApp(tester, banco);
  });
}
