// "Próxima linha" do começo ou da bifurcação (T20): a repetição com os tempos
// das 3 velocidades, o botão do fim da linha, ↺ e ✕ no meio dela, e a conta da
// sessão, igual nas duas escolhas. A folha: estudo_treinar_test.dart; a
// preferência guardada: preferencias_test.dart.
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/proxima_linha.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/arvore_com_planos.dart';
import '../apoio/caro_kann_do_treino.dart';
import '../apoio/roboto.dart';
import '../apoio/tela_do_treino_de_teste.dart';

const _inicial = 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR';
const _daBifurcacao = 'Linha completa. A próxima sai de 5. Nxf6+.';
const _doComeco = 'Linha completa. A próxima sai do começo.';
const _repetindo = 'Repetindo até 5. Nxf6+.';
const _pergunta = 'As brancas jogaram 5. Nxf6+. Qual é o seu lance?';

/// Do começo do treino do Caro-Kann ao fim da 1ª linha.
Future<void> _primeiraLinha(TreinoDeTeste t) async {
  await t.passar(200);
  await t.jogarTodos(['c7c6', 'd7d5', 'd5e4', 'g8f6']);
  await _daBifurcacaoAoFim(t);
}

Future<void> _daBifurcacaoAoFim(TreinoDeTeste t) async {
  await t.jogar('e7f6');
  await t.tocar('treino-seguir');
  await t.jogar('f8d6');
}

/// A ficha destacada; nula na posição inicial.
String? _destacada(WidgetTester tester) {
  for (var i = 0; chave('ficha-$i').evaluate().isNotEmpty; i++) {
    final texto = tester.widget<Text>(
      find.descendant(of: chave('ficha-$i'), matching: find.byType(Text)),
    );
    if (texto.style!.fontWeight == FontWeight.w600) return texto.data;
  }
  return null;
}

Future<void> _fechar(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox.shrink());

void main() {
  final arvore = caroKannDoTreino();

  testWidgets('o botão troca a escolha sem começar a linha; do começo, o app '
      'repete até a bifurcação e pergunta', (tester) async {
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir();
    expect(chave('treino-mudar-proxima'), findsNothing);
    await _primeiraLinha(t);
    expect(t.mensagem, _daBifurcacao);
    expect(find.text('Mudar para o começo'), findsOneWidget);
    expect(find.byIcon(Icons.first_page), findsOneWidget);
    // Revendo a linha, apagado, como o "Próxima linha".
    await t.tocar('treino-rever-linha');
    expect(t.ligado('treino-mudar-proxima'), isFalse);
    expect(t.ligado('treino-seguir'), isFalse);
    await t.tocar('treino-rever-linha');

    await t.tocar('treino-mudar-proxima');
    expect(t.preferencias.proximaLinha, ProximaLinha.comeco);
    expect(t.mensagem, _doComeco);
    expect(find.text('Mudar para a bifurcação'), findsOneWidget);
    expect(find.byIcon(Icons.fork_right), findsOneWidget);
    await t.passar(3000);
    expect(t.mensagem, _doComeco, reason: 'a linha não começou');
    await t.tocar('treino-mudar-proxima');
    expect(t.mensagem, _daBifurcacao);
    await t.tocar('treino-mudar-proxima');

    // Dois toques: um só vale.
    final onde = tester.getCenter(chave('treino-seguir'));
    await tester.tapAt(onde);
    await tester.tapAt(onde);
    await tester.pump();
    expect(t.pecas, _inicial);
    expect(t.mensagem, _repetindo);
    expect(chave('treino-seguir'), findsNothing);
    expect(chave('treino-mudar-proxima'), findsNothing);
    expect(t.ligado('treino-dica'), isFalse);
    expect(t.placar, 'Linha 2 de 2 | 6 | 0 | faltam 2 lances');
    expect(_destacada(tester), isNull);
    expect(
      t.tabuleiro.settings.animationDuration,
      const Duration(milliseconds: 200),
    );
    for (final ficha in [
      '1. e4',
      'c6',
      '2. d4',
      'd5',
      '3. Nc3',
      'dxe4',
      '4. Nxe4',
      'Nf6',
      '5. Nxf6+',
    ]) {
      await t.passar(299);
      expect(_destacada(tester), isNot(ficha));
      await t.passar(1);
      expect(_destacada(tester), ficha);
      expect(t.mensagem, _repetindo);
      expect(t.quemMove, PlayerSide.none);
    }
    expect(chave('ficha-8'), findsOneWidget);
    expect(chave('ficha-9'), findsNothing, reason: 'a linha toda, e só ela');
    await t.passar(300);
    expect(t.mensagem, _pergunta);
    expect(t.quemMove, PlayerSide.black);
    expect(
      t.tabuleiro.settings.animationDuration,
      const Duration(milliseconds: 400),
    );
    expect(t.placar, 'Linha 2 de 2 | 6 | 0 | faltam 2 lances');
    await _fechar(tester);
  });

  testWidgets('os tempos de 2x e 3x, e a troca no meio, a partir do próximo '
      'lance', (tester) async {
    final t = TreinoDeTeste(tester, arvore)
      ..preferencias.proximaLinha = ProximaLinha.comeco;
    await t.abrir();
    await _primeiraLinha(t);
    t.preferencias.velocidade = VelocidadeDoTreino.umaVez;
    await t.tocar('treino-seguir');
    await t.passar(450);
    expect(_destacada(tester), '1. e4');
    await t.tocar('treino-velocidade');
    expect(t.preferencias.velocidade, VelocidadeDoTreino.duasVezes);
    await t.passar(449);
    expect(_destacada(tester), '1. e4');
    await t.passar(1);
    expect(_destacada(tester), 'c6');
    expect(
      t.tabuleiro.settings.animationDuration,
      const Duration(milliseconds: 200),
    );
    await t.passar(299);
    expect(_destacada(tester), 'c6');
    await t.passar(1);
    expect(_destacada(tester), '2. d4');
    await t.tocar('treino-velocidade');
    await t.passar(300);
    expect(_destacada(tester), 'd5');
    for (final ficha in ['3. Nc3', 'dxe4', '4. Nxe4', 'Nf6', '5. Nxf6+']) {
      await t.passar(149);
      expect(_destacada(tester), isNot(ficha));
      await t.passar(1);
      expect(_destacada(tester), ficha);
    }
    await t.passar(150);
    expect(t.mensagem, _pergunta);
    await _fechar(tester);
  });

  testWidgets('o placar, a linha, os que faltam, as respostas e o fim são os '
      'mesmos nas duas escolhas', (tester) async {
    final vistos = <List<Object>>[];
    for (final escolha in ProximaLinha.values) {
      final t = TreinoDeTeste(tester, arvore)
        ..preferencias.proximaLinha = escolha;
      await t.abrir();
      await _primeiraLinha(t);
      final visto = <Object>[t.placar];
      await t.tocar('treino-seguir');
      visto.add(t.placar);
      await t.passar(3000);
      await t.passar(600);
      visto.addAll([t.placar, t.mensagem, t.pecas]);
      await t.jogar('f6d5'); // ilegal: o rei está em xeque
      await t.tocar('treino-dica');
      await t.jogarTodos(['g7f6']);
      visto.add(t.placar);
      await t.jogar('c8f5');
      await t.passar(600);
      visto.add(t.fim);
      visto.addAll([
        for (final g in t.treinos.gravadores)
          for (final r in g.gravadas) '${r.lance.san} ${r.resultado}',
      ]);
      vistos.add(visto);
      await _fechar(tester);
    }
    expect(vistos.last, vistos.first);
    expect(vistos.first, hasLength(greaterThan(12)));
  });

  testWidgets('"Daqui para a frente": repete da posição escolhida; se a '
      'próxima já sairia dela, nada a escolher nem a repetir', (tester) async {
    final meio = linhaDe(arvore, 'e4 c6 d4 d5 Nc3 dxe4');
    final t = TreinoDeTeste(tester, arvore)
      ..preferencias.proximaLinha = ProximaLinha.comeco;
    await t.abrir(comeco: meio);
    await t.passar(200);
    await t.jogarTodos(['g8f6']);
    await _daBifurcacaoAoFim(t);
    expect(t.mensagem, _doComeco);
    await t.tocar('treino-seguir');
    expect(_destacada(tester), 'dxe4');
    for (final ficha in ['4. Nxe4', 'Nf6', '5. Nxf6+']) {
      await t.passar(300);
      expect(_destacada(tester), ficha);
    }
    await t.passar(300);
    expect(t.mensagem, _pergunta);
    await _fechar(tester);

    final daBifurcacao = TreinoDeTeste(tester, arvore)
      ..preferencias.proximaLinha = ProximaLinha.comeco;
    await daBifurcacao.abrir(
      comeco: linhaDe(arvore, 'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+'),
    );
    await daBifurcacao.passar(200);
    await _daBifurcacaoAoFim(daBifurcacao);
    expect(daBifurcacao.mensagem, _daBifurcacao);
    expect(chave('treino-mudar-proxima'), findsNothing);
    await daBifurcacao.tocar('treino-seguir');
    expect(daBifurcacao.mensagem, _pergunta);
    await _fechar(tester);
  });

  testWidgets('↺ na repetição pula para a bifurcação; ✕ abre o fim em pausa, '
      'e "Continuar" volta à pergunta, sem repetir', (tester) async {
    final t = TreinoDeTeste(tester, arvore)
      ..preferencias.proximaLinha = ProximaLinha.comeco;
    await t.abrir();
    await _primeiraLinha(t);
    await t.tocar('treino-seguir');
    await t.passar(700);
    expect(t.ligado('treino-rever-linha'), isTrue);
    await t.tocar('treino-rever-linha');
    expect(t.mensagem, _pergunta);
    expect(_destacada(tester), '5. Nxf6+');
    await t.passar(3000);
    expect(t.mensagem, _pergunta);
    // Aqui, o ↺ volta a ser o "Rever a linha", desde a inicial.
    await t.tocar('treino-rever-linha');
    expect(t.pecas, _inicial);
    expect(t.mensagem, _pergunta);
    await t.passar(500);
    expect(_destacada(tester), '1. e4');
    await _fechar(tester);

    final outro = TreinoDeTeste(tester, arvore)
      ..preferencias.proximaLinha = ProximaLinha.comeco;
    await outro.abrir();
    await _primeiraLinha(outro);
    await outro.tocar('treino-seguir');
    await outro.passar(700);
    await outro.tocar('treino-fechar');
    expect(outro.texto('fim-titulo'), 'Treino em pausa');
    expect(outro.texto('fim-resumo'), 'Parou em 6 de 8 lances seus');
    await outro.passar(5000);
    await outro.tocar('fim-continuar');
    expect(outro.mensagem, _pergunta);
    expect(outro.quemMove, PlayerSide.black);

    // Sair da tela no meio da repetição: nenhum Timer fica.
    await _fechar(tester);
    final saindo = TreinoDeTeste(tester, arvore)
      ..preferencias.proximaLinha = ProximaLinha.comeco;
    await saindo.abrir();
    await _primeiraLinha(saindo);
    await saindo.tocar('treino-seguir');
    await saindo.passar(400);
    await _fechar(tester);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('linha com plano: a espera não gasta tempo na repetição', (
    tester,
  ) async {
    final comPlano = arvoreComPlanos([
      'e4 e5 Nf3 d6 — a6 — h6',
      'e4 e5 Nf3 d6 — a6 — Be7',
    ]);
    final t = TreinoDeTeste(tester, comPlano)
      ..preferencias.proximaLinha = ProximaLinha.comeco;
    await t.abrir();
    await t.passar(200);
    await t.jogarTodos(['e7e5', 'd7d6', 'a7a6', 'h7h6']);
    expect(t.mensagem, startsWith(_doComeco));
    await t.tocar('treino-seguir');
    expect(t.mensagem, startsWith('Repetindo até '));
    for (final uci in ['e2e4', 'e7e5', 'g1f3', 'd7d6', 'a7a6']) {
      await t.passar(300);
      expect(t.tabuleiro.controller.game.lastMove, Move.parse(uci));
      expect(t.mensagem, startsWith('Repetindo até '));
    }
    await t.passar(300);
    expect(t.mensagem, contains('Plano, passo 2 de 2.'));
    expect(t.quemMove, PlayerSide.black);
    await _fechar(tester);
  });

  testWidgets('360 × 640 dp com a fonte a 1,3: o fim da linha e a repetição '
      'cabem; deitado, não estoura', (tester) async {
    await carregarRoboto(tester);
    const tela = Size(360, 640);
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir(tamanho: tela, fonte: 1.3, familia: robotoDosTestes);
    await _primeiraLinha(t);
    void naTela(String c) {
      final r = tester.getRect(chave(c));
      expect(
        (Offset.zero & tela).contains(r.topLeft) &&
            (Offset.zero & tela).contains(r.bottomRight),
        isTrue,
        reason: '$c em $r',
      );
      final rolagem = Scrollable.of(tester.element(chave(c))).position;
      expect(rolagem.maxScrollExtent, 0, reason: c);
    }

    for (var i = 0; i < 2; i++) {
      naTela('treino-mensagem');
      naTela('treino-seguir');
      naTela('treino-mudar-proxima');
      await t.tocar('treino-mudar-proxima');
    }
    await t.tocar('treino-mudar-proxima');
    // À esquerda e abaixo da mensagem.
    final botao = tester.getRect(chave('treino-mudar-proxima'));
    final mensagem = tester.getRect(chave('treino-mensagem'));
    expect(botao.left, lessThan(24));
    expect(botao.top, greaterThanOrEqualTo(mensagem.bottom));
    await t.tocar('treino-seguir');
    naTela('treino-mensagem');
    tester.view.physicalSize = const Size(640, 360);
    await t.passar(100);
    await _fechar(tester);
  });
}
