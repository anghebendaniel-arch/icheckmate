// A aba Aprender (R14) no app inteiro, com motor falso e uma base de lances
// pequena: criar pela "＋ Abertura", montar e treinar uma variante, parar no meio
// e passar de uma aba para a outra. As contas dos níveis, sem tela:
// niveis_da_abertura_test.dart; o que cabe na tela: aprender_layout_test.dart.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/aprender_abertura.dart';
import 'package:icheckmate/telas/aprender_bolinha.dart';
import 'package:icheckmate/telas/estudo.dart';
import 'package:icheckmate/telas/montagem_rating.dart';
import 'package:icheckmate/telas/montagem_tela.dart';
import 'package:icheckmate/telas/treino.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/arvore_de_teste.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/ritmo_da_montagem.dart';
import '../apoio/treino_no_app.dart'
    show chave, esperar, jogar, telaDeCelular, texto, tocar;

final _aberturas = BaseDeAberturas.deTsv(const [
  "B00\tKing's Pawn Game\t1. e4",
  'B10\tCaro-Kann Defense\t1. e4 c6',
  'B12\tCaro-Kann Defense: Advance Variation\t1. e4 c6 2. d4 d5 3. e5',
  'B13\tCaro-Kann Defense: Exchange Variation\t1. e4 c6 2. d4 d5 3. exd5',
]);

class _App {
  _App(this.banco, this.preferencias);

  final BancoDoApp banco;
  final Preferencias preferencias;

  Future<List<LinhaDeTreino>> treinos(WidgetTester tester) async =>
      (await tester.runAsync(() => banco.select(banco.treinos).get()))!;
}

/// [linhas]: um repertório de pretas "Meu", com elas; [emAprender]: a linha de
/// partida dele, em UCI. [semPosicoes]: o repertório existe, vazio.
Future<_App> _abrir(
  WidgetTester tester, {
  List<String> linhas = const [],
  List<String>? emAprender,
  bool comRating = true,
  bool semPosicoes = false,
  Future<BaseDeLances> Function()? base,
}) async {
  telaDeCelular(tester);
  montarSemEspera();
  final preferencias = Preferencias.emMemoria();
  if (comRating) preferencias.ratingDosAdversarios = FaixaDeRating.de1400a1599;
  final banco = (await tester.runAsync(() async {
    final banco = BancoDoApp(NativeDatabase.memory());
    if (linhas.isEmpty && !semPosicoes) return banco;
    final id = await RepositorioDeRepertorios(banco)
        .criar(nome: 'Meu', descricao: '', cor: CorDoRepertorio.pretas);
    for (final linha in linhas) {
      await gravarLinha(RepositorioDaArvore(banco), id, linha);
    }
    return banco;
  }))!;
  if (emAprender != null) preferencias.aprender(1, emAprender);
  await abrirAppDeTeste(
    tester,
    banco: banco,
    base: _aberturas,
    motor: MotorFalso(responderTudo: true),
    preferencias: preferencias,
    baseDeLances: base ?? () async => baseDaCaroKann(),
  );
  await esperar(tester);
  return _App(banco, preferencias);
}

const _daCaroKann = ['e2e4', 'c7c6'];

/// Da aba até a tela da Caro-Kann recém-criada.
Future<void> _criarACaroKann(WidgetTester tester) async {
  await tocar(tester, 'aba-aprender');
  await tocar(tester, 'aprender-nova');
  await tocar(tester, 'montagem-pretas');
  await tester.ensureVisible(chave('abertura-e4 c6'));
  await tocar(tester, 'abertura-e4 c6');
}

Future<void> _voltar(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await esperar(tester);
}

/// As bolinhas, na ordem do caminho: a 2ª fileira vai ao contrário na tela.
List<String> _bolinhas(WidgetTester tester) => [
  for (final b
      in tester
          .widgetList<BolinhaDaVariante>(find.byType(BolinhaDaVariante))
          .toList()
        ..sort((a, b) => '${a.key}'.compareTo('${b.key}')))
    '${b.variante.nivel.name} ${b.variante.nomeNaTela}'
        '${b.feita ? ' ✓' : ''}${b.escolhida ? ' <' : ''}',
];

/// Joga no treino: as brancas levam um tempo para responder.
Future<void> _responder(WidgetTester tester, String uci) async {
  await tester.pump(const Duration(seconds: 2));
  await jogar(tester, uci);
  await tester.pump(const Duration(seconds: 2));
  await esperar(tester);
}

Future<void> _verETocar(WidgetTester tester, Finder onde) async {
  await tester.ensureVisible(onde);
  await tester.pumpAndSettle();
  await tester.tap(onde);
  await esperar(tester);
}

/// Escolhe a 1ª sugestão de cada pergunta, até a montagem sair.
Future<int> _responderTudo(WidgetTester tester) async {
  var respostas = 0;
  while (find.byType(TelaDaMontagem).evaluate().isNotEmpty) {
    expect(respostas, lessThan(9), reason: 'no máximo 8 por vez');
    final linha = find.byWidgetPredicate(
      (w) => switch (w.key) {
        ValueKey<String>(:final value) => value.startsWith('guardar-'),
        _ => false,
      },
    );
    await _verETocar(tester, linha.first);
    respostas++;
  }
  return respostas;
}

void main() {
  testWidgets('sem escolher a aba, nem a base é lida nem os níveis contados', (
    tester,
  ) async {
    var leituras = 0;
    final app = await _abrir(
      tester,
      linhas: ['e4 c6'],
      emAprender: _daCaroKann,
      base: () async {
        leituras++;
        return baseDaCaroKann();
      },
    );
    expect(leituras, 0);
    expect(find.text('Meu', skipOffstage: false), findsNothing);
    await tocar(tester, 'aba-aprender');
    expect(leituras, 1);
    expect(find.text('Meu'), findsOneWidget);
    expect(texto(tester, 'aprender-quanto-1'), '0%');
    expect(find.text('Por começar'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('＋ Abertura: nasce em Aprender, monta e treina a variante, e a '
      'bolinha fecha com a próxima escolhida', (tester) async {
    final app = await _abrir(tester);
    await tocar(tester, 'aba-aprender');
    expect(find.text('O que você quer aprender?'), findsOneWidget);
    await _criarACaroKann(tester);

    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(texto(tester, 'aprender-cor'), 'Pretas');
    expect(app.preferencias.aprendendo.value, {1: _daCaroKann});
    expect(app.preferencias.comecoDaMontagem(1), _daCaroKann);
    expect(_bolinhas(tester), [
      'latao 2. Nf3 <',
      'latao Advance Variation',
      'latao 2. Nc3',
      'latao 2. d4',
      'latao Exchange Variation',
    ]);
    expect(
      find.text('Aparece em 30 de cada 100 partidas desta abertura.'),
      findsOneWidget,
    );
    expect(find.text('Profundidade 2: vai até o lance 3.'), findsOneWidget);
    expect(chave('nivel-coberto-bronze'), findsOneWidget);

    await _verETocar(tester, chave('variante-latao-1'));
    expect(texto(tester, 'aprender-nome'), 'Advance Variation');
    await tocar(tester, 'aprender-treinar');
    expect(find.byType(TelaDaMontagem), findsOneWidget);
    expect(find.text('Advance Variation · faltam uns 2'), findsOneWidget);
    expect(await _responderTudo(tester), 2);

    // O treino no lugar da montagem, do lance 1, com o nome da variante.
    expect(find.byType(TelaDoTreino), findsOneWidget);
    expect(find.text('Treino · Variante: Advance Variation'), findsOneWidget);
    for (final uci in ['c7c6', 'd7d5', 'c8f5']) {
      await _responder(tester, uci);
    }
    await _voltar(tester);
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(_bolinhas(tester).take(3), [
      'latao 2. Nf3 <',
      'latao Advance Variation ✓',
      'latao 2. Nc3',
    ]);
    final treino = (await app.treinos(tester)).single;
    expect(treino.tipo.name, 'variante');
    expect(treino.desde, 'Advance Variation');

    // Feita: direto ao treino, com o botão "Treinar de novo".
    await _verETocar(tester, chave('variante-latao-1'));
    expect(find.text('Você já treinou esta variante.'), findsOneWidget);
    expect(find.text('Treinar de novo'), findsOneWidget);
    await tocar(tester, 'aprender-treinar');
    expect(find.byType(TelaDoTreino), findsOneWidget);
    await _voltar(tester);

    await _voltar(tester);
    expect(find.byType(TelaDaAbertura), findsNothing);
    expect(texto(tester, 'aprender-quanto-1'), isNot('0%'));
    expect(find.textContaining('1 de '), findsOneWidget);

    // De novo pela mesma linha: abre a que já existe.
    await _criarACaroKann(tester);
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(app.preferencias.aprendendo.value.keys, [1]);
    await fecharApp(tester, app.banco);
  });

  testWidgets(
    'sem rating, a pergunta tem o título da aba; nada fala em etapa',
    (tester) async {
      final app = await _abrir(tester, comRating: false);
      await _criarACaroKann(tester);
      expect(find.byType(TelaDoRating), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Aprender'), findsOneWidget);
      expect(find.text('Montar com ajuda'), findsNothing);
      await fecharApp(tester, app.banco);
    },
  );

  testWidgets(
    'parar no meio da montagem: volta à tela com o que foi guardado',
    (tester) async {
      final app = await _abrir(
        tester,
        linhas: ['e4 c6'],
        emAprender: _daCaroKann,
      );
      await tocar(tester, 'aba-aprender');
      await tocar(tester, 'aprender-1');
      await tester.tap(chave('variante-latao-1'));
      await esperar(tester);
      await tocar(tester, 'aprender-treinar');
      await tester.tap(chave('guardar-d7d5'));
      await esperar(tester);
      expect(find.text('Advance Variation · falta 1'), findsOneWidget);
      await _voltar(tester);
      expect(find.byType(TelaDaAbertura), findsOneWidget);
      expect(find.byType(TelaDoTreino), findsNothing);
      expect(await app.treinos(tester), isEmpty);
      expect(_bolinhas(tester).where((b) => b.contains('✓')), isEmpty);
      // Falta só a 3ª: a montagem abre nela.
      await tester.tap(find.text('Advance Variation').first);
      await esperar(tester);
      await tocar(tester, 'aprender-treinar');
      expect(find.text('Advance Variation · falta 1'), findsOneWidget);
      // Pulada, há o 2… d5 para treinar.
      await tocar(tester, 'montagem-pular');
      expect(find.byType(TelaDoTreino), findsOneWidget);
      await fecharApp(tester, app.banco);
    },
  );

  testWidgets('errar um e concluir deixa por fazer; errar de novo no treino '
      'seguinte fecha a bolinha, e o lance fica na Revisão do dia', (
    tester,
  ) async {
    final app = await _abrir(
      tester,
      linhas: ['e4 c6 d4 d5 e5 Bf5'],
      emAprender: _daCaroKann,
    );
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-1');
    Future<void> treinar() async {
      await _verETocar(tester, chave('variante-latao-1'));
      expect(texto(tester, 'aprender-nome'), 'Advance Variation');
      await tocar(tester, 'aprender-treinar');
      expect(find.byType(TelaDaMontagem), findsNothing);
      expect(find.byType(TelaDoTreino), findsOneWidget);
    }

    await treinar();
    for (final uci in ['c7c6', 'g7g6', 'd7d5', 'c8f5']) {
      await _responder(tester, uci);
    }
    await _verETocar(tester, chave('fim-concluir'));
    expect(_bolinhas(tester)[1], 'latao Advance Variation');

    // 3… Bf5 já foi: o treino pede só até 2… d5, que falta.
    await treinar();
    await _responder(tester, 'c7c6');
    await _responder(tester, 'g7g6');
    await _responder(tester, 'd7d5');
    expect(chave('fim-repetir'), findsOneWidget);
    await _voltar(tester);
    expect(_bolinhas(tester)[1], 'latao Advance Variation ✓');
    await _voltar(tester);
    await tocar(tester, 'aba-meus-treinos');
    // Nenhum repertório em Treinar: a tela vazia, com a revisão em cima.
    expect(find.text('Revisão do dia'), findsOneWidget);
    expect(chave('ver-prontos'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('errar e errar de novo na repetição: feita', (tester) async {
    final app = await _abrir(
      tester,
      linhas: ['e4 c6 d4 d5 e5 Bf5'],
      emAprender: _daCaroKann,
    );
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-1');
    await _verETocar(tester, chave('variante-latao-1'));
    await tocar(tester, 'aprender-treinar');
    for (final uci in ['c7c6', 'g7g6', 'd7d5', 'c8f5']) {
      await _responder(tester, uci);
    }
    await _verETocar(tester, chave('fim-repetir'));
    await _responder(tester, 'c7c6');
    if (chave('fim-titulo').evaluate().isEmpty) {
      await _responder(tester, 'g7g6');
      await _responder(tester, 'd7d5');
    }
    await _voltar(tester);
    expect(_bolinhas(tester)[1], 'latao Advance Variation ✓');
    await fecharApp(tester, app.banco);
  });

  testWidgets('pular tudo, sem lance a treinar, volta à tela da abertura', (
    tester,
  ) async {
    final app = await _abrir(
      tester,
      linhas: ['e4 c6'],
      emAprender: _daCaroKann,
    );
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-1');
    await tocar(tester, 'aprender-treinar');
    await tocar(tester, 'montagem-pular');
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(find.byType(TelaDoTreino), findsNothing);
    await fecharApp(tester, app.banco);
  });

  testWidgets('passar de aba e voltar, a lixeira e o DESFAZER', (tester) async {
    final app = await _abrir(tester, linhas: ['e4 c6 d4 d5']);
    await tocar(tester, 'menu-1');
    await tocar(tester, 'passar-1');
    expect(find.text('Agora está em Aprender.'), findsOneWidget);
    expect(find.text('Meu'), findsNothing);
    // A mesma linha de "Montar com ajuda".
    expect(app.preferencias.aprendendo.value, {1: _daCaroKann});

    await tocar(tester, 'aba-aprender');
    expect(find.text('Meu'), findsOneWidget);
    await tocar(tester, 'menu-1');
    expect(chave('montar-1'), findsNothing);
    for (final item in ['treinos', 'conferir', 'editar', 'exportar']) {
      expect(chave('$item-1'), findsOneWidget);
    }
    await tocar(tester, 'lixeira-1');
    expect(find.text('Meu'), findsNothing);
    await tester.tap(find.text('DESFAZER'));
    await esperar(tester);
    expect(find.text('Meu'), findsOneWidget);

    await tocar(tester, 'menu-1');
    await tocar(tester, 'passar-1');
    expect(find.text('Agora está em Treinar.'), findsOneWidget);
    expect(find.text('Meu'), findsNothing);
    await tocar(tester, 'aba-meus-treinos');
    expect(find.text('Meu'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('a faixa trocada com a aba montada refaz a conta; um nível '
      'coberto se descobre com um toque', (tester) async {
    final app = await _abrir(
      tester,
      linhas: ['e4 c6'],
      emAprender: _daCaroKann,
      base: () async => baseDeLancesPequena(const {
        'e4 c6': {'d4': 900, 'Nf3': 70},
        'e4 c6 d4': {'d5': 900},
        'e4 c6 Nf3': {'d5': 70},
      }),
    );
    await tocar(tester, 'aba-aprender');
    app.preferencias.ratingDosAdversarios = FaixaDeRating.de1600a1799;
    await esperar(tester);
    expect(texto(tester, 'aprender-quanto-1'), '0%');
    await tocar(tester, 'aprender-1');
    expect(_bolinhas(tester), hasLength(1));
    await tocar(tester, 'nivel-coberto-bronze');
    expect(_bolinhas(tester), hasLength(2));
    await tocar(tester, 'aprender-estudo');
    expect(find.byType(TelaDoEstudo), findsOneWidget);
    await _voltar(tester);
    expect(_bolinhas(tester), hasLength(2));
    await fecharApp(tester, app.banco);
  });

  testWidgets('poucas partidas e a base que não abre: o aviso no lugar dos '
      'níveis', (tester) async {
    final semPartidas = await _abrir(
      tester,
      linhas: ['a3 a6'],
      emAprender: const ['a2a3', 'a7a6'],
    );
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-1');
    expect(find.textContaining('Poucas partidas'), findsOneWidget);
    expect(chave('aprender-estudo'), findsOneWidget);
    await fecharApp(tester, semPartidas.banco);

    final registro = RegistroDeErros.emMemoria();
    final tratador = FlutterError.onError;
    FlutterError.onError = (_) {};
    final desinstalar = instalarCapturadorDeErros(registro);
    final semBase = await _abrir(
      tester,
      linhas: ['e4 c6'],
      emAprender: _daCaroKann,
      base: () async => throw const FormatException('estragada'),
    );
    await tocar(tester, 'aba-aprender');
    expect(find.text('Meu'), findsOneWidget);
    expect(registro.erros.keys, contains(AreaDoDiagnostico.aberturas));
    await tocar(tester, 'aprender-1');
    expect(find.byType(BolinhaDaVariante), findsNothing);
    expect(find.text('Não foi possível abrir a base de lances.'), findsWidgets);
    desinstalar();
    FlutterError.onError = tratador;
    await fecharApp(tester, semBase.banco);
  });

  testWidgets('de outra posição: sem falar em etapa, nasce em Aprender com a '
      'linha jogada', (tester) async {
    final app = await _abrir(tester);
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-nova');
    await tocar(tester, 'montagem-pretas');
    await tester.ensureVisible(chave('montagem-outra-posicao'));
    await tocar(tester, 'montagem-outra-posicao');
    for (final uci in _daCaroKann) {
      await jogar(tester, uci, tabuleiro: 'outra-tabuleiro');
      await esperar(tester);
    }
    final partidas = tester
        .widget<Text>(chave('outra-partidas'))
        .textSpan!
        .toPlainText();
    expect(partidas, endsWith('na sua faixa'));
    await tocar(tester, 'outra-comecar');
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(app.preferencias.aprendendo.value, {1: _daCaroKann});
    // Um caminho só: o voltar cai na aba.
    await _voltar(tester);
    expect(find.widgetWithText(AppBar, 'Aprender'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('sem posições, "Passar para Aprender" fica apagado', (
    tester,
  ) async {
    final app = await _abrir(tester, semPosicoes: true);
    await tocar(tester, 'menu-1');
    expect(
      tester.widget<PopupMenuItem<Object?>>(chave('passar-1')).enabled,
      isFalse,
    );
    await fecharApp(tester, app.banco);
  });

  testWidgets('"Treinos anteriores" diz a variante treinada', (tester) async {
    final app = await _abrir(
      tester,
      linhas: ['e4 c6 d4 d5 e5 Bf5'],
      emAprender: _daCaroKann,
    );
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-1');
    await _verETocar(tester, chave('variante-latao-1'));
    await tocar(tester, 'aprender-treinar');
    await _responder(tester, 'c7c6');
    await tocar(tester, 'treino-fechar');
    await _verETocar(tester, chave('fim-concluir'));
    // No meio do treino, nada se perde: a bolinha segue por fazer.
    expect(_bolinhas(tester)[1], 'latao Advance Variation');
    await _voltar(tester);
    await tocar(tester, 'menu-1');
    await tocar(tester, 'treinos-1');
    expect(find.text('Variante: Advance Variation'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });
}
