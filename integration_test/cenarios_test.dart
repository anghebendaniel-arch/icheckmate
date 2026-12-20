// Cenários de tela do emulador (TEC-02). Rodam no job "emulador" do
// .github/workflows/android.yml, por ferramentas/emulador/rodar.sh:
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/cenarios_test.dart
// Cada binding.takeScreenshot('<nome>') vira capturas/<nome>.png, no artefato
// capturas-emulador e no branch capturas. Cenário novo: um testWidgets a mais
// neste arquivo, com o nome da captura começando pelo número seguinte (12-…).
// Cada cenário abre o app num banco em memória novo, fechado no fim; só o
// banco_real_abre usa o banco do aparelho.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/carregar_aberturas.dart';
import 'package:icheckmate/app/icheckmate_app.dart';
import 'package:icheckmate/app/licencas.dart';
import 'package:icheckmate/app/versao.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/conexao.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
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

bool _licencasDosPacotesRegistradas = false;

Future<String> _lerNotices() async {
  final bytes = await rootBundle.load('NOTICES.Z');
  return utf8.decode(gzip.decode(bytes.buffer.asUint8List()));
}

/// O TestWidgetsFlutterBinding.initLicenses() (flutter_test, binding.dart) não
/// registra licença nenhuma, e o integration_test herda isso; no app de
/// verdade, o ServicesBinding (flutter, services/binding.dart, _addLicenses e
/// _parseLicenses) registra um coletor que lê o NOTICES.Z. Este faz o mesmo,
/// só aqui: no APK o Flutter já registra as licenças dos pacotes (R01b).
void _registrarLicencasDosPacotes() {
  if (_licencasDosPacotesRegistradas) return;
  _licencasDosPacotesRegistradas = true;
  LicenseRegistry.addLicense(() async* {
    final texto = await _lerNotices();
    for (final licenca in texto.split('\n${'-' * 80}\n')) {
      final corte = licenca.indexOf('\n\n');
      if (corte >= 0) {
        yield LicenseEntryWithLineBreaks(
          licenca.substring(0, corte).split('\n'),
          licenca.substring(corte + 2),
        );
      } else {
        yield LicenseEntryWithLineBreaks(const <String>[], licenca);
      }
    }
  });
}

/// Abre o app como o main.dart (base dos assets, versão do app instalado,
/// licenças), mas num banco em memória novo; devolve o repositório para
/// preparar dados. O app sai da tela e o banco fecha no fim do cenário.
Future<RepositorioDeRepertorios> _abrirApp(WidgetTester tester) async {
  registrarLicencas();
  _registrarLicencasDosPacotes();
  final banco = BancoDoApp(NativeDatabase.memory());
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await banco.close();
  });
  await tester.pumpWidget(
    ICheckmateApp(
      carregarAberturas: carregarAberturasDosAssets,
      banco: banco,
      lerVersao: lerVersaoDoAparelho,
    ),
  );
  await tester.pumpAndSettle();
  return RepositorioDeRepertorios(banco);
}

/// Espera [alvo] aparecer (Stream do banco, base em isolate, versão).
Future<void> _esperar(WidgetTester tester, Finder alvo) async {
  final limite = DateTime.now().add(const Duration(seconds: 20));
  while (alvo.evaluate().isEmpty && DateTime.now().isBefore(limite)) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
  await tester.pumpAndSettle();
  expect(alvo, findsWidgets);
}

Finder _chave(String chave) => find.byKey(Key(chave));

/// Os 3 repertórios do mockup; devolve os ids pelo nome.
Future<Map<String, int>> _tresRepertorios(
  WidgetTester tester,
  RepositorioDeRepertorios repo,
) async {
  final ids = {
    'Índia do Rei': await repo.criar(
      nome: 'Índia do Rei',
      descricao: 'Contra d4, c4 e Nf3',
      cor: CorDoRepertorio.pretas,
    ),
    'Caro-Kann': await repo.criar(
      nome: 'Caro-Kann',
      descricao: _descricaoDaCaro,
      cor: CorDoRepertorio.pretas,
    ),
    'Abert. Inglesa': await repo.criar(
      nome: 'Abert. Inglesa',
      descricao: 'Sistema com g3 e Bg2 contra tudo',
      cor: CorDoRepertorio.brancas,
    ),
  };
  await _esperar(tester, find.text('Abert. Inglesa'));
  return ids;
}

const _descricaoDaCaro = 'Tartakower e Clássica; contra o Avanço, c5';

/// Nomes dos cartões, de cima para baixo.
List<String> _nomesNaTela(WidgetTester tester, List<String> nomes) {
  final visiveis = [
    for (final n in nomes)
      if (find.text(n).evaluate().isNotEmpty) n,
  ];
  visiveis.sort(
    (a, b) => tester
        .getTopLeft(find.text(a))
        .dy
        .compareTo(tester.getTopLeft(find.text(b)).dy),
  );
  return visiveis;
}

const _nomes = ['Abert. Inglesa', 'Caro-Kann', 'Índia do Rei', 'Inglesa'];

/// Vai ao Tabuleiro livre.
Future<void> _abrirTabuleiroLivre(WidgetTester tester) async {
  await tester.tap(_chave('aba-tabuleiro-livre'));
  await tester.pumpAndSettle();
  expect(find.widgetWithText(AppBar, 'Tabuleiro livre'), findsOneWidget);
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
    await _abrirTabuleiroLivre(tester);
    expect(_nomeNaTela(tester), 'Posição inicial');
    await _capturar(tester, '02-posicao-inicial');
  });

  testWidgets('03-italiana e 04-recomecar', (tester) async {
    await _abrirApp(tester);
    await _abrirTabuleiroLivre(tester);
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

  testWidgets('05-novo-repertorio e 06-meus-treinos', (tester) async {
    final repo = await _abrirApp(tester);
    expect(find.text('Nenhum repertório ainda'), findsOneWidget);

    await tester.tap(_chave('criar-repertorio'));
    await tester.pumpAndSettle();
    await tester.enterText(_chave('campo-nome'), 'Caro-Kann');
    await tester.enterText(_chave('campo-descricao'), _descricaoDaCaro);
    await tester.tap(_chave('cor-pretas'));
    await _capturar(tester, '05-novo-repertorio');

    await tester.tap(_chave('confirmar-dialogo'));
    await _esperar(tester, find.text('Caro-Kann'));
    expect(find.text('Novo repertório'), findsNothing);
    expect(find.text('Pretas · nenhum lance ainda'), findsOneWidget);

    await repo.criar(
      nome: 'Abert. Inglesa',
      descricao: 'Sistema com g3 e Bg2 contra tudo',
      cor: CorDoRepertorio.brancas,
    );
    await repo.criar(
      nome: 'Índia do Rei',
      descricao: 'Contra d4, c4 e Nf3',
      cor: CorDoRepertorio.pretas,
    );
    await _esperar(tester, find.text('Índia do Rei'));
    FocusManager.instance.primaryFocus?.unfocus();
    expect(_nomesNaTela(tester, _nomes), [
      'Abert. Inglesa',
      'Caro-Kann',
      'Índia do Rei',
    ]);
    await _capturar(tester, '06-meus-treinos');

    await tester.enterText(_chave('pesquisa'), 'india');
    await tester.pumpAndSettle();
    expect(_nomesNaTela(tester, _nomes), ['Índia do Rei']);
  });

  testWidgets('07-filtro-pretas-escuro', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final repo = await _abrirApp(tester);
    await _tresRepertorios(tester, repo);
    await tester.tap(_chave('filtro-pretas'));
    await tester.pumpAndSettle();
    expect(_nomesNaTela(tester, _nomes), ['Caro-Kann', 'Índia do Rei']);
    await _capturar(tester, '07-filtro-pretas-escuro');
  });

  testWidgets('08-menu-do-cartao', (tester) async {
    final repo = await _abrirApp(tester);
    final ids = await _tresRepertorios(tester, repo);
    await tester.tap(_chave('menu-${ids['Abert. Inglesa']}'));
    await tester.pumpAndSettle();
    expect(find.text('Editar nome e descrição'), findsOneWidget);
    expect(find.text('Mover para a lixeira'), findsOneWidget);
    await _capturar(tester, '08-menu-do-cartao');

    // Editar: o nome novo muda a ordem.
    await tester.tap(find.text('Editar nome e descrição'));
    await tester.pumpAndSettle();
    await tester.enterText(_chave('campo-nome'), 'Inglesa');
    await tester.tap(_chave('confirmar-dialogo'));
    await _esperar(tester, find.text('Inglesa'));
    expect(_nomesNaTela(tester, _nomes), [
      'Caro-Kann',
      'Índia do Rei',
      'Inglesa',
    ]);
  });

  testWidgets('09-lixeira-desfazer', (tester) async {
    final repo = await _abrirApp(tester);
    final ids = await _tresRepertorios(tester, repo);
    final caro = ids['Caro-Kann']!;
    await tester.tap(_chave('menu-$caro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mover para a lixeira'));
    await _esperar(tester, find.text('DESFAZER'));
    expect(_chave('cartao-$caro'), findsNothing);
    expect(find.text('“Caro-Kann” foi para a lixeira'), findsOneWidget);
    await _capturar(tester, '09-lixeira-desfazer');

    await tester.tap(find.text('DESFAZER'));
    await _esperar(tester, _chave('cartao-$caro'));
    expect(_nomesNaTela(tester, _nomes), [
      'Abert. Inglesa',
      'Caro-Kann',
      'Índia do Rei',
    ]);
  });

  testWidgets('10-configuracoes e 11-licencas', (tester) async {
    await _abrirApp(tester);
    await tester.tap(_chave('aba-configuracoes'));
    await tester.pumpAndSettle();
    // Versão lida do APK instalado (package_info_plus).
    await _esperar(
      tester,
      find.descendant(
        of: _chave('versao'),
        matching: find.textContaining('(build '),
      ),
    );
    await _capturar(tester, '10-configuracoes');

    String notices;
    try {
      notices = await _lerNotices();
    } catch (_) {
      fail('o app não tem o NOTICES.Z');
    }
    for (final pacote in [
      'chessground',
      'dartchess',
      'drift',
      'multistockfish',
    ]) {
      if (!notices.contains(pacote)) {
        fail('o arquivo de licenças do app não tem $pacote');
      }
    }

    await tester.tap(_chave('licencas'));
    await tester.pumpAndSettle();
    expect(find.text('iCheckmate'), findsWidgets);
    expect(find.textContaining('(build '), findsWidgets);
    expect(
      find.textContaining('Código aberto sob a licença GPL-3'),
      findsOneWidget,
    );
    await _esperar(tester, find.textContaining('Base de aberturas do Lichess'));
    await _capturar(tester, '11-licencas');

    final lista = find.byType(Scrollable).last;
    for (final pacote in [
      'chessground',
      'dartchess',
      'drift',
      'multistockfish',
    ]) {
      await tester.scrollUntilVisible(
        find.text(pacote),
        300,
        scrollable: lista,
      );
      expect(find.text(pacote), findsOneWidget);
    }
  });

  testWidgets('banco_real_abre', (tester) async {
    // O banco do aparelho, aberto como o main.dart: grava um repertório e a
    // linha 1.e4 e5 da árvore, fecha, abre de novo e lê igual (CT-013). O
    // arquivo está onde a cópia antes de migrar o procura (CT-014). No fim,
    // apaga o repertório, e a árvore sai junto pela cascata.
    final nome = 'banco_real_abre ${DateTime.now().millisecondsSinceEpoch}';
    final primeiro = abrirBancoDoAparelho();
    final int id;
    try {
      id = await RepositorioDeRepertorios(primeiro)
          .criar(nome: nome, descricao: '', cor: CorDoRepertorio.brancas);
      final arvores = RepositorioDaArvore(primeiro);
      final e4 = await arvores.gravarLance(id, chaveInicial, 'e2e4');
      expect(e4.tipo, TipoDeJogada.novo);
      final e5 = await arvores.gravarLance(
        id,
        e4.jogada.chaveDeDestino!,
        'e7e5',
      );
      expect(e5.tipo, TipoDeJogada.novo);
    } finally {
      await primeiro.close();
    }

    final caminho = await caminhoDoBancoDoAparelho();
    expect(File(caminho).existsSync(), isTrue, reason: caminho);

    final segundo = abrirBancoDoAparelho();
    try {
      final lida = await (segundo.select(
        segundo.repertorios,
      )..where((t) => t.id.equals(id))).getSingle();
      expect(lida.nome, nome);
      expect(lida.cor, CorDoRepertorio.brancas);
      final arvore = await RepositorioDaArvore(segundo)
          .observarArvore(id)
          .first;
      expect(arvore.raiz!.chave, chaveInicial);
      expect(arvore.lances.map((l) => l.san), ['e4', 'e5']);
      expect(arvore.totalDePosicoes, 2);
    } finally {
      await (segundo.delete(
        segundo.repertorios,
      )..where((t) => t.id.equals(id))).go();
      final sobra = await (segundo.select(
        segundo.posicoes,
      )..where((t) => t.repertorioId.equals(id))).get();
      await segundo.close();
      expect(sobra, isEmpty, reason: 'cascata com as chaves estrangeiras');
    }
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
