// Diagnóstico (TEC-03): o fluxo pela tela (Configurações → Diagnóstico, sem
// erro, com erro, copiar e limpar) e o texto copiado.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/medidor.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/versao.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/configuracoes.dart';
import 'package:icheckmate/telas/diagnostico.dart';
import 'package:icheckmate/telas/diagnostico_textos.dart';
import 'package:icheckmate/telas/diagnostico_uso.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/medidor_falso.dart';
import '../apoio/motor_falso.dart';
import '../apoio/roboto.dart';

Finder _chave(String chave) => find.byKey(Key(chave));

final _agora = DateTime(2026, 12, 22, 14, 5);

/// 9 + 2 + 1 min.
UsoDoDia _diaDeUso() => UsoDoDia(_agora)
    .somar(UsoDoMotor.tabuleiro, const Duration(seconds: 4), _agora)
    .somar(UsoDoMotor.analise, const Duration(minutes: 8, seconds: 1), _agora)
    .somar(UsoDoMotor.aprender, const Duration(minutes: 2), _agora);

TrabalhoSemMotivo _vez({
  String? aba,
  StockfishNoTrabalho stockfish = StockfishNoTrabalho.parado,
}) => TrabalhoSemMotivo(
  quando: _agora,
  porcento: 92,
  aba: aba,
  stockfish: stockfish,
);

RegistroDeErros _registro() => RegistroDeErros.emMemoria(agora: () => _agora);

Future<void> _abrirConfiguracoes(WidgetTester tester) async {
  await tester.tap(_chave('aba-configuracoes'));
  await tester.pumpAndSettle();
}

/// Numa tela alta, onde a lista inteira aparece: ela só monta o que se vê.
Future<void> _abrirDiagnostico(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 3800);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  await _abrirConfiguracoes(tester);
  await tester.scrollUntilVisible(
    _chave('diagnostico'),
    200,
    scrollable: find.descendant(
      of: find.byType(TelaConfiguracoes),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(_chave('diagnostico'));
  await tester.pumpAndSettle();
}

/// O registro avisa depois do quadro; a tela se refaz no seguinte.
Future<void> _esperarAviso(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

Future<void> _tocarNoBotao(WidgetTester tester, String chave) async {
  await tester.scrollUntilVisible(
    _chave(chave),
    200,
    scrollable: find.descendant(
      of: find.byType(TelaDiagnostico),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(_chave(chave));
  await tester.pump();
}

String _subtitulo(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(of: _chave('diagnostico'), matching: find.byType(Text)),
    )
    .last
    .data!;

void main() {
  testWidgets('Configurações: seção Ajuda acima de Sobre, e o subtítulo muda '
      'sozinho com 0, 1 e 2 erros', (tester) async {
    // As seções de cima ocupam a tela padrão dos testes.
    tester.view.physicalSize = const Size(2400, 3600);
    addTearDown(tester.view.reset);
    final registro = _registro();
    final banco = await abrirAppDeTeste(tester, registro: registro);
    await _abrirConfiguracoes(tester);

    expect(
      tester.getTopLeft(find.text('Ajuda')).dy,
      lessThan(tester.getTopLeft(find.text('Sobre')).dy),
    );
    expect(_subtitulo(tester), 'Nenhum erro registrado');

    registro.registrar(AcaoDoApp.gravarRepertorio, StateError('a'));
    await _esperarAviso(tester);
    expect(_subtitulo(tester), '1 erro registrado');

    registro
      ..registrar(AcaoDoApp.gravarLance, StateError('b'))
      ..registrar(AcaoDoApp.carregarAberturas, StateError('c'));
    await _esperarAviso(tester);
    expect(_subtitulo(tester), '2 erros registrados');
    await fecharApp(tester, banco);
  });

  testWidgets('CT-033: sem erros, as 6 áreas em ordem, versões e Limpar '
      'apagado', (tester) async {
    final banco = await abrirAppDeTeste(tester, registro: _registro());
    await _abrirDiagnostico(tester);

    expect(find.widgetWithText(AppBar, 'Diagnóstico'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Nenhum erro registrado'), findsNWidgets(6));
    final topos = [
      for (final area in AreaDoDiagnostico.values)
        tester.getTopLeft(_chave('area-${area.name}')).dy,
    ];
    expect(topos, [...topos]..sort());
    expect(find.text('1.0.0 (build 1)'), findsOneWidget);
    expect(find.text('Versão 4'), findsOneWidget);
    expect(
      tester.widget<OutlinedButton>(_chave('limpar-diagnostico')).enabled,
      isFalse,
    );
    await fecharApp(tester, banco);
  });

  testWidgets('com erro: cartão com data, ação e mensagem; chega com a tela '
      'aberta; Limpar volta ao "Nenhum erro" e os repertórios ficam '
      '(CT-036)', (tester) async {
    final registro = _registro();
    final banco = await abrirAppDeTeste(tester, registro: registro);
    await tester.runAsync(
      () => RepositorioDeRepertorios(banco)
          .criar(nome: 'Caro-Kann', descricao: '', cor: CorDoRepertorio.pretas),
    );
    await _abrirDiagnostico(tester);

    registro.registrar(
      AcaoDoApp.gravarRepertorio,
      ArgumentError.value('Caro-Kann', 'nome', 'vazio ou maior que o limite'),
    );
    await _esperarAviso(tester);
    final cartao = _chave('area-repertorios');
    for (final texto in [
      'Repertórios',
      '22/12/2026 às 14:05',
      'Ao gravar um repertório',
      'ArgumentError(nome): vazio ou maior que o limite',
    ]) {
      expect(
        find.descendant(of: cartao, matching: find.text(texto)),
        findsOneWidget,
      );
    }
    expect(find.textContaining('Caro-Kann'), findsNothing);
    expect(find.text('Nenhum erro registrado'), findsNWidgets(5));

    await _tocarNoBotao(tester, 'limpar-diagnostico');
    await _esperarAviso(tester);
    expect(find.text('Nenhum erro registrado'), findsNWidgets(6));
    expect(registro.erros, isEmpty);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(_chave('aba-meus-treinos'));
    await tester.pumpAndSettle();
    expect(find.text('Caro-Kann'), findsOneWidget);
    await fecharApp(tester, banco);
  });

  testWidgets('Copiar tudo: texto com as versões e as 6 áreas, e o aviso '
      '"Copiado."', (tester) async {
    String? copiado;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (chamada) async {
        if (chamada.method == 'Clipboard.setData') {
          copiado = (chamada.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final registro = _registro()
      ..registrar(AcaoDoApp.copiarBanco, StateError('sem espaço'));
    final banco = await abrirAppDeTeste(tester, registro: registro);
    await _abrirDiagnostico(tester);

    await _tocarNoBotao(tester, 'copiar-tudo');

    expect(find.text('Copiado.'), findsOneWidget);
    expect(copiado, contains('Versão do app: 1.0.0 (build 1)'));
    expect(copiado, contains('Banco de dados: versão 4'));
    expect(copiado, contains('StateError: sem espaço'));
    await fecharApp(tester, banco);
  });

  test('texto copiado: as 6 áreas em ordem, com e sem erro; versão não '
      'lida', () {
    final textos = lookupAppLocalizations(const Locale('pt'));
    final texto = textoDoDiagnostico(
      textos,
      versao: null,
      versaoDoBanco: 4,
      uso: linhasDoUso(textos, medidor: MedidorFalso(), motor: motorFechado),
      erros: {
        AreaDoDiagnostico.aberturas: ErroRegistrado(
          quando: _agora,
          acao: AcaoDoApp.carregarAberturas,
          mensagem: 'FormatException: linha inválida',
        ),
      },
    );
    expect(texto, '''
iCheckmate · Diagnóstico
Versão do app: não lida
Banco de dados: versão 4

Uso do processador
Stockfish agora: Parado
Stockfish hoje: Não trabalhou hoje
App inteiro agora: 2% de um núcleo
Calor do celular: Normal
Trabalho sem motivo: Nenhuma vez

Repertórios
Nenhum erro registrado

Cópia antes de atualizar
Nenhum erro registrado

Aberturas
22/12/2026 às 14:05
Ao carregar a base de aberturas
FormatException: linha inválida

Stockfish
Nenhum erro registrado

Partidas
Nenhum erro registrado

Outros
Nenhum erro registrado''');

    final comVersao = textoDoDiagnostico(
      textos,
      versao: const VersaoDoApp(versao: '1.0.0', build: '1'),
      versaoDoBanco: 4,
      uso: const [],
      erros: const {},
    );
    expect(comVersao, contains('Versão do app: 1.0.0 (build 1)'));
  });

  group('uso do processador (TEC-10)', () {
    final textos = lookupAppLocalizations(const Locale('pt'));

    test('Stockfish agora: cada estado, e o nome de cada uso', () {
      String com(ProcessoAgora processo, [UsoDoMotor? uso]) =>
          stockfishAgora(textos, (processo: processo, uso: uso));
      expect(com(ProcessoAgora.fechado), 'Parado');
      expect(com(ProcessoAgora.aberto), 'Parado, fecha em até 1 minuto');
      expect(
        com(ProcessoAgora.naoFechou),
        'Não fechou. Feche o app e abra de novo.',
      );
      expect(
        [for (final u in UsoDoMotor.values) com(ProcessoAgora.aberto, u)],
        [
          for (final nome in [
            'Análise',
            'Conferir',
            'Aprender',
            'Montar',
            'Treinar',
            'Estudo',
            'Tabuleiro',
          ])
            'Trabalhando: $nome',
        ],
      );
    });

    test('Stockfish hoje: do maior para o menor, e o total é a soma do que '
        'aparece', () {
      expect(stockfishHoje(textos, UsoDoDia(_agora)), 'Não trabalhou hoje');
      expect(
        stockfishHoje(textos, _diaDeUso()),
        '12 min · Análise 9, Aprender 2, Tabuleiro 1',
      );
    });

    test('App inteiro agora e o calor', () {
      String app(double? porcento, {bool falhou = false}) =>
          appAgora(textos, (porcento: porcento, falhou: falhou));
      expect(app(null), 'Medindo…');
      expect(app(null, falhou: true), 'Não deu para medir');
      expect(app(0.99), 'Menos de 1% de um núcleo');
      expect(app(1), '1% de um núcleo');
      expect(app(2.4), '2% de um núcleo');
      expect(app(201.6), '202% de um núcleo');
      expect(
        [for (final c in CalorDoCelular.values) calorDoCelular(textos, c)],
        unorderedEquals([
          'Normal',
          'Morno',
          'Quente',
          'Este Android não informa',
        ]),
      );
    });

    test('trabalho sem motivo: a aba pelo nome da barra, ou fora da tela; as 3 '
        'frases do Stockfish', () {
      String com(String? aba, StockfishNoTrabalho stockfish) =>
          trabalhoSemMotivo(textos, _vez(aba: aba, stockfish: stockfish));
      expect(
        com('aprender', StockfishNoTrabalho.parado),
        'O app usou 92% de um núcleo por 2 minutos sem ninguém pedir, com a aba '
        'Aprender aberta. O Stockfish estava parado.',
      );
      expect(
        com(null, StockfishNoTrabalho.fechadoAgora),
        'O app usou 92% de um núcleo por 2 minutos sem ninguém pedir, com o app '
        'fora da tela. O Stockfish estava parado, mas aberto, e foi fechado.',
      );
      expect(
        com('configuracoes', StockfishNoTrabalho.naoFechou),
        endsWith(
          'com a aba Ajustar aberta. O Stockfish não fechou quando devia.',
        ),
      );
      expect(
        com('de_outra_versao', StockfishNoTrabalho.parado),
        contains('a aba de_outra_versao aberta'),
      );
    });

    testWidgets('na tela: no alto, muda sozinha; só mede com ela à vista', (
      tester,
    ) async {
      final medidor = MedidorFalso();
      final motor = MotorFalso();
      final banco = await abrirAppDeTeste(
        tester,
        registro: _registro(),
        medidor: medidor,
        motor: motor,
      );
      expect(medidor.olhando, isFalse);
      await _abrirDiagnostico(tester);
      expect(medidor.olhando, isTrue);
      expect(
        tester.getTopLeft(find.text('Uso do processador')).dy,
        lessThan(tester.getTopLeft(find.text('Último erro de cada área')).dy),
      );
      String linha(String qual) => tester
          .widgetList<Text>(
            find.descendant(
              of: _chave('uso-$qual'),
              matching: find.byType(Text),
            ),
          )
          .map((t) => t.data)
          .join(': ');
      expect(
        [
          for (final qual in [
            'stockfish-agora',
            'stockfish-hoje',
            'app-agora',
            'calor',
            'sem-motivo',
          ])
            linha(qual),
        ],
        [
          'Stockfish agora: Parado',
          'Stockfish hoje: Não trabalhou hoje',
          'App inteiro agora: 2% de um núcleo',
          'Calor do celular: Normal',
          'Trabalho sem motivo: Nenhuma vez',
        ],
      );
      motor.estado.value = (processo: ProcessoAgora.naoFechou, uso: null);
      medidor
        ..hoje.value = _diaDeUso()
        ..agora.value = (porcento: 0.2, falhou: false)
        ..calor.value = CalorDoCelular.quente;
      await tester.pump();
      expect(
        linha('stockfish-hoje'),
        endsWith(
          '12 min · Análise 9, Aprender 2, '
          'Tabuleiro 1',
        ),
      );
      expect(linha('app-agora'), endsWith('Menos de 1% de um núcleo'));
      expect(linha('calor'), endsWith('Quente'));
      final preso = find.text('Não fechou. Feche o app e abra de novo.');
      expect(
        tester.widget<Text>(preso).style!.color,
        Theme.of(tester.element(preso)).colorScheme.error,
      );

      for (final (estado, olhando) in [
        (AppLifecycleState.inactive, true),
        (AppLifecycleState.hidden, false),
        (AppLifecycleState.inactive, true),
        (AppLifecycleState.resumed, true),
      ]) {
        tester.binding.handleAppLifecycleStateChanged(estado);
        expect(medidor.olhando, olhando, reason: estado.name);
      }
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(medidor.olhando, isFalse);
      await fecharApp(tester, banco);
    });

    testWidgets('trabalho sem motivo: conta em Configurações, "Copiar tudo" '
        'leva e "Limpar" tira, sem apagar o Stockfish de hoje', (tester) async {
      String? copiado;
      final mensageiro = tester.binding.defaultBinaryMessenger;
      mensageiro.setMockMethodCallHandler(SystemChannels.platform, (c) async {
        if (c.method == 'Clipboard.setData') {
          copiado = (c.arguments as Map)['text'] as String;
        }
        return null;
      });
      addTearDown(
        () =>
            mensageiro.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final medidor = MedidorFalso()
        ..hoje.value = _diaDeUso()
        ..semMotivo.value = _vez(aba: 'aprender');
      final registro = _registro()
        ..registrar(AcaoDoApp.gravarLance, StateError('b'));
      final banco = await abrirAppDeTeste(
        tester,
        registro: registro,
        medidor: medidor,
      );
      await _abrirDiagnostico(tester);
      final cartao = _chave('uso-sem-motivo');
      for (final texto in [
        'Trabalho sem motivo',
        '22/12/2026 às 14:05',
        trabalhoSemMotivo(textos, _vez(aba: 'aprender')),
      ]) {
        expect(
          find.descendant(of: cartao, matching: find.text(texto)),
          findsOneWidget,
        );
      }
      await _tocarNoBotao(tester, 'copiar-tudo');
      expect(
        copiado,
        contains('''
Banco de dados: versão 4

Uso do processador
Stockfish agora: Parado
Stockfish hoje: 12 min · Análise 9, Aprender 2, Tabuleiro 1
App inteiro agora: 2% de um núcleo
Calor do celular: Normal
Trabalho sem motivo: 22/12/2026 às 14:05. O app usou 92% de um núcleo por 2 minutos sem ninguém pedir, com a aba Aprender aberta. O Stockfish estava parado.

Repertórios
'''),
      );
      // O "Copiado." some de cima dos botões.
      await tester.pump(const Duration(seconds: 5));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(_subtitulo(tester), '2 erros registrados');
      registro.limpar();
      await _esperarAviso(tester);
      expect(_subtitulo(tester), '1 erro registrado');

      await tester.tap(_chave('diagnostico'));
      await tester.pumpAndSettle();
      await _tocarNoBotao(tester, 'limpar-diagnostico');
      expect(medidor.semMotivo.value, isNull);
      await tester.pumpAndSettle();
      expect(find.text('Nenhuma vez'), findsOneWidget);
      expect(find.textContaining('12 min'), findsOneWidget);
      expect(
        tester.widget<OutlinedButton>(_chave('limpar-diagnostico')).enabled,
        isFalse,
      );
      await fecharApp(tester, banco);
    });

    testWidgets('320 de largura e a letra a 2,0: nada corta', (tester) async {
      await carregarRoboto(tester);
      tester.view
        ..physicalSize = const Size(320, 6000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final medidor = MedidorFalso()
        ..hoje.value = UsoDoMotor.values.fold(
          UsoDoDia(_agora),
          (dia, uso) => dia.somar(uso, const Duration(minutes: 40), _agora),
        )
        ..semMotivo.value = _vez(stockfish: StockfishNoTrabalho.fechadoAgora);
      final motor = MotorFalso()
        ..estado.value = (processo: ProcessoAgora.naoFechou, uso: null);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(fontFamily: robotoDosTestes),
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: 2,
            child: TelaDiagnostico(
              registro: _registro(),
              medidor: medidor,
              motor: motor,
              versao: null,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      for (final t in tester.renderObjectList<RenderParagraph>(
        find.descendant(
          of: find.byType(ListView),
          matching: find.byType(RichText),
        ),
      )) {
        expect(t.didExceedMaxLines, isFalse);
        final onde = t.localToGlobal(Offset.zero) & t.size;
        expect(onde.left, greaterThanOrEqualTo(0));
        expect(onde.right, lessThanOrEqualTo(320));
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });

  test('toda ação tem nome na tela', () {
    final textos = lookupAppLocalizations(const Locale('pt'));
    final nomes = {for (final a in AcaoDoApp.values) nomeDaAcao(textos, a)};
    expect(nomes, hasLength(AcaoDoApp.values.length));
    expect(nomeDaAcao(textos, AcaoDoApp.usoDoApp), 'Durante o uso do app');
  });
}
