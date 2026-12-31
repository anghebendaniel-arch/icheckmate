import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/icheckmate_app.dart';
import 'package:icheckmate/app/licencas.dart';
import 'package:icheckmate/app/versao.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/barra_de_baixo.dart';
import 'package:icheckmate/telas/configuracoes.dart';
import 'package:icheckmate/telas/aprender_aba.dart';
import 'package:icheckmate/telas/partidas_aba.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/medidor_falso.dart';
import '../apoio/roboto.dart';

Finder _chave(String chave) => find.byKey(Key(chave));

/// O "voltar" do Android; devolve se o app tratou (false = fecharia o app).
Future<bool> _voltar(WidgetTester tester) async {
  final tratou = await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
  return tratou;
}

String _titulo(WidgetTester tester) {
  final barras = find.byType(AppBar).hitTestable();
  final textos = find.descendant(of: barras.first, matching: find.byType(Text));
  return tester.widget<Text>(textos.first).data!;
}

void main() {
  testWidgets('o app abre em Aprender; as 5 abas, com o "voltar" (R14e)', (
    tester,
  ) async {
    // Sem escolher a aba: a de fábrica, que o main.dart não troca.
    expect(
      File('lib/main.dart').readAsStringSync(),
      isNot(contains('abaInicial')),
    );
    final banco = await abrirAppDeTeste(
      tester,
      abaInicial: ICheckmateApp.abaDeFabrica,
    );
    expect(_titulo(tester), 'Aprenda aberturas');
    expect(find.text('O que você quer aprender?'), findsOneWidget);
    // Aprender antes de Treinar (R14c).
    final rotulos = ['Aprender', 'Treinar', 'Analisar', 'Tabuleiro', 'Ajustar'];
    final aEsquerda = [
      for (final r in rotulos) tester.getCenter(find.text(r)).dx,
    ];
    expect(aEsquerda, [...aEsquerda]..sort());

    expect(find.byType(AbaDaAnalise, skipOffstage: false), findsNothing);
    for (final (aba, titulo) in [
      ('meus-treinos', 'Treine seus repertórios'),
      ('analise', 'Analise suas partidas'),
      ('tabuleiro-livre', 'Tabuleiro livre'),
      ('configuracoes', 'Ajustar'),
    ]) {
      await tester.tap(_chave('aba-$aba'));
      await tester.pumpAndSettle();
      expect(_titulo(tester), titulo);
      expect(find.byType(BackButton).hitTestable(), findsNothing);
      expect(await _voltar(tester), isTrue);
      expect(_titulo(tester), 'Aprenda aberturas');
    }

    // Em Aprender, o "voltar" não é tratado: o Android fecha o app.
    expect(await _voltar(tester), isFalse);
    await fecharApp(tester, banco);
  });

  testWidgets(
    'o sinal com 320 de largura e a letra a 2,0: não cobre o ícone do '
    'botão vizinho, e a barra não muda (TEC-10)',
    (tester) async {
      await carregarRoboto(tester);
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final brilho in Brightness.values) {
        Future<double> com(int? porcento) async {
          await tester.pumpWidget(
            MaterialApp(
              locale: const Locale('pt'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: ThemeData(brightness: brilho, fontFamily: robotoDosTestes),
              home: MediaQuery.withClampedTextScaling(
                minScaleFactor: 2,
                child: Scaffold(
                  bottomNavigationBar: BarraDeBaixo(
                    aba: AbaDoApp.analise,
                    aoEscolher: (_) {},
                    porcentoDaAnalise: porcento,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          return tester.getSize(find.byType(NavigationBar)).height;
        }

        final altura = await com(null);
        expect(_chave('sinal-da-analise'), findsNothing);
        for (final porcento in [0, 33, 99]) {
          expect(await com(porcento), altura);
          final sinal = tester.getRect(_chave('sinal-da-analise'));
          final icone = tester.getRect(find.byIcon(Icons.query_stats).first);
          expect(sinal.left, greaterThanOrEqualTo(icone.center.dx));
          expect(sinal.top, lessThan(icone.center.dy));
          for (final vizinho in [
            Icons.grid_on_outlined,
            Icons.menu_book_outlined,
          ]) {
            expect(
              sinal.overlaps(tester.getRect(find.byIcon(vizinho).first)),
              isFalse,
            );
          }
          final cores = Theme.of(tester.element(find.byType(NavigationBar)))
              .colorScheme;
          final etiqueta = tester.widget<Badge>(find.byType(Badge).first);
          expect(
            (etiqueta.backgroundColor, etiqueta.textColor),
            (cores.primary, cores.onPrimary),
          );
        }
      }
    },
  );

  testWidgets('o medidor sabe a aba aberta (TEC-10)', (tester) async {
    final medidor = MedidorFalso();
    final banco = await abrirAppDeTeste(tester, medidor: medidor);
    expect(medidor.aba, 'meusTreinos');
    await tester.tap(_chave('aba-tabuleiro-livre'));
    await tester.pumpAndSettle();
    expect(medidor.aba, 'tabuleiroLivre');
    await _voltar(tester);
    expect(medidor.aba, 'meusTreinos');
    await fecharApp(tester, banco);
  });

  testWidgets('com outra aba inicial, Aprender só é montada na 1ª escolha, e o '
      '"voltar" leva à inicial', (tester) async {
    final banco = await abrirAppDeTeste(tester);
    expect(_titulo(tester), 'Treine seus repertórios');
    expect(find.byType(AbaDeAprender, skipOffstage: false), findsNothing);
    await tester.tap(_chave('aba-aprender'));
    await tester.pumpAndSettle();
    expect(_titulo(tester), 'Aprenda aberturas');
    expect(await _voltar(tester), isTrue);
    expect(_titulo(tester), 'Treine seus repertórios');
    expect(await _voltar(tester), isFalse);
    await fecharApp(tester, banco);
  });

  testWidgets('o Tabuleiro livre guarda a linha ao trocar de aba', (
    tester,
  ) async {
    final banco = await abrirAppDeTeste(tester);
    await tester.tap(_chave('aba-tabuleiro-livre'));
    await tester.pumpAndSettle();
    final r = tester.getRect(_chave('tabuleiro'));
    final lado = r.width / 8;
    // e2 → e4, brancas embaixo.
    await tester.tapAt(Offset(r.left + 4.5 * lado, r.top + 6.5 * lado));
    await tester.pumpAndSettle();
    await tester.tapAt(Offset(r.left + 4.5 * lado, r.top + 4.5 * lado));
    await tester.pumpAndSettle();
    String nome() => [
      for (final e
          in find
              .descendant(
                of: _chave('estudo-nome-1'),
                matching: find.byType(Text),
              )
              .evaluate())
        (e.widget as Text).data ?? '',
    ].join(' ');
    expect(nome(), "B00 King's Pawn Game");
    expect(find.byKey(const Key('ficha-0')), findsOneWidget);

    await tester.tap(_chave('aba-meus-treinos'));
    await tester.pumpAndSettle();
    await tester.tap(_chave('aba-tabuleiro-livre'));
    await tester.pumpAndSettle();
    expect(nome(), "B00 King's Pawn Game");
    expect(find.byKey(const Key('ficha-0')), findsOneWidget);
    await fecharApp(tester, banco);
  });

  testWidgets('Configurações: Versão e Licenças com GPL-3, a base do '
      'Lichess, as peças do ícone e os repertórios prontos', (tester) async {
    registrarLicencas();
    final banco = await abrirAppDeTeste(
      tester,
      lerVersao: () async => const VersaoDoApp(versao: '1.0.0', build: '1'),
    );
    await tester.tap(_chave('aba-configuracoes'));
    await tester.pumpAndSettle();
    // A seção "Stockfish" vem antes: "Sobre" fica embaixo da tela.
    await tester.scrollUntilVisible(
      _chave('versao'),
      200,
      scrollable: find.descendant(
        of: find.byType(TelaConfiguracoes),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sobre'), findsOneWidget);
    expect(
      find.text('Código aberto (GPL-3) e licenças de terceiros'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: _chave('versao'),
        matching: find.text('1.0.0 (build 1)'),
      ),
      findsOneWidget,
    );

    await tester.tap(_chave('licencas'));
    await tester.pumpAndSettle();
    expect(find.text('iCheckmate'), findsWidgets);
    expect(
      find.text(
        'Código aberto sob a licença GPL-3. Código-fonte: '
        'github.com/anghebendaniel-arch/icheckmate',
      ),
      findsOneWidget,
    );
    // A lista de pacotes é lida em segundo plano.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      if (find
          .textContaining('Base de aberturas do Lichess')
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }
    expect(find.textContaining('Base de aberturas do Lichess'), findsWidgets);
    // As peças do ícone antigo saíram (POL-02b).
    expect(find.textContaining('Peças do ícone'), findsNothing);
    // Os textos dos repertórios prontos (R05, CC BY-SA 4.0).
    const prontos = 'Repertórios prontos (OpenRep, commit 10aa162)';
    await tester.scrollUntilVisible(
      find.text(prontos),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text(prontos));
    await tester.pumpAndSettle();
    for (final paragrafo in [
      'Oito cursos vêm do OpenRep, de mje07: github.com/mje07/openrep',
      'Licença: Creative Commons Atribuição-CompartilhaIgual 4.0 Internacional '
          '(CC BY-SA 4.0). https://creativecommons.org/licenses/by-sa/4.0/',
      'O que mudou: textos traduzidos para o português do Brasil, com ajustes; '
          'planos acrescentados; linhas juntadas num repertório só; sem setas, '
          'testes e vídeos.',
      'A tradução, os planos e os cursos French Defense e Sicilian Najdorf, do '
          'iCheckmate, têm a mesma licença.',
      'O OpenRep não participa do iCheckmate nem o recomenda.',
    ]) {
      expect(find.text(paragrafo), findsOneWidget);
    }
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    // O ícone das notificações (C02b3, Apache 2.0).
    await tester.scrollUntilVisible(
      find.textContaining('Ícone das notificações (insights'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    // As peças das medalhas (R12b, GPL).
    await tester.scrollUntilVisible(
      find.textContaining('Peças das medalhas (jogo cburnett'),
      200,
      scrollable: find.byType(Scrollable).last,
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    // A seção "Stockfish" vem antes: "Sobre" fica embaixo da tela.
    await tester.scrollUntilVisible(
      _chave('versao'),
      200,
      scrollable: find.descendant(
        of: find.byType(TelaConfiguracoes),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sobre'), findsOneWidget);
    await fecharApp(tester, banco);
  });
}
