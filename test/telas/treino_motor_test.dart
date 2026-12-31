// O motor no treino (E01b, E02b), com um motor falso: quando abre, conta como
// "com dica", pausa e se fecha; a escolha guardada das outras telas; e o que
// cabe na tela.
import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/erro_do_motor.dart';
import 'package:icheckmate/dominio/proxima_linha.dart';
import 'package:icheckmate/dominio/uso_do_motor.dart';
import 'package:icheckmate/telas/motor_bloco.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/arvore_de_teste.dart';
import '../apoio/caro_kann_do_treino.dart';
import '../apoio/motor_falso.dart';
import '../apoio/roboto.dart';
import '../apoio/tela_do_treino_de_teste.dart';
import '../apoio/treino_no_app.dart' as app;

final _d4 = chaveDepoisDe('e4 c6 d4');
const _antesDoExf6 = 'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+';
final _exf6 = chaveDepoisDe('$_antesDoExf6 exf6');
final _bd6 = chaveDepoisDe('$_antesDoExf6 exf6 c3 Bd6');

const _emD4 = <RespostaDoMotor>[
  (40, 'd7d5 e4e5 c8f5 h2h4 h7h5 c2c4 e7e6'),
  (70, 'g7g6 c2c4 d7d6 b1c3 g8f6 g1f3 f8g7'),
  (80, 'd7d6 b1c3 g7g6 a2a4 f8g7 f2f4 a7a5'),
  (90, 'g8f6 e4e5'),
  (95, 'e7e6 c2c4'),
];

final _respostas = <String, List<RespostaDoMotor>>{
  chaveDepoisDe('e4'): const [
    (30, 'c7c5 g1f3 d7d6 d2d4 c5d4 f3d4 g8f6'),
    (32, 'e7e5 g1f3 b8c6 f1b5 a7a6 b5a4 g8f6'),
    (36, 'c7c6 d2d4 d7d5 b1c3 d5e4 c3e4 c8f5'),
  ],
  _d4: _emD4,
  _exf6: const [
    (20, 'c2c3 f8d6 f1d3 e8g8 d1c2 f8e8 g1e2'),
    (18, 'f1c4 d8e7 d1e2 c8e6'),
    (15, 'g1f3 f8d6 f1e2 e8g8 e1g1'),
  ],
  _bd6: const [
    (20, 'f1d3 e8g8 d1c2 f8e8 g1e2 h7h5 e1g1'),
    (18, 'f1c4 e8g8 g1e2 f8e8 e1g1'),
    (15, 'g1f3 e8g8 f1e2 f8e8 e1g1'),
  ],
};

const _comOMotor =
    'Com o motor aberto, este lance conta como “com dica”. Qual é o seu lance?';

int _linhas() {
  var n = 0;
  while (chave('motor-linha-$n').evaluate().isNotEmpty) {
    n++;
  }
  return n;
}

bool _aberto() => chave('motor-barra').evaluate().isNotEmpty;

/// O ícone aceita toque.
bool _disponivel(WidgetTester tester) =>
    tester.widget<IconButton>(chave('motor')).onPressed != null;

Future<TreinoDeTeste> _abrir(
  WidgetTester tester, {
  ArvoreDoRepertorio? arvore,
  bool segurar = false,
  void Function(Preferencias)? preparar,
}) async {
  final t = TreinoDeTeste(tester, arvore ?? caroKannDoTreino())
    ..motor = MotorFalso(respostas: _respostas, segurar: segurar);
  preparar?.call(t.preferencias);
  await t.abrir();
  await t.passar(200);
  return t;
}

Future<void> _fechar(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox.shrink());

Future<void> _ligar(TreinoDeTeste t) async {
  await t.tocar('motor');
  await t.passar(0);
}

void main() {
  testWidgets('ligar na pergunta: barra, 3 linhas, mensagem e ✗ na hora; sem '
      'seta, e tocar numa linha não joga; responder o fecha na vez do app', (
    tester,
  ) async {
    final t = await _abrir(
      tester,
      preparar: (p) => p
        ..motorLigado = true
        ..linhasDoMotor = 5,
    );
    // A escolha das outras telas não vale aqui.
    expect(_aberto(), isFalse);
    expect(t.motor.pedidos, isEmpty);
    await t.jogarTodos(['c7c6']);
    expect(t.placar, startsWith('Linha 1 de 2 | 1 | 0'));

    await _ligar(t);
    expect(_aberto(), isTrue);
    expect(_linhas(), 3);
    expect(t.motor.pedidos.single, (chave: _d4, linhas: 3, segundos: 15));
    expect(t.motor.usos, [UsoDoMotor.treinar]);
    expect(find.textContaining('2… d5'), findsOneWidget);
    expect(t.mensagem, _comOMotor);
    expect(t.placar, startsWith('Linha 1 de 2 | 1 | 1'));
    expect(t.tabuleiro.shapes, isEmpty);
    final antes = t.pecas;
    await t.tocar('motor-linha-0');
    expect(t.pecas, antes);
    expect(find.byIcon(Icons.add_circle_outline), findsNothing);

    // Errar não o fecha; desligar e ligar na mesma pergunta não conta outra.
    await t.jogar('g7g6');
    expect(_aberto(), isTrue);
    expect(t.mensagem, startsWith('2… g6 não está neste repertório.'));
    await t.tocar('motor');
    expect(_aberto(), isFalse);
    await _ligar(t);
    expect(t.mensagem, startsWith('2… g6 não está neste repertório.'));
    expect(t.placar, startsWith('Linha 1 de 2 | 1 | 1'));

    await t.jogar('d7d5');
    expect(_aberto(), isFalse);
    expect(_disponivel(tester), isFalse); // a vez do app
    await t.passar(600);
    expect(_aberto(), isFalse);
    expect(_disponivel(tester), isTrue);
    expect(t.placar, startsWith('Linha 1 de 2 | 1 | 1'));
    // De novo, conta de novo.
    await _ligar(t);
    expect(t.placar, startsWith('Linha 1 de 2 | 1 | 2'));
    expect(t.preferencias.motorLigado, isTrue);
    await _fechar(tester);
    expect(t.motor.vezesDesligado, 0);
    expect(t.motor.abertos, isEmpty);
  });

  testWidgets('no comentário e no fim da linha não conta; "Seguir" e "Próxima '
      'linha" o fecham, também direto numa pergunta', (tester) async {
    final t = await _abrir(tester);
    await t.jogarTodos(['c7c6', 'd7d5', 'd5e4', 'g8f6']);
    await t.jogar('e7f6');
    await _ligar(t);
    expect(t.motor.pedidos.single.chave, _exf6);
    expect(find.textContaining('6. c3'), findsOneWidget);
    expect(find.text(comentarioDoExf6), findsOneWidget);
    expect(t.placar, startsWith('Linha 1 de 2 | 5 | 0'));
    await t.tocar('treino-seguir');
    expect(_aberto(), isFalse);
    await t.passar(300);
    expect(t.mensagem, startsWith('As brancas jogaram 6. c3.'));
    expect(_aberto(), isFalse);

    // Aberto na pergunta, segue aberto no fim da linha, na posição nova.
    await _ligar(t);
    expect(t.placar, startsWith('Linha 1 de 2 | 5 | 1'));
    await t.jogar('f8d6');
    await t.passar(0);
    expect(_aberto(), isTrue);
    expect(t.motor.pedidos.last.chave, _bd6);
    await t.tocar('motor');
    await _ligar(t);
    expect(t.placar, startsWith('Linha 1 de 2 | 5 | 1'));
    expect(t.mensagem, startsWith('Linha completa.'));

    // A bifurcação já é uma pergunta: sem a vez do app no meio.
    await t.tocar('treino-seguir');
    expect(t.quemMove, PlayerSide.black);
    expect(_aberto(), isFalse);
    expect(t.mensagem, startsWith('As brancas jogaram 5. Nxf6+.'));

    // Com o motor aberto, o ✕ leva ao fim; "Continuar" volta com ele fechado,
    // e dois toques rápidos não o ligam.
    await _ligar(t);
    expect(t.placar, startsWith('Linha 2 de 2 | 5 | 2'));
    await t.tocar('treino-fechar');
    await t.passar(500);
    expect(t.motor.abertos, isEmpty);
    await t.tocar('fim-continuar');
    await t.tocar('motor');
    expect(_aberto(), isFalse);
    await t.passar(400);
    expect(t.placar, startsWith('Linha 2 de 2 | 5 | 2'));
    await _ligar(t);
    expect(_aberto(), isTrue);
    expect(t.preferencias.motorLigado, isFalse);
    expect(t.motor.vezesDesligado, 0);
    await _fechar(tester);
    expect(t.motor.vezesDesligado, 1);
  });

  testWidgets('do começo, a repetição não tem motor; sem o abrir, sair não '
      'desliga nada', (tester) async {
    final t = await _abrir(
      tester,
      preparar: (p) => p.proximaLinha = ProximaLinha.comeco,
    );
    await t.jogarTodos(['c7c6', 'd7d5', 'd5e4', 'g8f6']);
    await t.jogar('e7f6');
    await t.tocar('treino-seguir');
    await t.jogar('f8d6');
    await t.tocar('treino-seguir');
    expect(t.mensagem, startsWith('Repetindo até'));
    expect(_disponivel(tester), isFalse);
    await _fechar(tester);
    expect(t.motor.vezesDesligado, 0);
  });

  testWidgets('"Rever a linha" e o segundo plano só o pausam; a dica e a '
      'resposta valem com ele aberto; a falha conta igual', (tester) async {
    final t = await _abrir(tester, segurar: true);
    await t.jogarTodos(['c7c6']);
    await _ligar(t);
    expect(t.motor.abertos, hasLength(1));
    await t.tocar('treino-rever-linha');
    expect(_aberto(), isFalse);
    expect(_disponivel(tester), isFalse);
    expect(t.motor.abertos, isEmpty);
    await t.tocar('treino-rever-linha');
    expect(_aberto(), isTrue);
    expect(t.motor.abertos, hasLength(1));
    expect(t.mensagem, _comOMotor);

    for (final estado in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(estado);
    }
    await tester.pump();
    expect(t.motor.abertos, isEmpty);
    t.motor.falhar = true;
    for (final estado in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(estado);
    }
    await t.passar(0);
    expect(tester.takeException(), isA<ErroDoMotor>()); // foi ao relatarErro
    expect(_aberto(), isTrue);
    expect(find.text('O Stockfish não respondeu.'), findsOneWidget);
    expect(t.mensagem, _comOMotor);

    await t.tocar('treino-dica');
    expect(t.mensagem, startsWith('Dica:'));
    expect(t.tabuleiro.shapes.single, isA<Circle>());
    await t.tocar('treino-dica');
    expect(t.mensagem, startsWith('Resposta:'));
    expect(t.placar, startsWith('Linha 1 de 2 | 1 | 1'));
    await t.jogarTodos(['d7d5']);
    await t.tocar('treino-fechar');
    expect([t.texto('fim-dica'), t.texto('fim-resposta')], ['0', '1']);
    await _fechar(tester);
  });

  testWidgets('no app, por cima do estudo com o motor ligado: ao sair, o '
      'estudo volta a pedir análise e nada o desliga', (tester) async {
    final motor = MotorFalso(segurar: true);
    final preferencias = Preferencias.emMemoria()..motorLigado = true;
    final (banco, _) = await app.abrirEstudo(
      tester,
      motor: motor,
      preferencias: preferencias,
    );
    expect(motor.abertos.single.$1, chaveInicial);
    await app.tocar(tester, 'treinar');
    await app.tocar(tester, 'treinar-tudo');
    expect(chave('treino-tabuleiro'), findsOneWidget);
    expect(motor.abertos, isEmpty);
    await tester.pump(const Duration(milliseconds: 600)); // 1. e4
    await tester.pump();
    await tester.tap(chave('motor').hitTestable());
    await app.esperar(tester);
    expect(motor.abertos.single.$1, chaveDepoisDe('e4'));
    // Sai direto: ainda não respondeu nada.
    await app.tocar(tester, 'treino-fechar');
    expect(chave('treino-tabuleiro'), findsNothing);
    expect(motor.abertos.single.$1, chaveInicial);
    expect(motor.vezesDesligado, 0);
    expect(preferencias.motorLigado, isTrue);
    await fecharApp(tester, banco);
  });

  group('o que cabe na tela', () {
    /// Abre em [tela], com [barras] do Android em cima e embaixo.
    Future<TreinoDeTeste> abrir(
      WidgetTester tester,
      Size tela, {
      double fonte = 1,
      (double, double) barras = (0, 0),
    }) async {
      await carregarRoboto(tester);
      final t = TreinoDeTeste(tester, caroKannDoTreino())
        ..motor = MotorFalso(respostas: _respostas);
      tester.view.padding = FakeViewPadding(top: barras.$1, bottom: barras.$2);
      await t.abrir(tamanho: tela, fonte: fonte, familia: robotoDosTestes);
      await t.passar(200);
      return t;
    }

    /// Na tela, acima da barra de gestos e, dentro de uma rolagem, na parte
    /// visível dela.
    void naTela(WidgetTester tester, String c, String momento) {
      final r = tester.getRect(chave(c));
      final embaixo =
          tester.view.physicalSize.height - tester.view.padding.bottom;
      var visivel = Rect.fromLTRB(
        0,
        0,
        tester.view.physicalSize.width,
        embaixo,
      );
      final rolagem = Scrollable.maybeOf(tester.element(chave(c)));
      if (rolagem != null) {
        visivel = visivel.intersect(
          tester.getRect(find.byWidget(rolagem.widget)),
        );
      }
      expect(
        r.top >= visivel.top - 0.01 &&
            r.bottom <= visivel.bottom + 0.01 &&
            r.left >= 0 &&
            r.right <= visivel.right,
        isTrue,
        reason: '$momento: $c em $r, visível $visivel',
      );
    }

    double tabuleiro(WidgetTester tester) =>
        tester.getSize(chave('treino-tabuleiro')).width;

    /// Os três momentos com o motor em [ligado]; devolve o lado do tabuleiro,
    /// o mesmo nos três.
    Future<double> osTres(
      TreinoDeTeste t, {
      required bool ligado,
      required void Function(String momento) conferir,
    }) async {
      final tester = t.tester;
      final lados = <double>{};
      Future<void> momento(String nome, List<String> chaves) async {
        if (ligado) await _ligar(t);
        expect(tester.takeException(), isNull, reason: nome);
        expect(_aberto(), ligado, reason: nome);
        for (final c in ['motor', ...chaves]) {
          naTela(tester, c, nome);
        }
        conferir(nome);
        lados.add(tabuleiro(tester));
      }

      await t.jogarTodos(['c7c6']);
      await momento('pergunta', ['treino-mensagem']);
      await t.jogarTodos(['d7d5', 'd5e4', 'g8f6']);
      await t.jogar('e7f6');
      await momento('comentário', ['treino-seguir']);
      await t.tocar('treino-seguir');
      await t.jogar('f8d6');
      await momento('fim da linha', [
        'treino-mensagem',
        'treino-seguir',
        'treino-mudar-proxima',
      ]);
      expect(find.text('Mudar para o começo'), findsOneWidget);
      expect(lados, hasLength(1), reason: '$lados');
      return lados.single;
    }

    double rolaNoBloco(WidgetTester tester) =>
        Scrollable.of(tester.element(find.byType(BlocoDoMotor)))
            .position
            .maxScrollExtent;

    for (final (nome, tela, barras, fechado, aberto) in [
      ('411 × 850', const Size(411, 850), (0.0, 0.0), 411.0, 397.0),
      ('360 × 780', const Size(360, 780), (0.0, 0.0), 360.0, 346.0),
      (
        '360 × 780 com as barras do Android',
        const Size(360, 780),
        (33.0, 24.0),
        360.0,
        310.0,
      ),
    ]) {
      testWidgets('$nome: na pergunta, tudo sem rolar; no comentário e no fim '
          'da linha, o ícone, a 1ª linha do motor, a mensagem e os botões', (
        tester,
      ) async {
        var t = await abrir(tester, tela, barras: barras);
        final semMotor = await osTres(t, ligado: false, conferir: (_) {});
        expect(semMotor, fechado);
        await _fechar(tester);
        t = await abrir(tester, tela, barras: barras);
        final comMotor = await osTres(
          t,
          ligado: true,
          conferir: (momento) {
            naTela(tester, 'motor-linha-0', momento);
            if (momento == 'pergunta') {
              naTela(tester, 'motor-linha-2', momento);
              expect(rolaNoBloco(tester), 0);
            }
          },
        );
        expect(comMotor, greaterThanOrEqualTo(aberto));
        await _fechar(tester);
      });
    }

    for (final fonte in [1.0, 1.3]) {
      testWidgets('360 × 640 com a fonte a $fonte: o ícone, a mensagem e os '
          'botões, e na pergunta a 1ª linha do motor', (tester) async {
        const tela = Size(360, 640);
        var t = await abrir(tester, tela, fonte: fonte);
        await osTres(t, ligado: false, conferir: (_) {});
        await _fechar(tester);
        t = await abrir(tester, tela, fonte: fonte);
        final lado = await osTres(
          t,
          ligado: true,
          conferir: (momento) {
            if (momento == 'pergunta') {
              naTela(tester, 'motor-linha-0', momento);
            }
          },
        );
        expect(lado, greaterThanOrEqualTo((640 - 56) * 0.4));
        // No fim da linha, chega-se à 1ª linha rolando.
        await tester.ensureVisible(chave('motor-linha-0'));
        await tester.pump();
        expect(chave('motor-linha-0').hitTestable(), findsOneWidget);
        await _fechar(tester);
      });
    }

    testWidgets('deitado, nada estoura, e o ícone se alcança rolando', (
      tester,
    ) async {
      final t = await abrir(tester, const Size(640, 360), fonte: 1.3);
      await t.jogarTodos(['c7c6']);
      await tester.ensureVisible(chave('motor'));
      await tester.pump();
      await _ligar(t);
      expect(_aberto(), isTrue);
      expect(tester.takeException(), isNull);
      await t.jogarTodos(['d7d5', 'd5e4', 'g8f6']);
      await t.jogar('e7f6');
      await t.tocar('treino-seguir');
      await t.jogar('f8d6');
      expect(tester.takeException(), isNull);
      // Virar o aparelho não perde o motor.
      await tester.ensureVisible(chave('motor'));
      await tester.pump();
      await _ligar(t);
      tester.view.physicalSize = const Size(360, 640);
      await t.passar(0);
      expect(_aberto(), isTrue);
      expect(tester.takeException(), isNull);
      await _fechar(tester);
    });
  });
}
