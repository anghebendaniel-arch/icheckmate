// "Colar" no Tabuleiro livre (P05), com o app inteiro: a janela, os erros, o
// que abre e o que continua ao trocar de aba. As regras de leitura estão em
// test/dominio/texto_colado_test.dart.
import 'dart:async';
import 'dart:io';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/carregar_aberturas.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/texto_colado.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/tabuleiro_livre.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/motor_falso.dart';

final BaseDeAberturas _base = BaseDeAberturas.deTsv([
  for (final caminho in arquivosDaBase) File(caminho).readAsStringSync(),
]);

const _veioDeLa = 'Veio da área de transferência';
const _grande =
    'O texto copiado é grande demais. Use “Importar arquivo PGN” em Meus '
    'treinos.';
const _semVariantes = 'Linha aberta. As variantes ficaram de fora.';
const _fenDePretas = '8/8/8/4k3/8/8/4P3/4K3 b - - 0 40';

Finder _chave(String chave) => find.byKey(Key(chave));
final Finder _janela = find.text('Colar FEN ou PGN');

/// A área de transferência do teste: responde [ler] a cada leitura.
void _areaDeTransferencia(
  WidgetTester tester,
  FutureOr<String?> Function() ler,
) {
  final mensageiro = tester.binding.defaultBinaryMessenger;
  mensageiro.setMockMethodCallHandler(SystemChannels.platform, (chamada) async {
    if (chamada.method != 'Clipboard.getData') return null;
    final texto = await ler();
    return texto == null ? null : {'text': texto};
  });
  addTearDown(
    () => mensageiro.setMockMethodCallHandler(SystemChannels.platform, null),
  );
}

Future<void> _tocar(WidgetTester tester, String chave) async {
  await tester.tap(_chave(chave));
  await tester.pumpAndSettle();
}

Future<BancoDoApp> _abrirApp(WidgetTester tester) async {
  final banco = await abrirAppDeTeste(tester, base: _base);
  await _tocar(tester, 'aba-tabuleiro-livre');
  return banco;
}

/// Toca "Colar", escreve [texto] e toca "Abrir".
Future<void> _colar(WidgetTester tester, String texto) async {
  await _tocar(tester, 'colar');
  await tester.enterText(_chave('colar-campo'), texto);
  await tester.pump();
  await _tocar(tester, 'colar-abrir');
}

String _texto(WidgetTester tester, String chave) => [
  for (final e
      in find
          .descendant(of: _chave(chave), matching: find.byType(Text))
          .evaluate())
    (e.widget as Text).data ?? '',
].join(' ');

String _nome(WidgetTester tester) =>
    '${_texto(tester, 'estudo-nome-1')}|${_texto(tester, 'estudo-nome-2')}';

List<String> _fichas(WidgetTester tester) => [
  for (var i = 0; _chave('ficha-$i').evaluate().isNotEmpty; i++)
    _texto(tester, 'ficha-$i'),
];

bool _destacada(WidgetTester tester, int i) =>
    tester
        .widget<Text>(
          find.descendant(of: _chave('ficha-$i'), matching: find.byType(Text)),
        )
        .style
        ?.fontWeight ==
    FontWeight.w600;

Chessboard _tabuleiro(WidgetTester tester) =>
    tester.widget<Chessboard>(_chave('tabuleiro'));

String _fen(WidgetTester tester) => _tabuleiro(tester).controller.game.fen;

TextField _campo(WidgetTester tester) =>
    tester.widget<TextField>(_chave('colar-campo'));

bool _abrirLigado(WidgetTester tester) =>
    tester.widget<TextButton>(_chave('colar-abrir')).onPressed != null;

void main() {
  testWidgets('a janela vem com o texto copiado e a ajuda, que some ao mudar o '
      'texto; Cancelar, tocar fora e voltar não mudam nada', (tester) async {
    _areaDeTransferencia(tester, () => '1. e4 e5');
    final banco = await _abrirApp(tester);
    expect(
      tester.getCenter(_chave('colar')).dx,
      greaterThan(tester.getCenter(find.text('Tabuleiro livre').first).dx),
    );
    await _tocar(tester, 'colar');
    expect(_janela, findsOneWidget);
    expect(_campo(tester).controller!.text, '1. e4 e5');
    expect(find.text(_veioDeLa), findsOneWidget);
    expect(_abrirLigado(tester), isTrue);
    expect(tester.testTextInput.isVisible, isFalse, reason: 'sem teclado');

    await tester.enterText(_chave('colar-campo'), '1. e4 ');
    await tester.pumpAndSettle();
    expect(find.text(_veioDeLa), findsNothing);
    await tester.enterText(_chave('colar-campo'), ' \n ');
    await tester.pump();
    expect(_abrirLigado(tester), isFalse);
    await _tocar(tester, 'colar-cancelar');
    expect(_janela, findsNothing);

    await _tocar(tester, 'colar');
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(_janela, findsNothing);
    await _tocar(tester, 'colar');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_janela, findsNothing);
    expect(_nome(tester), 'Posição inicial|');
    expect(_fichas(tester), isEmpty);
    await fecharApp(tester, banco);
  });

  testWidgets('área de transferência vazia, só com espaços ou sem texto: campo '
      'vazio, sem ajuda; grande demais: só a ajuda diz', (tester) async {
    String? copiado;
    _areaDeTransferencia(tester, () => copiado);
    final banco = await _abrirApp(tester);
    for (copiado in [null, '', ' \n ']) {
      await _tocar(tester, 'colar');
      expect(_campo(tester).controller!.text, isEmpty);
      expect(find.text(_veioDeLa), findsNothing);
      expect(_abrirLigado(tester), isFalse);
      await _tocar(tester, 'colar-cancelar');
    }
    copiado = 'e4 ' * limiteDoTextoColado;
    await _tocar(tester, 'colar');
    expect(_campo(tester).controller!.text, isEmpty);
    expect(find.text(_grande), findsOneWidget);
    // Digitado ou colado no campo, é erro ao abrir.
    await tester.enterText(_chave('colar-campo'), copiado);
    await tester.pump();
    expect(find.text(_grande), findsNothing);
    await _tocar(tester, 'colar-abrir');
    expect(find.text(_grande), findsOneWidget);
    expect(_campo(tester).controller!.text, copiado, reason: 'sem cortar');
    await fecharApp(tester, banco);
  });

  testWidgets('texto que não serve: a janela fica, com a mensagem, que some ao '
      'digitar', (tester) async {
    _areaDeTransferencia(tester, () => 'olá');
    final banco = await _abrirApp(tester);
    await _tocar(tester, 'colar');
    await _tocar(tester, 'colar-abrir');
    const naoDeu = 'Não deu para ler. Cole um FEN ou um PGN.';
    expect(find.text(naoDeu), findsOneWidget);
    expect(find.text(_veioDeLa), findsNothing, reason: 'o erro no lugar dela');
    expect(_campo(tester).controller!.text, 'olá');
    for (final (texto, mensagem) in [
      (
        '1. e4 e5 2. Nf3 Nc6 3. Bb4',
        'Lance 3. Bb4: lance ilegal ou que não se entende.',
      ),
      (
        '8/8/8/8/8/8/8/4K3 w - - 0 1',
        'FEN inválido: confira as peças e quem joga.',
      ),
    ]) {
      await tester.enterText(_chave('colar-campo'), texto);
      await tester.pumpAndSettle();
      expect(_campo(tester).decoration!.errorText, isNull);
      await _tocar(tester, 'colar-abrir');
      expect(find.text(mensagem), findsOneWidget);
      expect(_janela, findsOneWidget);
    }
    expect(_fichas(tester), isEmpty);
    await fecharApp(tester, banco);
  });

  testWidgets('PGN: no fim da linha principal, com o aviso; o lado não muda; '
      'trocar de aba mantém', (tester) async {
    _areaDeTransferencia(
      tester,
      () =>
          '1. d4 Nf6 2. c4 g6 3. Nc3 Bg7 4. e4 d6 5. Nf3 O-O ( 5... c5 ) '
          '6. Be2 e5',
    );
    final banco = await _abrirApp(tester);
    await _tocar(tester, 'estudo-virar');
    await _tocar(tester, 'colar');
    await _tocar(tester, 'colar-abrir');
    expect(_janela, findsNothing);
    expect(find.text(_semVariantes), findsOneWidget);
    expect(_fichas(tester), hasLength(12));
    expect(_fichas(tester).last, 'e5');
    expect(_destacada(tester, 11), isTrue);
    expect(_nome(tester), "E92 King's Indian Defense|Orthodox Variation");
    expect(_tabuleiro(tester).orientation, Side.black);
    expect(
      _tabuleiro(tester).controller.game.lastMove,
      NormalMove.fromUci('e7e5'),
    );

    await _tocar(tester, 'estudo-voltar');
    await _tocar(tester, 'aba-meus-treinos');
    await _tocar(tester, 'aba-tabuleiro-livre');
    expect(_fichas(tester), hasLength(12));
    expect(_destacada(tester, 10), isTrue);
    expect(_tabuleiro(tester).orientation, Side.black);
    await _tocar(tester, 'estudo-inicio');
    expect(_nome(tester), 'Posição inicial|');

    // De novo, o mesmo texto: abre de novo, igual; o aviso é um só.
    await _tocar(tester, 'colar');
    await _tocar(tester, 'colar-abrir');
    expect(_destacada(tester, 11), isTrue);
    expect(find.text(_semVariantes), findsOneWidget);
    await _colar(tester, '1. e4 e5 *\n\n[Event "B"]\n\n1. d4 *');
    expect(find.text('Linha aberta. Só o 1º jogo entrou.'), findsOneWidget);
    // Sem nada de fora, sem aviso; o de antes sai.
    await _colar(tester, '1. e4');
    expect(find.byType(SnackBar), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets(
    'FEN: o lado que joga embaixo, "Posição colada", jogar dali e ⏮',
    (tester) async {
      _areaDeTransferencia(tester, () => _fenDePretas);
      final banco = await _abrirApp(tester);
      await _tocar(tester, 'colar');
      await _tocar(tester, 'colar-abrir');
      expect(_fen(tester), _fenDePretas);
      expect(_tabuleiro(tester).orientation, Side.black);
      expect(_fichas(tester), isEmpty);
      expect(_nome(tester), 'Posição colada|');

      // e5-d4, com as pretas embaixo.
      final r = tester.getRect(_chave('tabuleiro'));
      final lado = r.width / 8;
      for (final (coluna, fileira) in [(3.5, 4.5), (4.5, 3.5)]) {
        await tester.tapAt(
          Offset(r.left + coluna * lado, r.top + fileira * lado),
        );
        await tester.pumpAndSettle();
      }
      expect(_fichas(tester), ['40… Kd4']);
      expect(_nome(tester), 'Posição colada|');
      await _tocar(tester, 'estudo-inicio');
      expect(_fen(tester), _fenDePretas);

      // Posição da base: o nome dela já na abertura, e continua nos lances.
      const caroKann =
          'rnbqkbnr/pp1ppppp/2p5/8/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2';
      await _colar(tester, caroKann);
      expect(_nome(tester), 'B10 Caro-Kann Defense|');
      expect(_tabuleiro(tester).orientation, Side.white);
      await _colar(tester, '[FEN "$caroKann"]\n\n2. a4 a5 3. h4');
      expect(_fichas(tester), ['2. a4', 'a5', '3. h4']);
      expect(_nome(tester), 'B10 Caro-Kann Defense|');
      // A inicial: igual a recomeçar.
      await _colar(tester, kInitialFEN);
      expect(_nome(tester), 'Posição inicial|');
      await fecharApp(tester, banco);
    },
  );

  testWidgets('a base ainda carrega: "Posição colada"; o nome aparece quando '
      'ela termina', (tester) async {
    _areaDeTransferencia(tester, () => null);
    final carregando = Completer<BaseDeAberturas>();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: TelaTabuleiroLivre(
          carregarAberturas: () => carregando.future,
          motor: MotorFalso(),
          preferencias: Preferencias.emMemoria(),
        ),
      ),
    );
    await _colar(
      tester,
      'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1',
    );
    expect(_nome(tester), 'Posição colada|');
    carregando.complete(_base);
    await tester.pumpAndSettle();
    expect(_nome(tester), "B00 King's Pawn Game|");
  });

  testWidgets(
    'dois toques em "Colar": uma janela só; trocar de aba enquanto lê: '
    'nenhuma',
    (tester) async {
      var leitura = Completer<String?>();
      var leituras = 0;
      _areaDeTransferencia(tester, () {
        leituras++;
        return leitura.future;
      });
      final banco = await _abrirApp(tester);
      await tester.tap(_chave('colar'));
      await tester.pump();
      await tester.tap(_chave('colar'));
      leitura.complete('e4');
      await tester.pumpAndSettle();
      expect(leituras, 1);
      expect(_janela, findsOneWidget);
      await _tocar(tester, 'colar-cancelar');
      expect(_janela, findsNothing);

      leitura = Completer();
      await tester.tap(_chave('colar'));
      await _tocar(tester, 'aba-meus-treinos');
      leitura.complete('e4');
      await tester.pumpAndSettle();
      expect(_janela, findsNothing);
      // E o botão volta a valer.
      await _tocar(tester, 'aba-tabuleiro-livre');
      await _tocar(tester, 'colar');
      expect(_janela, findsOneWidget);
      await fecharApp(tester, banco);
    },
  );

  testWidgets('falha ao ler a área de transferência: campo vazio, e o erro no '
      'Diagnóstico, em Outros', (tester) async {
    _areaDeTransferencia(
      tester,
      () => throw PlatformException(code: 'error', message: 'segredo'),
    );
    final banco = await _abrirApp(tester);
    final relatados = <FlutterErrorDetails>[];
    final doTeste = FlutterError.onError;
    FlutterError.onError = relatados.add;
    await _tocar(tester, 'colar');
    FlutterError.onError = doTeste;
    expect(_janela, findsOneWidget);
    expect(_campo(tester).controller!.text, isEmpty);
    expect(find.text(_veioDeLa), findsNothing);
    final acao = (relatados.single as DetalhesDoErroDoApp).acao;
    expect(acao, AcaoDoApp.lerAreaDeTransferencia);
    expect(acao.area, AreaDoDiagnostico.outros);
    await fecharApp(tester, banco);
  });

  testWidgets('teclado aberto na janela: o tabuleiro mantém o tamanho e os '
      'botões continuam à vista', (tester) async {
    tester.view.physicalSize = const Size(411, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    _areaDeTransferencia(tester, () => null);
    final banco = await _abrirApp(tester);
    final antes = tester.getRect(_chave('tabuleiro'));
    await _tocar(tester, 'colar');
    // Mais alto que o normal: a janela também não cabe inteira.
    tester.view.viewInsets = const FakeViewPadding(bottom: 560);
    await tester.pumpAndSettle();
    expect(tester.getRect(_chave('tabuleiro')), antes);
    expect(tester.getRect(_chave('colar-abrir')).bottom, lessThan(300));
    expect(_chave('colar-abrir').hitTestable(), findsOneWidget);

    // Altura comum: a mensagem de erro também fica à vista.
    tester.view.viewInsets = const FakeViewPadding(bottom: 330);
    await tester.enterText(_chave('colar-campo'), '1. Cf3');
    await tester.pumpAndSettle();
    await _tocar(tester, 'colar-abrir');
    expect(
      find
          .text('Lance 1. Cf3: lance ilegal ou que não se entende.')
          .hitTestable(),
      findsOneWidget,
    );
    expect(tester.getRect(_chave('tabuleiro')), antes);
    await fecharApp(tester, banco);
  });
}
