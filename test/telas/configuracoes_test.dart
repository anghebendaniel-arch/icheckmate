// Configurações, seções "Aparência", com o tema (TEC-07), e "Sobre": a política de privacidade (POL-04), com o
// navegador trocado. Licenças e Versão: tela_principal_test.dart.
import 'dart:async';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/pagina_no_navegador.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/erro_de_pagina.dart';
import 'package:icheckmate/dominio/tema_do_app.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/configuracoes.dart';
import 'package:icheckmate/telas/configuracoes_aparencia.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/roboto.dart';

const _aviso = 'Não foi possível abrir a página.';

Finder _chave(String chave) => find.byKey(Key(chave));

/// O app em Configurações, rolado até o fim: "Sobre" fica embaixo da tela.
Future<BancoDoApp> _abrirSobre(
  WidgetTester tester,
  AbrirPagina abrirPagina, {
  RegistroDeErros? registro,
}) async {
  final banco = await abrirAppDeTeste(
    tester,
    abrirPagina: abrirPagina,
    registro: registro,
  );
  await tester.tap(_chave('aba-configuracoes'));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    _chave('versao'),
    200,
    scrollable: find.descendant(
      of: find.byType(TelaConfiguracoes),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.pumpAndSettle();
  return banco;
}

/// Um registro que recebe os erros relatados até o [desligar].
({RegistroDeErros registro, VoidCallback desligar}) _capturar() {
  final registro = RegistroDeErros.emMemoria();
  final doTeste = FlutterError.onError;
  FlutterError.onError = (_) {};
  final devolver = instalarCapturadorDeErros(registro);
  return (
    registro: registro,
    desligar: () {
      devolver();
      FlutterError.onError = doTeste;
    },
  );
}

/// O tema com que [chave] está pintada.
Brightness _brilho(WidgetTester tester, String chave) =>
    Theme.of(tester.element(_chave(chave))).brightness;

void main() {
  testWidgets('Aparência (TEC-07): a 1ª seção; claro de fábrica, também com o '
      'celular no escuro; a troca vale na hora e fica guardada', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final preferencias = Preferencias.emMemoria();
    final banco = await abrirAppDeTeste(tester, preferencias: preferencias);
    expect(_brilho(tester, 'aba-configuracoes'), Brightness.light);
    await tester.tap(_chave('aba-configuracoes'));
    await tester.pumpAndSettle();
    expect(find.text('De fábrica, claro.'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Aparência')).dy,
      lessThan(tester.getTopLeft(find.text('Stockfish')).dy),
    );

    Future<void> escolher(String nome) async {
      await tester.tap(find.text(nome));
      await tester.pumpAndSettle();
    }

    await escolher('Escuro');
    expect(_brilho(tester, 'tema'), Brightness.dark);
    expect(preferencias.tema, TemaDoApp.escuro);
    await escolher('Claro');
    expect(_brilho(tester, 'tema'), Brightness.light);
    await escolher('Igual ao celular');
    expect(preferencias.tema, TemaDoApp.sistema);
    expect(_brilho(tester, 'tema'), Brightness.dark);
    // Acompanha o celular com o app aberto.
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(_brilho(tester, 'tema'), Brightness.light);
    await fecharApp(tester, banco);
  });

  testWidgets('Aparência em 320 × 640 com a letra em 1,3: nada estoura', (
    tester,
  ) async {
    await carregarRoboto(tester);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: robotoDosTestes),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: Scaffold(
          body: ListView(
            children: [
              ConfiguracoesDaAparencia(preferencias: Preferencias.emMemoria()),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final nome in ['Claro', 'Escuro', 'Igual ao celular']) {
      // Com o ✓ ao lado.
      await tester.tap(find.text(nome));
      await tester.pumpAndSettle();
      final r = tester.renderObject<RenderParagraph>(find.text(nome));
      expect(r.didExceedMaxLines, isFalse, reason: '"$nome" cortado');
      expect(
        r.getMinIntrinsicWidth(double.infinity),
        lessThanOrEqualTo(r.size.width),
        reason: '"$nome" com uma palavra partida',
      );
    }
  });

  testWidgets('Sobre: Política de privacidade, Licenças e Versão, nesta ordem; '
      'tocar pede o endereço da política', (tester) async {
    final pedidos = <Uri>[];
    final banco = await _abrirSobre(tester, (uri) async => pedidos.add(uri));
    final alturas = [
      find.text('Sobre'),
      _chave('politica'),
      _chave('licencas'),
      _chave('versao'),
    ].map((alvo) => tester.getTopLeft(alvo).dy).toList();
    expect(alturas, [...alturas]..sort());
    for (final parte in [
      find.text('Política de privacidade'),
      find.text('O que fica no aparelho e o que sai dele'),
      find.byIcon(Icons.privacy_tip_outlined),
      find.byIcon(Icons.open_in_new),
    ]) {
      expect(
        find.descendant(of: _chave('politica'), matching: parte),
        findsOneWidget,
      );
    }

    await tester.tap(_chave('politica'));
    await tester.pumpAndSettle();
    expect(pedidos, [enderecoDaPolitica]);
    expect(find.text(_aviso), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('dois toques seguidos: um pedido; depois da resposta, vale de '
      'novo', (tester) async {
    var pedidos = 0;
    final resposta = Completer<void>();
    final banco = await _abrirSobre(tester, (_) {
      pedidos++;
      return resposta.future;
    });
    await tester.tap(_chave('politica'));
    await tester.tap(_chave('politica'));
    await tester.pumpAndSettle();
    expect(pedidos, 1);
    resposta.complete();
    await tester.pumpAndSettle();
    await tester.tap(_chave('politica'));
    await tester.pumpAndSettle();
    expect(pedidos, 2);
    await fecharApp(tester, banco);
  });

  testWidgets('não abriu: aviso, erro em Outros, e dá para tentar de novo', (
    tester,
  ) async {
    final captura = _capturar();
    try {
      var pedidos = 0;
      final banco = await _abrirSobre(tester, (_) async {
        pedidos++;
        throw const ErroDePagina('sem_navegador');
      }, registro: captura.registro);
      await tester.tap(_chave('politica'));
      await tester.pumpAndSettle();
      expect(find.text(_aviso), findsOneWidget);
      final erro = captura.registro.erros[AreaDoDiagnostico.outros]!;
      expect(erro.acao, AcaoDoApp.abrirPolitica);
      expect(erro.mensagem, 'sem_navegador');

      // Com o aviso na tela: o novo entra no lugar dele.
      await tester.tap(_chave('politica'));
      await tester.pumpAndSettle();
      expect(pedidos, 2);
      expect(find.text(_aviso), findsOneWidget);
      await fecharApp(tester, banco);
    } finally {
      captura.desligar();
    }
  });

  testWidgets('a tela saiu antes da falha: sem aviso, e o erro ainda vai ao '
      'Diagnóstico', (tester) async {
    final captura = _capturar();
    try {
      final resposta = Completer<void>();
      final banco = await _abrirSobre(
        tester,
        (_) => resposta.future,
        registro: captura.registro,
      );
      await tester.tap(_chave('politica'));
      await tester.pump();
      await fecharApp(tester, banco);
      resposta.completeError(const ErroDePagina('nao_abriu'));
      await tester.pump();
      await tester.pump();
      final erro = captura.registro.erros[AreaDoDiagnostico.outros]!;
      expect(erro.acao, AcaoDoApp.abrirPolitica);
      expect(erro.mensagem, 'nao_abriu');
    } finally {
      captura.desligar();
    }
  });
}
