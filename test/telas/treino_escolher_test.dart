// O fim do treino que leva a outro (T16, T19), com um gravador em memória: o
// tamanho e o "Continuar", também depois de "Repetir os N", e o ramo mais
// fraco. A folha: estudo_treinar_test.dart; as regras: rodada_do_treino_test e
// ramo_mais_fraco_test.dart.
import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/tamanho_do_treino.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/caro_kann_do_treino.dart';
import '../apoio/roboto.dart';
import '../apoio/tela_do_treino_de_teste.dart';

/// A 1ª linha do Caro-Kann, 6 lances, com erro no 1… c6 e dica no 5… exf6 e no
/// 6… Bd6 se [aRever]; com tamanho 5 ou menos, o treino acaba nela, e ficam 2.
Future<void> _primeiraLinha(TreinoDeTeste t, {bool aRever = false}) async {
  await t.passar(200);
  await t.jogar('e7e5');
  await t.jogarTodos(['c7c6', 'd7d5', 'd5e4', 'g8f6']);
  if (aRever) await t.tocar('treino-dica');
  await t.jogar('e7f6');
  await t.tocar('treino-seguir');
  if (aRever) await t.tocar('treino-dica');
  await t.jogar('f8d6');
  await t.passar(600);
}

/// Espera o app jogar sozinho até a pergunta.
Future<void> _ateAPergunta(TreinoDeTeste t) async {
  for (var i = 0; i < 25 && t.quemMove == PlayerSide.none; i++) {
    await t.passar(200);
  }
}

void main() {
  final arvore = caroKannDoTreino();

  testWidgets('acabou pelo tamanho: não é pausa; "Continuar" pede só os que '
      'faltaram, em outro treino do mesmo tipo; ✕ sem resposta volta ao mesmo '
      'fim', (tester) async {
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir(lances: 5);
    await _primeiraLinha(t);
    const fim = 'Muito bom! | 1 linha · 6 lances seus | 83% | 5 | 1 | 0 | 0';
    expect(t.fim, fim);
    expect(find.text('Faltam 2 lances do repertório'), findsOneWidget);
    expect(chave('fim-ramo'), findsNothing, reason: 'só 1 para rever');

    // Dois toques começam um treino só.
    await tester.tap(chave('fim-continuar'));
    await tester.tap(chave('fim-continuar'));
    await tester.pump();
    expect(t.placar, 'Linha 1 de 1 | 0 | 0 | faltam 2 lances');
    await _ateAPergunta(t);
    expect(t.mensagem, startsWith('As brancas jogaram 5. Nxf6+.'));
    await t.tocarEEsperar('treino-fechar');
    expect(t.fim, fim);
    expect(t.treinos.gravadores, hasLength(1));

    await t.tocar('fim-continuar');
    await _ateAPergunta(t);
    await t.jogarTodos(['g7f6']);
    await t.jogar('c8f5');
    await t.passar(600);
    expect(t.fim, 'Perfeito! | 1 linha · 2 lances seus | 100% | 2 | 0 | 0 | 0');
    expect(chave('fim-continuar'), findsNothing);
    expect(
      [for (final g in t.treinos.gravadores) (g.tipo, g.pedidos)],
      [
        (TipoDeTreino.repertorioInteiro, 6),
        (TipoDeTreino.repertorioInteiro, 2),
      ],
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('repetir e depois seguir: no fim completo da repetição, o '
      '"Continuar" do treino que acabou pelo tamanho; sair do bloco sem '
      'responder volta ao fim da repetição', (tester) async {
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir(lances: 5);
    await _primeiraLinha(t);
    // Errou de novo: a repetição da repetição também leva ao 1º treino.
    await t.tocar('fim-repetir');
    await t.passar(600);
    await t.jogar('e7e5');
    await t.jogarTodos(['c7c6']);
    expect(find.text('Faltam 2 lances do repertório'), findsOneWidget);
    await t.tocar('fim-repetir');
    await t.passar(600);
    await t.jogarTodos(['c7c6']);
    const fim = 'Perfeito! | 1 linha · 1 lance seu | 100% | 1 | 0 | 0 | 0';
    expect(t.fim, fim);
    expect(tester.widget(chave('fim-continuar')), isA<FilledButton>());

    await t.tocar('fim-continuar');
    expect(t.placar, 'Linha 1 de 1 | 0 | 0 | faltam 2 lances');
    await _ateAPergunta(t);
    await t.tocarEEsperar('treino-fechar');
    expect(t.fim, fim);
    await t.tocar('fim-continuar');
    await _ateAPergunta(t);
    await t.jogarTodos(['g7f6']);
    expect(
      [for (final g in t.treinos.gravadores) g.tipo],
      [
        TipoDeTreino.repertorioInteiro,
        TipoDeTreino.repeticao,
        TipoDeTreino.repeticao,
        TipoDeTreino.repertorioInteiro,
      ],
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('repetir e depois seguir, de um treino em pausa: "Continuar" '
      'volta à mesma pergunta, no mesmo treino; a repetição em pausa segue a '
      'própria repetição', (tester) async {
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir();
    await t.passar(200);
    await t.jogar('e7e5');
    await t.jogarTodos(['c7c6']);
    await t.jogar('e7e6');
    await t.jogarTodos(['d7d5']);
    await t.tocarEEsperar('treino-fechar');
    expect(t.texto('fim-resumo'), 'Parou em 2 de 8 lances seus');

    await t.tocar('fim-repetir');
    await t.passar(600);
    await t.jogarTodos(['c7c6']);
    await t.tocarEEsperar('treino-fechar');
    expect(t.texto('fim-resumo'), 'Parou em 1 de 2 lances seus');
    await t.tocar('fim-continuar');
    expect(t.placar, 'Linha 1 de 1 | 1 | 0 | falta 1 lance');
    await t.jogarTodos(['d7d5']);
    expect(t.texto('fim-titulo'), 'Perfeito!');
    expect(tester.widget(chave('fim-continuar')), isA<FilledButton>());

    await t.tocar('fim-continuar');
    expect(t.placar, 'Linha 1 de 2 | 0 | 2 | faltam 6 lances');
    expect(t.mensagem, startsWith('As brancas jogaram 3. Nc3.'));
    await t.jogarTodos(['d5e4']);
    expect(t.treinos.gravadores, hasLength(2));
    expect(t.treinos.gravadores.first.gravadas, hasLength(3));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('o ramo mais fraco: pede todos os lances dele e conta como '
      'treino; não aparece no fim dele nem no de uma repetição', (
    tester,
  ) async {
    final t = TreinoDeTeste(tester, arvore);
    t.preferencias.tamanho = TamanhoDoTreino.vinte;
    await t.abrir(lances: 5, base: aberturasDoCaroKann);
    await _primeiraLinha(t, aRever: true);
    expect(find.text('Tartakower Variation · 2 para rever'), findsOneWidget);
    final alturas = [
      for (final c in ['fim-continuar', 'fim-ramo', 'fim-lista'])
        tester.getTopLeft(chave(c)).dy,
    ];
    expect(alturas, [...alturas]..sort());
    final fim = t.fim;

    await tester.tap(chave('fim-ramo'));
    await tester.tap(chave('fim-ramo'));
    await tester.pump();
    expect(t.placar, 'Linha 1 de 1 | 0 | 0 | faltam 2 lances');
    expect(t.texto('treino-tipo'), 'Treino · Ramo: Tartakower Variation');
    await _ateAPergunta(t);
    expect(t.mensagem, startsWith('As brancas jogaram 5. Nxf6+.'));
    await t.tocarEEsperar('treino-fechar');
    expect(t.fim, fim);
    expect(t.texto('treino-tipo'), 'Treino · Repertório inteiro');
    expect(find.text('Faltam 2 lances do repertório'), findsOneWidget);

    await t.tocar('fim-repetir');
    await t.passar(600);
    await t.jogarTodos(['c7c6']);
    await _ateAPergunta(t);
    for (final uci in ['e7f6', 'f8d6']) {
      await t.tocar('treino-dica');
      await t.jogar(uci);
      if (uci == 'e7f6') await t.tocar('treino-seguir');
    }
    await t.passar(600);
    expect(find.text('Repetir os 2'), findsOneWidget);
    expect(chave('fim-ramo'), findsNothing, reason: 'fim de repetição');
    await tester.pumpWidget(const SizedBox.shrink());

    // De novo, até o fim do treino do ramo.
    await t.abrir(lances: 5, base: aberturasDoCaroKann);
    await _primeiraLinha(t, aRever: true);
    await t.tocar('fim-ramo');
    await _ateAPergunta(t);
    for (final uci in ['e7f6', 'f8d6']) {
      await t.tocar('treino-dica');
      await t.jogar(uci);
      if (uci == 'e7f6') await t.tocar('treino-seguir');
    }
    await t.passar(600);
    expect(t.texto('fim-dica'), '2');
    expect(chave('fim-ramo'), findsNothing, reason: 'fim do ramo');
    final ultimo = t.treinos.gravadores.last;
    expect(ultimo.tipo, TipoDeTreino.ramoMaisFraco);
    expect(ultimo.rodada.rotulo, 'Tartakower Variation');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('os lances que faltavam saíram do repertório: "Continuar" some e '
      'nada começa', (tester) async {
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir(lances: 5);
    await _primeiraLinha(t);
    t.arvore = semOLance(arvore, 'gxf6');
    final fim = t.fim;
    await t.tocar('fim-continuar');
    await t.passar(100);
    expect(t.fim, fim);
    expect(chave('fim-continuar'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('360 × 640 dp com a fonte a 1,3: o fim com as 3 opções não '
      'estoura, e os botões ficam na tela', (tester) async {
    await carregarRoboto(tester);
    final t = TreinoDeTeste(tester, arvore);
    const tela = Size(360, 640);
    await t.abrir(
      lances: 5,
      base: aberturasDoCaroKann,
      tamanho: tela,
      fonte: 1.3,
      familia: robotoDosTestes,
    );
    await _primeiraLinha(t, aRever: true);
    for (final c in ['fim-concluir', 'fim-repetir']) {
      expect(
        (Offset.zero & tela).contains(tester.getRect(chave(c)).bottomRight),
        isTrue,
        reason: c,
      );
    }
    for (final c in ['fim-continuar', 'fim-ramo', 'fim-lista']) {
      await tester.scrollUntilVisible(
        chave(c),
        60,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
