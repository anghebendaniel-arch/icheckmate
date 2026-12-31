// A análise completa no app inteiro (C02b2), com o motor falso: cada estado do
// quadro do alto, o cartão do resumo, os números, um detalhe de cada tipo, o "?"
// e apagar. O que cabe em cada tela fica em analise_layout_test.dart; quem
// começa, para e guarda, em analise_completa_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/analise_completa.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/app/servico_da_analise.dart';
import 'package:icheckmate/dominio/analise_guardada.dart';
import 'package:icheckmate/dominio/calor_do_celular.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/telas/analise_detalhe.dart';
import 'package:icheckmate/telas/analise_frases.dart';
import 'package:icheckmate/telas/analise_regua.dart';
import 'package:icheckmate/telas/analise_tela.dart';
import 'package:icheckmate/telas/partidas_aberturas.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/analise_de_teste.dart';
import '../apoio/app_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/partidas_no_app.dart';
import '../apoio/partidas_online_de_teste.dart';
import '../apoio/servico_da_analise_falso.dart';
import '../apoio/treino_no_app.dart';

List<PartidaOnline> _varias(
  int quantas, {
  String prefixo = 'x',
  int dia = 20,
}) => variasPartidas(
  quantas,
  data: DateTime.utc(2026, 12, dia, 12),
  prefixo: prefixo,
);

/// O resumo das partidas; as 120 da análise, se nulas.
Future<AppComPartidas> _abrir(
  WidgetTester tester, {
  List<PartidaOnline>? partidas,
  int? segurarDepoisDe,
  AnaliseGuardada analisadas = nenhumaAnalise,
  Object? erroDaTabela,
  ServicoDaAnalise servico = const SemServicoDaAnalise(),
}) async {
  final app = await AppComPartidas.abrir(
    tester,
    guardadas: guardadasDosDois(partidas ?? partidasDaAnalise()),
    motor: MotorFalso(
      responderTudo: true,
      centipeoes: centipeoesInventados,
      partidasAteSegurar: segurarDepoisDe,
    ),
    analisadas: analisadas,
    erroDaTabela: erroDaTabela,
    servico: servico,
  );
  await tocar(tester, 'aba-analise');
  return app;
}

/// Vistas inventadas: tudo 0.
AnaliseGuardada _jaVistas(
  List<PartidaOnline> partidas, {
  DateTime? terminouEm,
}) => (
  vistas: {
    for (final p in partidas)
      p.endereco: List.filled(p.sans.length + 1, '0').join('|'),
  },
  terminouEm: terminouEm,
);

Future<void> _voltar(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await esperar(tester);
}

Future<void> _rolarAte(WidgetTester tester, String nome) async {
  await tester.scrollUntilVisible(
    chave(nome),
    150,
    scrollable: find
        .descendant(
          of: find.byType(ListView).hitTestable().last,
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

/// Os textos dentro de [nome], na ordem da árvore, também os de várias partes.
List<String> _textosDe(WidgetTester tester, String nome) => [
  for (final t in tester.widgetList<Text>(
    find.descendant(of: chave(nome), matching: find.byType(Text)),
  ))
    (t.data ?? t.textSpan!.toPlainText(includePlaceholders: false)).trim(),
];

Color? _corDe(WidgetTester tester, String nome) =>
    tester.widget<Text>(chave(nome)).style!.color;

void main() {
  testWidgets('do cartão ao fim: começar, no meio, parar, continuar e pronta', (
    tester,
  ) async {
    final app = await _abrir(tester, segurarDepoisDe: 40);
    expect(_textosDe(tester, 'cartao-da-analise'), [
      'ANÁLISE COMPLETA',
      'Avaliação detalhada do seu perfil',
      'Análise em profundidade com o Stockfish',
    ]);
    // O 1º dos cartões, com RESULTADO logo abaixo (C02d).
    expect(
      tester.getRect(chave('cartao-do-resultado')).top -
          tester.getRect(chave('cartao-da-analise')).bottom,
      inInclusiveRange(0, 12),
    );
    await tocar(tester, 'cartao-da-analise');
    expect(find.byType(TelaDaAnalise), findsOneWidget);
    expect(
      texto(tester, 'analise-periodo'),
      'Suas 120 partidas\n30 do Chess.com · 90 do Lichess\n15/10 a 27/12',
    );
    expect(texto(tester, 'analise-titulo'), '120 partidas');
    expect(texto(tester, 'analise-tempo'), 'Cerca de 6 minutos.');
    for (final (icone, linha) in [
      (
        Icons.exit_to_app,
        'Pode sair do app. A análise continua em segundo plano, até com a tela '
            'apagada.',
      ),
      (
        Icons.notifications_none,
        'O celular avisa quando terminar. Enquanto isso, uma notificação mostra '
            'o andamento.',
      ),
      (
        Icons.pause,
        'Dá para parar e continuar depois. Fechar o app na lista de recentes '
            'também para a análise; nada se perde.',
      ),
    ]) {
      expect(find.byIcon(icone), findsOneWidget);
      expect(find.text(linha), findsOneWidget);
    }
    expect(app.motor.partidasPedidas, isEmpty);
    expect(app.telaAcesa, isEmpty);
    expect(chave('cartao-das-medidas'), findsNothing);

    await tocar(tester, 'analise-comecar');
    expect(chave('analise-comecar'), findsNothing);
    expect(texto(tester, 'analise-titulo'), '40 de 120 partidas');
    expect(texto(tester, 'analise-tempo'), 'Faltam uns 3 minutos');
    expect(
      tester.widget<LinearProgressIndicator>(chave('analise-barra')).value,
      40 / 120,
    );
    expect(chave('cartao-das-medidas'), findsOneWidget);
    // Como na captura 144: já há régua, e ainda há poucas.
    expect(find.byType(ReguaDaComparacao), findsWidgets);
    expect(find.text('poucas partidas'), findsWidgets);
    // As frases só no fim.
    expect(find.byType(FraseEmBloco), findsNothing);
    expect(app.telaAcesa, [true]);

    // Sair não a para; o cartão conta.
    await _voltar(tester);
    expect(app.telaAcesa, [true, false]);
    expect(
      texto(tester, 'cartao-da-analise-como'),
      'Analisando: 40 de 120 partidas',
    );
    app.motor.soltarPartidas(5);
    await esperar(tester);
    expect(
      texto(tester, 'cartao-da-analise-como'),
      'Analisando: 45 de 120 partidas',
    );
    expect(
      tester
          .widget<LinearProgressIndicator>(chave('cartao-da-analise-barra'))
          .value,
      45 / 120,
    );

    await tocar(tester, 'cartao-da-analise');
    await tocar(tester, 'analise-parar');
    expect(texto(tester, 'analise-titulo'), 'Parado em 45 de 120 partidas');
    expect(app.telaAcesa.last, isFalse);
    await _voltar(tester);
    expect(
      texto(tester, 'cartao-da-analise-como'),
      'Parado em 45 de 120 partidas',
    );

    await tocar(tester, 'cartao-da-analise');
    app.motor.partidasAteSegurar = null;
    await tocar(tester, 'analise-continuar');
    expect(chave('analise-titulo'), findsNothing);
    expect(
      texto(tester, 'analise-periodo'),
      'Suas 120 partidas\n30 do Chess.com · 90 do Lichess\n15/10 a 27/12 · '
      'analisadas hoje, 12:00',
    );
    // Como o cenário do emulador espera o fim.
    expect(find.textContaining('analisadas hoje'), findsOneWidget);
    expect(app.telaAcesa.last, isFalse);
    for (final frase in [
      'Você joga a abertura como alguém de 1700 a 2100.',
      'O seu final está melhor que o normal.',
      'Você converte vantagem pior que o normal.',
    ]) {
      expect(find.text(frase, findRichText: true), findsOneWidget);
    }
    expect(
      [
        for (final f in tester.widgetList<FraseEmBloco>(
          find.byType(FraseEmBloco),
        ))
          f.frase.icone,
      ],
      unorderedEquals([
        Icons.trending_up,
        Icons.trending_up,
        Icons.trending_down,
      ]),
    );

    // As mesmas frases no cartão.
    await _voltar(tester);
    expect(_textosDe(tester, 'cartao-da-analise'), [
      'ANÁLISE COMPLETA',
      'Você joga a abertura como alguém de 1700 a 2100.',
      'O seu final está melhor que o normal.',
      'Você converte vantagem pior que o normal.',
    ]);
    await fecharApp(tester, app.banco);
  });

  testWidgets('o cartão das medidas: números, símbolos, "poucas partidas" e o que o '
      'leitor de tela diz', (tester) async {
    final app = await _abrir(tester);
    app.analise.comecar();
    await esperar(tester);
    await tocar(tester, 'cartao-da-analise');
    await _rolarAte(tester, 'medida-relogio');
    expect(_textosDe(tester, 'cartao-das-medidas'), [
      'VOCÊ E GENTE DO SEU RATING',
      'Comparado com quem tem 1500 no Lichess, o seu rating.',
      'pior', 'normal', 'melhor', //
      'Fases do jogo',
      'Abertura', '17 erros em 100 lances', 'Nível de 1700 a 2100', //
      'Meio-jogo', '12 erros em 100 lances',
      'Final', '10 erros em 100 lances',
      'Momentos que decidem',
      'Erros graves', '6,9 em 100 lances', 'Nível de 1400 a 1800', //
      'Punir erros', '80 de 100', 'poucas partidas',
      'Converter vantagem', '49 de 100',
      'Salvar posição perdida', '66 de 100',
      'Relógio', '2,4 de 100 com pouco tempo',
    ]);
    for (final (nome, icone) in [
      ('abertura', Icons.trending_up),
      ('meioJogo', Icons.check),
      ('finalDaPartida', Icons.trending_up),
      ('errosGraves', Icons.check),
      ('punir', Icons.hourglass_empty),
      ('converter', Icons.trending_down),
      ('salvar', Icons.check),
      ('relogio', Icons.trending_down),
    ]) {
      expect(
        tester.widget<Icon>(chave('simbolo-$nome')).icon,
        icone,
        reason: nome,
      );
    }

    final leitor = tester.ensureSemantics();
    for (final linha in [
      'Abertura, 17 erros em 100 lances, melhor que o normal, nível de 1700 a '
          '2100',
      'Erros graves, 6,9 erros graves em 100 lances, no normal, nível de 1400 '
          'a 1800',
      'Converter vantagem, 49 de 100 partidas vencidas, pior que o normal',
      'Punir erros, 80 de 100 erros punidos, poucas partidas',
    ]) {
      expect(
        find.bySemanticsLabel(linha, skipOffstage: false),
        findsOneWidget,
        reason: linha,
      );
    }
    leitor.dispose();
    await fecharApp(tester, app.banco);
  });

  testWidgets('o sinal no botão Analisar: em todas as abas, na pausa por calor '
      'também, e some ao parar (TEC-10)', (tester) async {
    final leitor = tester.ensureSemantics();
    final app = await _abrir(tester, segurarDepoisDe: 40);
    final sinal = chave('sinal-da-analise');
    expect(sinal, findsNothing);
    await tocar(tester, 'cartao-da-analise');
    await tocar(tester, 'analise-comecar');
    await _voltar(tester);
    for (final aba in [
      'aprender',
      'meus-treinos',
      'tabuleiro-livre',
      'configuracoes',
      'analise',
    ]) {
      await tocar(tester, 'aba-$aba');
      expect(texto(tester, 'sinal-da-analise'), '33%', reason: aba);
      expect(
        find.descendant(of: chave('aba-analise'), matching: sinal),
        findsOneWidget,
      );
    }
    expect(
      find.semantics.byLabel(RegExp(r'^Analisar, análise em 33%\n')),
      isSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    expect(find.semantics.byLabel(RegExp(r'^Aprender\n')), findsOne);
    leitor.dispose();

    app.medidor.calor.value = CalorDoCelular.quente;
    await esperar(tester);
    expect(texto(tester, 'sinal-da-analise'), '33%');
    app.medidor.calor.value = CalorDoCelular.normal;
    await esperar(tester);
    // 41 de 120 é 34,1%; 47, 39,1%.
    app.motor.soltarPartidas(7);
    await esperar(tester);
    expect(texto(tester, 'sinal-da-analise'), '39%');
    await tocar(tester, 'cartao-da-analise');
    await tocar(tester, 'analise-parar');
    await _voltar(tester);
    expect(sinal, findsNothing);
    await fecharApp(tester, app.banco);
  });

  testWidgets('a pausa por calor no quadro e no cartão; volta sozinha '
      '(TEC-10)', (tester) async {
    final app = await _abrir(tester, segurarDepoisDe: 40);
    await tocar(tester, 'cartao-da-analise');
    await tocar(tester, 'analise-comecar');
    app.medidor.calor.value = CalorDoCelular.quente;
    await esperar(tester);
    expect(texto(tester, 'analise-titulo'), '40 de 120 partidas');
    expect(
      texto(tester, 'analise-tempo'),
      'Pausada: o celular está quente. Volta sozinha quando ele esfriar.',
    );
    expect(chave('analise-parar'), findsOneWidget);
    expect(_corDe(tester, 'analise-tempo'), const Color(0xFF8A4B12));
    final barra = tester.widget<LinearProgressIndicator>(
      chave('analise-barra'),
    );
    expect((barra.value, barra.color), (40 / 120, const Color(0xFFB9862F)));
    expect(app.telaAcesa, [true, false]);

    await _voltar(tester);
    expect(
      texto(tester, 'cartao-da-analise-como'),
      'Pausada: o celular está quente',
    );
    app.medidor.calor.value = CalorDoCelular.morno;
    await esperar(tester);
    expect(
      texto(tester, 'cartao-da-analise-como'),
      'Analisando: 40 de 120 partidas',
    );
    app.motor.soltarPartidas(80);
    await esperar(tester);
    expect(app.analise.situacao, SituacaoDaAnalise.pronta);
    await fecharApp(tester, app.banco);
  });

  testWidgets('com o serviço do Android ligado: "Pode sair do app.", e a tela '
      'do aparelho apaga normalmente', (tester) async {
    final servico = ServicoDaAnaliseFalso();
    final app = await _abrir(tester, segurarDepoisDe: 40, servico: servico);
    await tocar(tester, 'cartao-da-analise');
    await tocar(tester, 'analise-comecar');
    expect(
      texto(tester, 'analise-tempo'),
      'Faltam uns 3 minutos. Pode sair do app.',
    );
    app.motor.soltarPartidas(70);
    await esperar(tester);
    expect(
      texto(tester, 'analise-tempo'),
      'Falta menos de 1 minuto. Pode sair do app.',
    );
    // "Parar" na notificação, com a tela aberta.
    servico.pararPeloAndroid();
    await esperar(tester);
    expect(texto(tester, 'analise-titulo'), 'Parado em 110 de 120 partidas');
    expect(find.textContaining('Pode sair do app.'), findsNothing);
    expect(app.telaAcesa, isEmpty);
    await fecharApp(tester, app.banco);
  });

  testWidgets('os detalhes: com nível, "de 100", no normal e poucas; as '
      'aberturas; o "?"', (tester) async {
    final app = await _abrir(tester);
    app.analise.comecar();
    await esperar(tester);
    await tocar(tester, 'cartao-da-analise');

    Future<void> abrirMedida(String nome) async {
      await _rolarAte(tester, 'medida-$nome');
      await tocar(tester, 'medida-$nome');
      expect(find.byType(TelaDaMedida), findsOneWidget);
    }

    await abrirMedida('abertura');
    expect(find.widgetWithText(AppBar, 'Abertura'), findsOneWidget);
    expect(texto(tester, 'medida-etiqueta'), 'Melhor que o normal');
    expect(
      texto(tester, 'medida-explicacao'),
      'Você está jogando como alguém de 1700 a 2100 no Lichess.',
    );
    expect(_textosDe(tester, 'cartao-do-numero').sublist(1, 7), [
      'Melhor que o normal',
      'pior', 'normal', 'melhor', //
      'Você está jogando como alguém de 1700 a 2100 no Lichess.',
      'Na régua, a parte cinza é a margem: dentro dela, a diferença pode ser '
          'sorte.',
    ]);
    // A régua na largura do cartão, menos a margem de dentro.
    expect(
      tester.getSize(chave('regua-abertura')).width,
      tester.getSize(chave('cartao-do-numero')).width - 28,
    );
    expect(_textosDe(tester, 'medida-brancas').first, 'Brancas');
    expect(_textosDe(tester, 'medida-pretas').first, 'Pretas');
    await _rolarAte(tester, 'o-que-conta');
    // A pessoa, com 17, entre os 1700 (19) e os 1900 (17,0…).
    final barras = _textosDe(tester, 'cartao-da-comparacao');
    expect(barras.first, 'ERROS EM 100 LANCES, POR RATING');
    expect(
      [for (var i = 1; i < 15; i += 2) barras[i]],
      ['1100', '1300', '1500', '1700', 'você', '1900', '2100'],
    );
    expect(
      texto(tester, 'o-que-conta'),
      'Os seus 10 primeiros lances de cada partida: 1.200 lances. Erro é o '
      'lance que tira 10 pontos ou mais da sua chance de ganhar.',
    );
    await tocar(tester, 'medida-ver-aberturas');
    expect(find.byType(TelaDasAberturas), findsOneWidget);
    await _voltar(tester);
    await _voltar(tester);

    await abrirMedida('converter');
    expect(texto(tester, 'medida-etiqueta'), 'Pior que o normal');
    expect(
      texto(tester, 'medida-explicacao'),
      'Você venceu 33 das 68 partidas em que teve uma peça a mais. Gente do '
      'seu rating vence 69 de cada 100.',
    );
    expect(chave('medida-ver-aberturas'), findsNothing);
    await _rolarAte(tester, 'comparacao-embaixo');
    expect(_textosDe(tester, 'cartao-da-comparacao'), [
      'EM 100 PARTIDAS COM VANTAGEM',
      'você', '49', 'gente do seu rating', '69', //
      'Com 68 partidas, a margem é de 12. A diferença de 20 é maior que ela.',
    ]);
    await _voltar(tester);

    await abrirMedida('meioJogo');
    expect(texto(tester, 'medida-etiqueta'), 'No normal');
    expect(
      texto(tester, 'medida-explicacao'),
      'Você errou 193 dos 1.571 lances de meio-jogo. Gente do seu rating erra '
      '13 de cada 100.',
    );
    await _rolarAte(tester, 'comparacao-embaixo');
    expect(
      texto(tester, 'comparacao-embaixo'),
      'Com 1.571 lances, a margem é de 1,2. A diferença de 0,7 pode ser sorte.',
    );
    await _voltar(tester);

    await abrirMedida('punir');
    expect(chave('medida-etiqueta'), findsNothing);
    expect(chave('regua-punir'), findsNothing);
    expect(chave('medida-margem'), findsNothing);
    expect(
      texto(tester, 'medida-explicacao'),
      'Ainda são poucas partidas para comparar.',
    );
    expect(chave('cartao-da-comparacao'), findsNothing);
    expect(chave('o-que-conta'), findsOneWidget);
    await _voltar(tester);

    await tocar(tester, 'analise-ajuda');
    expect(find.text('Como funciona a análise'), findsOneWidget);
    expect(find.textContaining('A régua', findRichText: true), findsOneWidget);
    expect(
      find.textContaining('Só em abertura e erros', findRichText: true),
      findsOneWidget,
    );
    await _rolarAteNaFolha(tester, 'analise-entendi');
    await tocar(tester, 'analise-entendi');
    expect(find.text('Como funciona a análise'), findsNothing);
    await fecharApp(tester, app.banco);
  });

  testWidgets(
    'o detalhe aberto acompanha a análise, e a tela do aparelho segue '
    'acesa nele e no "?"',
    (tester) async {
      final app = await _abrir(tester, segurarDepoisDe: 60);
      await tocar(tester, 'cartao-da-analise');
      await tocar(tester, 'analise-comecar');
      await _rolarAte(tester, 'medida-abertura');
      await tocar(tester, 'medida-abertura');
      await _rolarAte(tester, 'o-que-conta');
      final antes = texto(tester, 'o-que-conta');
      app.motor.soltarPartidas(20);
      await esperar(tester);
      expect(texto(tester, 'o-que-conta'), isNot(antes));
      await _voltar(tester);
      await tocar(tester, 'analise-ajuda');
      expect(app.telaAcesa, [true]);
      await fecharApp(tester, app.banco);
    },
  );

  testWidgets('poucas, novas e o motor que falha', (tester) async {
    final app = await _abrir(tester, partidas: _varias(18));
    await tocar(tester, 'cartao-da-analise');
    expect(texto(tester, 'analise-titulo'), 'Só 18 partidas');
    expect(
      texto(tester, 'analise-tempo'),
      'A análise começa com 20. Jogue mais e toque em atualizar, em Analisar.',
    );
    expect(find.byType(FilledButton), findsNothing);
    await fecharApp(tester, app.banco);
  });

  testWidgets('novas: quantas, quanto tempo e as frases de antes; o motor que '
      'falha e tentar de novo', (tester) async {
    final velhas = _varias(25);
    final app = await _abrir(
      tester,
      partidas: [
        ..._varias(12, prefixo: 'n', dia: 26),
        ...velhas,
      ],
      analisadas: _jaVistas(velhas, terminouEm: DateTime(2026, 12, 20)),
    );
    final relatados = <AcaoDoApp>[];
    final original = FlutterError.onError;
    FlutterError.onError = (d) =>
        d is DetalhesDoErroDoApp ? relatados.add(d.acao) : original?.call(d);
    expect(
      _textosDe(tester, 'cartao-da-analise').last,
      'Ainda são poucas partidas para comparar.',
    );
    await tocar(tester, 'cartao-da-analise');
    expect(texto(tester, 'analise-titulo'), '12 partidas novas');
    expect(texto(tester, 'analise-tempo'), 'Menos de 1 minuto');
    expect(
      texto(tester, 'analise-periodo'),
      'Suas 37 partidas\nTodas do Chess.com\n19/12 a 26/12',
    );
    expect(find.byType(FraseEmBloco), findsOneWidget);
    expect(chave('cartao-das-medidas'), findsOneWidget);

    app.motor.falhar = true;
    await tocar(tester, 'analise-novas');
    expect(texto(tester, 'analise-titulo'), 'O Stockfish não respondeu.');
    expect(
      _corDe(tester, 'analise-titulo'),
      Theme.of(tester.element(chave('analise-titulo'))).colorScheme.error,
    );
    expect(relatados, [AcaoDoApp.analisarPosicao]);
    app.motor.falhar = false;
    await tocar(tester, 'analise-tentar');
    expect(texto(tester, 'analise-periodo'), contains('analisadas hoje'));
    FlutterError.onError = original;
    await fecharApp(tester, app.banco);
  });

  testWidgets('sem a tabela: o aviso junto do estado, os números sem nível nem '
      'comparação', (tester) async {
    final original = FlutterError.onError;
    FlutterError.onError = (d) {
      if (d is! DetalhesDoErroDoApp) original?.call(d);
    };
    final app = await _abrir(tester, erroDaTabela: StateError('sem o asset'));
    await tocar(tester, 'cartao-da-analise');
    expect(
      texto(tester, 'analise-sem-tabela-titulo'),
      'Não foi possível abrir a comparação por rating.',
    );
    expect(texto(tester, 'analise-titulo'), '120 partidas');
    await tocar(tester, 'analise-comecar');
    expect(chave('analise-sem-tabela-titulo'), findsOneWidget);
    expect(find.byIcon(Icons.trending_up), findsNothing);
    expect(_textosDe(tester, 'cartao-das-medidas').take(4), [
      'SEUS NÚMEROS',
      'Fases do jogo',
      'Abertura', '17 erros em 100 lances', //
    ]);
    expect(find.text('melhor que o normal'), findsNothing);
    await _rolarAte(tester, 'medida-converter');
    await tocar(tester, 'medida-converter');
    expect(chave('medida-etiqueta'), findsNothing);
    expect(chave('regua-converter'), findsNothing);
    expect(chave('medida-margem'), findsNothing);
    expect(
      texto(tester, 'medida-explicacao'),
      'Você venceu 33 das 68 partidas em que teve uma peça a mais.',
    );
    expect(chave('cartao-da-comparacao'), findsNothing);
    // O cartão do resumo volta ao de sempre.
    await _voltar(tester);
    await _voltar(tester);
    expect(
      texto(tester, 'cartao-da-analise-como'),
      'Análise em profundidade com o Stockfish',
    );
    FlutterError.onError = original;
    await fecharApp(tester, app.banco);
  });

  testWidgets('"Apagar contas e partidas" para a análise e a apaga', (
    tester,
  ) async {
    final app = await _abrir(tester, segurarDepoisDe: 10);
    app.analise.comecar();
    await esperar(tester);
    final emVista = app.motor.partidaAberta!;
    await _voltar(tester);
    await tocar(tester, 'aba-configuracoes');
    await tester.ensureVisible(chave('apagar-partidas'));
    await tester.pumpAndSettle();
    await tocar(tester, 'apagar-partidas');
    expect(find.textContaining('a análise delas'), findsOneWidget);
    await tester.tap(find.text('Apagar'));
    await esperar(tester);
    expect(emVista.acabou, isTrue);
    expect((app.analise.total, app.analise.vistas), (0, 0));
    expect(app.motor.vezesSemUso, 1);
    await fecharApp(tester, app.banco);
  });

  testWidgets('atualizar no resumo sobe a lista', (tester) async {
    final app = await _abrir(tester);
    await tester.drag(chave('resumo-das-partidas'), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(chave('cartao-do-resultado'), findsNothing);
    app.rede.porNoChessCom([
      for (final p in partidasDaAnalise())
        if (p.site == SiteDePartidas.chessCom) p,
    ]);
    app.rede.porNoLichess(const []);
    await tocar(tester, 'atualizar-partidas');
    expect(
      tester.widget<ListView>(chave('resumo-das-partidas')).controller!.offset,
      0,
    );
    expect(chave('periodo-das-partidas'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });
}

/// Numa folha, que rola por outro caminho.
Future<void> _rolarAteNaFolha(WidgetTester tester, String nome) async {
  await tester.ensureVisible(chave(nome));
  await tester.pumpAndSettle();
}
