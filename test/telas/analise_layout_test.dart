// O que cabe nas telas da análise completa (C02b2), com a Roboto de verdade: 320
// de largura com a letra a 2,0, claro e escuro, e o fim de cada lista acima da
// barra do Android 15. Texto que não cabe derruba o teste sozinho.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/medidas_da_partida.dart';
import 'package:icheckmate/telas/partidas_pecas.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/analise_de_teste.dart';
import '../apoio/bancada_das_partidas.dart';
import '../apoio/motor_falso.dart';
import '../apoio/partidas_no_app.dart';
import '../apoio/servico_da_analise_falso.dart';
import '../apoio/treino_no_app.dart' show chave, esperar, tocar;

const _estreita = Size(320, 640);
const _barra = 48.0;

/// Com o serviço do Android ligado: o quadro do andamento é o mais comprido.
BancadaDasPartidas _bancada({int? segurarDepoisDe}) => BancadaDasPartidas(
  servico: ServicoDaAnaliseFalso(),
  motor: MotorFalso(
    responderTudo: true,
    centipeoes: centipeoesInventados,
    partidasAteSegurar: segurarDepoisDe,
  ),
);

/// Rola a lista da frente até o fim; [ultimo] fica inteiro acima da barra do
/// sistema.
Future<void> _ateOFim(WidgetTester tester, Finder ultimo) async {
  final lista = find.byType(Scrollable).hitTestable().last;
  for (var i = 0; i < 25; i++) {
    await tester.drag(lista, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
  final tela = tester.view.physicalSize.height;
  expect(ultimo.hitTestable(), findsOneWidget);
  expect(
    tester.getRect(ultimo).bottom,
    lessThanOrEqualTo(tela - tester.view.padding.bottom),
  );
}

Future<void> _voltar(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await esperar(tester);
}

void main() {
  for (final brilho in Brightness.values) {
    testWidgets('320 com a letra a 2,0, ${brilho.name}: todos os estados, os '
        'cartões e os 8 detalhes', (tester) async {
      final b = _bancada(segurarDepoisDe: 60);
      await b.abrir(
        tester,
        brilho,
        guardadas: guardadasDosDois(partidasDaAnalise()),
        tamanho: _estreita,
        fonte: 2,
        barraDoSistema: _barra,
      );
      unawaited(b.fluxo.abrir(b.contexto));
      await esperar(tester);
      await tester.scrollUntilVisible(
        chave('cartao-da-analise'),
        100,
        scrollable: find.byType(Scrollable).hitTestable().last,
      );
      b.fluxo.abrirAnalise(tester.element(chave('cartao-da-analise')));
      await esperar(tester);
      await _ateOFim(tester, find.textContaining('sem internet'));
      await tocar(tester, 'analise-comecar');
      await tester.scrollUntilVisible(
        find.textContaining('Pode sair do app.'),
        -100,
        scrollable: find.byType(Scrollable).hitTestable().last,
      );
      await _ateOFim(tester, chave('medida-relogio'));
      b.analise.parar();
      await esperar(tester);
      b.motor.partidasAteSegurar = null;
      b.analise.comecar();
      await esperar(tester);
      await _ateOFim(tester, chave('medida-relogio'));
      final telaDaAnalise = tester.element(chave('cartao-das-medidas'));
      for (final medida in MedidaDaPartida.values) {
        b.fluxo.abrirMedida(telaDaAnalise, medida);
        await esperar(tester);
        expect(chave('cartao-do-numero'), findsOneWidget);
        await _ateOFim(tester, chave('o-que-conta'));
        await _voltar(tester);
      }
      await tocar(tester, 'analise-ajuda');
      await _ateOFim(tester, chave('analise-entendi'));
      await tocar(tester, 'analise-entendi');
      // De volta ao resumo, com as frases no cartão.
      await _voltar(tester);
      expect(find.textContaining('joga a abertura'), findsOneWidget);
      await b.fechar(tester);
    });
  }

  testWidgets('a barra do Android: o fim do resumo e da lista de aberturas '
      'fica acima dela', (tester) async {
    final b = _bancada();
    await b.abrir(
      tester,
      Brightness.light,
      guardadas: guardadasDosDois(partidasDaAnalise()),
      tamanho: _estreita,
      fonte: 1,
      barraDoSistema: _barra,
    );
    unawaited(b.fluxo.abrir(b.contexto));
    await esperar(tester);
    await _ateOFim(tester, find.byType(CartaoDasPartidas).last);
    b.fluxo.abrirAberturas(tester.element(chave('resumo-das-partidas')));
    await esperar(tester);
    await _ateOFim(tester, find.byType(Text).last);
    await b.fechar(tester);
  });
}
