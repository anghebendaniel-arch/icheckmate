// O toque numa notificação da análise completa (C02b3), no app inteiro: de onde
// a pessoa estiver, a análise entra por cima, e "voltar" leva aonde ela estava.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/telas/analise_detalhe.dart';
import 'package:icheckmate/telas/analise_tela.dart';
import 'package:icheckmate/telas/partidas_contas.dart';
import 'package:icheckmate/telas/partidas_resumo.dart';
import 'package:icheckmate/telas/tela_bloqueada.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/analise_de_teste.dart';
import '../apoio/app_de_teste.dart';
import '../apoio/partidas_no_app.dart';
import '../apoio/partidas_online_de_teste.dart';
import '../apoio/servico_da_analise_falso.dart';
import '../apoio/treino_no_app.dart';

Future<(AppComPartidas, ServicoDaAnaliseFalso)> _abrir(
  WidgetTester tester, {
  bool comPartidas = true,
  bool tocada = false,
}) async {
  final servico = ServicoDaAnaliseFalso();
  if (tocada) servico.tocar(avisando: false);
  final app = await AppComPartidas.abrir(
    tester,
    guardadas: comPartidas ? guardadasDosDois(partidasDaAnalise()) : const {},
    servico: servico,
  );
  return (app, servico);
}

Future<void> _tocarNaNotificacao(
  WidgetTester tester,
  ServicoDaAnaliseFalso servico,
) async {
  servico.tocar();
  await esperar(tester);
}

Future<void> _voltar(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await esperar(tester);
}

/// A análise na frente; por baixo, o resumo. Volta dos dois.
Future<void> _analiseEVoltar(WidgetTester tester) async {
  expect(find.byType(TelaDaAnalise).hitTestable(), findsOneWidget);
  await _voltar(tester);
  expect(chave('resumo-das-partidas').hitTestable(), findsOneWidget);
  await _voltar(tester);
  expect(find.byType(TelaDaAnalise, skipOffstage: false), findsNothing);
}

void main() {
  testWidgets('app fechado: a análise abre por cima de Meus treinos, uma vez', (
    tester,
  ) async {
    final (app, _) = await _abrir(tester, tocada: true);
    await _analiseEVoltar(tester);
    expect(chave('partidas-faixa').hitTestable(), findsOneWidget);
    // Entrar de novo em Minhas partidas não a abre.
    await tocar(tester, 'partidas-faixa');
    expect(chave('resumo-das-partidas').hitTestable(), findsOneWidget);
    expect(find.byType(TelaDaAnalise), findsNothing);
    await fecharApp(tester, app.banco);
  });

  testWidgets('com um estudo e um treino abertos: o treino continua por '
      'baixo', (tester) async {
    final (app, servico) = await _abrir(tester);
    await tocar(tester, 'cartao-${app.ids['Meu']}');
    await tocar(tester, 'treinar');
    await tocar(tester, 'treinar-tudo');
    expect(chave('treino-tabuleiro').hitTestable(), findsOneWidget);
    await _tocarNaNotificacao(tester, servico);
    await _analiseEVoltar(tester);
    expect(chave('treino-tabuleiro').hitTestable(), findsOneWidget);
    // Outro toque, da mesma tela.
    await _tocarNaNotificacao(tester, servico);
    await _analiseEVoltar(tester);
    expect(chave('treino-tabuleiro').hitTestable(), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('noutra aba: "voltar" leva a ela', (tester) async {
    final (app, servico) = await _abrir(tester);
    await tocar(tester, 'aba-configuracoes');
    await _tocarNaNotificacao(tester, servico);
    await _analiseEVoltar(tester);
    expect(chave('partidas-faixa').hitTestable(), findsNothing);
    expect(find.text('Configurações').hitTestable(), findsWidgets);
    await fecharApp(tester, app.banco);
  });

  testWidgets('com a tela coberta: espera ela sair', (tester) async {
    final (app, servico) = await _abrir(tester);
    final fim = Completer<void>();
    final coberta = comTelaBloqueada<void>(
      tester.element(chave('partidas-faixa')),
      (_) => fim.future,
    );
    await tester.pump();
    servico.tocar();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(TelaDaAnalise), findsNothing);
    fim.complete();
    await coberta;
    await esperar(tester);
    await _analiseEVoltar(tester);
    expect(chave('partidas-faixa').hitTestable(), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('com um diálogo gravando: ele se fecha antes; se a gravação '
      'falha, a análise entra por cima dele', (tester) async {
    final (app, servico) = await _abrir(tester);
    // O toque chega no meio da gravação.
    var gravacoes = 0;
    void aoOcupar() {
      if (telasOcupadas.value == 0) return;
      gravacoes++;
      servico.tocar();
    }

    telasOcupadas.addListener(aoOcupar);
    addTearDown(() => telasOcupadas.removeListener(aoOcupar));
    Future<void> criar(String nome) async {
      await tocar(tester, 'criar-repertorio');
      await tester.tap(chave('menu-novo-repertorio'));
      await tester.pumpAndSettle();
      await tester.enterText(chave('campo-nome'), nome);
      await tester.pump();
      await tester.tap(chave('confirmar-dialogo'));
      await esperar(tester);
      expect(telasOcupadas.value, 0);
    }

    await criar('Novo');
    await _analiseEVoltar(tester);
    // "Criar" abre o estudo do novo: ele já está por baixo da análise.
    expect(find.byType(Dialog), findsNothing);
    expect(chave('estudo-tabuleiro').hitTestable(), findsOneWidget);
    await _voltar(tester);
    expect(find.text('Novo').hitTestable(), findsOneWidget);

    await tester.runAsync(
      () => app.banco.customStatement(
        'CREATE TRIGGER falha BEFORE INSERT ON repertorios '
        "BEGIN SELECT RAISE(ABORT, 'sem espaço'); END",
      ),
    );
    final original = FlutterError.onError;
    FlutterError.onError = (_) {};
    try {
      await criar('Outro');
    } finally {
      FlutterError.onError = original;
    }
    await _analiseEVoltar(tester);
    expect(chave('confirmar-dialogo').hitTestable(), findsOneWidget);
    expect(gravacoes, 2);
    await fecharApp(tester, app.banco);
  });

  testWidgets('em Minhas partidas: só a análise entra; com as aberturas por '
      'cima, um resumo novo também', (tester) async {
    final (app, servico) = await _abrir(tester);
    await tocar(tester, 'partidas-faixa');
    await _tocarNaNotificacao(tester, servico);
    expect(find.byType(TelaDaAnalise).hitTestable(), findsOneWidget);
    expect(find.byType(ResumoDasPartidas, skipOffstage: false), findsOneWidget);
    await _voltar(tester);
    expect(chave('resumo-das-partidas').hitTestable(), findsOneWidget);

    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(builder: (_) => const Text('outra tela')),
        );
    await esperar(tester);
    await _tocarNaNotificacao(tester, servico);
    await _analiseEVoltar(tester);
    expect(find.text('outra tela').hitTestable(), findsOneWidget);
    await _voltar(tester);
    await _voltar(tester);
    expect(chave('partidas-faixa').hitTestable(), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('na própria análise, numa medida e no "?": nada muda', (
    tester,
  ) async {
    final (app, servico) = await _abrir(tester);
    await tocar(tester, 'partidas-faixa');
    await tocar(tester, 'cartao-da-analise');
    await tocar(tester, 'analise-comecar');
    Future<void> nada() async {
      await _tocarNaNotificacao(tester, servico);
      expect(app.analise.toquePorAtender, isFalse);
      expect(find.byType(TelaDaAnalise, skipOffstage: false), findsOneWidget);
    }

    await nada();
    await tocar(tester, 'analise-ajuda');
    await nada();
    await tester.ensureVisible(chave('analise-entendi'));
    await tester.pumpAndSettle();
    await tocar(tester, 'analise-entendi');
    await tester.ensureVisible(chave('medida-converter'));
    await tester.pumpAndSettle();
    await tocar(tester, 'medida-converter');
    await nada();
    expect(find.byType(TelaDaMedida).hitTestable(), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('sem partidas: ficam as contas, e a análise não abre depois da '
      'busca', (tester) async {
    final (app, servico) = await _abrir(tester, comPartidas: false);
    await _tocarNaNotificacao(tester, servico);
    expect(find.byType(TelaDasContas).hitTestable(), findsOneWidget);
    app.rede.porNoChessCom(variasPartidas(30, data: hojeDosTestes()));
    await tester.enterText(
      chave('conta-${SiteDePartidas.chessCom.texto}'),
      contaDeExemplo,
    );
    await tester.pump();
    await tocar(tester, 'buscar-partidas');
    await esperar(tester);
    expect(chave('resumo-das-partidas').hitTestable(), findsOneWidget);
    expect(find.byType(TelaDaAnalise), findsNothing);
    await fecharApp(tester, app.banco);
  });
}
