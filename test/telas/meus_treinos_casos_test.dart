// Casos de borda de Meus treinos: toque duplo, dois avisos de lixeira
// seguidos, falhas do banco (abrir e gravar) e a virada do dia.
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/conferencias.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/erros_do_banco.dart';
import 'package:icheckmate/dados/gravacao_da_montagem.dart';
import 'package:icheckmate/dados/importacao_de_repertorio.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/estudo.dart';
import 'package:icheckmate/telas/meus_treinos.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/partidas_no_app.dart';
import '../apoio/treino_no_app.dart' show bancoComCaroKann;
import '../apoio/treinos_de_teste.dart';

Finder _chave(String chave) => find.byKey(Key(chave));

Future<void> _esperarBanco(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

/// Repositório cujas gravações (ou a leitura) falham.
class _RepositorioQueFalha extends RepositorioDeRepertorios {
  _RepositorioQueFalha(super.banco, {this.erroDeLeitura});

  /// Com valor, a leitura falha com ele.
  final Object? erroDeLeitura;

  @override
  Stream<List<Repertorio>> observarAtivos() => switch (erroDeLeitura) {
    final erro? => Stream.error(erro),
    null => super.observarAtivos(),
  };

  @override
  Future<int> criar({
    required String nome,
    required String descricao,
    required CorDoRepertorio cor,
  }) async => throw StateError('disco cheio');
}

Widget _tela(
  RepositorioDeRepertorios repo,
  BancoDoApp banco, {
  RepositorioDeTreinos? treinos,
}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('pt'),
  home: TelaMeusTreinos(
    repertorios: repo,
    arvores: RepositorioDaArvore(banco),
    treinos: treinos ?? RepositorioDeTreinos(banco),
    importacao: ImportacaoDeRepertorio(banco),
    gravacaoDaMontagem: GravacaoDaMontagem(banco),
    escolherArquivo: () async => null,
    salvarArquivo: (_, _) async => false,
    abrirPagina: (_) async {},
    preferencias: Preferencias.emMemoria(),
    motor: MotorFalso(),
    conferencias: Conferencias.emMemoria(),
    partidas: MinhasPartidas.emMemoria(preferencias: Preferencias.emMemoria()),
    analise: analiseVazia(),
    carregarAberturas: () async => baseDeTeste,
    carregarBaseDeLances: () async => baseDeLancesDeTeste,
    aoEscolherAnalise: () {},
  ),
);

void main() {
  late FlutterExceptionHandler? tratadorOriginal;
  late List<FlutterErrorDetails> relatados;

  setUp(() {
    tratadorOriginal = FlutterError.onError;
    relatados = [];
  });
  tearDown(() => FlutterError.onError = tratadorOriginal);

  /// Guarda os erros relatados em vez de falhar o teste.
  void capturarErros() => FlutterError.onError = relatados.add;

  testWidgets('toque duplo em "Criar" grava um repertório só e abre um estudo '
      'só', (tester) async {
    final banco = await abrirAppDeTeste(tester);
    await tester.tap(_chave('criar-repertorio'));
    await tester.pumpAndSettle();
    await tester.tap(_chave('menu-novo-repertorio'));
    await tester.pumpAndSettle();
    await tester.enterText(_chave('campo-nome'), 'Caro');
    await tester.pump();
    await tester.tap(_chave('confirmar-dialogo'));
    await tester.pump();
    await tester.tap(_chave('confirmar-dialogo'), warnIfMissed: false);
    await _esperarBanco(tester);
    final todos = await tester.runAsync(
      () => RepositorioDeRepertorios(banco).observarAtivos().first,
    );
    expect(todos, hasLength(1));
    expect(find.byType(TelaDoEstudo, skipOffstage: false), findsOneWidget);
    await fecharApp(tester, banco);
  });

  testWidgets('dois para a lixeira seguidos: o 2º aviso troca o 1º e o 1º '
      'fica na lixeira', (tester) async {
    final banco = await abrirAppDeTeste(tester);
    final repo = RepositorioDeRepertorios(banco);
    for (final nome in ['Caro', 'Inglesa', 'Siciliana']) {
      await tester.runAsync(
        () =>
            repo.criar(nome: nome, descricao: '', cor: CorDoRepertorio.pretas),
      );
      await tester.pumpAndSettle();
    }
    final ids = [
      for (final r in (await tester.runAsync(
        () => repo.observarAtivos().first,
      ))!)
        r.id,
    ];
    for (final id in ids.take(2)) {
      await tester.tap(_chave('menu-$id'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mover para a lixeira'));
      await _esperarBanco(tester);
    }
    expect(find.text('“Caro” foi para a lixeira'), findsNothing);
    expect(find.text('“Inglesa” foi para a lixeira'), findsOneWidget);

    await tester.tap(find.text('DESFAZER'));
    await _esperarBanco(tester);
    final ativos = await tester.runAsync(() => repo.observarAtivos().first);
    expect([for (final r in ativos!) r.nome], ['Inglesa', 'Siciliana']);
    await fecharApp(tester, banco);
  });

  testWidgets('gravação que falha: aviso, erro relatado e diálogo aberto com o '
      'texto', (tester) async {
    capturarErros();
    final banco = BancoDoApp(NativeDatabase.memory());
    await tester.pumpWidget(_tela(_RepositorioQueFalha(banco), banco));
    await _esperarBanco(tester);
    await tester.tap(_chave('criar-repertorio'));
    await tester.pumpAndSettle();
    await tester.tap(_chave('menu-novo-repertorio'));
    await tester.pumpAndSettle();
    await tester.enterText(_chave('campo-nome'), 'Caro');
    await tester.pump();
    await tester.tap(_chave('confirmar-dialogo'));
    await _esperarBanco(tester);

    expect(
      find.text('Não foi possível salvar. Tente de novo.'),
      findsOneWidget,
    );
    expect(find.text('Novo repertório'), findsOneWidget);
    expect(find.text('Caro'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(_chave('confirmar-dialogo')).enabled,
      isTrue,
    );
    expect(relatados.single.exception, isA<StateError>());
    await fecharApp(tester, banco);
  });

  testWidgets('banco que não abre: a lista mostra o aviso e o erro é '
      'relatado', (tester) async {
    capturarErros();
    final banco = BancoDoApp(NativeDatabase.memory());
    await tester.pumpWidget(
      _tela(
        _RepositorioQueFalha(
          banco,
          erroDeLeitura: StateError('banco corrompido'),
        ),
        banco,
      ),
    );
    await _esperarBanco(tester);
    expect(find.text('Não foi possível abrir os repertórios.'), findsOneWidget);
    expect(find.text('Atualize o iCheckmate'), findsNothing);
    expect(_chave('criar-repertorio'), findsOneWidget);
    expect(relatados.single.exception, isA<StateError>());
    await fecharApp(tester, banco);
  });

  testWidgets('banco de versão maior (CT-037): "Atualize o iCheckmate", sem '
      '"Criar", e o erro vai ao Diagnóstico', (tester) async {
    capturarErros();
    final banco = BancoDoApp(NativeDatabase.memory());
    await tester.pumpWidget(
      _tela(
        _RepositorioQueFalha(
          banco,
          erroDeLeitura: const BancoDeVersaoMaior(3, 2),
        ),
        banco,
      ),
    );
    await _esperarBanco(tester);
    expect(find.text('Atualize o iCheckmate'), findsOneWidget);
    expect(
      find.text(
        'Seus repertórios foram salvos por uma versão mais nova do app. Eles '
        'continuam guardados: instale a versão mais nova para abrir.',
      ),
      findsOneWidget,
    );
    expect(find.text('Não foi possível abrir os repertórios.'), findsNothing);
    expect(_chave('criar-repertorio'), findsNothing);
    final relatado = relatados.single as DetalhesDoErroDoApp;
    expect(relatado.exception, isA<BancoDeVersaoMaior>());
    expect(relatado.acao.area, AreaDoDiagnostico.repertorios);
    await fecharApp(tester, banco);
  });

  testWidgets('voltar ao app no outro dia: "último hoje" vira "ontem"', (
    tester,
  ) async {
    final (banco, id, arvore) = await bancoComCaroKann(tester);
    var agora = DateTime(2026, 12, 24, 23, 50);
    final treinos = RepositorioDeTreinos(banco, agora: () => agora);
    await tester.runAsync(() => gravarTreino(treinos, id, arvore, 'c6 d5'));
    await tester.pumpWidget(
      _tela(RepositorioDeRepertorios(banco), banco, treinos: treinos),
    );
    await _esperarBanco(tester);
    await _esperarBanco(tester);
    expect(find.text('1 treino · último hoje'), findsOneWidget);
    agora = DateTime(2026, 12, 25, 8);
    for (final estado in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(estado);
    }
    await tester.pump();
    expect(find.text('1 treino · último ontem'), findsOneWidget);
    await fecharApp(tester, banco);
  });
}
