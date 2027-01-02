// Cenários de "Montar com ajuda" (R09b): 99 a 106, com um motor falso (as
// avaliações são inventadas), e o montar_de_verdade, com o nativo. Os de outra
// posição e de continuar: cenarios_de_continuar.dart. A base de
// lances é a do app. Chamados pelo main() de cenarios_parte_2_test.dart. Do Android,
// usam o toque, a captura e o teclado na busca, pela função digitar.
import 'package:dartchess/dartchess.dart' show Side;
import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/processo_do_stockfish.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/telas/montagem_espera.dart';
import 'package:icheckmate/telas/montagem_etiquetas.dart';
import 'package:icheckmate/telas/montagem_sugestoes.dart';
import 'package:icheckmate/telas/motor_bloco.dart';
import 'package:material_ui/material_ui.dart';

import '../test/apoio/arvore_de_teste.dart';
import '../test/apoio/motor_falso.dart';
import 'apoio_dos_cenarios.dart';
import 'cenarios_do_motor.dart';

/// As posições das capturas; as outras valem 0.0.
MotorFalso motorDaMontagem() {
  const respostas = {
    'e4 c6 d4': (35, 'd7d5 e4e5'),
    'e4 c6 d4 d6': (62, 'b1c3'),
    'e4 c6 d4 e6': (45, 'b1c3'),
    'e4 c6 d4 d5 e5': (30, 'c6c5 d4c5'),
    'e4 c6 d4 d5 e5 Bf5': (38, 'g1f3 e7e6'),
    'e4 c6 d4 d5 e5 f6': (130, 'f1d3'),
    'd4 d5 Bf4': (12, 'c7c5 e2e3'),
    'd4 d5 Bf4 Nf6': (16, 'e2e3'),
    'd4 d5 Bf4 e6': (22, 'e2e3'),
    'd4 d5 Bf4 Bf5': (28, 'e2e3'),
    'd4 d5 Bf4 Nc6': (40, 'e2e3'),
    'd4 d5 Bf4 c6': (24, 'e2e3'),
    'd4 Nf6 c4 g6 Nc3': (30, 'f8g7 e2e4'),
    'd4 Nf6 Bf4 g6': (10, 'b1c3'),
  };
  return MotorFalso(
    responderTudo: true,
    respostas: {
      for (final MapEntry(key: sans, value: resposta) in respostas.entries)
        chaveDepoisDe(sans): [resposta],
    },
  );
}

Future<void> abrirALista(WidgetTester tester) async {
  await tocar(tester, 'criar-repertorio');
  await tocar(tester, 'menu-montar-com-ajuda');
  // A 1ª vez carrega a base de lances.
  await esperar(tester, chave('montagem-pretas'));
}

/// Toca a abertura das pretas de linha [linha], com a lista rolada até ela.
Future<void> escolherAbertura(WidgetTester tester, String linha) async {
  await tocar(tester, 'montagem-pretas');
  await tester.scrollUntilVisible(
    chave('abertura-$linha'),
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.pumpAndSettle();
  await tocar(tester, 'abertura-$linha');
}

/// Espera a pergunta com [lance] e o nome da abertura, que vem de um isolate.
Future<void> esperarPergunta(WidgetTester tester, String lance) async {
  await esperar(tester, find.textContaining(lance, findRichText: true));
  await esperar(
    tester,
    find.descendant(
      of: chave('estudo-nome-1'),
      matching: find.byType(Container),
    ),
  );
}

Preferencias comRating(FaixaDeRating faixa) =>
    Preferencias.emMemoria()..ratingDosAdversarios = faixa;

List<IconeDaSugestao> _icones(WidgetTester tester, String uci) => [
  for (final e in tester.widgetList<EtiquetaDaSugestao>(
    find.descendant(
      of: chave('sugestao-$uci'),
      matching: find.byType(EtiquetaDaSugestao),
    ),
  ))
    e.tipo,
];

/// O texto da pergunta, que tem o lance em negrito, ou nulo na espera entre
/// duas perguntas (R09d) e no fim da etapa.
String? _pergunta(WidgetTester tester) {
  final pergunta = chave('montagem-pergunta').evaluate();
  if (pergunta.isEmpty) return null;
  return (pergunta.single.widget as Text).textSpan!.toPlainText();
}

/// Espera a pergunta deixar de ser a de [lance]: a resposta foi gravada.
Future<void> _esperarOutra(WidgetTester tester, String lance) async {
  await ate(
    tester,
    'a pergunta depois de $lance',
    () => !(_pergunta(tester)?.contains(lance) ?? true),
  );
  await tester.pumpAndSettle();
}

/// Se o chip está na linha de [uci]: a conferência da posição acabou.
Future<void> _esperarOChip(WidgetTester tester, String uci) => ate(
  tester,
  'o chip em $uci',
  () => _icones(tester, uci).contains(IconeDaSugestao.maquina),
);

/// O 1º "+" à vista, ou nulo enquanto está apagado (o lance não foi conferido).
Finder? _primeiroMais(WidgetTester tester) {
  final mais = find.descendant(
    of: find.byType(SugestoesDaMontagem),
    matching: find.widgetWithIcon(IconButton, Icons.add),
  );
  if (mais.evaluate().isEmpty) return null;
  final botao = tester.widget<IconButton>(mais.first);
  return botao.onPressed == null ? null : mais.first;
}

/// Espera o "+" de [uci] acender: a ordem saiu, e o lance foi conferido.
Future<void> _esperarOMais(WidgetTester tester, String uci) async {
  await ate(tester, 'o + de $uci', () {
    final botao = chave('guardar-$uci').evaluate();
    return botao.isNotEmpty &&
        (botao.single.widget as IconButton).onPressed != null;
  });
  await tester.pumpAndSettle();
}

/// Espera o "+" de [uci] acender e toca nele.
Future<void> guardarLance(WidgetTester tester, String uci) async {
  await _esperarOMais(tester, uci);
  await tocar(tester, 'guardar-$uci');
}

/// Guarda a 1ª sugestão, com o "+" já aceso, e espera a próxima pergunta ou,
/// [comEspera], só o lance guardado.
Future<void> tocarNoPrimeiroMais(
  WidgetTester tester, {
  bool comEspera = false,
}) async {
  final antes = _pergunta(tester);
  await ate(tester, 'um + aceso', () => _primeiroMais(tester) != null);
  await tester.tap(_primeiroMais(tester)!);
  await ate(
    tester,
    'a próxima pergunta',
    () =>
        chave('montagem-fim').evaluate().isNotEmpty ||
        // Presa a uma variante de Aprender (R14), dá lugar ao treino.
        chave('treino-tabuleiro').evaluate().isNotEmpty ||
        (comEspera && chave('montagem-espera').evaluate().isNotEmpty) ||
        (_pergunta(tester) ?? antes) != antes,
  );
  await tester.pumpAndSettle();
}

void cenariosDaMontagem() {
  testWidgets('99-criar-montar, 100-escolher-abertura, '
      '101-rating-dos-adversarios, 102-sua-vez, 104-lance-ruim e '
      '105-ja-guardou', (tester) async {
    // CT-147, CT-148, CT-150 e CT-151.
    final app = await abrirApp(tester, motor: motorDaMontagem());
    await tocar(tester, 'criar-repertorio');
    expect(find.text('O app sugere os lances'), findsOneWidget);
    await capturar(tester, '99-criar-montar');
    await tocar(tester, 'menu-montar-com-ajuda');
    await esperar(tester, chave('montagem-pretas'));
    await tocar(tester, 'montagem-pretas');
    await esperar(tester, find.text('1. e4 c6 · 8%'));
    await capturar(tester, '100-escolher-abertura');

    await digitar(tester, chave('montagem-busca'), 'caro');
    await fecharTeclado(tester);
    await esperarSumir(tester, find.text('Sicilian Defense'));
    await tocar(tester, 'abertura-e4 c6');
    expect(find.text('Pretas, com 1. e4 c6'), findsOneWidget);
    // CT-214.
    expect(chave('rating-2200-ou-mais').hitTestable(), findsOneWidget);
    expect(chave('rating-a-sua'), findsNothing);
    await capturar(tester, '101-rating-dos-adversarios');
    await tocar(tester, 'rating-comecar');

    await esperarPergunta(tester, '2. d4');
    expect(
      textoDe(tester, 'montagem-etapa'),
      startsWith('Montagem · etapa 1 · faltam uns '),
    );
    await guardarLance(tester, 'd7d5');
    await esperarPergunta(tester, '3. e5');
    await _esperarOChip(tester, 'c6c5');
    expect(_icones(tester, 'c8f5'), [
      IconeDaSugestao.teoria,
      IconeDaSugestao.maisJogado,
    ]);
    expect(_icones(tester, 'c6c5'), [
      IconeDaSugestao.teoria,
      IconeDaSugestao.maquina,
    ]);
    await capturar(tester, '102-sua-vez');

    await jogar(
      tester,
      'f7',
      'f6',
      tabuleiro: 'montagem-tabuleiro',
      pretasEmbaixo: true,
    );
    await esperar(tester, chave('montagem-lance-ruim'));
    expect(find.text('3… f6 não é recomendado.'), findsOneWidget);
    expect(find.text('Avaliação: +0.3 → +1.3'), findsOneWidget);
    expect(find.text('Imprecisão'), findsOneWidget);
    await capturar(tester, '104-lance-ruim');
    await tocar(tester, 'escolher-outro');
    expect(_pergunta(tester), contains('3. e5'));

    await guardarLance(tester, 'c8f5');
    await esperarPergunta(tester, '4. Nf3');
    await guardarLance(tester, 'e7e6');
    await _esperarOutra(tester, '4. Nf3');
    await tocar(tester, 'montagem-voltar');
    await tocar(tester, 'montagem-voltar');
    await esperarPergunta(tester, '3. e5');
    await guardarLance(tester, 'c6c5');
    expect(find.text('Você já guardou 3… Bf5'), findsOneWidget);
    expect(
      find.text('Trocar apaga 3… Bf5 e o lance seu que vem depois dele.'),
      findsOneWidget,
    );
    await capturar(tester, '105-ja-guardou');
    await tocar(tester, 'guardar-os-dois');
    await _esperarOutra(tester, '3. e5');
    await tocar(tester, 'montagem-parar');
    await esperar(tester, chave('estudo-tabuleiro'));
    final repertorio = (await app.repertorios.observarAtivos().first).single;
    expect(repertorio.nome, 'Caro-Kann Defense');
    final arvore = await app.arvores.observarArvore(repertorio.id).first;
    final e5 = arvore.lances.singleWhere((l) => l.san == 'e5');
    expect(
      [
        for (final l in arvore.lances)
          if (l.dePosicaoId == e5.paraPosicaoId) l.san,
      ],
      ['Bf5', 'c5'],
    );
  });

  testWidgets('103-popular-nao-e-teoria', (tester) async {
    // CT-149 e CT-160.
    await abrirApp(
      tester,
      motor: motorDaMontagem(),
      preferencias: comRating(FaixaDeRating.ate1199),
    );
    await abrirALista(tester);
    await escolherAbertura(tester, 'd4 d5');
    await esperarPergunta(tester, '2. Bf4');
    // Primeiro a teoria que dura mais: 2… e6 (6,0 lances), depois 2… c5 e
    // 2… Nf6 (5,5 cada), com o 2… c5, o melhor do Stockfish, na frente; por
    // último o 2… Nc6, que não é teoria (R14c). Inteiras acima do rodapé, sem
    // rolar (CT-160). Os "+" só acendem com a ordem decidida, que não muda mais.
    const ordem = ['e7e6', 'c7c5', 'g8f6', 'b8c6'];
    await _esperarOChip(tester, 'c7c5');
    for (final uci in ordem) {
      await _esperarOMais(tester, uci);
    }
    var antes = tester.getRect(chave('montagem-pergunta')).bottom;
    for (final uci in ordem) {
      final linha = tester.getRect(chave('sugestao-$uci'));
      expect(linha.top, greaterThanOrEqualTo(antes), reason: uci);
      antes = linha.bottom;
    }
    expect(
      antes,
      lessThanOrEqualTo(tester.getRect(chave('montagem-pular')).top),
    );
    expect(_icones(tester, 'b8c6'), [IconeDaSugestao.maisJogado]);
    expect(_icones(tester, 'g8f6'), [IconeDaSugestao.teoria]);
    expect(find.text('38%'), findsOneWidget);
    await capturar(tester, '103-popular-nao-e-teoria');
  });

  testWidgets('106-etapa-pronta-escuro', (tester) async {
    // CT-153.
    temaEscuro(tester);
    await abrirApp(
      tester,
      motor: motorDaMontagem(),
      preferencias: comRating(FaixaDeRating.de1400a1599),
    );
    await abrirALista(tester);
    await escolherAbertura(tester, 'e4 c6');
    await esperarPergunta(tester, '2. d4');
    var respondidas = 0;
    while (chave('montagem-fim').evaluate().isEmpty && respondidas < 40) {
      respondidas++;
      // A 10ª e a 12ª, puladas.
      if (respondidas == 10 || respondidas == 12) {
        await tocar(tester, 'montagem-pular');
      } else {
        await tocarNoPrimeiroMais(tester);
      }
    }
    expect(find.text('Etapa 1 pronta'), findsOneWidget);
    expect(find.text('${respondidas - 2} lances seus'), findsOneWidget);
    expect(find.text('2 pulados'), findsOneWidget);
    await capturar(tester, '106-etapa-pronta-escuro');
    await tester.ensureVisible(chave('montagem-continuar'));
    await tocar(tester, 'montagem-continuar');
    expect(
      textoDe(tester, 'montagem-etapa'),
      startsWith('Montagem · etapa 2 · faltam uns '),
    );
  });

  testWidgets('montar_de_verdade', (tester) async {
    // A base e o Stockfish de verdade pelas telas. O capturador anota o erro e
    // o repassa: um erro reprova o cenário.
    final registro = RegistroDeErros.emMemoria();
    final desinstalar = instalarCapturadorDeErros(registro);
    var fechados = 0;
    final servico = ServicoDoMotor(
      abrir: ({required aoLer, required aoMorrer}) async => ProcessoVigiado(
        await abrirStockfish(aoLer: aoLer, aoMorrer: aoMorrer),
        () => fechados++,
      ),
    );
    try {
      final app = await abrirApp(
        tester,
        motor: servico,
        registro: registro,
        preferencias: comRating(FaixaDeRating.de1400a1599),
        ritmo: const RitmoDaMontagem(),
      );
      await abrirALista(tester);
      await escolherAbertura(tester, 'e4 c6');
      await ate(
        tester,
        'a 1ª avaliação',
        () => find
            .descendant(
              of: chave('sugestao-d7d5'),
              matching: find.byType(EtiquetaDaAvaliacao),
            )
            .evaluate()
            .isNotEmpty,
      );
      expect(
        tester.widget<Chessboard>(chave('montagem-tabuleiro')).orientation,
        Side.black,
      );
      await guardarLance(tester, 'd7d5');
      await _esperarOutra(tester, '2. d4');
      await tester.tap(chave('montagem-sair'));
      await ate(tester, 'o motor fechado', () => fechados == 1);
      await tester.pumpAndSettle();
      expect(await app.repertorios.observarAtivos().first, hasLength(1));
      expect(registro.erros, isEmpty);
    } finally {
      desinstalar();
      await servico.fechar();
    }
  });
}
