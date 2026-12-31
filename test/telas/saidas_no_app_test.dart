// O repertório nas partidas (C03) no app inteiro: o cartão, as listas, as três
// posições, as partidas e o que cada tela mostra depois que a árvore muda.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/erro_de_pagina.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/uso_do_motor.dart';
import 'package:icheckmate/telas/cartao_de_repertorio.dart';
import 'package:icheckmate/telas/estudo.dart';
import 'package:icheckmate/telas/saidas_item.dart';
import 'package:icheckmate/telas/saidas_lista.dart';
import 'package:icheckmate/telas/saidas_posicao.dart';
import 'package:icheckmate/telas/treino.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart' show fecharApp;
import '../apoio/arvore_de_teste.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/partidas_com_repertorio.dart';
import '../apoio/partidas_no_app.dart';
import '../apoio/partidas_online_de_teste.dart';
import '../apoio/ritmo_da_montagem.dart';
import '../apoio/treino_no_app.dart';

const _pretas = CorDoRepertorio.pretas;
const _doisRepertorios = [caroKannDasPartidas, italianaDasPartidas];

Future<AppComPartidas> _abrir(
  WidgetTester tester, {
  List<PartidaOnline>? partidas,
  List<RepertorioDoTeste> repertorios = _doisRepertorios,
  MotorFalso? motor,
  BaseDeLances? baseDeLances,
}) async {
  final app = await AppComPartidas.abrir(
    tester,
    guardadas: guardadasDe(partidas ?? partidasComRepertorio()),
    repertorios: repertorios,
    motor: motor,
    baseDeLances: baseDeLances == null ? null : () async => baseDeLances,
  );
  await tocar(tester, 'aba-analise');
  return app;
}

Future<void> _voltar(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await esperar(tester);
}

Future<void> _tocarRolando(WidgetTester tester, String nome) async {
  // A lista só monta o que está perto da tela.
  if (chave(nome).evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      chave(nome),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).hitTestable().last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
  }
  await tester.ensureVisible(chave(nome));
  await tester.pumpAndSettle();
  await tocar(tester, nome);
}

/// O item com o título [titulo].
Finder _item(String titulo) =>
    find.ancestor(of: find.text(titulo), matching: find.byType(ItemDaSaida));

Future<void> _abrirItem(WidgetTester tester, Finder item) async {
  await tester.ensureVisible(item);
  await tester.pumpAndSettle();
  await tester.tap(item);
  await esperar(tester);
}

/// Os textos de cada item montado, de cima para baixo.
List<List<String>> _itens(WidgetTester tester) => [
  for (final item in find.byType(ItemDaSaida).evaluate())
    [
      for (final t in tester.widgetList<Text>(
        find.descendant(
          of: find.byWidget(item.widget),
          matching: find.byType(Text),
        ),
      ))
        t.data ?? t.textSpan!.toPlainText(),
    ],
];

bool _aceso(WidgetTester tester, String nome) =>
    tester.widget<ButtonStyleButton>(chave(nome)).onPressed != null;

/// Partidas iguais, de pretas, da mais nova à mais velha.
List<PartidaOnline> _iguais(int quantas, String lances, {int dia = 20}) => [
  for (var i = 0; i < quantas; i++)
    partida(
      lances: lances,
      cor: _pretas,
      data: DateTime.utc(2026, 12, dia, 15 - i),
    ),
];

void main() {
  setUp(montarSemEspera);

  testWidgets('o cartão: os três números somam as que passaram, e a lista tem '
      'os nomes dos repertórios, as abas e as de uma partida só', (
    tester,
  ) async {
    final app = await _abrir(tester);
    expect(
      texto(tester, 'quantas-passaram'),
      startsWith('$quantasPassam partidas passaram por um repertório seu.'),
    );
    final numeros = [
      for (final quem in ['voce', 'adversario', 'ninguem'])
        int.parse(texto(tester, 'saiu-$quem')),
    ];
    expect(numeros, [16, 15, 7]);
    expect(numeros.reduce((a, b) => a + b), quantasPassam);
    expect(
      find.descendant(
        of: chave('ver-demoras'),
        matching: find.text('em 2 posições do repertório'),
      ),
      findsOneWidget,
    );

    await _tocarRolando(tester, 'ver-as-posicoes');
    expect(texto(tester, 'ver-voce'), 'Você saiu (3)');
    expect(texto(tester, 'ver-adversario'), 'O adversário saiu (3)');
    expect(_itens(tester).first, [
      '3… c5', 'Advance Variation, Botvinnik-Carls Defense', //
      'você jogou 3… Bf5',
      'Também é bom', '7 partidas · última 22/12',
    ]);
    expect(find.text('Caro-Kann para treinar'), findsWidgets);
    final tabuleiro = tester.widget<MiniTabuleiro>(
      find
          .descendant(
            of: find.byType(ItemDaSaida).first,
            matching: find.byType(MiniTabuleiro),
          )
          .first,
    );
    expect((tabuleiro.lado, tabuleiro.formas.length), (136, 2));

    await tester.scrollUntilVisible(chave('mostrar-de-uma-so'), 200);
    expect(find.text('Mostrar as 2 de uma partida só'), findsOneWidget);
    await _tocarRolando(tester, 'mostrar-de-uma-so');
    expect(chave('mostrar-de-uma-so'), findsNothing);
    await tester.scrollUntilVisible(_item('2… d5'), 200);
    expect(_itens(tester).last, contains('1 partida · 22/12'));

    // O adversário: sem setas e sem o Stockfish.
    final pedidos = app.motor.pedidos.length;
    expect(app.motor.usos.toSet(), {UsoDoMotor.analise});
    await tocar(tester, 'ver-adversario');
    expect(app.motor.pedidos, hasLength(pedidos));
    expect(_itens(tester).first, [
      '4. dxc5', 'Advance Variation, Botvinnik-Carls Defense', //
      'você jogou 4… Nc6 e outros', '6 partidas · última 22/12',
    ]);
    expect(
      tester
          .widget<MiniTabuleiro>(find.byType(MiniTabuleiro).hitTestable().first)
          .formas,
      isEmpty,
    );
    await tester.scrollUntilVisible(
      find.text('Mostrar a de uma partida só'),
      200,
    );

    // Ao abrir de novo, as de uma partida só estão escondidas.
    await _voltar(tester);
    await _tocarRolando(tester, 'ver-as-posicoes');
    await tester.scrollUntilVisible(chave('mostrar-de-uma-so'), 200);
    await fecharApp(tester, app.banco);
  });

  for (final (nome, repertorios) in [
    ('sem repertório', const <RepertorioDoTeste>[]),
    (
      'sem partida que passou',
      const [
        (nome: 'Outro', cor: _pretas, linhas: ['d4 d5']),
      ],
    ),
  ]) {
    testWidgets('$nome: o quadro E; "Ver as aberturas" abre a lista delas', (
      tester,
    ) async {
      final app = await _abrir(
        tester,
        partidas: _iguais(3, 'e4 c6 d4 d5'),
        repertorios: repertorios,
      );
      expect(chave('nenhuma-passou'), findsOneWidget);
      expect(chave('ver-as-posicoes'), findsNothing);
      await _tocarRolando(tester, 'ver-as-aberturas');
      expect(find.byType(TelaDasSaidas), findsNothing);
      expect(find.textContaining('Caro-Kann Defense'), findsWidgets);
      await fecharApp(tester, app.banco);
    });
  }

  testWidgets('até a 1ª comparação chegar, o cartão diz que está comparando; '
      'se ela falha, só ele some', (tester) async {
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: guardadasDe(partidasComRepertorio()),
      repertorios: _doisRepertorios,
    );
    final segura = app.segurarComparacao = Completer();
    app.comparacaoFalha = true;
    await tocar(tester, 'aba-analise');
    expect(texto(tester, 'comparando'), 'Comparando com os seus repertórios…');
    final doTeste = FlutterError.onError;
    FlutterError.onError = (_) {};
    final desligar = instalarCapturadorDeErros(app.registro);
    segura.complete();
    await esperar(tester);
    desligar();
    FlutterError.onError = doTeste;
    expect(chave('cartao-do-repertorio'), findsNothing);
    expect(chave('cartao-do-resultado'), findsOneWidget);
    expect(chave('cartao-das-aberturas'), findsOneWidget);
    expect(
      app.registro.erros[AreaDoDiagnostico.partidas]!.acao,
      AcaoDoApp.compararComRepertorio,
    );
    await fecharApp(tester, app.banco);
  });

  testWidgets('sem nenhuma saída não há botão', (tester) async {
    final app = await _abrir(tester, partidas: _iguais(2, 'e4 c6 d4 d5'));
    expect(chave('cartao-do-repertorio'), findsOneWidget);
    expect(texto(tester, 'saiu-ninguem'), '2');
    expect(chave('ver-as-posicoes'), findsNothing);
    expect(chave('ver-demoras'), findsNothing);
    await fecharApp(tester, app.banco);
  });

  testWidgets('só o adversário saiu: a lista abre na aba dele, e a outra diz '
      'que está vazia', (tester) async {
    final app = await _abrir(
      tester,
      partidas: _iguais(1, 'e4 c6 d4 d5 Nc3 dxe4'),
    );
    expect(
      texto(tester, 'quantas-passaram'),
      startsWith('1 partida passou por um repertório seu.'),
    );
    await _tocarRolando(tester, 'ver-as-posicoes');
    expect(texto(tester, 'ver-adversario'), 'O adversário saiu (1)');
    expect(_itens(tester).single, contains('você jogou 3… dxe4'));
    expect(chave('mostrar-de-uma-so'), findsNothing);
    await tocar(tester, 'ver-voce');
    expect(texto(tester, 'ver-voce'), 'Você saiu (0)');
    expect(
      texto(tester, 'aba-vazia'),
      'Você não saiu do repertório em nenhuma partida.',
    );
    await fecharApp(tester, app.banco);
  });

  testWidgets('você saiu: guardar, DESFAZER, guardar de novo; na volta, a '
      'posição não está mais na lista', (tester) async {
    final app = await _abrir(tester);
    await _tocarRolando(tester, 'ver-as-posicoes');
    await _abrirItem(tester, find.byType(ItemDaSaida).first);
    expect(find.text('1 de 3'), findsOneWidget);
    expect(texto(tester, 'posicao-lances'), '1. e4 c6 2. d4 d5 3. e5');
    expect(find.text('Ver as 7 partidas'), findsOneWidget);
    expect(find.text('a última em 22/12'), findsOneWidget);
    expect(find.text('Guardar 3… Bf5 também'), findsOneWidget);
    expect(find.text('Também é bom'), findsOneWidget);
    expect(_aceso(tester, 'posicao-treinar'), isTrue);

    Future<bool> guardado() async => (await tester.runAsync(() async {
      final arvore = await RepositorioDaArvore(app.banco)
          .observarArvore(app.ids[caroKannDasPartidas.nome]!)
          .first;
      return arvore.lanceGuardado(chaveDepoisDe('e4 c6 d4 d5 e5'), 'c8f5') !=
          null;
    }))!;

    // Dois toques rápidos: uma gravação.
    await tester.tap(chave('posicao-guardar'));
    await tester.tap(chave('posicao-guardar'));
    await esperar(tester);
    expect(await guardado(), isTrue);
    expect(find.text('3… Bf5 guardado.'), findsOneWidget);
    expect(find.text('✓ Guardado'), findsOneWidget);
    expect(find.textContaining('agora também no seu'), findsOneWidget);
    expect(chave('posicao-montar'), findsOneWidget);
    expect(find.text('1 de 3'), findsOneWidget);

    await tester.tap(find.text('DESFAZER'));
    await esperar(tester);
    expect(await guardado(), isFalse);
    expect(chave('posicao-guardar'), findsOneWidget);

    await tocar(tester, 'posicao-guardar');
    await _voltar(tester);
    expect(find.text('DESFAZER'), findsNothing);
    expect(texto(tester, 'ver-voce'), 'Você saiu (2)');
    expect(
      _itens(tester).expand((i) => i),
      isNot(contains('você jogou 3… Bf5')),
    );
    await fecharApp(tester, app.banco);
  });

  testWidgets('o lance que não é bom não se guarda, e enquanto o Stockfish '
      'calcula o botão fica apagado', (tester) async {
    final motor = MotorFalso(responderTudo: true, segurar: true);
    final app = await _abrir(tester, motor: motor);
    await _tocarRolando(tester, 'ver-as-posicoes');
    expect(
      motor.pedidos.first.chave,
      anyOf(
        chaveDepoisDe('e4 c6 d4 d5 e5'),
        chaveDepoisDe('e4 c6 d4 d5 e5 Bf5'),
      ),
    );
    await _abrirItem(tester, find.byType(ItemDaSaida).first);
    expect(_aceso(tester, 'posicao-guardar'), isFalse);
    final doTeste = FlutterError.onError;
    FlutterError.onError = (_) {};
    motor.falhar = true;
    motor.interromper();
    await esperar(tester);
    FlutterError.onError = doTeste;
    expect(chave('posicao-guardar'), findsNothing);
    expect(_aceso(tester, 'posicao-treinar'), isTrue);
    await fecharApp(tester, app.banco);
  });

  testWidgets('"Treinar daqui": o treino começa ali, com o Stockfish parado, e '
      'a volta cai na posição', (tester) async {
    final app = await _abrir(tester);
    await _tocarRolando(tester, 'ver-as-posicoes');
    await _abrirItem(tester, find.byType(ItemDaSaida).first);
    await tester.tap(chave('posicao-treinar'));
    await tester.tap(chave('posicao-treinar'));
    await esperar(tester);
    expect(find.byType(TelaDoTreino, skipOffstage: false), findsOneWidget);
    await jogar(tester, 'c6c5');
    await tester.pump(const Duration(milliseconds: 600));
    await esperar(tester);
    expect(find.textContaining('c5'), findsWidgets);
    await tocar(tester, 'treino-fechar');
    if (find.byType(TelaDoTreino).evaluate().isNotEmpty) {
      await _voltar(tester);
    }
    expect(find.byType(TelaDaPosicaoDaSaida), findsOneWidget);
    expect(find.text('1 de 3'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('o adversário saiu: a montagem parte do lance dele, que entra '
      'com a resposta; "Voltar às partidas", e a posição sai da lista', (
    tester,
  ) async {
    final app = await _abrir(
      tester,
      baseDeLances: baseDeLancesPequena(const {
        'e4 c6 d4 d5 e5 c5 dxc5': {'Nc6': 5000, 'e6': 3000},
        'e4 c6 d4 d5 e5 c5 dxc5 Nc6': {'Nf3': 4000},
        'e4 c6 d4 d5 e5 c5 dxc5 Nc6 Nf3': {'Bg4': 3000},
      }),
    );
    final ate = chaveDepoisDe('e4 c6 d4 d5 e5 c5 dxc5');
    await _tocarRolando(tester, 'ver-as-posicoes');
    await tocar(tester, 'ver-adversario');
    await _abrirItem(tester, find.byType(ItemDaSaida).first);
    expect(
      texto(tester, 'sem-resposta'),
      'As brancas jogaram 4. dxc5, e o seu repertório não tem resposta.',
    );
    expect(find.text('você jogou 4… Nc6 em 4 e 4… e6 em 2'), findsOneWidget);
    expect(chave('posicao-menu'), findsNothing);
    await tocar(tester, 'posicao-montar');
    await tocar(tester, 'falta-comecar');
    expect(chave('montagem-pergunta'), findsOneWidget);
    // Até o fim da etapa, sempre a 1ª sugestão.
    for (var i = 0; i < 30 && chave('montagem-fim').evaluate().isEmpty; i++) {
      await tester.tap(find.byIcon(Icons.add).first);
      await esperar(tester);
    }
    expect(find.text('Voltar às partidas'), findsOneWidget);
    expect(find.text('Voltar ao treino'), findsNothing);
    await tocar(tester, 'montagem-voltar');
    expect(find.byType(TelaDasSaidas), findsOneWidget);
    // As partidas seguem no repertório, e a saída delas é mais adiante.
    expect(_item('4. dxc5'), findsNothing);
    final arvore = (await tester.runAsync(
      () =>
          RepositorioDaArvore(app.banco)
              .observarArvore(app.ids[caroKannDasPartidas.nome]!)
              .first,
    ))!;
    expect(
      arvore.lanceGuardado(chaveDepoisDe('e4 c6 d4 d5 e5 c5'), 'd4c5'),
      isNotNull,
    );
    expect(arvore.guardadosEm(ate), hasLength(1));
    await fecharApp(tester, app.banco);
  });

  testWidgets(
    'o estudo que apaga a posição: a tela fecha, e a lista se refaz',
    (tester) async {
      final app = await _abrir(tester);
      await _tocarRolando(tester, 'ver-as-posicoes');
      await _abrirItem(tester, find.byType(ItemDaSaida).first);
      await tocar(tester, 'posicao-menu');
      await tocar(tester, 'posicao-estudo');
      expect(find.byType(TelaDoEstudo), findsOneWidget);
      await tester.runAsync(() async {
        final arvores = RepositorioDaArvore(app.banco);
        final arvore = await arvores
            .observarArvore(app.ids[caroKannDasPartidas.nome]!)
            .first;
        await arvores.apagarRamo(
          arvore.lanceGuardado(chaveDepoisDe('e4 c6 d4 d5'), 'e4e5')!.id,
        );
      });
      await _voltar(tester);

      expect(find.byType(TelaDaPosicaoDaSaida), findsNothing);
      expect(texto(tester, 'ver-voce'), 'Você saiu (2)');
      await fecharApp(tester, app.banco);
    },
  );

  testWidgets('onde demorou: a frase, a etiqueta, a posição e o tempo de cada '
      'partida', (tester) async {
    final app = await _abrir(tester);
    await _tocarRolando(tester, 'ver-demoras');
    expect(
      texto(tester, 'o-que-e-demorar'),
      'Você jogou o lance do repertório, mas pensou mais que o triplo do seu '
      'normal, que é de 4 s por lance.',
    );
    expect(_itens(tester), [
      [
        '3… c5', 'Advance Variation, Botvinnik-Carls Defense', //
        '14 s, em geral', '6 partidas · última 22/12',
      ],
      ['4. c3', isA<String>(), '21 s, em geral', '3 partidas · última 22/12'],
    ]);
    await _abrirItem(tester, find.byType(ItemDaSaida).first);
    expect(
      find.text('3… c5 · o do seu repertório, e você jogou'),
      findsOneWidget,
    );
    expect(find.text('o seu normal no repertório é 4 s'), findsOneWidget);
    expect(chave('posicao-menu'), findsNothing);
    expect(chave('posicao-estudo'), findsOneWidget);
    expect(_aceso(tester, 'posicao-treinar'), isTrue);
    await _tocarRolando(tester, 'ver-as-partidas');
    expect(texto(tester, 'frase-da-posicao'), 'Você jogou 3… c5.');
    expect(find.textContaining('· pensou 14 s'), findsNWidgets(4));
    await fecharApp(tester, app.banco);
  });

  testWidgets('as partidas: a que abre, a que não abre e a de endereço '
      'estranho', (tester) async {
    final boas = _iguais(1, 'e4 c6 d4 d5 e5 Bf5');
    final estranha = partida(
      lances: 'e4 c6 d4 d5 e5 Bf5',
      cor: _pretas,
      endereco: 'https://chess.com.exemplo.net/game/1',
      data: DateTime.utc(2025, 11, 3, 12),
      resultado: ResultadoDaPartida.derrota,
      fim: FimDaPartida.mate,
      acrescimo: 2,
      segundosIniciais: 180,
      ratingDele: 1232,
    );
    final app = await _abrir(tester, partidas: [...boas, estranha]);
    await _tocarRolando(tester, 'ver-as-posicoes');
    await _abrirItem(tester, find.byType(ItemDaSaida).first);
    await _tocarRolando(tester, 'ver-as-partidas');
    expect(find.text('2 partidas'), findsOneWidget);
    expect(
      texto(tester, 'frase-da-posicao'),
      'Você jogou 3… Bf5, e o repertório tem 3… c5.',
    );
    expect(find.text('Blitz 5 min · desistência'), findsOneWidget);
    expect(find.text('Blitz 3+2 · xeque-mate'), findsOneWidget);
    expect(find.text('contra 1232'), findsOneWidget);
    expect(find.textContaining('03/11/25, '), findsOneWidget);
    expect(find.byIcon(Icons.open_in_new), findsOneWidget);

    await tester.tap(chave('partida-${estranha.endereco}'));
    await esperar(tester);
    expect(app.paginas, isEmpty);
    await tester.tap(chave('partida-${boas.single.endereco}'));
    await tester.tap(chave('partida-${boas.single.endereco}'));
    await esperar(tester);
    expect(app.paginas, [Uri.parse(boas.single.endereco)]);

    await tester.pump(const Duration(seconds: 1));
    app.erroDaPagina = const ErroDePagina('sem_navegador');
    final doTeste = FlutterError.onError;
    FlutterError.onError = (_) {};
    final desligar = instalarCapturadorDeErros(app.registro);
    await tester.tap(chave('partida-${boas.single.endereco}'));
    await esperar(tester);
    desligar();
    FlutterError.onError = doTeste;
    expect(find.text('Não foi possível abrir a página.'), findsOneWidget);
    final erro = app.registro.erros[AreaDoDiagnostico.partidas]!;
    expect(erro.acao, AcaoDoApp.abrirPartida);
    expect(erro.mensagem, 'sem_navegador');
    await fecharApp(tester, app.banco);
  });

  testWidgets(
    'uma abertura: só as posições dela, com o nome embaixo das abas',
    (tester) async {
      final app = await _abrir(tester);
      await _tocarRolando(tester, 'ver-todas-aberturas');
      const caro = 'Caro-Kann Defense';
      await _tocarRolando(tester, 'abertura-$caro');
      expect(find.text('Fora do repertório (4)'), findsOneWidget);
      await tocar(tester, 'fora-do-repertorio');
      expect(texto(tester, 'so-as-partidas-de'), 'Só as partidas de $caro');
      expect(texto(tester, 'ver-voce'), 'Você saiu (2)');
      expect(texto(tester, 'ver-adversario'), 'O adversário saiu (2)');
      await fecharApp(tester, app.banco);
    },
  );

  testWidgets('uma busca que termina com a lista aberta não a troca; na volta '
      'de uma posição, sim', (tester) async {
    final app = await _abrir(tester);
    await _tocarRolando(tester, 'ver-as-posicoes');
    app.rede.porNoChessCom([
      ...partidasComRepertorio(),
      ..._iguais(9, 'e4 c6 d4 d5 exd5 Qxd5', dia: 26),
    ]);
    unawaited(app.partidas.atualizar());
    await esperar(tester);
    expect(_itens(tester).first, contains('você jogou 3… Bf5'));
    expect(texto(tester, 'ver-voce'), 'Você saiu (3)');
    await _abrirItem(tester, find.byType(ItemDaSaida).first);
    expect(find.text('1 de 3'), findsOneWidget);
    await _voltar(tester);
    expect(texto(tester, 'ver-voce'), 'Você saiu (4)');
    expect(_itens(tester).first, contains('você jogou 3… Qxd5'));
    await fecharApp(tester, app.banco);
  });

  group('a lista é trocada depois que a pessoa volta (ajuste do plano)', () {
    /// Guarda o lance do item aberto e volta com a conta nova ainda por fazer.
    Future<void> guardarEVoltar(WidgetTester tester, AppComPartidas app) async {
      app.segurarComparacao = Completer();
      await tocar(tester, 'posicao-guardar');
      await _voltar(tester);
    }

    Future<void> trocar(WidgetTester tester, AppComPartidas app) async {
      app.segurarComparacao!.complete();
      app.segurarComparacao = null;
      await esperar(tester);
    }

    testWidgets('quem volta antes vê a cópia antiga; a troca vem no lugar, sem '
        'voltar ao topo e com as de uma partida só abertas', (tester) async {
      final app = await _abrir(tester);
      await _tocarRolando(tester, 'ver-as-posicoes');
      await tester.scrollUntilVisible(chave('mostrar-de-uma-so'), 200);
      await _tocarRolando(tester, 'mostrar-de-uma-so');
      await tester.scrollUntilVisible(find.text('você jogou 2… g6'), 100);
      await tester.pumpAndSettle();
      double rolagem() => tester
          .state<ScrollableState>(
            find.descendant(
              of: chave('saidas-voce'),
              matching: find.byType(Scrollable),
            ),
          )
          .position
          .pixels;
      await _abrirItem(tester, _item('2… d5'));
      expect(find.text('Guardar 2… g6 também'), findsOneWidget);
      await guardarEVoltar(tester, app);
      final antes = rolagem();
      expect(antes, greaterThan(0));
      expect(find.text('você jogou 2… g6'), findsOneWidget);
      // Na cópia antiga, ele abre com o lance já guardado.
      await _abrirItem(tester, _item('2… d5'));
      expect(find.text('✓ Guardado'), findsOneWidget);
      await _voltar(tester);

      await trocar(tester, app);
      expect(find.text('você jogou 2… g6'), findsNothing);
      expect(find.text('você jogou 2. d4'), findsOneWidget);
      expect(chave('mostrar-de-uma-so'), findsNothing);
      expect(rolagem(), greaterThan(0));
      await fecharApp(tester, app.banco);
    });

    testWidgets('com uma posição aberta, a troca espera a volta', (
      tester,
    ) async {
      final app = await _abrir(tester);
      await _tocarRolando(tester, 'ver-as-posicoes');
      await _abrirItem(tester, find.byType(ItemDaSaida).first);
      await guardarEVoltar(tester, app);
      await _abrirItem(tester, _item('4. c3'));
      await trocar(tester, app);
      // O "de 3" é o da lista de quando ela foi aberta.
      expect(find.text('2 de 3'), findsOneWidget);
      await _voltar(tester);
      expect(texto(tester, 'ver-voce'), 'Você saiu (2)');
      await fecharApp(tester, app.banco);
    });

    for (final (nome, titulo, abre) in [
      ('o item em que o dedo pousou', '4. c3', true),
      ('nada, se ele saiu da lista', '3… c5', false),
    ]) {
      testWidgets('um toque durante a troca abre $nome', (tester) async {
        final app = await _abrir(tester);
        await _tocarRolando(tester, 'ver-as-posicoes');
        await _abrirItem(tester, find.byType(ItemDaSaida).first);
        await guardarEVoltar(tester, app);
        final dedo = await tester.startGesture(
          tester.getCenter(_item(titulo).first),
        );
        await tester.pump(const Duration(milliseconds: 150));
        await trocar(tester, app);
        expect(texto(tester, 'ver-voce'), 'Você saiu (2)');
        await dedo.up();
        await esperar(tester);
        if (abre) {
          expect(find.text('4. O-O · o que você jogou'), findsOneWidget);
          expect(find.text('1 de 2'), findsOneWidget);
        } else {
          expect(find.byType(TelaDaPosicaoDaSaida), findsNothing);
        }
        await fecharApp(tester, app.banco);
      });
    }
  });
}
