// Cenários da aba Aprender (R14), 154 a 161, 173 e 174 (as etapas e a prova, 162 a 172:
// cenarios_da_prova.dart), com a base de lances do app e o
// motor falso de cenarios_da_montagem.dart. Chamados pelo main() de
// cenarios_parte_2_test.dart. Do Android, usam só o toque, a rolagem, o voltar e a
// captura; o que já foi aprendido entra pelo banco, sem toques.
import 'package:chessground/chessground.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/carregar_aberturas.dart';
import 'package:icheckmate/app/carregar_base_de_lances.dart';
import 'package:icheckmate/app/icheckmate_app.dart';
import 'package:icheckmate/app/medidor.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/livro_da_abertura.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';
import 'package:icheckmate/telas/aprender_bolinha.dart';
import 'package:icheckmate/telas/medalha.dart';
import 'package:material_ui/material_ui.dart';

import '../test/apoio/aprender_de_teste.dart';
import 'apoio_dos_cenarios.dart';
import 'cenarios_da_montagem.dart';
import 'cenarios_do_motor.dart' show ate;

/// 1000 a 1300 no Chess.com.
const _faixa = FaixaDeRating.de1400a1599;

/// O app com o que cada abertura já tem feito, e as [provas] em que passou, na aba
/// Aprender. Com o motor da montagem, falso, se [motor] é nulo.
Future<List<int>> comAberturas(
  WidgetTester tester,
  Map<String, int Function(MapaDosNiveis)> aberturas, {
  Map<String, Set<NivelDaAbertura>> provas = const {},
  Map<String, Iterable<PosicaoDaVariante> Function(LivroDaAbertura)> doLivro =
      const {},
  MotorDeAnalise? motor,
  Medidor? medidor,
  Preferencias? preferencias,
  RegistroDeErros? registro,
}) async {
  final banco = BancoDoApp(NativeDatabase.memory());
  // Em 3x: são muitas perguntas, e o tempo do emulador é contado.
  preferencias = (preferencias ?? Preferencias.emMemoria())
    ..velocidadeDeAprender = VelocidadeDoTreino.tresVezes;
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
        provas: provas[nome] ?? const {},
        doLivro: doLivro[nome],
        faixa: _faixa,
      ),
  ];
  await abrirApp(
    tester,
    banco: banco,
    motor: motor ?? motorDaMontagem(),
    medidor: medidor,
    preferencias: preferencias,
    registro: registro,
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

/// Espera os níveis da abertura e as medalhas.
Future<void> esperarOsNiveis(WidgetTester tester) async {
  await esperar(tester, find.byType(BolinhaDaVariante));
  await esperar(tester, chave('aprender-nome'));
  await esperarAsMedalhas(tester);
}

/// Espera as medalhas à vista aparecerem.
Future<void> esperarAsMedalhas(WidgetTester tester) =>
    ate(tester, 'as medalhas', () {
      final imagens = tester.widgetList<RawImage>(
        find.descendant(
          of: find.byType(Medalha),
          matching: find.byType(RawImage),
        ),
      );
      return imagens.isNotEmpty && imagens.every((i) => i.image != null);
    });

/// Joga na tela da montagem os lances de antes da pergunta, de memória (R14b) ou
/// ensinados (R14e).
Future<void> relembrar(WidgetTester tester, List<String> ucis) async {
  for (final uci in ucis) {
    await ate(
      tester,
      'a vez de $uci',
      () =>
          tester
              .widget<Chessboard>(chave('montagem-tabuleiro'))
              .controller
              .game
              .playerSide !=
          PlayerSide.none,
    );
    await tester.pumpAndSettle();
    await jogar(
      tester,
      uci.substring(0, 2),
      uci.substring(2, 4),
      tabuleiro: 'montagem-tabuleiro',
      pretasEmbaixo: true,
    );
  }
}

/// Toca [c] depois de rolar até ele.
Future<void> verETocar(WidgetTester tester, String c) async {
  await tester.ensureVisible(chave(c));
  await tester.pumpAndSettle();
  await tocar(tester, c);
}

void cenariosDeAprender() {
  testWidgets('154-aprender-vazia, 155-aprender-abertura, '
      '174-ensinar-do-lance-1 e 156-aprender-montagem', (tester) async {
    // CT-220, CT-221, CT-230, CT-246 e CT-247. Abre onde o app abre (R14e).
    await abrirApp(
      tester,
      motor: motorDaMontagem(),
      preferencias: comRating(_faixa),
      abaInicial: ICheckmateApp.abaDeFabrica,
    );
    expect(find.widgetWithText(AppBar, 'Aprenda aberturas'), findsOneWidget);
    for (final (aba, titulo) in [
      ('meus-treinos', 'Treine seus repertórios'),
      ('analise', 'Analise suas partidas'),
      ('tabuleiro-livre', 'Tabuleiro livre'),
      ('configuracoes', 'Ajustar'),
    ]) {
      await tocar(tester, 'aba-$aba');
      expect(find.widgetWithText(AppBar, titulo), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Aprenda aberturas'), findsOneWidget);
    }
    await esperar(tester, chave('aprender-primeira'));
    await capturar(tester, '154-aprender-vazia');

    await tocar(tester, 'aprender-nova');
    await esperar(tester, chave('montagem-pretas'));
    await escolherAbertura(tester, 'e4 c6');
    await esperarOsNiveis(tester);
    expect(chave('nivel-bronze'), findsOneWidget);
    expect(chave('variante-bronze-2'), findsOneWidget);
    expect(chave('variante-bronze-3'), findsNothing);
    await capturar(tester, '155-aprender-abertura');

    final nome = textoDe(tester, 'aprender-nome');
    await tocar(tester, 'aprender-treinar');
    // Abertura nova: o 1… c6 é ensinado, com a seta.
    await esperar(tester, chave('relembrar-frase'));
    await esperar(
      tester,
      find.textContaining('começa assim. Jogue 1… c6.', findRichText: true),
    );
    expect(chave('relembrar-mostrar'), findsNothing);
    await capturar(tester, '174-ensinar-do-lance-1');
    await relembrar(tester, ['c7c6']);
    await esperar(tester, chave('montagem-lance-novo'));
    expect(textoDe(tester, 'montagem-etapa'), startsWith('$nome · falta'));
    await capturar(tester, '156-aprender-montagem');
  });

  testWidgets('157-aprender-variante-feita', (tester) async {
    // CT-222.
    final ids = await comAberturas(tester, {'Caro-Kann Defense': (_) => 1});
    await tocar(tester, 'aprender-${ids.single}');
    await esperarOsNiveis(tester);
    expect(
      tester.widget<BolinhaDaVariante>(chave('variante-bronze-0')).feita,
      isTrue,
    );
    expect(
      tester.widget<BolinhaDaVariante>(chave('variante-bronze-1')).escolhida,
      isTrue,
    );
    await capturar(tester, '157-aprender-variante-feita');
  });

  testWidgets('158-aprender-nivel-seguinte e 173-medalhas-ajuda', (
    tester,
  ) async {
    // CT-224 e CT-242.
    final ids = await comAberturas(
      tester,
      {'Caro-Kann Defense': asDoBronze},
      provas: {
        'Caro-Kann Defense': {NivelDaAbertura.bronze},
      },
    );
    await tocar(tester, 'aprender-${ids.single}');
    await esperarOsNiveis(tester);
    expect(textoDe(tester, 'nivel-direita-bronze'), 'Conquistado');
    expect(chave('nivel-prata'), findsOneWidget);
    expect(chave('nivel-coberto-ouro'), findsOneWidget);
    expect(
      tester
          .widgetList<BolinhaDaVariante>(find.byType(BolinhaDaVariante))
          .where((b) => b.variante.jaApareceu),
      isNotEmpty,
    );
    await capturar(tester, '158-aprender-nivel-seguinte');

    await tocar(tester, 'aprender-ajuda');
    await esperar(tester, chave('medalhas-entendi'));
    await esperarAsMedalhas(tester);
    await capturar(tester, '173-medalhas-ajuda');
  });

  for (final (nome, escuro) in [
    ('159-aprender-lista', false),
    ('160-aprender-escuro', true),
  ]) {
    testWidgets(nome, (tester) async {
      if (escuro) temaEscuro(tester);
      final ids = await comAberturas(
        tester,
        {
          'London System': (mapa) => asDoBronze(mapa) + 2,
          'Italian Game': (_) => 0,
          'Caro-Kann Defense': (_) => 1,
        },
        provas: {
          'London System': {NivelDaAbertura.bronze},
        },
      );
      expect(find.text('Por começar'), findsOneWidget);
      await esperarAsMedalhas(tester);
      if (!escuro) return capturar(tester, nome);
      await tester.ensureVisible(chave('aprender-${ids.first}'));
      await tester.pumpAndSettle();
      await tocar(tester, 'aprender-${ids.first}');
      await esperarOsNiveis(tester);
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
