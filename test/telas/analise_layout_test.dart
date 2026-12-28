// O que cabe nas telas da análise completa (C02b2), com a Roboto de verdade: 320
// de largura com a letra a 2,0, claro e escuro, e o fim de cada lista acima da
// barra do Android 15. Texto que não cabe derruba o teste sozinho.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/medidas_da_partida.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/partidas_pecas.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/analise_de_teste.dart';
import '../apoio/bancada_das_partidas.dart';
import '../apoio/motor_falso.dart';
import '../apoio/partidas_no_app.dart';
import '../apoio/partidas_online_de_teste.dart';
import '../apoio/treino_no_app.dart' show chave, esperar, texto, tocar;

const _estreita = Size(320, 640);
const _celular = Size(412, 915);
const _barra = 48.0;

BancadaDasPartidas _bancada({int? segurarDepoisDe}) => BancadaDasPartidas(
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
      await _ateOFim(tester, find.textContaining('o normal de gente'));
      b.analise.parar();
      await esperar(tester);
      b.motor.partidasAteSegurar = null;
      b.analise.comecar();
      await esperar(tester);
      await _ateOFim(tester, find.textContaining('o normal de gente'));
      final telaDaAnalise = tester.element(chave('cartao-dos-normais'));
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

  testWidgets(
    'num celular comum: o eixo com as duas pontas, a linha no lugar do '
    'rating e a coluna do nome com 164',
    (tester) async {
      final b = _bancada();
      await b.abrir(
        tester,
        Brightness.light,
        guardadas: guardadasDosDois(partidasDaAnalise()),
        tamanho: _celular,
        fonte: 1,
      );
      await b.analise.pedir();
      b.analise.comecar();
      await esperar(tester);
      b.fluxo.abrirAnalise(b.contexto);
      await esperar(tester);
      for (final numero in ['1000', '1500', '2200']) {
        expect(find.text(numero), findsOneWidget, reason: numero);
      }
      final linha = tester.getRect(chave('medida-abertura'));
      final barra = tester.getRect(find.text('Rating no Lichess'));
      expect(barra.left - linha.left, 164);
      // 1500 fica a 5/12 da escala de 1000 a 2200.
      final largura = linha.width - 164 - 24;
      final doRating = tester.getCenter(chave('linha-do-rating')).dx;
      expect(doRating, closeTo(barra.left + largura * 5 / 12, 0.1));
      expect(
        tester.getCenter(chave('rating-da-pessoa')).dx,
        closeTo(doRating, 0.6),
      );
      // Atravessa as duas linhas.
      final tracejado = tester.getRect(chave('linha-do-rating'));
      expect(tracejado.top, lessThanOrEqualTo(linha.top));
      expect(
        tracejado.bottom,
        greaterThanOrEqualTo(
          tester.getRect(chave('medida-errosGraves')).bottom,
        ),
      );
      expect(linha.height, 44);
      await tester.ensureVisible(chave('medida-relogio'));
      expect(tester.getSize(chave('medida-relogio')).height, 58);
      await b.fechar(tester);
    },
  );

  testWidgets('rating fora da escala: a linha encosta na ponta, com o número '
      'certo no lugar dela; estimado, a legenda diz', (tester) async {
    for (final (rating, estimado, some, fica) in [
      (850, false, '1000', '2200'),
      (2450, false, '2200', '1000'),
      (3000, true, '2200', '1000'),
    ]) {
      final b = _bancada();
      final partidas = [
        for (final (n, p) in partidasDaAnalise(quantas: 40).indexed)
          partida(
            site: estimado ? SiteDePartidas.chessCom : SiteDePartidas.lichess,
            lances: p.sans.join(' '),
            data: p.data,
            cor: n.isEven ? CorDoRepertorio.brancas : CorDoRepertorio.pretas,
            meuRating: rating,
          ),
      ];
      await b.abrir(
        tester,
        Brightness.light,
        guardadas: guardadasDosDois(partidas),
        tamanho: _celular,
        fonte: 1,
      );
      await b.analise.pedir();
      b.analise.comecar();
      await esperar(tester);
      b.fluxo.abrirAnalise(b.contexto);
      await esperar(tester);
      expect(
        texto(tester, 'rating-da-pessoa'),
        // 760 + 0,66 × 3000 = 2740.
        estimado ? '2740' : '$rating',
      );
      expect(find.text(some), findsNothing);
      expect(find.text(fica), findsOneWidget);
      expect(
        find.textContaining('seu rating, estimado', findRichText: true),
        estimado ? findsOneWidget : findsNothing,
      );
      final linha = tester.getRect(chave('medida-abertura'));
      final doRating = tester.getCenter(chave('linha-do-rating')).dx;
      expect(
        doRating,
        closeTo(rating < 1000 ? linha.left + 164 : linha.right - 24, 0.1),
      );
      await b.fechar(tester);
    }
  });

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
