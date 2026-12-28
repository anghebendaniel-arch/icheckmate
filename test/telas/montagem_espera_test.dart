// A espera de "Montar com ajuda" (R09d), sem tela e com o relógio do teste: a
// ordem e os tempos dos passos, o toque que pula, a saída no meio e a falha ao
// gravar. O que a tela mostra em cada passo: montagem_test.dart.
import 'package:dartchess/dartchess.dart' show Move;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/telas/montagem_controle.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/arvore_de_teste.dart';
import '../apoio/bancada_da_montagem.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/motor_falso.dart';

/// Depois do 2… d5, o 3. Nc3 e, com a resposta dele, o 4. Nxe4.
BaseDeLances _umaLinhaSo() => baseDeLancesPequena(const {
  'e4 c6': {'d4': 1000},
  'e4 c6 d4': {'d5': 1000},
  'e4 c6 d4 d5': {'Nc3': 1000},
  'e4 c6 d4 d5 Nc3': {'dxe4': 1000},
  'e4 c6 d4 d5 Nc3 dxe4': {'Nxe4': 1000},
});

class _Relogio {
  _Relogio(this.tester, this.b);

  final WidgetTester tester;
  final BancadaDaMontagem b;

  static Future<_Relogio> abrir(
    WidgetTester tester, {
    BancadaDaMontagem? bancada,
  }) async {
    final r = _Relogio(tester, bancada ?? BancadaDaMontagem());
    r.b.controle.comecar();
    await r.assentar();
    return r;
  }

  PassoDaEspera? get passo => b.controle.espera?.passo;

  /// O motor falso e a gravação, sem o relógio andar.
  Future<void> assentar() async {
    for (var i = 0; i < 6; i++) {
      await tester.pump();
    }
  }

  Future<void> passar(int ms) => tester.pump(Duration(milliseconds: ms));

  Future<void> guardar(String san) async {
    b.controle.escolher(b.lance(san));
    await assentar();
  }

  /// O passo dura mais [ms], e não mais do que isso.
  Future<void> dura(PassoDaEspera este, int ms) async {
    await passar(ms - 1);
    expect(passo, este);
    await passar(1);
    expect(passo, isNot(este));
  }

  Future<void> fechar() async {
    b.controle.dispose();
    await tester.runAsync(b.banco.close);
  }
}

void main() {
  test('o ritmo do app', () {
    final ritmo = RitmoDaMontagem.atual;
    expect(
      [
        for (final d in [ritmo.andar, ritmo.guardado, ritmo.mudanca])
          d.inMilliseconds,
      ],
      [500, 900, 1200],
    );
  });

  testWidgets('a próxima vem logo depois: a peça anda, "guardado", o '
      'adversário anda e a pergunta', (tester) async {
    final r = await _Relogio.abrir(tester);
    final faltavam = r.b.controle.faltam!;
    await r.guardar('d5');
    final espera = r.b.controle.espera!;
    expect(espera.passo, PassoDaEspera.guardado);
    expect(espera.chave, c6('d4 d5'));
    expect(espera.lance!.san, 'd5');
    expect(espera.respondida.numerado, '2… d5');
    expect(espera.chaves.last, c6('d4'), reason: 'o nome ainda é o de antes');
    // O resto já é da próxima, e o Stockfish já a confere.
    expect(r.b.onde, 'd4 d5 e5');
    expect(r.b.controle.faltam, isNot(faltavam));
    expect(r.b.motor.pedidos.map((p) => p.chave), contains(c6('d4 d5 e5')));
    await r.dura(PassoDaEspera.guardado, 1400);
    expect(r.passo, PassoDaEspera.adversario);
    expect(r.b.controle.espera!.chave, c6('d4 d5 e5'));
    expect(r.b.controle.espera!.chaves.last, c6('d4 d5 e5'));
    await r.dura(PassoDaEspera.adversario, 500);
    expect(r.passo, isNull);
    expect(r.b.controle.perguntando, isTrue);
    await r.fechar();
  });

  testWidgets('no tabuleiro: por toque, a peça conta do toque; arrastada, já '
      'está na casa', (tester) async {
    final r = await _Relogio.abrir(tester);
    r.b.jogar('d5');
    await r.assentar();
    await r.dura(PassoDaEspera.guardado, 1400);
    await r.passar(500);
    r.b.controle.jogar(Move.parse(r.b.lance('c5').uci)!, arrastado: true);
    await r.assentar();
    await r.dura(PassoDaEspera.guardado, 900);
    await r.fechar();
  });

  testWidgets('a peça chega antes ou depois de o Stockfish conferir', (
    tester,
  ) async {
    for (final (conferiu, falta) in [(300, 1100), (800, 900)]) {
      final motor = MotorFalso(segurar: true, responderTudo: true);
      final r = await _Relogio.abrir(
        tester,
        bancada: BancadaDaMontagem(motor: motor),
      );
      r.b.jogar('g6');
      await r.passar(conferiu);
      expect(r.passo, isNull);
      motor.soltar();
      await r.assentar();
      await r.dura(PassoDaEspera.guardado, falta);
      await r.fechar();
    }
  });

  testWidgets('de outra linha: a posição de antes do último lance do '
      'adversário', (tester) async {
    final r = await _Relogio.abrir(tester);
    await r.guardar('d5');
    await r.passar(1400);
    await r.passar(500);
    await r.guardar('Bf5');
    expect(r.b.onde, 'Nf3');
    await r.dura(PassoDaEspera.guardado, 1400);
    final espera = r.b.controle.espera!;
    expect(espera.passo, PassoDaEspera.outraLinha);
    expect(espera.chave, chaveDepoisDe('e4 c6'));
    expect(espera.lance!.san, 'c6');
    // O nome é o da posição mostrada, e não o da linha anterior (R09e).
    expect(espera.chaves.last, chaveDepoisDe('e4 c6'));
    await r.dura(PassoDaEspera.outraLinha, 1200);
    expect(r.b.controle.espera!.chave, c6('Nf3'));
    await r.dura(PassoDaEspera.adversario, 500);
    expect(r.passo, isNull);
    await r.fechar();
  });

  testWidgets('mais adiante na mesma linha: a do meio já tem resposta, por '
      'outra ordem de lances', (tester) async {
    final r = await _Relogio.abrir(
      tester,
      bancada: await continuarEm(const [
        'e4 c6 Nc3 d5 d4 dxe4',
      ], base: _umaLinhaSo()),
    );
    expect(r.b.onde, 'd4');
    await r.guardar('d5');
    expect(r.b.onde, 'd4 d5 Nc3 dxe4 Nxe4');
    await r.dura(PassoDaEspera.guardado, 1400);
    expect(r.passo, PassoDaEspera.maisAdiante);
    expect(r.b.controle.espera!.chave, c6('d4 d5 Nc3 dxe4'));
    await r.dura(PassoDaEspera.maisAdiante, 1200);
    expect(r.passo, PassoDaEspera.adversario);
    await r.fechar();
  });

  testWidgets('a última da etapa: depois de "guardado", o fim', (tester) async {
    final r = await _Relogio.abrir(tester);
    while (r.b.controle.faltam! > 1) {
      await r.guardar(r.b.controle.sugestoes.aVista.first.lance.san);
      await r.passar(1400);
      await r.passar(1200);
      await r.passar(500);
    }
    await r.guardar(r.b.controle.sugestoes.aVista.first.lance.san);
    expect(r.b.controle.fim, isNull);
    await r.dura(PassoDaEspera.guardado, 1400);
    expect(r.passo, isNull);
    expect(r.b.controle.fim, isNotNull);
    // "Continuar" vai direto.
    r.b.controle.continuar();
    expect(r.passo, isNull);
    expect(r.b.controle.perguntando, isTrue);
    await r.fechar();
  });

  testWidgets('o toque pula "guardado" e a mudança, mas não o lance do '
      'adversário; na espera, nada mais vale', (tester) async {
    final r = await _Relogio.abrir(tester);
    await r.guardar('d5');
    r.b.controle
      ..voltar()
      ..pular()
      ..escolher(r.b.lance('Bf5'))
      ..jogar(Move.parse('c8f5')!);
    await r.assentar();
    expect(r.passo, PassoDaEspera.guardado);
    expect(r.b.controle.guardados, 1);
    r.b.controle.pularEspera();
    expect(r.passo, PassoDaEspera.adversario);
    r.b.controle.pularEspera();
    await r.dura(PassoDaEspera.adversario, 500);
    await r.guardar('Bf5');
    r.b.controle.pularEspera();
    expect(r.passo, PassoDaEspera.outraLinha);
    r.b.controle.pularEspera();
    await r.dura(PassoDaEspera.adversario, 500);
    expect(r.passo, isNull);
    // "Voltar", o ✓ e "Pular este" vão direto.
    r.b.controle.voltar();
    expect((r.passo, r.b.onde), (null, 'd4 d5 e5'));
    r.b.controle.escolher(r.b.lance('Bf5'));
    expect((r.passo, r.b.onde), (null, 'Nf3'));
    r.b.controle.pular();
    expect(r.passo, isNull);
    await r.fechar();
  });

  testWidgets('sair no meio: a espera para onde está, e o lance já está '
      'gravado', (tester) async {
    final r = await _Relogio.abrir(tester);
    await r.guardar('d5');
    await r.passar(300);
    var avisos = 0;
    r.b.controle
      ..addListener(() => avisos++)
      ..sair();
    await r.passar(10000);
    r.b.controle.pularEspera();
    expect(r.passo, PassoDaEspera.guardado);
    expect(avisos, 0);
    expect(await tester.runAsync(() => r.b.em('d4')), ['d5']);
    await r.fechar();
  });

  testWidgets('falha ao gravar: sem espera, com o aviso e a pergunta', (
    tester,
  ) async {
    final tratador = FlutterError.onError;
    FlutterError.onError = (_) {};
    final desinstalar = instalarCapturadorDeErros(RegistroDeErros.emMemoria());
    final r = await _Relogio.abrir(tester);
    await r.b.banco.customStatement(
      'CREATE TRIGGER recusa BEFORE INSERT ON lances '
      "BEGIN SELECT RAISE(ABORT, 'recusado'); END",
    );
    r.b.jogar('d5');
    await r.assentar();
    desinstalar();
    FlutterError.onError = tratador;
    expect(r.b.avisos, [AvisoDaMontagem.naoSalvou]);
    expect(r.passo, isNull);
    expect(r.b.controle.perguntando, isTrue);
    expect(r.b.onde, 'd4');
    await r.passar(2000);
    expect(r.passo, isNull);
    await r.fechar();
  });
}
