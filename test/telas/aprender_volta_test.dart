// A volta à tela da abertura (TEC-10): atrás da montagem, do treino e do estudo
// Aprender não conta; na volta, pelo X, pelo gesto do Android ou pelo fim do
// treino, a variante escolhida e a % já são as novas.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/telas/aprender_abertura.dart';
import 'package:icheckmate/telas/aprender_contas.dart';
import 'package:icheckmate/telas/estudo.dart';
import 'package:icheckmate/telas/montagem_tela.dart';
import 'package:icheckmate/telas/treino.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/aprender_no_app.dart';
import '../apoio/treino_no_app.dart'
    show chave, esperar, gravarComATela, texto, tocar;

void main() {
  ContasDeAprender contasDe(WidgetTester tester) => tester
      .widget<TelaDaAbertura>(find.byType(TelaDaAbertura, skipOffstage: false))
      .fluxo
      .contas;

  /// Os mapas que apareceram desde agora, sem repetir.
  List<Object> vigiar(ContasDeAprender contas) {
    final mapas = <Object>[?contas.abertura(1)?.andamento?.mapa];
    void olhar() {
      final mapa = contas.abertura(1)?.andamento?.mapa;
      if (mapa != null && !mapas.contains(mapa)) mapas.add(mapa);
    }

    contas.addListener(olhar);
    addTearDown(() => contas.removeListener(olhar));
    return mapas;
  }

  int porCento(ContasDeAprender contas) =>
      contas.abertura(1)!.andamento!.porCento;

  /// Quantos lances faltam na variante do Bronze [i].
  int faltam(ContasDeAprender contas, int i) =>
      contas.abertura(1)!.andamento!.mapa.todas.elementAt(i).semLance;

  Future<void> aba(WidgetTester tester) async {
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-1');
  }

  for (final (como, sair) in [
    ('pelo fim do treino', 'fim-concluir'),
    ('pelo gesto do Android', null),
  ]) {
    testWidgets('o lance que completa a variante, e a volta $como', (
      tester,
    ) async {
      final app = await abrirEmAprender(
        tester,
        linhas: ['e4 c6 d4 d5'],
        emAprender: partidaDaCaroKann,
      );
      await aba(tester);
      final contas = contasDe(tester);
      expect(porCento(contas), 0);
      expect(texto(tester, 'aprender-nome'), 'Advance Variation');
      await tocar(tester, 'aprender-treinar');
      await relembrar(tester, ['c7c6', 'd7d5']);
      expect(find.text('Advance Variation · falta 1'), findsOneWidget);
      expect(await guardarTudo(tester), 1);
      expect(find.byType(TelaDoTreino), findsOneWidget);
      await comecarOTeste(tester);
      for (final uci in ['c7c6', 'd7d5', 'c6c5']) {
        await responderNoTreino(tester, uci);
      }
      if (sair == null) {
        await voltar(tester);
      } else {
        await verETocar(tester, chave(sair));
      }
      expect(find.byType(TelaDaAbertura), findsOneWidget);
      expect(bolinhas(tester).take(2), [
        'bronze Advance Variation ✓',
        'bronze Cavalo em f3 <',
      ]);
      expect(texto(tester, 'aprender-nome'), 'Cavalo em f3');
      final agora = porCento(contas);
      expect(agora, greaterThan(0));
      await voltar(tester);
      expect(texto(tester, 'aprender-quanto-1'), '$agora%');
      await fecharApp(tester, app.banco);
    });
  }

  for (final (como, sair) in [
    ('pelo X', 'montagem-sair'),
    ('pelo gesto do Android', null),
  ]) {
    testWidgets('dois lances guardados na montagem, e a volta $como: nenhuma '
        'conta atrás dela, e uma só na volta', (tester) async {
      final app = await abrirEmAprender(
        tester,
        linhas: ['e4 c6'],
        emAprender: partidaDaCaroKann,
      );
      await aba(tester);
      final contas = contasDe(tester);
      final faltavam = faltam(contas, 0);
      await tocar(tester, 'aprender-treinar');
      await relembrar(tester, ['c7c6']);
      final mapas = vigiar(contas);
      expect(mapas, hasLength(1));
      await tocar(tester, 'guardar-d7d5');
      // Outros, por fora: o que muda o banco não acorda a conta.
      for (final linha in ['e4 c6 Nf3 d5', 'e4 c6 Nc3 d5']) {
        await gravarComATela(tester, app.banco, 1, linha);
        await esperar(tester);
      }
      expect(find.byType(TelaDaMontagem), findsOneWidget);
      expect(mapas, hasLength(1), reason: 'nenhuma conta atrás da montagem');

      if (sair == null) {
        await voltar(tester);
      } else {
        await tocar(tester, sair);
      }
      expect(find.byType(TelaDaAbertura), findsOneWidget);
      expect(mapas, hasLength(2), reason: 'uma conta só na volta');
      expect(faltam(contas, 0), faltavam - 1);
      expect(texto(tester, 'aprender-nome'), 'Advance Variation');
      // A montagem abre no que falta: o mapa era o novo.
      await tocar(tester, 'aprender-treinar');
      await relembrar(tester, ['c7c6', 'd7d5']);
      expect(find.text('Advance Variation · falta 1'), findsOneWidget);
      await fecharApp(tester, app.banco);
    });
  }

  testWidgets(
    'lances guardados com o estudo aberto por Aprender: nenhuma conta '
    'atrás dele, e uma só na volta',
    (tester) async {
      final app = await abrirEmAprender(
        tester,
        linhas: ['e4 c6'],
        emAprender: partidaDaCaroKann,
      );
      await aba(tester);
      final contas = contasDe(tester);
      final faltavam = faltam(contas, 0);
      await tocar(tester, 'aprender-estudo');
      expect(find.byType(TelaDoEstudo), findsOneWidget);
      final mapas = vigiar(contas);
      for (final linha in ['e4 c6 d4 d5', 'e4 c6 Nf3 d5', 'e4 c6 Nc3 d5']) {
        await gravarComATela(tester, app.banco, 1, linha);
        await esperar(tester);
      }
      expect(mapas, hasLength(1));
      await voltar(tester);
      expect(find.byType(TelaDaAbertura), findsOneWidget);
      expect(mapas, hasLength(2));
      expect(faltam(contas, 0), faltavam - 1);
      await fecharApp(tester, app.banco);
    },
  );
}
