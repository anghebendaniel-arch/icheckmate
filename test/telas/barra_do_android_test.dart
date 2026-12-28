// Do Android 15 em diante o app desenha até a borda, por baixo da barra do
// sistema: a última linha de cada lista fica inteira acima dela (C02b2). As das
// partidas e da análise ficam em analise_layout_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/telas/diagnostico.dart';
import 'package:icheckmate/telas/estudo_painel.dart';
import 'package:icheckmate/telas/meus_treinos.dart';
import 'package:icheckmate/telas/tabuleiro_livre.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/treino_no_app.dart';

/// A tela de [telaDeCelular], de 1080 × 2400, com a barra de três botões.
void _comBarra(WidgetTester tester) {
  telaDeCelular(tester);
  const barra = FakeViewPadding(bottom: 126);
  tester.view
    ..padding = barra
    ..viewPadding = barra;
}

double _altoDaBarra(WidgetTester tester) =>
    (tester.view.physicalSize.height - tester.view.padding.bottom) /
    tester.view.devicePixelRatio;

/// Rola [onde] até o fim e devolve a base do último [tipo] dele.
Future<double> _fimDe(
  WidgetTester tester,
  Finder onde, {
  bool Function(Widget) tipo = _ehTexto,
}) async {
  final lista = find.descendant(of: onde, matching: find.byType(Scrollable));
  for (var i = 0; i < 10; i++) {
    await tester.drag(lista.first, const Offset(0, -400), warnIfMissed: false);
    await tester.pumpAndSettle();
  }
  final ultimo = find
      .descendant(of: onde, matching: find.byWidgetPredicate(tipo))
      .last;
  expect(ultimo.hitTestable(), findsOneWidget);
  return tester.getRect(ultimo).bottom;
}

bool _ehTexto(Widget w) => w is Text;

void main() {
  testWidgets('Diagnóstico', (tester) async {
    _comBarra(tester);
    // Baixa, para a lista rolar.
    tester.view.physicalSize = const Size(1080, 1400);
    final banco = await abrirAppDeTeste(tester);
    await tocar(tester, 'aba-configuracoes');
    await tester.scrollUntilVisible(
      chave('diagnostico'),
      200,
      scrollable: find.byType(Scrollable).hitTestable().last,
    );
    await tester.pumpAndSettle();
    await tocar(tester, 'diagnostico');
    expect(
      await _fimDe(
        tester,
        find.byType(TelaDiagnostico),
        tipo: (w) => w.key == const Key('limpar-diagnostico'),
      ),
      lessThanOrEqualTo(_altoDaBarra(tester)),
    );
    await fecharApp(tester, banco);
  });

  testWidgets('os lances guardados do estudo', (tester) async {
    // 20 respostas na mesma posição: o painel rola.
    final (banco, _) = await abrirEstudo(
      tester,
      linhas: [
        for (final san in [
          for (final coluna in 'abcdefgh'.split('')) ...[
            '${coluna}3',
            '${coluna}4',
          ],
          'Nf3', 'Nc3', 'Na3', 'Nh3', //
        ])
          san,
      ],
    );
    const barra = FakeViewPadding(bottom: 126);
    tester.view
      ..padding = barra
      ..viewPadding = barra;
    await esperar(tester);
    expect(
      await _fimDe(tester, find.byType(PainelDoEstudo)),
      lessThanOrEqualTo(_altoDaBarra(tester)),
    );
    await fecharApp(tester, banco);
  });

  // Não têm o defeito: a barra de navegação do app fica embaixo, e ela já
  // cresce com a do sistema.
  testWidgets('nas abas, a navegação do app fica entre a lista e a barra', (
    tester,
  ) async {
    final (banco, _, _) = await bancoComCaroKann(tester);
    _comBarra(tester);
    await abrirAppDeTeste(tester, banco: banco);
    await esperar(tester);
    final navegacao = tester.getRect(find.byType(NavigationBar));
    expect(
      navegacao.bottom,
      tester.view.physicalSize.height / tester.view.devicePixelRatio,
    );
    expect(navegacao.height, greaterThan(48 + 56));
    expect(tester.getRect(find.byType(TelaMeusTreinos)).bottom, navegacao.top);
    await tocar(tester, 'aba-tabuleiro-livre');
    expect(
      tester.getRect(find.byType(TelaTabuleiroLivre)).bottom,
      navegacao.top,
    );
    await fecharApp(tester, banco);
  });
}
