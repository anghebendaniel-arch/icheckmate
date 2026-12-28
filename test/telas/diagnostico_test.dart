// Diagnóstico (TEC-03): o fluxo pela tela (Configurações → Diagnóstico, sem
// erro, com erro, copiar e limpar) e o texto copiado.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/versao.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/configuracoes.dart';
import 'package:icheckmate/telas/diagnostico.dart';
import 'package:icheckmate/telas/diagnostico_textos.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';

Finder _chave(String chave) => find.byKey(Key(chave));

final _agora = DateTime(2026, 12, 22, 14, 5);

RegistroDeErros _registro() => RegistroDeErros.emMemoria(agora: () => _agora);

Future<void> _abrirConfiguracoes(WidgetTester tester) async {
  await tester.tap(_chave('aba-configuracoes'));
  await tester.pumpAndSettle();
}

/// Numa tela alta: a lista só monta as áreas que aparecem.
Future<void> _abrirDiagnostico(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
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
      erros: const {},
    );
    expect(comVersao, contains('Versão do app: 1.0.0 (build 1)'));
  });

  test('toda ação tem nome na tela', () {
    final textos = lookupAppLocalizations(const Locale('pt'));
    final nomes = {for (final a in AcaoDoApp.values) nomeDaAcao(textos, a)};
    expect(nomes, hasLength(AcaoDoApp.values.length));
    expect(nomeDaAcao(textos, AcaoDoApp.usoDoApp), 'Durante o uso do app');
  });
}
