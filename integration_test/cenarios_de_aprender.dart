// Cenários da aba Aprender (R14), 154 a 161, com a base de lances do app e o
// motor falso de cenarios_da_montagem.dart. Chamados pelo main() de
// cenarios_test.dart. Do Android, usam só o toque, a rolagem, o voltar e a
// captura; o que já foi aprendido entra pelo banco, sem toques.
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/carregar_aberturas.dart';
import 'package:icheckmate/app/carregar_base_de_lances.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dominio/aberturas.dart' show chaveDaPosicao;
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/telas/aprender_bolinha.dart';
import 'package:icheckmate/telas/aprender_variante.dart';
import 'package:material_ui/material_ui.dart';

import '../test/apoio/aprender_de_teste.dart';
import 'apoio_dos_cenarios.dart';
import 'cenarios_da_montagem.dart';
import 'cenarios_do_motor.dart' show ate;

/// 1000 a 1300 no Chess.com.
const _faixa = FaixaDeRating.de1400a1599;

/// O app com o que cada abertura já tem feito, na aba Aprender.
Future<List<int>> _comAberturas(
  WidgetTester tester,
  Map<String, int Function(MapaDosNiveis)> aberturas,
) async {
  final banco = BancoDoApp(NativeDatabase.memory());
  final preferencias = Preferencias.emMemoria();
  final base = await carregarBaseDeLancesDosAssets();
  final nomes = await carregarAberturasDosAssets();
  final ids = [
    for (final MapEntry(key: nome, value: feitas) in aberturas.entries)
      await prepararEmAprender(
        banco,
        preferencias,
        nome,
        base: base,
        aberturas: nomes,
        feitas: feitas,
        faixa: _faixa,
      ),
  ];
  await abrirApp(
    tester,
    banco: banco,
    motor: motorDaMontagem(),
    preferencias: preferencias,
  );
  await tocar(tester, 'aba-aprender');
  for (final id in ids) {
    await ate(
      tester,
      'a conta de $id',
      () =>
          chave('aprender-quanto-$id').evaluate().isNotEmpty &&
          textoDe(tester, 'aprender-quanto-$id').endsWith('%'),
    );
  }
  await tester.pumpAndSettle();
  return ids;
}

/// Espera os níveis da abertura e as imagens das peças.
Future<void> _esperarOsNiveis(WidgetTester tester) async {
  await esperar(tester, find.byType(BolinhaDaVariante));
  await esperar(tester, find.byType(CartaoDaVariante));
}

/// Joga o treino inteiro, sempre com o lance guardado na posição.
Future<void> _treinar(WidgetTester tester, ArvoreDoRepertorio arvore) async {
  bool tem(String nome) => chave(nome).evaluate().isNotEmpty;
  GameData jogo() =>
      tester.widget<Chessboard>(chave('treino-tabuleiro')).controller.game;
  bool minhaVez() =>
      tem('treino-tabuleiro') && jogo().playerSide != PlayerSide.none;
  String? antes;
  while (true) {
    await ate(
      tester,
      'a vez ou o fim',
      () =>
          tem('fim-titulo') ||
          tem('treino-seguir') ||
          minhaVez() && jogo().fen != antes,
    );
    await tester.pumpAndSettle();
    if (tem('fim-titulo')) return;
    if (tem('treino-seguir')) {
      await tocar(tester, 'treino-seguir');
      continue;
    }
    antes = jogo().fen;
    final aqui = chaveDaPosicao(Chess.fromSetup(Setup.parseFen(antes)));
    final uci = arvore.guardadosEm(aqui).first.uci;
    await jogar(
      tester,
      uci.substring(0, 2),
      uci.substring(2, 4),
      tabuleiro: 'treino-tabuleiro',
      pretasEmbaixo: true,
    );
  }
}

void cenariosDeAprender() {
  testWidgets('154-aprender-vazia, 155-aprender-abertura, '
      '156-aprender-montagem e 157-aprender-variante-feita', (tester) async {
    // CT-220, CT-221 e CT-222.
    final app = await abrirApp(
      tester,
      motor: motorDaMontagem(),
      preferencias: comRating(_faixa),
    );
    for (final (aba, titulo) in [
      ('analise', 'Analisar'),
      ('tabuleiro-livre', 'Tabuleiro livre'),
      ('configuracoes', 'Ajustar'),
      ('aprender', 'Aprender'),
    ]) {
      await tocar(tester, 'aba-$aba');
      expect(find.widgetWithText(AppBar, titulo), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Treinar'), findsOneWidget);
    }
    await tocar(tester, 'aba-aprender');
    await esperar(tester, chave('aprender-primeira'));
    await capturar(tester, '154-aprender-vazia');

    await tocar(tester, 'aprender-nova');
    await esperar(tester, chave('montagem-pretas'));
    await escolherAbertura(tester, 'e4 c6');
    await _esperarOsNiveis(tester);
    expect(chave('nivel-latao'), findsOneWidget);
    expect(chave('variante-latao-2'), findsOneWidget);
    expect(chave('variante-latao-3'), findsNothing);
    await capturar(tester, '155-aprender-abertura');

    final nome = textoDe(tester, 'aprender-nome');
    await tocar(tester, 'aprender-treinar');
    await esperar(tester, chave('montagem-pergunta'));
    expect(textoDe(tester, 'montagem-etapa'), startsWith('$nome · falta'));
    await capturar(tester, '156-aprender-montagem');

    for (var i = 0; i < 8; i++) {
      if (chave('montagem-tabuleiro').evaluate().isEmpty) break;
      await tocarNoPrimeiroMais(tester);
    }
    await esperar(tester, chave('treino-tabuleiro'));
    final id = (await app.repertorios.observarAtivos().first).single.id;
    await _treinar(tester, await app.arvores.lerArvore(id));
    await tocar(tester, 'fim-concluir');
    await _esperarOsNiveis(tester);
    await ate(
      tester,
      'a bolinha feita',
      () => tester.widget<BolinhaDaVariante>(chave('variante-latao-0')).feita,
    );
    await tester.pumpAndSettle();
    expect(textoDe(tester, 'aprender-nome'), isNot(nome));
    await capturar(tester, '157-aprender-variante-feita');
  });

  testWidgets('158-aprender-nivel-seguinte', (tester) async {
    // CT-224.
    final ids = await _comAberturas(tester, {'Caro-Kann Defense': asDoLatao});
    await tocar(tester, 'aprender-${ids.single}');
    await _esperarOsNiveis(tester);
    expect(find.text('Completo'), findsOneWidget);
    expect(chave('nivel-bronze'), findsOneWidget);
    expect(chave('nivel-coberto-prata'), findsOneWidget);
    expect(
      tester
          .widgetList<BolinhaDaVariante>(find.byType(BolinhaDaVariante))
          .where((b) => b.variante.jaApareceu),
      isNotEmpty,
    );
    await capturar(tester, '158-aprender-nivel-seguinte');
  });

  for (final (nome, escuro) in [
    ('159-aprender-lista', false),
    ('160-aprender-escuro', true),
  ]) {
    testWidgets(nome, (tester) async {
      if (escuro) temaEscuro(tester);
      final ids = await _comAberturas(tester, {
        'London System': (mapa) => asDoLatao(mapa) + 2,
        'Italian Game': (_) => 0,
        'Caro-Kann Defense': (_) => 1,
      });
      expect(find.text('Por começar'), findsOneWidget);
      if (!escuro) return capturar(tester, nome);
      await tester.ensureVisible(chave('aprender-${ids.first}'));
      await tester.pumpAndSettle();
      await tocar(tester, 'aprender-${ids.first}');
      await _esperarOsNiveis(tester);
      await capturar(tester, nome);
    });
  }

  testWidgets('161-passar-para-aprender', (tester) async {
    // CT-226.
    final app = await abrirApp(tester, preferencias: comRating(_faixa));
    final id = await criarCaroKann(app);
    await esperar(tester, chave('menu-$id'));
    await tocar(tester, 'menu-$id');
    await capturar(tester, '161-passar-para-aprender');
    await tocar(tester, 'passar-$id');
    await esperarSumir(tester, chave('cartao-$id'));
    expect(find.text('Agora está em Aprender.'), findsOneWidget);
    await tocar(tester, 'aba-aprender');
    await esperar(tester, chave('aprender-$id'));
    await tocar(tester, 'menu-$id');
    expect(chave('montar-$id'), findsNothing);
    await tocar(tester, 'passar-$id');
    await esperarSumir(tester, chave('aprender-$id'));
    await tocar(tester, 'aba-meus-treinos');
    await esperar(tester, chave('cartao-$id'));
  });
}
