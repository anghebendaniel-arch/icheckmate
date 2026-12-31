// A tela da prova (R12b) sem banco: os tempos do app, as marcas e a seta, a
// gravação que falha e o que cabe em 320 com a letra a 2,0. O caminho inteiro, no
// app: prova_test.dart.
import 'dart:math';

import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/andamento_da_abertura.dart';
import 'package:icheckmate/dominio/gravador_do_treino.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/dominio/prova.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/treino.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/efeito_do_resultado.dart';
import 'package:icheckmate/telas/medalha.dart';
import 'package:icheckmate/telas/prova_controle.dart';
import 'package:icheckmate/telas/prova_corpo.dart';
import 'package:icheckmate/telas/prova_resultado.dart';
import 'package:icheckmate/telas/prova_tela.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/lances_de_teste.dart';
import '../apoio/niveis_de_teste.dart';
import '../apoio/ritmo_do_resultado.dart';
import '../apoio/roboto.dart';
import '../apoio/treino_no_app.dart' show chave, jogar, texto;

const _bronze = NivelDaAbertura.bronze;

final AndamentoDaAbertura _comOBronze = andamentoCompleto(
  baseDeLancesDeVerdade(),
  baseDeAberturasDeVerdade(),
  partida: 'e4 c6',
);

class _Gravador implements GravadorDoTreino {
  final respostas = <(LanceTreinado, int, int)>[];
  bool falha = false;

  @override
  int? get treinoId => null;
  @override
  DateTime? get primeiraRespostaEm => null;
  @override
  bool get faltaGravar => falha;

  @override
  Future<void> responder(
    LanceTreinado resposta, {
    required int linhas,
    required int pedidos,
  }) async => respostas.add((resposta, linhas, pedidos));

  @override
  Future<void> gravarOQueFalta() async {}
}

/// A prova do Bronze, com [perguntas] das 12, em 2x.
Future<_Gravador> _abrir(
  WidgetTester tester, {
  AndamentoDaAbertura? andamento,
  int perguntas = 2,
  Size tamanho = const Size(411, 850),
  double fonte = 1,
  Brightness brilho = Brightness.light,
  RitmoDoResultado ritmo = const RitmoDoResultado(),
  bool ateValer = true,
}) async {
  await carregarRoboto(tester);
  resultadoNoRitmo(ritmo);
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = tamanho;
  tester.platformDispatcher.textScaleFactorTestValue = fonte;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final gravador = _Gravador();
  final agora = DateTime(2026, 12, 30);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(fontFamily: robotoDosTestes, brightness: brilho),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: TelaDaProva(
        repertorio: Repertorio(
          id: 1,
          nome: 'Caro-Kann Defense',
          descricao: '',
          cor: CorDoRepertorio.pretas,
          criadoEm: agora,
          atualizadoEm: agora,
        ),
        andamento: andamento ?? _comOBronze,
        nivel: _bronze,
        velocidade: VelocidadeDoTreino.duasVezes,
        comecar: () => gravador,
        repetir: (_) {},
        sortear: (a, n) =>
            sortearProva(a, n, sorteio: Random(3)).take(perguntas).toList(),
      ),
    ),
  );
  await tester.pump();
  if (ateValer) await _ateValer(tester);
  return gravador;
}

/// Espera a peça do adversário andar (R14c).
Future<void> _ateValer(WidgetTester tester) => tester.pump(antesDoAdversario);

ControleDaProva _controle(WidgetTester tester) =>
    tester.widget<CorpoDaProva>(find.byType(CorpoDaProva)).controle;

Chessboard _tabuleiro(WidgetTester tester) =>
    tester.widget<Chessboard>(chave('prova-tabuleiro'));

Future<void> _certo(WidgetTester tester) => jogar(
  tester,
  _controle(tester).pergunta.guardados.first.uci,
  tabuleiro: 'prova-tabuleiro',
);

Future<void> _passar(WidgetTester tester, int ms) =>
    tester.pump(Duration(milliseconds: ms));

String _pecas(WidgetTester tester) =>
    _tabuleiro(tester).controller.fen.split(' ').first;

void main() {
  testWidgets('a pergunta abre antes do lance do adversário, que anda 0,4 s '
      'depois; "Fazer de novo" e "Remover animações" também (R14c)', (
    tester,
  ) async {
    await _abrir(tester, ateValer: false);
    Future<void> conferir() async {
      final pergunta = _controle(tester).pergunta;
      final depois = pergunta.posicao.chave.split(' ').first;
      expect(texto(tester, 'prova-frase'), 'As brancas jogam…');
      expect(texto(tester, 'prova-numero'), startsWith('1 de'));
      expect(_pecas(tester), isNot(depois));
      expect(_tabuleiro(tester).controller.game.playerSide, PlayerSide.none);
      expect(
        tester.widget<OutlinedButton>(chave('prova-nao-sei')).onPressed,
        isNull,
      );
      final fichas = pergunta.posicao.caminho.length;
      expect(chave('ficha-${fichas - 2}'), findsOneWidget);
      expect(chave('ficha-${fichas - 1}'), findsNothing);
      await _passar(tester, 390);
      expect(_pecas(tester), isNot(depois));
      await _passar(tester, 20);
      expect(_pecas(tester), depois);
      expect(texto(tester, 'prova-frase'), endsWith('Qual é o seu lance?'));
      expect(_tabuleiro(tester).controller.game.playerSide, PlayerSide.black);
      expect(chave('ficha-${fichas - 1}'), findsOneWidget);
    }

    await conferir();
    for (var i = 0; i < 2; i++) {
      await _ateValer(tester);
      await tester.tap(chave('prova-nao-sei'));
      await _passar(tester, 1100);
    }
    await _passar(tester, 900);
    await tester.pumpAndSettle();
    await tester.ensureVisible(chave('prova-de-novo'));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await tester.tap(chave('prova-de-novo'));
    await tester.pump();
    await conferir();
    // Sair no intervalo não deixa espera para trás.
    await tester.tap(chave('prova-nao-sei'));
    await _passar(tester, 1100);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('certo: ✓ e a próxima na pausa da velocidade; "Não sei": a seta '
      'do guardado, a espera do erro ou um toque; a parada antes do resultado, '
      'que sobe', (tester) async {
    final gravador = await _abrir(tester, perguntas: 3);
    expect(texto(tester, 'prova-numero'), '1 de 3');
    await _certo(tester);
    expect(_tabuleiro(tester).annotations.values.single.symbol, '✓');
    expect(texto(tester, 'prova-certas'), '1 certa');
    await _passar(tester, 550);
    expect(texto(tester, 'prova-numero'), '1 de 3');
    await _passar(tester, 100);
    expect(texto(tester, 'prova-numero'), '2 de 3');
    await _ateValer(tester);

    final guardado = _controle(tester).pergunta.guardados.first;
    await tester.tap(chave('prova-nao-sei'));
    await tester.pump();
    final seta = _tabuleiro(tester).shapes.single as Arrow;
    expect('${seta.orig.name}${seta.dest.name}', guardado.uci);
    expect(texto(tester, 'prova-frase'), endsWith('${guardado.san}.'));
    expect(
      tester.widget<OutlinedButton>(chave('prova-nao-sei')).onPressed,
      isNull,
    );
    await tester.tap(chave('prova-seguir'));
    await tester.pump();
    expect(texto(tester, 'prova-numero'), '3 de 3');
    await _ateValer(tester);

    await _certo(tester);
    expect(texto(tester, 'parada-frase'), 'Prova completa');
    await _passar(tester, 850);
    expect(find.byType(ResultadoDaProva), findsNothing);
    await _passar(tester, 60);
    expect(find.byType(CorpoDaProva), findsNothing);
    double escala() => tester
        .widget<ScaleTransition>(
          find.descendant(
            of: find.byType(ResultadoDaProva),
            matching: find.byType(ScaleTransition),
          ),
        )
        .scale
        .value;
    expect(escala(), closeTo(0.8, 0.05));
    await _passar(tester, 400);
    expect(escala(), 1);
    // 2 de 3 não bastam.
    expect(texto(tester, 'prova-titulo'), '2 de 3');

    expect(
      [
        for (final (r, linhas, pedidos) in gravador.respostas)
          (r.resultado, linhas, pedidos),
      ],
      [
        (ResultadoDoLance.certo, 3, 3),
        (ResultadoDoLance.resposta, 3, 3),
        (ResultadoDoLance.certo, 3, 3),
      ],
    );
    await tester.pumpAndSettle();
  });

  testWidgets('errado: ✗ na casa, a peça volta e o toque que errou não pula a '
      'espera; um toque pula a parada', (tester) async {
    await _abrir(tester);
    final antes = _tabuleiro(tester).controller.game.fen;
    await jogar(tester, 'h7h5', tabuleiro: 'prova-tabuleiro');
    expect(_tabuleiro(tester).annotations.values.single.symbol, '✗');
    expect(_tabuleiro(tester).controller.game.fen, antes);
    await _passar(tester, 950);
    expect(texto(tester, 'prova-numero'), '1 de 2');
    await _passar(tester, 100);
    expect(texto(tester, 'prova-numero'), '2 de 2');
    await _ateValer(tester);
    await _certo(tester);
    expect(chave('parada-frase'), findsOneWidget);
    await tester.tapAt(const Offset(200, 300));
    await tester.pumpAndSettle();
    expect(find.byType(ResultadoDaProva), findsOneWidget);
    expect(find.text('Repetir o lance'), findsOneWidget);
  });

  testWidgets('com "Remover animações": a parada fica, e o resto aparece '
      'pronto', (tester) async {
    await _abrir(tester, perguntas: 1);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await _certo(tester);
    await _passar(tester, 850);
    expect(chave('parada-frase'), findsOneWidget);
    await _passar(tester, 60);
    expect(texto(tester, 'prova-titulo'), 'Parabéns!');
    expect(
      tester
          .widget<ScaleTransition>(
            find
                .ancestor(
                  of: find.byWidgetPredicate(
                    (w) => w is Medalha && w.altura == medalhaQuePassou,
                  ),
                  matching: find.byType(ScaleTransition),
                )
                .first,
          )
          .scale
          .value,
      1,
    );
    await tester.pumpAndSettle();
  });

  testWidgets('resposta que não gravou: o aviso no resultado', (tester) async {
    final gravador = await _abrir(
      tester,
      perguntas: 1,
      ritmo: RitmoDoResultado.semEspera,
    );
    gravador.falha = true;
    await _certo(tester);
    await tester.pumpAndSettle();
    expect(chave('fim-nao-guardado'), findsOneWidget);
  });

  testWidgets('com todas as medalhas: sem "Próxima", só "Concluir"', (
    tester,
  ) async {
    await _abrir(
      tester,
      andamento: AndamentoDaAbertura(
        _comOBronze.mapa,
        _comOBronze.treinados,
        medalhas: {...NivelDaAbertura.values.skip(1)},
      ),
      perguntas: 1,
      ritmo: RitmoDoResultado.semEspera,
    );
    await _certo(tester);
    await tester.pumpAndSettle();
    expect(chave('prova-proxima'), findsNothing);
    expect(chave('prova-comecar'), findsNothing);
    expect(chave('prova-concluir'), findsOneWidget);
    // As cinco, com a do Bronze ganha agora.
    expect(
      tester
          .widgetList<Medalha>(find.byType(Medalha))
          .where((m) => m.altura == 52)
          .map((m) => m.ganha),
      [true, true, true, true, true],
    );
  });

  testWidgets('o leitor de tela', (tester) async {
    final leitor = tester.ensureSemantics();
    await _abrir(tester, ritmo: RitmoDoResultado.semEspera);
    await _certo(tester);
    await _passar(tester, 700);
    expect(find.bySemanticsLabel('Pergunta 2 de 2, 1 certa'), findsOneWidget);
    await _ateValer(tester);
    await _certo(tester);
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Medalha de Bronze, ganha', skipOffstage: false),
      findsWidgets,
    );
    await tester.scrollUntilVisible(chave('prova-medalha-ouro'), 100);
    expect(
      find.bySemanticsLabel('Medalha de Ouro, por ganhar'),
      findsOneWidget,
    );
    leitor.dispose();
  });

  for (final brilho in Brightness.values) {
    testWidgets('320 × 640 com a letra a 2,0, ${brilho.name}: a pergunta, o '
        'erro e os dois resultados cabem', (tester) async {
      const pequeno = Size(320, 640);
      Future<void> abrir() => _abrir(
        tester,
        perguntas: 1,
        tamanho: pequeno,
        fonte: 2,
        brilho: brilho,
        ritmo: RitmoDoResultado.semEspera,
      );
      void dentro(Finder onde) {
        final r = tester.getRect(onde);
        expect(r.left, greaterThanOrEqualTo(0));
        expect(r.right, lessThanOrEqualTo(320));
        expect(r.bottom, lessThanOrEqualTo(640));
      }

      await abrir();
      dentro(chave('prova-nao-sei'));
      dentro(chave('prova-tabuleiro'));
      expect(tester.getSize(chave('prova-tabuleiro')).width, greaterThan(150));
      await tester.scrollUntilVisible(
        find.text('Vale o primeiro lance que você fizer.'),
        60,
      );
      dentro(find.text('Vale o primeiro lance que você fizer.'));
      await _certo(tester);
      await tester.pumpAndSettle();
      dentro(chave('prova-comecar'));
      dentro(chave('prova-concluir'));
      // As cinco medalhas em duas fileiras; os quadros, um embaixo do outro.
      await tester.scrollUntilVisible(chave('prova-medalha-diamante'), 80);
      expect(
        tester.getRect(chave('prova-medalha-diamante')).top,
        greaterThan(
          tester
              .getRect(
                find.byKey(
                  const Key('prova-medalha-bronze'),
                  skipOffstage: false,
                ),
              )
              .top,
        ),
      );
      await tester.ensureVisible(find.text('até onde vai'));
      await tester.pumpAndSettle();
      dentro(find.text('até onde vai'));

      await tester.pumpWidget(const SizedBox.shrink());
      await abrir();
      await tester.tap(chave('prova-nao-sei'));
      await tester.pump();
      dentro(chave('prova-tabuleiro'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      for (final c in ['prova-repetir', 'prova-de-novo', 'prova-concluir']) {
        dentro(chave(c));
      }
      await tester.scrollUntilVisible(chave('prova-nota'), 60);
    });
  }
}
