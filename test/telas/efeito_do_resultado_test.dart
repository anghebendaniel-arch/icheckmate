// O efeito de todo resultado (R14b), com os tempos do app: a parada com o ✓, o
// resultado que sobe, o anel e os quadrinhos. A parada depois do "Seguir" de um
// comentário: treino_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/telas/efeito_do_resultado.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/caro_kann_do_treino.dart';
import '../apoio/tela_do_treino_de_teste.dart';

/// Um repertório de um lance só: 1. e4 c6.
Future<TreinoDeTeste> _deUmLance(
  WidgetTester tester, {
  TipoDeTreino? tipo,
}) async {
  final t = TreinoDeTeste(tester, arvoreDasLinhas(['1. e4 c6']));
  await t.abrir(resultado: const RitmoDoResultado(), tipo: tipo);
  await t.passar(200);
  return t;
}

double _opacidade(WidgetTester tester, String c) => tester
    .widgetList<FadeTransition>(
      find.ancestor(of: chave(c), matching: find.byType(FadeTransition)),
    )
    .map((f) => f.opacity.value)
    .reduce((a, b) => a * b);

double _alto(WidgetTester tester) => tester.getTopLeft(chave('fim-titulo')).dy;

void main() {
  for (final (tipo, frase) in [
    (TipoDeTreino.repertorioInteiro, 'Treino completo'),
    (TipoDeTreino.repeticao, 'Treino completo'),
    (TipoDeTreino.variante, 'Variante completa'),
    (TipoDeTreino.revisaoDoDia, 'Revisão completa'),
  ]) {
    testWidgets('${tipo.name}: a parada com o ✓ e "$frase"; o histórico é lido '
        'nela, e o resultado sobe, enche e mostra os quadrinhos', (
      tester,
    ) async {
      final t = await _deUmLance(tester, tipo: tipo);
      expect(t.treinos.leituras, 0);
      await t.jogar('c7c6');
      expect(t.texto('parada-frase'), frase);
      expect(
        t.tabuleiro.annotations.values.map((a) => a.symbol),
        contains('✓'),
      );
      expect(t.treinos.leituras, 1);
      await t.passar(850);
      expect(chave('fim-titulo'), findsNothing);
      await t.passar(60);
      expect(chave('treino-tabuleiro'), findsNothing);
      expect(t.texto('fim-porcentagem'), '0%');
      expect(_opacidade(tester, 'fim-titulo'), lessThan(0.5));
      final embaixo = _alto(tester);
      await t.passar(320);
      expect(_opacidade(tester, 'fim-titulo'), 1);
      expect(_alto(tester), lessThan(embaixo - 10));
      expect(_opacidade(tester, 'fim-resposta'), 0);
      expect(t.texto('fim-porcentagem'), isNot('100%'));
      await t.passar(700);
      expect(t.texto('fim-porcentagem'), '100%');
      expect(_opacidade(tester, 'fim-resposta'), 1);
      expect(t.treinos.leituras, 1);
    });
  }

  testWidgets('um toque, o ✕ e o voltar pulam a parada, e os botões do '
      'resultado já valem', (tester) async {
    for (final pular in [
      () => tester.tapAt(const Offset(200, 300)),
      () => tester.tap(chave('treino-fechar')),
      () => tester.binding.handlePopRoute(),
    ]) {
      final t = await _deUmLance(tester);
      await t.jogar('c7c6');
      await t.passar(100);
      expect(chave('parada-frase'), findsOneWidget);
      await pular();
      await t.passar(16);
      expect(chave('fim-titulo'), findsOneWidget);
      await tester.tap(chave('fim-concluir'));
      await t.passar(500);
      await t.passar(500);
      expect(find.text('estudo'), findsOneWidget);
    }
  });

  testWidgets(
    'em pausa: sem a parada, os quadrinhos prontos e o anel enchendo; '
    'voltar a esse fim, sem efeito',
    (tester) async {
      final t = TreinoDeTeste(tester, caroKannDoTreino());
      await t.abrir(resultado: const RitmoDoResultado());
      await t.passar(200);
      await t.jogarTodos(['c7c6']);
      await t.jogar('e7e6'); // errado
      await t.jogarTodos(['d7d5']);
      await t.tocar('treino-fechar');
      expect(t.texto('fim-titulo'), 'Treino em pausa');
      expect(t.texto('fim-porcentagem'), '0%');
      await t.passar(310);
      expect(_opacidade(tester, 'fim-resposta'), 1);
      await t.passar(700);
      expect(t.texto('fim-porcentagem'), '50%');

      await t.tocar('fim-repetir');
      await t.tocar('treino-fechar');
      expect(t.texto('fim-porcentagem'), '50%');
      expect(_opacidade(tester, 'fim-titulo'), 1);
    },
  );

  testWidgets('"Remover animações": a parada fica, e o resto aparece pronto', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final t = await _deUmLance(tester);
    await t.jogar('c7c6');
    await t.passar(850);
    expect(chave('parada-frase'), findsOneWidget);
    await t.passar(60);
    expect(t.texto('fim-porcentagem'), '100%');
    expect(_opacidade(tester, 'fim-resposta'), 1);
  });
}
