// A lista "Lances para rever" e a posição de cada um (T22), pela tela do treino
// e com o banco e o estudo de mentira: etiquetas, setas, guardar, DESFAZER, as
// avaliações com outra tela por cima e o que cabe na tela. No app inteiro, com
// banco e montagem: treino_rever_no_app_test.dart.
import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Square;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/erro_do_motor.dart';
import 'package:icheckmate/telas/cartao_de_repertorio.dart';
import 'package:icheckmate/telas/estudo_vista.dart' show corDasSetas;
import 'package:icheckmate/telas/treino_lista.dart';
import 'package:icheckmate/telas/treino_posicao.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/arvore_com_planos.dart';
import '../apoio/arvore_de_teste.dart';
import '../apoio/caro_kann_do_treino.dart';
import '../apoio/motor_falso.dart';
import '../apoio/roboto.dart';
import '../apoio/tela_do_treino_de_teste.dart';

const _antes = 'e4 c6 d4 d5 Nc3 dxe4 Nxe4';

/// 1… e5 perde 1 peão; 4… Bf5 também é bom.
Map<String, List<RespostaDoMotor>> get _respostas => {
  chaveDepoisDe('e4'): const [(30, 'c7c5 g1f3')],
  chaveDepoisDe('e4 e5'): const [(130, 'g1f3')],
  chaveDepoisDe(_antes): const [(30, 'g8f6 e4f6')],
  chaveDepoisDe('$_antes Bf5'): const [(40, 'e4g3')],
};

final _arvore = caroKannDoTreino();
int _id(String san) => _arvore.lances.singleWhere((l) => l.san == san).id;

final _c6 = 'rever-${_id('c6')}';
final _d5 = 'rever-${_id('d5')}';
final _nf6 = 'rever-${_id('Nf6')}';

/// No fim, com o 1… c6 errado (jogou 1… e5), o 2… d5 com dica e o 4… Nf6
/// errado, com o 4… Bf5 marcado (ou não).
Future<TreinoDeTeste> _treinado(
  WidgetTester tester, {
  bool marcar = true,
  MotorFalso? motor,
  bool comMontagem = true,
  Size tamanho = const Size(411, 850),
  double fonte = 1,
  String? familia,
}) async {
  final t = TreinoDeTeste(tester, _arvore)
    ..motor = motor ?? MotorFalso(respostas: _respostas)
    ..comMontagem = comMontagem;
  await t.abrir(
    tamanho: tamanho,
    fonte: fonte,
    familia: familia,
    base: aberturasDoCaroKann,
  );
  await t.passar(200);
  await t.jogar('e7e5');
  await t.jogarTodos(['c7c6']);
  await t.tocar('treino-dica');
  await t.jogarTodos(['d7d5', 'd5e4']);
  await t.jogar('c8f5');
  await t.passar(0);
  if (marcar) await t.tocar('treino-marcar');
  await t.jogarTodos(['g8f6']);
  await t.tocar('treino-fechar');
  return t;
}

Future<void> _fechar(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox.shrink());

/// Os textos de um item da lista, de cima para baixo.
List<String> _textos(WidgetTester tester, String item) => [
  for (final t in tester.widgetList<Text>(
    find.descendant(of: chave(item), matching: find.byType(Text)),
  ))
    t.data ?? t.textSpan!.toPlainText(),
];

const _verde = 'verde', _azul = 'azul', _vermelha = 'vermelha';

/// A cor e a casa de cada seta.
List<(String, Square)> _setas(Iterable<Shape> formas) => [
  for (final seta in formas.cast<Arrow>())
    (
      switch (seta.color.toARGB32() & 0xFFFFFF) {
        0x15781B => _verde,
        0x1565C0 => _azul,
        0xC62828 => _vermelha,
        final outra => '$outra',
      },
      seta.dest,
    ),
];

List<(String, Square)> _setasDoItem(WidgetTester tester, String item) => _setas(
  tester
      .widget<MiniTabuleiro>(
        find.descendant(of: chave(item), matching: find.byType(MiniTabuleiro)),
      )
      .formas,
);

List<(String, Square)> _setasDaPosicao(WidgetTester tester) =>
    _setas(tester.widget<Chessboard>(chave('posicao-tabuleiro')).shapes);

/// As linhas dos dois lances, com o selo da segunda.
List<String> _linhas(WidgetTester tester) => [
  for (final t in tester.widgetList<Text>(
    find.descendant(
      of: find.byType(TelaDaPosicaoParaRever),
      matching: find.byType(Text),
    ),
  ))
    if (t.textSpan?.toPlainText() ?? t.data! case final texto
        when texto.contains(' · ') ||
            texto == 'Também é bom' ||
            texto.contains('perde') ||
            texto.startsWith('✓'))
      texto,
];

void main() {
  group('a lista', () {
    testWidgets('os marcados primeiro, com as setas, o ícone, a variante e a '
        'etiqueta', (tester) async {
      final t = await _treinado(tester);
      expect(find.text('1 marcado por você'), findsOneWidget);
      await t.tocarEEsperar('fim-lista');
      expect(find.text('MARCADOS POR VOCÊ (1)'), findsOneWidget);
      expect(find.text('OUTROS (2)'), findsOneWidget);
      final alturas = [
        for (final c in [_nf6, _c6, _d5]) tester.getTopLeft(chave(c)).dy,
      ];
      expect(alturas, [...alturas]..sort());
      expect(_textos(tester, _nf6), [
        '4… Nf6', 'Caro-Kann Defense', 'você jogou 4… Bf5', //
        'Também é bom',
      ]);
      expect(_textos(tester, _c6), [
        '1… c6', 'Caro-Kann Defense', 'você jogou 1… e5', //
        'Imprecisão · perde 1.0',
      ]);
      expect(_textos(tester, _d5), ['2… d5', 'Caro-Kann Defense', 'com dica']);
      expect(_setasDoItem(tester, _nf6), [
        (_verde, Square.f6), (_azul, Square.f5), //
      ]);
      expect(_setasDoItem(tester, _c6), [
        (_verde, Square.c6), (_vermelha, Square.e5), //
      ]);
      expect(_setasDoItem(tester, _d5), [(_verde, Square.d5)]);
      expect(find.text('Repetir os 3'), findsOneWidget);
      await _fechar(tester);
    });

    testWidgets('sem marcados, sem títulos', (tester) async {
      final t = await _treinado(tester, marcar: false);
      expect(find.text('Um toque abre a posição'), findsOneWidget);
      await t.tocarEEsperar('fim-lista');
      expect(find.textContaining('MARCADOS'), findsNothing);
      expect(find.textContaining('OUTROS'), findsNothing);
      expect(find.textContaining('você jogou'), findsNWidgets(2));
      await _fechar(tester);
    });

    testWidgets('todos marcados: só o primeiro título', (tester) async {
      final t = TreinoDeTeste(tester, _arvore)
        ..motor = MotorFalso(responderTudo: true);
      await t.abrir();
      await t.passar(200);
      await t.jogar('e7e5');
      await t.passar(0);
      await t.tocar('treino-marcar');
      await t.jogarTodos(['c7c6']);
      await t.tocar('treino-fechar');
      await t.tocarEEsperar('fim-lista');
      expect(find.text('MARCADOS POR VOCÊ (1)'), findsOneWidget);
      expect(find.textContaining('OUTROS'), findsNothing);
      await _fechar(tester);
    });

    testWidgets('as que faltam se calculam na ordem da lista, uma por vez; a '
        'da posição aberta passa na frente', (tester) async {
      // No treino nada responde: os dois lances chegam à lista sem avaliação.
      final motor = MotorFalso(responderTudo: true, segurar: true);
      final t = await _treinado(tester, marcar: false, motor: motor);
      expect(motor.abertos, isEmpty);
      await t.tocarEEsperar('fim-lista');
      expect(_textos(tester, _c6).last, '…');
      expect(_textos(tester, _nf6).last, '…');
      expect(_setasDoItem(tester, _c6).last, (_azul, Square.e5));
      expect(motor.abertos.single.$1, chaveDepoisDe('e4'));
      motor.mandar(const [(30, 'e7e5')], terminou: true);
      await t.passar(0);
      expect(_textos(tester, _c6).last, 'Também é bom', reason: 'o melhor');
      expect(_textos(tester, _nf6).last, '…');
      expect(motor.abertos.single.$1, chaveDepoisDe(_antes));
      await t.tocar('rever-voltar');
      await t.passar(500);
      expect(motor.abertos, isEmpty, reason: 'a lista saiu');

      // De novo: o que chegou ficou, e só o que falta se calcula.
      await t.tocarEEsperar('fim-lista');
      expect(_textos(tester, _c6).last, 'Também é bom');
      expect(motor.abertos.single.$1, chaveDepoisDe(_antes));
      await _fechar(tester);
      expect(motor.vezesDesligado, 1);
    });

    testWidgets('o Stockfish falha no meio: as que chegaram ficam, somem as '
        'que faltam, com um erro só; a próxima abertura tenta de novo', (
      tester,
    ) async {
      final motor = MotorFalso(responderTudo: true, segurar: true);
      final t = await _treinado(tester, marcar: false, motor: motor);
      await t.tocarEEsperar('fim-lista');
      motor
        ..mandar(const [(30, 'e7e5')], terminou: true)
        ..falhar = true;
      final relatados = <FlutterErrorDetails>[];
      final doTeste = FlutterError.onError;
      FlutterError.onError = relatados.add;
      await t.passar(0);
      await t.passar(0);
      FlutterError.onError = doTeste;
      expect(relatados.single.exception, isA<ErroDoMotor>());
      expect(_textos(tester, _c6).last, 'Também é bom');
      expect(_textos(tester, _nf6).last, 'você jogou 4… Bf5');

      // Na posição: quem tem avaliação guarda; quem não tem, só o estudo.
      await t.tocarEEsperar(_nf6);
      expect(chave('posicao-guardar'), findsNothing);
      expect(chave('posicao-estudo'), findsOneWidget);
      expect(_linhas(tester).last, '4… Bf5 · o que você jogou');
      await t.tocar('posicao-anterior');
      await t.tocar('posicao-anterior');
      expect(t.ligado('posicao-guardar'), isTrue);
      await t.tocarEEsperar('posicao-voltar');
      await t.tocarEEsperar('rever-voltar');

      motor
        ..falhar = false
        ..segurar = false;
      await t.tocarEEsperar('fim-lista');
      expect(_textos(tester, _nf6).last, 'Também é bom');
      await _fechar(tester);
    });
  });

  group('a posição', () {
    testWidgets('‹ › seguem a lista; bom, ruim e com dica: o que cada um '
        'mostra e deixa fazer', (tester) async {
      final t = await _treinado(tester);
      await t.tocarEEsperar('fim-lista');
      await tester.tap(chave(_nf6));
      await tester.tap(chave(_nf6), warnIfMissed: false);
      await t.passar(500);
      await t.passar(500);
      expect(
        find.byType(TelaDaPosicaoParaRever, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.text('1 de 3'), findsOneWidget);
      expect(find.text('Caro-Kann Defense'), findsWidgets);
      expect(
        t.texto('posicao-lances'),
        '1. e4 c6 2. d4 d5 3. Nc3 dxe4 4. Nxe4',
      );
      expect(tester.getSize(chave('posicao-tabuleiro')).width, 411);
      expect(_linhas(tester), [
        '4… Nf6 · o do seu repertório',
        '4… Bf5 · o que você jogou',
        'Também é bom',
      ]);
      expect(_setasDaPosicao(tester), [
        (_verde, Square.f6), (_azul, Square.f5), //
      ]);
      expect(find.text('Guardar 4… Bf5 também'), findsOneWidget);
      expect(t.ligado('posicao-guardar'), isTrue);

      bool anda(String c) =>
          tester.widget<IconButton>(chave(c)).onPressed != null;
      expect(
        (anda('posicao-anterior'), anda('posicao-proxima')),
        (false, true),
      );
      // Dois toques no mesmo quadro andam um só.
      await tester.tap(chave('posicao-proxima'));
      await tester.tap(chave('posicao-proxima'));
      await tester.pump();
      expect(find.text('2 de 3'), findsOneWidget);
      expect(_linhas(tester), [
        '1… c6 · o do seu repertório',
        '1… e5 · o que você jogou',
        'Imprecisão · perde 1.0',
      ]);
      expect(_setasDaPosicao(tester).last, (_vermelha, Square.e5));
      expect(chave('posicao-guardar'), findsNothing);
      expect(chave('posicao-montar'), findsNothing);
      expect(chave('posicao-estudo'), findsOneWidget);

      await t.tocar('posicao-proxima');
      expect(_linhas(tester), ['2… d5 · o do seu repertório']);
      expect(chave('posicao-guardar'), findsNothing);
      expect(
        (anda('posicao-anterior'), anda('posicao-proxima')),
        (true, false),
      );
      await _fechar(tester);
    });

    testWidgets('"Guardar" fica apagado até a avaliação, que passa na '
        'frente', (tester) async {
      final motor = MotorFalso(responderTudo: true, segurar: true);
      final t = await _treinado(tester, marcar: false, motor: motor);
      await t.tocarEEsperar('fim-lista');
      expect(motor.abertos.single.$1, chaveDepoisDe('e4'));
      await t.tocarEEsperar(_nf6);
      expect(motor.abertos.single.$1, chaveDepoisDe(_antes));
      expect(t.ligado('posicao-guardar'), isFalse);
      motor.mandar(const [(30, 'c8f5')], terminou: true);
      await t.passar(0);
      expect(t.ligado('posicao-guardar'), isTrue);
      // Os outros continuam, com esta tela por cima da lista.
      expect(motor.abertos.single.$1, chaveDepoisDe('e4'));
      await _fechar(tester);
    });

    testWidgets('guardar: a linha, o ✓, as duas setas verdes e o botão da '
        'montagem; DESFAZER volta, na lista também', (tester) async {
      final t = await _treinado(tester);
      await t.tocarEEsperar('fim-lista');
      await t.tocarEEsperar(_nf6);
      await tester.tap(chave('posicao-guardar'));
      await tester.tap(chave('posicao-guardar'));
      await t.passar(0);
      await t.passar(400);
      expect(t.gravacoes, 1);
      expect(find.text('4… Bf5 guardado.'), findsOneWidget);
      expect(_linhas(tester), [
        '4… Nf6 · o do seu repertório',
        '4… Bf5 · agora também no seu repertório',
        '✓ Guardado',
      ]);
      expect(_setasDaPosicao(tester), [
        (_verde, Square.f6), (_verde, Square.f5), //
      ]);
      expect(_setasDaPosicao(tester).map((s) => s.$1).toSet(), {_verde});
      expect(
        (tester.widget<Chessboard>(chave('posicao-tabuleiro')).shapes.last
                as Arrow)
            .color,
        corDasSetas,
      );
      expect(chave('posicao-guardar'), findsNothing);
      // O aviso fica por cima dos botões, que continuam tocáveis.
      for (final c in ['posicao-estudo', 'posicao-montar']) {
        expect(chave(c).hitTestable(), findsOneWidget, reason: c);
      }
      expect(
        tester.getRect(find.byType(SnackBar).last).bottom,
        lessThanOrEqualTo(tester.getRect(chave('posicao-montar')).top),
      );

      // ‹ › não o tiram.
      await t.tocar('posicao-proxima');
      await t.tocar('posicao-anterior');
      expect(find.text('DESFAZER'), findsOneWidget);
      await tester.tap(find.text('DESFAZER'));
      await t.passar(0);
      await t.passar(400);
      expect(_linhas(tester).skip(1), [
        '4… Bf5 · o que você jogou', 'Também é bom', //
      ]);
      expect(_setasDaPosicao(tester).last, (_azul, Square.f5));
      expect(t.ligado('posicao-guardar'), isTrue);
      expect(t.arvore.lances, hasLength(_arvore.lances.length));

      // Guardado de novo: o aviso sai ao voltar, também pelo Android, e a seta
      // da lista fica verde. O resto do item não muda.
      await t.tocar('posicao-guardar');
      await t.passar(400);
      expect(find.text('DESFAZER'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await t.passar(500);
      await t.passar(500);
      expect(find.text('DESFAZER'), findsNothing);
      expect(find.byType(TelaDaPosicaoParaRever), findsNothing);
      expect(find.byType(TelaDeRever), findsOneWidget);
      expect(_setasDoItem(tester, _nf6), [
        (_verde, Square.f6), (_verde, Square.f5), //
      ]);
      expect(_textos(tester, _nf6).skip(2), [
        'você jogou 4… Bf5', 'Também é bom', //
      ]);
      await _fechar(tester);
    });

    testWidgets('o DESFAZER some em 5 s e ao abrir o estudo e a montagem; dois '
        'toques abrem uma montagem só, da posição depois do lance', (
      tester,
    ) async {
      final t = await _treinado(tester);
      await t.tocarEEsperar('fim-lista');
      await t.tocarEEsperar(_nf6);
      await t.tocar('posicao-guardar');
      await t.passar(400);
      expect(find.text('DESFAZER'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('DESFAZER'), findsNothing);

      await t.tocar('posicao-proxima');
      await t.tocar('posicao-anterior');
      var volta = Completer<void>();
      t.naMontagem = () => volta.future;
      await tester.tap(chave('posicao-montar'));
      await tester.tap(chave('posicao-montar'));
      await t.passar(0);
      expect(
        [for (final l in t.montagens.single.lances) l.san].join(' '),
        '$_antes Bf5',
      );
      volta.complete();
      await t.passar(0);

      // Desfeito por fora e guardado de novo, com o aviso na tela.
      t.arvore = _arvore;
      volta = Completer<void>();
      t.noEstudo = () => volta.future;
      await t.tocar('posicao-estudo');
      volta.complete();
      await t.passar(0);
      expect(t.estudosAbertos.single.lances.last.san, 'Nxe4');
      await t.tocar('posicao-guardar');
      await t.passar(400);
      expect(find.text('DESFAZER'), findsOneWidget);
      t.noEstudo = null;
      await t.tocar('posicao-estudo');
      await t.passar(400);
      expect(find.text('DESFAZER'), findsNothing);
      await _fechar(tester);
    });

    testWidgets('a gravação falha: o aviso e o Diagnóstico; o DESFAZER que '
        'não dá mais, também', (tester) async {
      final t = await _treinado(tester);
      await t.tocarEEsperar('fim-lista');
      await t.tocarEEsperar(_nf6);
      final relatados = <FlutterErrorDetails>[];
      final doTeste = FlutterError.onError;
      FlutterError.onError = relatados.add;
      t.aoGuardar = () => throw StateError('disco');
      await t.tocar('posicao-guardar');
      await t.passar(400);
      FlutterError.onError = doTeste;
      expect('${relatados.single.context}', contains('gravarLance'));
      expect(
        find.text('Não foi possível salvar. Tente de novo.'),
        findsOneWidget,
      );
      expect(t.ligado('posicao-guardar'), isTrue);

      t.aoGuardar = null;
      await t.tocar('posicao-guardar');
      await t.passar(400);
      t.arvore = _arvore; // já saiu
      await tester.tap(find.text('DESFAZER'));
      await t.passar(0);
      await t.passar(400);
      expect(
        find.text('Não deu para desfazer: o repertório mudou depois.'),
        findsOneWidget,
      );
      await _fechar(tester);
    });

    testWidgets('a tela fechada antes de a gravação acabar: nenhum aviso', (
      tester,
    ) async {
      final t = await _treinado(tester);
      await t.tocarEEsperar('fim-lista');
      await t.tocarEEsperar(_nf6);
      final grava = Completer<void>();
      t.aoGuardar = () => grava.future;
      await t.tocar('posicao-guardar');
      await t.tocarEEsperar('posicao-voltar');
      grava.complete();
      await t.passar(400);
      expect(find.byType(SnackBar), findsNothing);
      expect(_setasDoItem(tester, _nf6).last, (_verde, Square.f5));
      await _fechar(tester);
    });

    testWidgets('com o estudo e a montagem por cima, as avaliações param, e '
        'continuam na volta', (tester) async {
      final motor = MotorFalso(responderTudo: true, segurar: true);
      final t = await _treinado(tester, marcar: false, motor: motor);
      await t.tocarEEsperar('fim-lista');
      await t.tocarEEsperar(_nf6);
      motor.mandar(const [(30, 'c8f5')], terminou: true);
      await t.passar(0);
      final volta = Completer<void>();
      t
        ..noEstudo = (() => volta.future)
        ..naMontagem = (() => expect(motor.abertos, isEmpty));
      expect(motor.abertos, hasLength(1));
      await t.tocar('posicao-estudo');
      expect(motor.abertos, isEmpty);
      volta.complete();
      await t.passar(0);
      expect(motor.abertos, hasLength(1));
      await t.tocar('posicao-guardar');
      await t.passar(400);
      expect(motor.abertos, hasLength(1), reason: 'guardar não as para');
      await t.tocar('posicao-montar');
      await t.passar(0);
      expect(t.montagens, hasLength(1));
      expect(motor.abertos, hasLength(1));
      await _fechar(tester);
    });

    testWidgets('lance bom que repete uma posição: só o estudo, e o porquê', (
      tester,
    ) async {
      final t = TreinoDeTeste(
        tester,
        arvoreDasLinhas(const ['Nf3 Nf6 Ng1 e6 e4']),
      )..motor = MotorFalso(responderTudo: true);
      await t.abrir();
      await t.passar(200);
      await t.jogarTodos(['g8f6']);
      await t.jogar('f6g8');
      await t.jogarTodos(['e7e6']);
      await t.tocar('treino-fechar');
      await t.tocarEEsperar('fim-lista');
      await tester.tap(find.text('2… e6'));
      await t.passar(500);
      await t.passar(500);
      expect(_linhas(tester).last, 'Também é bom');
      expect(
        t.texto('posicao-repete'),
        'Esse lance repete uma posição anterior e não entra no repertório.',
      );
      expect(chave('posicao-guardar'), findsNothing);
      expect(chave('posicao-montar'), findsNothing);
      await _fechar(tester);
    });

    testWidgets('sem montagem, não há "Montar daqui com ajuda"', (
      tester,
    ) async {
      final t = await _treinado(tester, comMontagem: false);
      await t.tocarEEsperar('fim-lista');
      await t.tocarEEsperar(_nf6);
      await t.tocar('posicao-guardar');
      await t.passar(400);
      expect(_linhas(tester).last, '✓ Guardado');
      expect(chave('posicao-montar'), findsNothing);
      await _fechar(tester);
    });

    testWidgets('guardar não muda o treino em pausa: "Continuar" segue na '
        'mesma pergunta, com os mesmos lances', (tester) async {
      final t = await _treinado(tester);
      await t.tocarEEsperar('fim-lista');
      await t.tocarEEsperar(_nf6);
      await t.tocar('posicao-guardar');
      await t.passar(400);
      await t.tocarEEsperar('posicao-voltar');
      await t.tocarEEsperar('rever-voltar');
      expect(t.texto('fim-resumo'), 'Parou em 4 de 8 lances seus');
      expect(find.text('1 marcado por você'), findsOneWidget);
      await t.tocar('fim-continuar');
      await t.passar(600);
      expect(t.mensagem, startsWith('As brancas jogaram 5. Nxf6+.'));
      expect(t.placar, 'Linha 1 de 2 | 1 | 3 | faltam 4 lances');
      await _fechar(tester);
    });

    testWidgets('num passo de plano, só o estudo', (tester) async {
      final plano = arvoreComPlanos(const [linhaComPlano]);
      final t = TreinoDeTeste(tester, plano)
        ..motor = MotorFalso(responderTudo: true);
      await t.abrir(comeco: linhaDe(plano, linhaAntesDoPlano));
      await t.passar(600);
      await t.jogar('c8g4');
      await t.jogar('c5a7');
      await t.passar(600);
      await t.tocar('treino-fechar');
      await t.tocarEEsperar('fim-lista');
      final ba7 = plano.lances.singleWhere((l) => l.san == 'Ba7').id;
      expect(_textos(tester, 'rever-$ba7').last, startsWith('você jogou'));
      await t.tocarEEsperar('rever-$ba7');
      expect(_linhas(tester), hasLength(2));
      expect(chave('posicao-guardar'), findsNothing);
      expect(chave('posicao-estudo'), findsOneWidget);
      expect(t.motor.pedidos, isEmpty);
      await _fechar(tester);
    });
  });

  group('o que cabe na tela', () {
    testWidgets('360 × 780 com as barras do Android: três itens inteiros, e '
        'na posição tudo sem rolar', (tester) async {
      await carregarRoboto(tester);
      tester.view.padding = const FakeViewPadding(top: 32, bottom: 48);
      final t = await _treinado(
        tester,
        tamanho: const Size(360, 780),
        familia: robotoDosTestes,
      );
      await t.tocarEEsperar('fim-lista');
      expect(tester.takeException(), isNull);
      final lista = tester.getRect(
        find.descendant(
          of: find.byType(TelaDeRever),
          matching: find.byType(ListView),
        ),
      );
      for (final c in [_nf6, _c6, _d5]) {
        final r = tester.getRect(chave(c));
        expect(r.top, greaterThanOrEqualTo(lista.top), reason: c);
        expect(r.bottom, lessThanOrEqualTo(lista.bottom), reason: c);
      }
      expect(
        tester.getRect(chave('rever-repetir')).bottom,
        lessThanOrEqualTo(780 - 48),
      );
      await t.tocarEEsperar(_nf6);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(chave('posicao-tabuleiro')).width, 360);
      final embaixo = tester.getRect(chave('posicao-guardar'));
      expect(embaixo.bottom, lessThanOrEqualTo(780 - 48));
      expect(
        tester.getRect(find.text('Também é bom')).bottom,
        lessThanOrEqualTo(embaixo.top),
      );
      await _fechar(tester);
    });

    testWidgets('320 × 640 com a letra 1,3 e deitado: nada estoura, e se '
        'alcança tudo', (tester) async {
      await carregarRoboto(tester);
      final t = await _treinado(
        tester,
        tamanho: const Size(320, 640),
        fonte: 1.3,
        familia: robotoDosTestes,
      );
      Future<void> nosDois(List<String> chaves) async {
        for (final tamanho in const [Size(320, 640), Size(640, 320)]) {
          tester.view.physicalSize = tamanho;
          await t.passar(0);
          expect(tester.takeException(), isNull, reason: '$tamanho');
          for (final c in chaves) {
            expect(
              chave(c).hitTestable(),
              findsOneWidget,
              reason: '$c em $tamanho',
            );
          }
        }
        tester.view.physicalSize = const Size(320, 640);
        await t.passar(0);
      }

      await tester.scrollUntilVisible(chave('fim-lista'), 80);
      await t.tocarEEsperar('fim-lista');
      await nosDois(['rever-repetir', _nf6]);
      await t.tocarEEsperar(_nf6);
      await nosDois(['posicao-estudo', 'posicao-guardar']);
      await t.tocar('posicao-guardar');
      await t.passar(400);
      await nosDois(['posicao-estudo', 'posicao-montar']);
      await tester.scrollUntilVisible(
        find.text('✓ Guardado'),
        50,
        scrollable: find
            .descendant(
              of: find.byType(TelaDaPosicaoParaRever),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await _fechar(tester);
    });
  });
}
