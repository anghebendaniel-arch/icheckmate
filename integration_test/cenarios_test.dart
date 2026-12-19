// Cenários de tela do emulador (TEC-02). Rodam no job "emulador" do
// .github/workflows/android.yml, por ferramentas/emulador/rodar.sh:
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/cenarios_test.dart
// Cada binding.takeScreenshot('<nome>') vira capturas/<nome>.png, no artefato
// capturas-emulador e no branch capturas. Cenário novo: um testWidgets a mais
// neste arquivo, com o nome da captura começando pelo número seguinte (05-…).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/carregar_aberturas.dart';
import 'package:icheckmate/app/icheckmate_app.dart';
import 'package:integration_test/integration_test.dart';
import 'package:multistockfish/multistockfish.dart';

// Preparado na 1ª linha do main(), antes de qualquer testWidgets. Variável de
// topo com inicializador só roda no 1º uso, e aí o testWidgets já criou outro
// binding, e o resultado não chega ao driver (TEC-02b).
late final IntegrationTestWidgetsFlutterBinding binding;

bool _superficieConvertida = false;

/// Captura a tela com o nome dado. No Android, a superfície do Flutter
/// precisa virar imagem antes da 1ª captura de cada cenário: o
/// integration_test desfaz a conversão no fim de cada teste (TEC-02c).
Future<void> _capturar(WidgetTester tester, String nome) async {
  if (!_superficieConvertida) {
    await binding.convertFlutterSurfaceToImage();
    _superficieConvertida = true;
  }
  await tester.pumpAndSettle();
  await binding.takeScreenshot(nome);
}

/// Abre o app como o main.dart, com a base real dos assets.
Future<void> _abrirApp(WidgetTester tester) async {
  await tester.pumpWidget(
    const ICheckmateApp(carregarAberturas: carregarAberturasDosAssets),
  );
  await tester.pumpAndSettle();
}

/// Centro da casa (ex.: "e2") pelo retângulo do tabuleiro, brancas embaixo.
Offset _centroDaCasa(WidgetTester tester, String casa) {
  final r = tester.getRect(find.byKey(const Key('tabuleiro')));
  final coluna = casa.codeUnitAt(0) - 'a'.codeUnitAt(0);
  final fileira = int.parse(casa[1]) - 1;
  final lado = r.width / 8;
  return Offset(
    r.left + (coluna + 0.5) * lado,
    r.top + (7 - fileira + 0.5) * lado,
  );
}

/// Toca a casa de origem e depois a de destino.
Future<void> _jogar(WidgetTester tester, String de, String para) async {
  await tester.tapAt(_centroDaCasa(tester, de));
  await tester.pumpAndSettle();
  await tester.tapAt(_centroDaCasa(tester, para));
  await tester.pumpAndSettle();
}

String _nomeNaTela(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('nome-da-abertura'))).data!;

/// Espera o texto do nome da abertura (a base carrega num isolate).
Future<void> _esperarNome(WidgetTester tester, String esperado) async {
  final limite = DateTime.now().add(const Duration(seconds: 20));
  while (_nomeNaTela(tester) != esperado && DateTime.now().isBefore(limite)) {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await tester.pump();
  }
  expect(_nomeNaTela(tester), esperado);
}

void main() {
  binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => _superficieConvertida = false);

  testWidgets('02-posicao-inicial', (tester) async {
    await _abrirApp(tester);
    expect(find.text('iCheckmate'), findsOneWidget);
    expect(_nomeNaTela(tester), 'Posição inicial');
    await _capturar(tester, '02-posicao-inicial');
  });

  testWidgets('03-italiana e 04-recomecar', (tester) async {
    await _abrirApp(tester);
    // 1. e4 e5 2. Nf3 Nc6 3. Bc4
    await _jogar(tester, 'e2', 'e4');
    await _jogar(tester, 'e7', 'e5');
    await _jogar(tester, 'g1', 'f3');
    await _jogar(tester, 'b8', 'c6');
    await _jogar(tester, 'f1', 'c4');
    await _esperarNome(tester, 'C50 Italian Game');
    await _capturar(tester, '03-italiana');

    await tester.tap(find.byKey(const Key('recomecar')));
    await tester.pumpAndSettle();
    expect(_nomeNaTela(tester), 'Posição inicial');
    await _capturar(tester, '04-recomecar');
  });

  testWidgets('stockfish_responde', (tester) async {
    // Prova que a biblioteca nativa do sabor light carrega no Android. O
    // create só termina com o motor pronto.
    const limite = Duration(seconds: 20);
    final motor = await Stockfish.create(flavor: StockfishFlavor.light);
    try {
      final pronto = motor.stdout.firstWhere((l) => l.trim() == 'readyok');
      motor.stdin = 'isready';
      await pronto.timeout(limite);

      final lance = motor.stdout.firstWhere((l) => l.startsWith('bestmove'));
      motor.stdin = 'position startpos';
      motor.stdin = 'go depth 8';
      final resposta = await lance.timeout(limite);
      expect(resposta, startsWith('bestmove '));
    } finally {
      await motor.dispose();
    }
  });
}
