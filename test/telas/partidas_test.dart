// "Minhas partidas" no app inteiro (C02a), com a rede falsa: a aba, as contas,
// a busca, os avisos e Configurações. As aberturas ficam em
// partidas_aberturas_test.dart; o que cabe em cada tela, em
// partidas_layout_test.dart.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/erro_da_rede.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/telas/meus_treinos.dart';
import 'package:icheckmate/telas/partidas_aba.dart';
import 'package:icheckmate/telas/partidas_contas.dart';
import 'package:icheckmate/telas/partidas_resumo.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/partidas_no_app.dart';
import '../apoio/partidas_online_de_teste.dart';
import '../apoio/treino_no_app.dart';

const _chessCom = SiteDePartidas.chessCom;
const _lichess = SiteDePartidas.lichess;

bool _ligado(WidgetTester tester, String nome) =>
    switch (tester.widget(chave(nome))) {
      final ButtonStyleButton b => b.enabled,
      final ListTile l => l.enabled,
      final IconButton i => i.onPressed != null,
      final outro => throw StateError('$outro'),
    };

String _campo(WidgetTester tester, String site) =>
    tester.widget<TextField>(chave('conta-$site')).controller!.text;

Future<void> _escrever(WidgetTester tester, String site, String nome) async {
  await tester.enterText(chave('conta-$site'), nome);
  await tester.pump();
}

Future<void> _voltar(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await esperar(tester);
}

Future<void> _irAConfiguracoes(WidgetTester tester) async {
  await tocar(tester, 'aba-configuracoes');
  await tester.ensureVisible(chave('apagar-partidas'));
  await tester.pumpAndSettle();
}

/// Os textos dos quadros de aviso na tela.
List<String> _avisos(WidgetTester tester) => [
  for (final t in tester.widgetList<Text>(
    find.descendant(
      of: find.byWidgetPredicate(
        (w) => switch (w.key) {
          ValueKey<String>(:final value) => value.startsWith('aviso-'),
          _ => false,
        },
      ),
      matching: find.byType(Text),
    ),
  ))
    t.data!,
];

/// Os erros da rede são relatados: aqui, só ao registro do app, sem falhar o
/// teste.
Future<void> _comErros(Future<void> Function() acao) async {
  final original = FlutterError.onError;
  FlutterError.onError = (d) {
    if (d.exception is! ErroDaRede) original?.call(d);
  };
  try {
    await acao();
  } finally {
    FlutterError.onError = original;
  }
}

/// A lista do resumo.
final _daLista = find
    .descendant(
      of: chave('resumo-das-partidas'),
      matching: find.byType(Scrollable),
    )
    .first;

void main() {
  testWidgets('da aba às contas, à busca e ao resumo; sair e voltar encontra '
      'o andamento', (tester) async {
    final app = await AppComPartidas.abrir(tester);
    app.rede.porNoChessCom(partidasDeExemplo());
    await tocar(tester, 'aba-analise');
    expect(find.byType(TelaDasContas), findsOneWidget);
    expect(find.text('Opcional'), findsNWidgets(2));
    expect(_ligado(tester, 'buscar-partidas'), isFalse);
    await _escrever(tester, 'chess_com', '  @$contaDeExemplo ');
    expect(_ligado(tester, 'buscar-partidas'), isTrue);

    final trava = app.rede.segurar[enderecoDoMes(2026, 11)] = Completer();
    await tocar(tester, 'buscar-partidas');
    expect(find.text('Buscando no Chess.com'), findsOneWidget);
    expect(
      find.textContaining(RegExp(r'^Novembro · \d+ de 300 partidas$')),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(chave('conta-lichess')).enabled, isFalse);
    expect(chave('buscar-partidas'), findsNothing);

    await _voltar(tester);
    expect(find.byType(TelaMeusTreinos).hitTestable(), findsOneWidget);
    await tocar(tester, 'aba-analise');
    expect(find.text('Buscando no Chess.com'), findsOneWidget);
    expect(_campo(tester, 'chess_com'), contaDeExemplo);

    trava.complete();
    await esperar(tester);
    expect(find.byType(TelaDasContas), findsNothing);
    expect(
      texto(tester, 'periodo-das-partidas'),
      matches(r'^Suas 76 partidas\nTodas do Chess\.com\n\d\d/10 a \d\d/12$'),
    );
    await fecharApp(tester, app.banco);
  });

  testWidgets('nome com letra que não vale: no campo, sem ir à rede; nome que '
      'não existe: em vermelho, até mudar o campo', (tester) async {
    final app = await AppComPartidas.abrir(tester);
    await tocar(tester, 'aba-analise');
    for (final ruim in ['a', 'com espaço', 'ação', 'a' * 31, 'a/b', '..']) {
      await _escrever(tester, 'lichess', ruim);
      await tocar(tester, 'buscar-partidas');
      expect(
        find.text('Use só letras, números, _ e -.'),
        findsOneWidget,
        reason: ruim,
      );
    }
    expect(app.rede.abertas, 0);

    await _escrever(tester, 'lichess', 'nao_existe');
    expect(find.text('Use só letras, números, _ e -.'), findsNothing);
    await tocar(tester, 'buscar-partidas');
    expect(find.text('Não existe esse nome no Lichess.'), findsOneWidget);
    expect(_avisos(tester), isEmpty);
    await _escrever(tester, 'lichess', 'nao_existe2');
    expect(find.text('Não existe esse nome no Lichess.'), findsNothing);
    expect(app.registro.erros, isEmpty);

    // Sair da aba não apaga o que a pessoa escreveu; Configurações abre com as
    // contas que valem, não com as tentadas.
    await _voltar(tester);
    await tocar(tester, 'aba-analise');
    expect(_campo(tester, 'lichess'), 'nao_existe2');
    await _irAConfiguracoes(tester);
    await tocar(tester, 'suas-contas');
    expect(_campo(tester, 'lichess'), '');
    await fecharApp(tester, app.banco);
  });

  testWidgets('"Cancelar" volta como estava', (tester) async {
    final app = await AppComPartidas.abrir(tester);
    app.rede
      ..porNoChessCom(partidasDeExemplo())
      ..segurar['meses/$contaDeExemplo'] = Completer();
    await tocar(tester, 'aba-analise');
    await _escrever(tester, 'chess_com', contaDeExemplo);
    await tocar(tester, 'buscar-partidas');
    await tocar(tester, 'cancelar-busca');
    expect(chave('andamento-da-busca'), findsNothing);
    expect(_campo(tester, 'chess_com'), contaDeExemplo);
    expect(_ligado(tester, 'buscar-partidas'), isTrue);
    expect(app.partidas.total, 0);
    await fecharApp(tester, app.banco);
  });

  testWidgets(
    'um site falha: a tela das contas fica, com o aviso, e o outro já '
    'está gravado',
    (tester) async {
      final app = await AppComPartidas.abrir(tester);
      app.rede
        ..porNoChessCom(partidasDeExemplo())
        ..respostas['lichess/$contaDeExemplo'] = const ErroDaRede(
          'sem_internet',
        );
      await tocar(tester, 'aba-analise');
      await _escrever(tester, 'chess_com', contaDeExemplo);
      await _escrever(tester, 'lichess', contaDeExemplo);
      await _comErros(() => tocar(tester, 'buscar-partidas'));
      expect(find.byType(TelaDasContas), findsOneWidget);
      expect(_campo(tester, 'lichess'), contaDeExemplo);
      expect(_avisos(tester), [
        'Lichess: Sem internet',
        matches(
          r'^Ficam as partidas já baixadas, até \d\d/12\. Tente de novo mais '
          r'tarde\.$',
        ),
      ]);
      expect(app.partidas.total, 76);

      // Deu certo agora: a tela vira o resumo.
      app.rede.porNoLichess([partida(site: _lichess)]);
      await tocar(tester, 'buscar-partidas');
      expect(find.byType(ResumoDasPartidas), findsOneWidget);
      expect(
        texto(tester, 'periodo-das-partidas'),
        contains('\n76 do Chess.com · 1 do Lichess\n'),
      );
      await fecharApp(tester, app.banco);
    },
  );

  testWidgets('os avisos, sem partidas guardadas', (tester) async {
    final app = await AppComPartidas.abrir(tester);
    await tocar(tester, 'aba-analise');
    await _escrever(tester, 'chess_com', contaDeExemplo);
    for (final (resposta, titulo, embaixo) in <(Object, String, String)>[
      (
        const ErroDaRede('sem_internet'),
        'Sem internet',
        'Confira a conexão e tente de novo.',
      ),
      (
        const ErroDaRede('muitos_pedidos'),
        'O site pediu para esperar',
        'Tente de novo em alguns minutos.',
      ),
      (
        const ErroDaRede('tempo_esgotado'),
        'Não foi possível buscar agora',
        'Tente de novo mais tarde.',
      ),
      (
        corpoDosMeses(const []),
        'Nenhuma partida para avaliar',
        'Contam as que valem rating: blitz, rápidas e clássicas.',
      ),
    ]) {
      app.rede.respostas['meses/$contaDeExemplo'] = resposta;
      await _comErros(() => tocar(tester, 'buscar-partidas'));
      expect(_avisos(tester), [titulo, embaixo]);
    }
    await fecharApp(tester, app.banco);
  });

  testWidgets(
    'no resumo: atualizar, "Nenhuma partida nova", o nome que sumiu e '
    'o aviso que espera a tela',
    (tester) async {
      final exemplo = partidasDeExemplo();
      final app = await AppComPartidas.abrir(
        tester,
        guardadas: guardadasDe(exemplo),
      );
      app.rede.porNoChessCom(exemplo);
      await tocar(tester, 'aba-analise');
      expect(find.byType(ResumoDasPartidas), findsOneWidget);
      expect(_avisos(tester), isEmpty);

      final trava = app.rede.segurar[enderecoDoMes(2026, 12)] = Completer();
      await tocar(tester, 'atualizar-partidas');
      expect(
        texto(tester, 'atualizando-partidas'),
        'Buscando no Chess.com · Dezembro',
      );
      expect(chave('periodo-das-partidas'), findsNothing);
      expect(chave('cartao-do-resultado'), findsOneWidget);
      expect(_ligado(tester, 'atualizar-partidas'), isFalse);
      trava.complete();
      await esperar(tester);
      expect(_avisos(tester), [
        'Nenhuma partida nova',
        'O Chess.com pode levar até 12 horas para mostrar as últimas.',
      ]);

      // Com a tela fechada, o aviso espera por ela.
      app.rede.respostas.clear();
      final outra = app.rede.segurar['meses/$contaDeExemplo'] = Completer();
      await tocar(tester, 'atualizar-partidas');
      expect(_avisos(tester), isEmpty);
      await _voltar(tester);
      outra.complete();
      await esperar(tester);
      await tocar(tester, 'aba-analise');
      expect(_avisos(tester), ['Não existe esse nome no Chess.com.']);
      expect(app.partidas.total, 76);
      expect(app.registro.erros, isEmpty);
      await fecharApp(tester, app.banco);
    },
  );

  testWidgets('as contas por cima do resumo fecham, e ele já é o '
      'novo', (tester) async {
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: guardadasDe([partida()]),
    );
    app.rede.porNoLichess([partida(site: _lichess), partida(site: _lichess)]);
    await tocar(tester, 'aba-analise');
    await tocar(tester, 'contas-das-partidas');
    expect(_campo(tester, 'chess_com'), contaDeExemplo);
    // O campo esvaziado: as do Chess.com saem.
    await _escrever(tester, 'chess_com', '');
    await _escrever(tester, 'lichess', contaDeExemplo);
    await tocar(tester, 'buscar-partidas');
    expect(find.byType(TelaDasContas), findsNothing);
    expect(
      texto(tester, 'periodo-das-partidas'),
      'Suas 2 partidas\nTodas do Lichess\n10/12 a 10/12',
    );
    expect(app.partidas.contas, {_lichess: contaDeExemplo});
    expect(chave('cartao-do-resultado'), findsOneWidget);
    await _voltar(tester);
    expect(find.byType(TelaMeusTreinos), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('com a aba nunca escolhida, nada é montado nem calculado', (
    tester,
  ) async {
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: guardadasDe(partidasDeExemplo()),
    );
    app.segurarComparacao = Completer();
    await tocar(tester, 'aba-configuracoes');
    await tocar(tester, 'aba-meus-treinos');
    expect(find.text('Minhas partidas'), findsNothing);
    expect(find.byType(AbaDaAnalise, skipOffstage: false), findsNothing);
    expect(app.partidas.analise, isNull);
    expect(app.comparacoes, 0);
    await tocar(tester, 'aba-analise');
    expect(app.partidas.analise, isNotNull);
    expect(app.comparacoes, 1);
    app.segurarComparacao!.complete();
    await fecharApp(tester, app.banco);
  });

  testWidgets('trocar de aba: a rolagem fica, o teclado fecha, e a busca em '
      'curso não troca a tela', (tester) async {
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: guardadasDe(partidasDeExemplo()),
    );
    await tocar(tester, 'aba-analise');
    await tester.drag(chave('resumo-das-partidas'), const Offset(0, -500));
    await tester.pumpAndSettle();
    double rolagem() => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: chave('resumo-das-partidas'),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position
        .pixels;
    final antes = rolagem();
    expect(antes, greaterThan(0));
    await tocar(tester, 'aba-tabuleiro-livre');
    await tocar(tester, 'aba-analise');
    expect(rolagem(), antes);

    // O andamento continua no resumo, sem as contas.
    app.rede.segurar['meses/$contaDeExemplo'] = Completer();
    await tocar(tester, 'atualizar-partidas');
    await tocar(tester, 'aba-meus-treinos');
    await tester.tap(find.byType(EditableText).first);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    await tocar(tester, 'aba-analise');
    expect(tester.testTextInput.isVisible, isFalse);
    expect(app.partidas.buscando, isTrue);
    expect(chave('atualizando-partidas'), findsOneWidget);
    app.partidas.cancelar();
    await esperar(tester);
    await fecharApp(tester, app.banco);
  });

  testWidgets('na volta à aba, o cartão do repertório mostra o anterior até o '
      'novo chegar', (tester) async {
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: guardadasDe(partidasDeExemplo()),
    );
    await tocar(tester, 'aba-analise');
    await tester.scrollUntilVisible(
      chave('cartao-do-repertorio'),
      200,
      scrollable: _daLista,
    );
    expect(chave('comparando'), findsNothing);
    await tocar(tester, 'aba-meus-treinos');
    final segura = app.segurarComparacao = Completer();
    await tocar(tester, 'aba-analise');
    expect(chave('cartao-do-repertorio'), findsOneWidget);
    expect(chave('comparando'), findsNothing);
    expect(app.comparacoes, 2);
    segura.complete();
    await esperar(tester);
    await fecharApp(tester, app.banco);
  });

  testWidgets('um site falhou: sair da aba e voltar mostra o resumo do que '
      'há', (tester) async {
    final app = await AppComPartidas.abrir(tester);
    app.rede
      ..porNoChessCom(partidasDeExemplo())
      ..respostas['lichess/$contaDeExemplo'] = const ErroDaRede('sem_internet');
    await tocar(tester, 'aba-analise');
    await _escrever(tester, 'chess_com', contaDeExemplo);
    await _escrever(tester, 'lichess', contaDeExemplo);
    await _comErros(() => tocar(tester, 'buscar-partidas'));
    expect(find.byType(TelaDasContas), findsOneWidget);
    await tocar(tester, 'aba-configuracoes');
    await tocar(tester, 'aba-analise');
    expect(find.byType(ResumoDasPartidas), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('treinar pela aba: a Revisão do dia e o cartão já estão certos '
      'em Meus treinos', (tester) async {
    final app = await AppComPartidas.abrir(
      tester,
      guardadas: guardadasDe(partidasDeExemplo()),
    );
    expect(chave('revisao-faixa'), findsNothing);
    await tocar(tester, 'aba-analise');
    await tester.scrollUntilVisible(
      chave('ver-todas-aberturas'),
      200,
      scrollable: _daLista,
    );
    await tester.pumpAndSettle();
    await tocar(tester, 'ver-todas-aberturas');
    await tester.ensureVisible(chave('abertura-Caro-Kann Defense'));
    await tester.pumpAndSettle();
    await tocar(tester, 'abertura-Caro-Kann Defense');
    await tocar(tester, 'botao-da-abertura');
    await tocar(tester, 'treinar-tudo');
    await tester.pump(const Duration(milliseconds: 600));
    await jogar(tester, 'c7c6');
    await tester.pump(const Duration(milliseconds: 600));
    await tocar(tester, 'treino-fechar');
    await tocar(tester, 'fim-concluir');
    for (final _ in ['estudo', 'abertura', 'aberturas']) {
      expect(chave('aba-meus-treinos').hitTestable(), findsNothing);
      await _voltar(tester);
    }
    expect(chave('resumo-das-partidas').hitTestable(), findsOneWidget);
    await _voltar(tester);
    expect(chave('revisao-faixa').hitTestable(), findsOneWidget);
    expect(
      texto(tester, 'cartao-treinos-${app.ids['Meu']}'),
      '1 treino · último hoje',
    );
    await fecharApp(tester, app.banco);
  });

  group('Configurações', () {
    testWidgets('"Suas contas": busca, fecha e avisa; daqui não se abre o '
        'resumo', (tester) async {
      final app = await AppComPartidas.abrir(tester);
      app.rede.porNoChessCom(partidasDeExemplo());
      await _irAConfiguracoes(tester);
      expect(find.text('Nenhuma conta'), findsOneWidget);
      expect(find.text('Nenhuma partida neste aparelho'), findsOneWidget);
      expect(_ligado(tester, 'apagar-partidas'), isFalse);

      await tocar(tester, 'suas-contas');
      await _escrever(tester, 'chess_com', contaDeExemplo);
      await tocar(tester, 'buscar-partidas');
      expect(find.byType(TelaDasContas), findsNothing);
      expect(find.byType(ResumoDasPartidas), findsNothing);
      expect(
        find.text('76 partidas prontas. Veja em Analisar.'),
        findsOneWidget,
      );
      expect(find.text('Chess.com: $contaDeExemplo'), findsOneWidget);
      expect(find.text('76 partidas neste aparelho'), findsOneWidget);

      await tocar(tester, 'suas-contas');
      await tocar(tester, 'buscar-partidas');
      expect(find.text('Nenhuma partida nova.'), findsOneWidget);

      await tocar(tester, 'suas-contas');
      await _escrever(tester, 'lichess', 'Outro');
      app.rede.respostas['lichess/outro'] = corpoDoLichess([
        partida(site: _lichess),
      ], conta: 'Outro');
      await tocar(tester, 'buscar-partidas');
      expect(
        find.text('Chess.com: $contaDeExemplo · Lichess: Outro'),
        findsOneWidget,
      );
      await fecharApp(tester, app.banco);
    });

    testWidgets('"Apagar contas e partidas" durante uma busca', (tester) async {
      final app = await AppComPartidas.abrir(
        tester,
        guardadas: guardadasDe(partidasDeExemplo()),
      );
      app.rede.segurar['meses/$contaDeExemplo'] = Completer();
      unawaited(app.partidas.atualizar());
      await tester.pump();
      expect(app.partidas.buscando, isTrue);
      await _irAConfiguracoes(tester);

      await tocar(tester, 'apagar-partidas');
      expect(find.text('Apagar contas e partidas?'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await esperar(tester);
      expect(app.partidas.total, 76);
      expect(app.partidas.buscando, isTrue);

      await tocar(tester, 'apagar-partidas');
      await tocar(tester, 'apagar-partidas-sim');
      expect(app.partidas.buscando, isFalse);
      expect(app.partidas.total, 0);
      expect(find.text('Nenhuma conta'), findsOneWidget);
      expect(_ligado(tester, 'apagar-partidas'), isFalse);
      await tocar(tester, 'aba-analise');
      expect(find.byType(TelaDasContas), findsOneWidget);
      expect(_campo(tester, 'chess_com'), '');
      expect(app.registro.erros, isEmpty);
      await fecharApp(tester, app.banco);
    });

    testWidgets('com a aba já montada: apagar volta às contas, vazias; buscar '
        'leva ao resumo novo', (tester) async {
      final app = await AppComPartidas.abrir(
        tester,
        guardadas: guardadasDe(partidasDeExemplo()),
      );
      await tocar(tester, 'aba-analise');
      expect(find.byType(ResumoDasPartidas), findsOneWidget);
      await _irAConfiguracoes(tester);
      await tocar(tester, 'apagar-partidas');
      await tocar(tester, 'apagar-partidas-sim');
      await tocar(tester, 'aba-analise');
      expect(find.byType(TelaDasContas), findsOneWidget);
      expect(_campo(tester, 'chess_com'), '');
      // Um nome escrito e não buscado também sai.
      await _escrever(tester, 'lichess', 'rascunho');

      app.rede.porNoChessCom(partidasDeExemplo());
      await _irAConfiguracoes(tester);
      await tocar(tester, 'suas-contas');
      expect(find.widgetWithText(AppBar, 'Suas contas'), findsOneWidget);
      await _escrever(tester, 'chess_com', contaDeExemplo);
      await tocar(tester, 'buscar-partidas');
      await tocar(tester, 'apagar-partidas');
      await tocar(tester, 'apagar-partidas-sim');
      await tocar(tester, 'aba-analise');
      expect(_campo(tester, 'lichess'), '');

      await _irAConfiguracoes(tester);
      await tocar(tester, 'suas-contas');
      await _escrever(tester, 'chess_com', contaDeExemplo);
      await tocar(tester, 'buscar-partidas');
      await tocar(tester, 'aba-analise');
      expect(find.byType(ResumoDasPartidas), findsOneWidget);
      expect(texto(tester, 'periodo-das-partidas'), contains('76 partidas'));
      expect(app.registro.erros, isEmpty);
      await fecharApp(tester, app.banco);
    });

    testWidgets('celular novo: o nome voltou, as partidas não', (tester) async {
      final app = await AppComPartidas.abrir(tester);
      app.preferencias.guardarContas({_chessCom: contaDeExemplo});
      await _irAConfiguracoes(tester);
      expect(find.text('Nenhuma partida neste aparelho'), findsOneWidget);
      expect(_ligado(tester, 'apagar-partidas'), isTrue);
      await tocar(tester, 'aba-meus-treinos');
      await tocar(tester, 'aba-analise');
      expect(find.byType(TelaDasContas), findsOneWidget);
      expect(_campo(tester, 'chess_com'), contaDeExemplo);
      expect(_ligado(tester, 'buscar-partidas'), isTrue);
      await fecharApp(tester, app.banco);
    });
  });
}
