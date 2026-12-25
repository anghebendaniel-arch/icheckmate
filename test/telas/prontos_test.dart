// Os repertórios prontos (R05) no app inteiro: da tela vazia ao estudo, os
// três caminhos de volta a Meus treinos, o "já tenho", os toques repetidos e
// as falhas. O tamanho da tela e o leitor de tela: prontos_layout_test.dart.
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/importacao_de_repertorio.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/estudo.dart';
import 'package:icheckmate/telas/prontos_curso.dart';
import 'package:icheckmate/telas/prontos_lista.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/arvore_de_teste.dart';
import '../apoio/pacote_que_falha.dart';
import '../apoio/treino_no_app.dart';

const _caro = 'Caro-Kann Defense';

/// Dá pumps até [alvo] aparecer (o isolate da leitura e o banco). [aCadaVez]:
/// conferido em cada quadro.
Future<void> _ate(
  WidgetTester tester,
  Finder alvo, {
  VoidCallback? aCadaVez,
}) async {
  for (var i = 0; i < 500 && alvo.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 10));
    aCadaVez?.call();
  }
  expect(alvo, findsWidgets);
  await tester.pumpAndSettle();
  await esperar(tester);
}

Future<void> _abrirPeloMenu(WidgetTester tester) async {
  await tocar(tester, 'criar-repertorio');
  await tocar(tester, 'menu-prontos');
  expect(find.byType(TelaDosProntos), findsOneWidget);
}

/// Rola a lista até o curso [id], no meio da tela.
Future<void> _rolarAte(WidgetTester tester, String id) async {
  final lista = find
      .descendant(
        of: find.byType(TelaDosProntos),
        matching: find.byType(Scrollable),
      )
      .first;
  await tester.scrollUntilVisible(chave('pronto-$id'), 200, scrollable: lista);
  await tester.pumpAndSettle();
}

Future<void> _abrirCurso(WidgetTester tester, String id) async {
  await _abrirPeloMenu(tester);
  await _rolarAte(tester, id);
  await tocar(tester, 'pronto-$id');
  expect(find.byType(TelaDoCurso), findsOneWidget);
}

Future<void> _voltar(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await esperar(tester);
}

/// Em Meus treinos, sem nada por baixo nem por cima.
void _emMeusTreinos() {
  expect(chave('criar-repertorio'), findsOneWidget);
  for (final tela in [TelaDosProntos, TelaDoCurso, TelaDoEstudo]) {
    expect(find.byType(tela, skipOffstage: false), findsNothing);
  }
}

/// O cartão [id] abre o estudo: `_telaAberta` não ficou presa.
Future<void> _cartaoAbre(WidgetTester tester, int id) async {
  await tocar(tester, 'cartao-$id');
  expect(find.byType(TelaDoEstudo), findsOneWidget);
  await _voltar(tester);
  _emMeusTreinos();
}

/// Do estudo aberto: acerta o 1… c6, para e volta a Meus treinos.
Future<void> _treinarEVoltar(WidgetTester tester) async {
  await tocar(tester, 'treinar');
  await tocar(tester, 'treinar-tudo');
  await tester.pump(const Duration(milliseconds: 600));
  await jogar(tester, 'c7c6');
  await tester.pump(const Duration(milliseconds: 600));
  await tocar(tester, 'treino-fechar');
  await tocar(tester, 'fim-concluir');
  await _voltar(tester);
  _emMeusTreinos();
}

Future<List<LinhaDeRepertorio>> _gravados(
  WidgetTester tester,
  BancoDoApp banco,
) async =>
    (await tester.runAsync(() => banco.select(banco.repertorios).get()))!;

/// Um banco com um "Caro-Kann Defense" de pretas da própria pessoa.
Future<(BancoDoApp, int)> _bancoComOCaro(WidgetTester tester) async =>
    (await tester.runAsync(() async {
      final banco = BancoDoApp(NativeDatabase.memory());
      final id = await RepositorioDeRepertorios(banco)
          .criar(nome: _caro, descricao: '', cor: CorDoRepertorio.pretas);
      await gravarLinha(RepositorioDaArvore(banco), id, 'e4 c6 d4 d5');
      return (banco, id);
    }))!;

/// Dois toques antes do próximo quadro. Direto no botão: num `tap`, o Navigator
/// já barra o 2º, e a trava do app não seria testada.
void _duasVezes(VoidCallback tocar) {
  tocar();
  tocar();
}

bool _ligado(WidgetTester tester, String nome) =>
    tester.widget<ButtonStyleButton>(chave(nome)).enabled;

void main() {
  late FlutterExceptionHandler? tratador;
  setUp(() => tratador = FlutterError.onError);
  tearDown(() => FlutterError.onError = tratador);

  /// Junta os erros relatados até a função devolvida ser chamada: um expect que
  /// falha com o tratador trocado trava o executor.
  List<AcaoDoApp> Function() juntarErros() {
    final relatados = <FlutterErrorDetails>[];
    FlutterError.onError = relatados.add;
    return () {
      FlutterError.onError = tratador;
      return [for (final r in relatados) (r as DetalhesDoErroDoApp).acao];
    };
  }

  testWidgets('tela vazia → lista → curso → dois toques em "Adicionar" → um '
      'estudo → ← em Meus treinos', (tester) async {
    telaDeCelular(tester);
    final banco = await abrirAppDeTeste(tester);
    await tester.tap(chave('ver-prontos'));
    await tester.tap(chave('ver-prontos'), warnIfMissed: false);
    await esperar(tester);
    expect(find.byType(TelaDosProntos), findsOneWidget);
    expect(find.text('Italian Game'), findsOneWidget);
    expect(chave('pronto-tenho-italian'), findsNothing);

    // Dois toques no mesmo quadro abrem um curso só.
    final cartao = tester.widget<InkWell>(chave('pronto-italian'));
    _duasVezes(cartao.onTap!);
    await esperar(tester);
    expect(find.byType(TelaDoCurso, skipOffstage: false), findsOneWidget);
    expect(find.text('Brancas, com 1. e4 e5'), findsOneWidget);
    expect(find.text('323 posições', findRichText: true), findsOneWidget);
    expect(find.text('163 lances seus', findRichText: true), findsOneWidget);
    expect(find.text('220 explicações', findRichText: true), findsOneWidget);
    expect(find.text('15 planos', findRichText: true), findsOneWidget);
    await _voltar(tester);
    expect(find.byType(TelaDosProntos), findsOneWidget);
    await tocar(tester, 'pronto-italian');

    await tester.tap(chave('pronto-adicionar'));
    await tester.tap(chave('pronto-adicionar'));
    await tester.pump();
    expect(find.text('Adicionando…'), findsOneWidget);
    expect(_ligado(tester, 'pronto-adicionar'), isFalse);
    // Nem o ← nem o voltar do Android.
    await tester.tap(find.byType(BackButton));
    expect(await tester.binding.handlePopRoute(), isTrue);
    await _ate(
      tester,
      find.byType(TelaDoEstudo),
      // O repertório novo chega pelo Stream antes de o estudo abrir.
      aCadaVez: () => expect(chave('pronto-ja-tenho'), findsNothing),
    );
    expect(find.byType(TelaDoEstudo), findsOneWidget);
    expect(find.byType(TelaDosProntos, skipOffstage: false), findsNothing);
    await _voltar(tester);
    _emMeusTreinos();
    final r = (await _gravados(tester, banco)).single;
    expect((r.nome, r.cor), ('Italian Game', CorDoRepertorio.brancas));
    expect(r.descricao, 'Do OpenRep (CC BY-SA 4.0), traduzido.');
    expect(find.text('Brancas · 323 posições'), findsOneWidget);
    await fecharApp(tester, banco);
  });

  testWidgets('voltar da lista, "Abrir o que já tenho" e "Adicionar outra '
      'cópia": o cartão conta o treino e volta a abrir', (tester) async {
    telaDeCelular(tester);
    final (banco, meu) = await _bancoComOCaro(tester);
    await abrirAppDeTeste(tester, banco: banco);
    await esperar(tester);

    // Sair da lista sem abrir nada; a rolagem fica onde estava.
    await _abrirCurso(tester, 'caro-kann');
    expect(chave('pronto-ja-tenho'), findsOneWidget);
    await _voltar(tester);
    expect(chave('pronto-caro-kann'), findsOneWidget);
    expect(chave('pronto-tenho-caro-kann'), findsOneWidget);
    await _voltar(tester);
    _emMeusTreinos();
    await _cartaoAbre(tester, meu);

    // Dois toques em "Abrir o que já tenho": um estudo, e nada gravado.
    await _abrirCurso(tester, 'caro-kann');
    final abrir = tester.widget<FilledButton>(chave('pronto-abrir'));
    _duasVezes(abrir.onPressed!);
    await esperar(tester);
    expect(find.byType(TelaDoEstudo, skipOffstage: false), findsOneWidget);
    await _treinarEVoltar(tester);
    expect(texto(tester, 'cartao-treinos-$meu'), '1 treino · último hoje');
    expect(await _gravados(tester, banco), hasLength(1));
    await _cartaoAbre(tester, meu);

    await _abrirCurso(tester, 'caro-kann');
    await tester.tap(chave('pronto-adicionar'));
    await tester.pump();
    expect(find.text('Adicionando…'), findsOneWidget);
    expect(_ligado(tester, 'pronto-abrir'), isFalse);
    await _ate(tester, find.byType(TelaDoEstudo));
    await _treinarEVoltar(tester);
    final ids = [for (final r in await _gravados(tester, banco)) r.id];
    expect(ids, hasLength(2));
    expect(
      texto(tester, 'cartao-treinos-${ids.last}'),
      '1 treino · último hoje',
    );
    await _cartaoAbre(tester, ids.last);
    await fecharApp(tester, banco);
  });

  testWidgets('o curso aberto antes de o banco responder passa a "já tenho" '
      'quando ele responde', (tester) async {
    telaDeCelular(tester);
    final banco = BancoDoApp(NativeDatabase.memory());
    final ativos = StreamController<List<Repertorio>>.broadcast();
    addTearDown(ativos.close);
    final repositorio = _RepositorioQueDemora(banco, ativos);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TelaDosProntos(
          repertorios: repositorio,
          importacao: ImportacaoDeRepertorio(banco),
          aoAbrirEstudo: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _rolarAte(tester, 'caro-kann');
    await tocar(tester, 'pronto-caro-kann');
    expect(find.text('Adicionar aos meus treinos'), findsOneWidget);
    expect(chave('pronto-ja-tenho'), findsNothing);
    final agora = DateTime(2026);
    ativos.add([
      Repertorio(
        id: 1,
        nome: _caro,
        descricao: '',
        cor: CorDoRepertorio.pretas,
        criadoEm: agora,
        atualizadoEm: agora,
      ),
    ]);
    await tester.pumpAndSettle();
    expect(chave('pronto-ja-tenho'), findsOneWidget);
    expect(chave('pronto-abrir'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(banco.close);
  });

  testWidgets('o arquivo não abre: o erro, nada gravado e o Diagnóstico; '
      'tentar de novo lê de novo', (tester) async {
    telaDeCelular(tester);
    final assets = PacoteQueFalha()..falham.add('italian.pgn');
    final banco = await abrirAppDeTeste(tester, assets: assets);
    await _abrirCurso(tester, 'italian');
    final parar = juntarErros();
    await tester.tap(chave('pronto-adicionar'));
    await esperar(tester);
    expect(parar(), [AcaoDoApp.adicionarPronto]);
    expect(
      tester.getRect(chave('erro-ao-salvar')).bottom,
      lessThanOrEqualTo(tester.getRect(chave('pronto-adicionar')).top),
    );
    expect(_ligado(tester, 'pronto-adicionar'), isTrue);
    expect(await _gravados(tester, banco), isEmpty);

    assets.falham.clear();
    await tester.tap(chave('pronto-adicionar'));
    await tester.pump();
    expect(chave('erro-ao-salvar'), findsNothing);
    await _ate(tester, find.byType(TelaDoEstudo));
    expect(await _gravados(tester, banco), hasLength(1));
    await fecharApp(tester, banco);
  });

  testWidgets('o catálogo não abre: o aviso no meio e o Diagnóstico; voltar e '
      'entrar tenta de novo', (tester) async {
    telaDeCelular(tester);
    final assets = PacoteQueFalha()..falham.add('catalogo.json');
    final banco = await abrirAppDeTeste(tester, assets: assets);
    final parar = juntarErros();
    await tester.tap(chave('ver-prontos'));
    await esperar(tester);
    expect(parar(), [AcaoDoApp.abrirProntos]);
    const aviso = 'Não foi possível abrir os repertórios prontos.';
    expect(find.text(aviso), findsOneWidget);
    await _voltar(tester);
    _emMeusTreinos();

    assets.falham.clear();
    await tocar(tester, 'ver-prontos');
    expect(find.text(aviso), findsNothing);
    expect(chave('pronto-italian'), findsOneWidget);
    await fecharApp(tester, banco);
  });
}

/// Os repertórios só chegam quando o teste manda.
class _RepositorioQueDemora extends RepositorioDeRepertorios {
  _RepositorioQueDemora(super.banco, this.ativos);

  final StreamController<List<Repertorio>> ativos;

  @override
  Stream<List<Repertorio>> observarAtivos() => ativos.stream;
}
