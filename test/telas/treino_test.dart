// A tela do treino (T01b, T03, T04, T12, T14, T15): os fluxos, com a sessão
// pronta. As regras da sessão e do fim ficam em test/dominio/. A folha
// "Treinar" e o estudo de verdade: estudo_treinar_test.dart.
import 'dart:async';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/leitor_de_pgn.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';
import 'package:icheckmate/telas/treino_posicao.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/arvore_com_planos.dart' show linhaDe;
import '../apoio/arvore_do_pgn.dart';
import '../apoio/caro_kann_do_treino.dart';
import '../apoio/roboto.dart';
import '../apoio/tela_do_treino_de_teste.dart';

/// Até a pergunta do 5… exf6.
const _ateNxf6 = ['c7c6', 'd7d5', 'd5e4', 'g8f6'];

void main() {
  final arvore = caroKannDoTreino();
  late FlutterExceptionHandler? tratador;
  setUp(() => tratador = FlutterError.onError);
  tearDown(() => FlutterError.onError = tratador);

  testWidgets('um treino inteiro, com erro, "também está", dica, resposta e '
      'comentário, até o fim e a lista', (tester) async {
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir();
    // O app joga o 1. e4 depois da pausa.
    await t.passar(200);
    expect(t.mensagem, 'As brancas jogaram 1. e4. Qual é o seu lance?');
    expect(t.placar, 'Linha 1 de 2 | 0 | 0 | faltam 8 lances');
    expect(t.quemMove, PlayerSide.black);

    // Acertou: ✓, sem mensagem, e o app responde só depois da pausa.
    await t.jogar('c7c6');
    expect(t.tabuleiro.annotations.keys, [Square.c6]);
    expect(t.tabuleiro.annotations.values.single.symbol, '✓');
    expect(t.mensagem, '');
    expect(t.ligado('treino-dica'), isFalse);
    await t.passar(550);
    expect(t.quemMove, PlayerSide.none);
    await t.passar(50);
    expect(t.mensagem, 'As brancas jogaram 2. d4. Qual é o seu lance?');
    expect(t.tabuleiro.annotations, isEmpty);

    // Fora do repertório: a peça volta, ✗ na casa, e a pergunta continua.
    await t.jogarTodos(['d7d5', 'd5e4']);
    final antes = t.pecas;
    await t.jogar('c8f5');
    expect(t.mensagem, '4… Bf5 não está neste repertório. Tente de novo.');
    expect(t.tabuleiro.annotations.keys, [Square.f5]);
    expect(t.tabuleiro.annotations.values.single.symbol, '✗');
    await t.esperarAPeca();
    expect(t.pecas, antes);
    expect(t.placar, 'Linha 1 de 2 | 3 | 1 | faltam 5 lances');

    // A dica tira o ✗, marca a peça; o 2º toque mostra a seta e apaga o botão.
    await t.tocar('treino-dica');
    expect(t.mensagem, 'Dica: mexa a peça marcada.');
    expect(t.tabuleiro.annotations, isEmpty);
    expect((t.tabuleiro.shapes.single as Circle).orig, Square.g8);
    await t.jogar('e7e6');
    expect(t.mensagem, startsWith('4… e6 não está'));
    expect(t.tabuleiro.shapes.single, isA<Circle>(), reason: 'a dica fica');
    expect(find.text('Ver resposta'), findsOneWidget);
    await t.tocar('treino-dica');
    expect(t.mensagem, 'Resposta: 4… Nf6. Jogue esse lance.');
    expect((t.tabuleiro.shapes.single as Arrow).dest, Square.f6);
    expect(t.ligado('treino-dica'), isFalse);
    await t.jogar('e7e6');
    expect(t.tabuleiro.shapes.single, isA<Arrow>(), reason: 'a seta fica');
    expect(t.ligado('treino-dica'), isFalse);
    await t.jogarTodos(['g8f6']);
    expect(find.text('Dica'), findsOneWidget);
    expect(t.tabuleiro.shapes, isEmpty);

    // Comentário: espera o "Seguir", e aí o app joga na hora.
    await t.tocar('treino-dica');
    await t.jogar('e7f6');
    expect(find.text(comentarioDoExf6), findsOneWidget);
    await t.passar(5000);
    expect(t.mensagem, '');
    expect(find.text('Seguir'), findsOneWidget);
    await t.tocar('treino-seguir');
    expect(t.mensagem, 'As brancas jogaram 6. c3. Qual é o seu lance?');
    expect(find.text(comentarioDoExf6), findsNothing);

    // Fim da linha: espera, com o ✓, e a posição troca sem animação.
    await t.jogar('f8d6');
    expect(t.mensagem, 'Linha completa. A próxima sai de 5. Nxf6+.');
    expect(t.tabuleiro.annotations.keys, [Square.d6]);
    await t.passar(5000);
    await t.tocar('treino-seguir');
    expect(t.placar, 'Linha 2 de 2 | 4 | 2 | faltam 2 lances');
    expect(t.mensagem, 'As brancas jogaram 5. Nxf6+. Qual é o seu lance?');

    // Guardado, mas já respondido: não é erro.
    await t.jogar('e7f6');
    expect(
      t.mensagem,
      '5… exf6 também está no repertório. Agora jogue o outro lance.',
    );
    expect(t.tabuleiro.annotations, isEmpty);
    expect(t.placar, 'Linha 2 de 2 | 4 | 2 | faltam 2 lances');
    await t.jogarTodos(['g7f6']);
    await t.tocar('treino-dica');
    await t.tocar('treino-dica');
    await t.jogar('c8f5');
    expect(chave('fim-titulo'), findsNothing, reason: 'a pausa do último');
    await t.passar(600);
    expect(
      t.fim,
      'Bom treino! | 2 linhas · 8 lances seus | 62% | 5 | 1 | 1 | 1',
    );
    expect(chave('fim-continuar'), findsNothing);
    expect(find.text('Repetir os 3'), findsOneWidget);

    await t.tocarEEsperar('fim-lista');
    final itens = [
      for (final san in ['Nf6', 'exf6', 'Bf5'])
        chave('rever-${arvore.lances.singleWhere((l) => l.san == san).id}'),
    ];
    final alturas = [for (final i in itens) tester.getTopLeft(i).dy];
    expect(alturas, [...alturas]..sort());
    expect(find.text('você jogou 4… Bf5'), findsOneWidget);
    expect(find.text('com dica'), findsOneWidget);
    expect(find.text('viu a resposta'), findsOneWidget);
    // Só o 1. e4 está na base de teste: sem ramificação, a família.
    expect(find.text('4… Nf6'), findsOneWidget);
    expect(find.text("King's Pawn Game"), findsNWidgets(3));
    // Dois toques abrem uma posição só, e nela um estudo só, na linha da
    // pergunta.
    final volta = Completer<void>();
    t.noEstudo = () => volta.future;
    await tester.tap(itens.first);
    await tester.tap(itens.first, warnIfMissed: false);
    await t.passar(500);
    await t.passar(500);
    expect(find.byType(TelaDaPosicaoParaRever), findsOneWidget);
    await tester.tap(chave('posicao-estudo'));
    await tester.tap(chave('posicao-estudo'));
    await t.passar(100);
    expect(t.estudosAbertos, hasLength(1));
    expect(t.estudosAbertos.single.lances.last.san, 'Nxe4');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('embaixo do nome, o tipo do treino, também no fim (T03b)', (
    tester,
  ) async {
    for (final (tipo, comeco, texto) in [
      (TipoDeTreino.repertorioInteiro, '', 'Repertório inteiro'),
      (TipoDeTreino.daquiParaAFrente, 'e4 c6 d4', 'Desde 2. d4'),
      (TipoDeTreino.revisaoDoDia, '', 'Revisão do dia'),
      (TipoDeTreino.novos, '', 'Novos'),
    ]) {
      final t = TreinoDeTeste(tester, arvore);
      await t.abrir(
        tipo: tipo,
        comeco: comeco.isEmpty
            ? LinhaDoEstudo.inicial
            : linhaDe(arvore, comeco),
      );
      expect(t.texto('treino-tipo'), 'Treino · $texto');
      expect(find.text('Caro-Kann'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir();
    await t.passar(600);
    await t.jogar('e7e5');
    await t.jogarTodos(['c7c6']);
    await t.tocarEEsperar('treino-fechar');
    expect(chave('fim-titulo'), findsOneWidget);
    expect(t.texto('treino-tipo'), 'Treino · Repertório inteiro');
    await tester.ensureVisible(chave('fim-repetir'));
    await t.tocarEEsperar('fim-repetir');
    expect(t.texto('treino-tipo'), 'Treino · Repetição');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a barra não estoura em 320 de largura com a letra do sistema em '
      '2', (tester) async {
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir(
      tamanho: const Size(320, 640),
      fonte: 2,
      familia: robotoDosTestes,
    );
    final barra = tester.getRect(find.byType(AppBar));
    final tipo = tester.getRect(chave('treino-tipo'));
    expect(tipo.bottom, lessThanOrEqualTo(barra.bottom));
    expect(tipo.top, greaterThan(tester.getRect(find.text('Caro-Kann')).top));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('na vez do app a pessoa não move peça, nem com lance '
      'antecipado; a velocidade vale do próximo lance em diante', (
    tester,
  ) async {
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir();
    await t.passar(200);
    await t.jogar('c7c6');
    final antes = t.pecas;
    await t.jogar('d7d5'); // na pausa
    expect(t.pecas, antes);
    expect(t.tabuleiro.controller.premove, isNull);
    await t.passar(600);
    expect(t.mensagem, startsWith('As brancas jogaram 2. d4.'));
    expect(t.placar, 'Linha 1 de 2 | 1 | 0 | faltam 7 lances');
    // Só as peças da pessoa.
    await t.jogar('g1f3');
    expect(t.placar, 'Linha 1 de 2 | 1 | 0 | faltam 7 lances');

    await t.tocar('treino-velocidade');
    expect(find.text('3x'), findsOneWidget);
    expect(t.preferencias.velocidade, VelocidadeDoTreino.tresVezes);
    expect(t.tabuleiro.settings.animationDuration.inMilliseconds, 200);
    await t.jogar('d7d5');
    await t.passar(290);
    expect(t.quemMove, PlayerSide.none);
    await t.passar(10);
    expect(t.quemMove, PlayerSide.black);
    await t.tocar('treino-velocidade');
    expect(find.text('1x'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('sair: sem resposta, volta ao estudo; com resposta, o fim em '
      'pausa e "Continuar" na mesma pergunta; na pausa do último lance, o '
      'fim completo', (tester) async {
    final t = TreinoDeTeste(tester, arvore);
    // Sem resposta, mesmo com um erro; dois toques fecham só o treino.
    await t.abrir();
    await t.passar(200);
    await t.jogar('e7e5');
    await tester.tap(chave('treino-fechar'));
    await tester.tap(chave('treino-fechar'), warnIfMissed: false);
    await t.passar(500);
    await t.passar(500);
    expect(find.text('estudo'), findsOneWidget);
    expect(chave('treino-tabuleiro'), findsNothing);

    // Com resposta e um erro na pergunta aberta: pelo voltar do Android.
    await tester.tap(find.text('estudo'));
    await t.passar(500);
    await t.passar(600);
    await t.jogarTodos(['c7c6']);
    await t.tocar('treino-dica');
    await t.jogar('e7e6');
    expect(t.placar, 'Linha 1 de 2 | 1 | 1 | faltam 7 lances');
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(
      t.fim,
      'Treino em pausa | Parou em 1 de 8 lances seus | 100% | 1 | 0 | 0 | 0',
    );
    expect(chave('fim-lista'), findsNothing);
    expect(chave('fim-repetir'), findsNothing);
    expect(
      tester.widget(chave('fim-continuar')),
      isA<FilledButton>(),
      reason: 'o botão cheio',
    );
    // O ✕ do fim fica no lugar do ✕ do treino: não vale logo depois de abrir.
    await t.tocar('treino-fechar');
    expect(chave('fim-titulo'), findsOneWidget);
    await t.tocar('fim-continuar');
    expect(t.mensagem, 'As brancas jogaram 2. d4. Qual é o seu lance?');
    expect(find.text('Dica'), findsOneWidget);
    expect(t.tabuleiro.shapes, isEmpty);
    // O erro da pergunta aberta continua valendo.
    expect(t.placar, 'Linha 1 de 2 | 1 | 1 | faltam 7 lances');

    // Sair na pausa: "Continuar" espera de novo e o app joga.
    await t.jogar('d7d5');
    await t.passar(300);
    await t.tocar('treino-fechar');
    await t.passar(5000);
    expect(t.texto('fim-resumo'), 'Parou em 2 de 8 lances seus');
    expect(find.text('Repetir o lance'), findsOneWidget);
    expect(find.text('Faltam 6 lances'), findsOneWidget);
    await t.tocar('fim-continuar');
    await t.passar(550);
    expect(t.quemMove, PlayerSide.none);
    await t.passar(50);
    expect(t.mensagem, startsWith('As brancas jogaram 3. Nc3.'));

    await t.jogarTodos(['d5e4', 'g8f6']);
    await t.jogar('e7f6');
    await t.tocar('treino-seguir');
    await t.jogar('f8d6');
    await t.tocar('treino-seguir');
    await t.jogarTodos(['g7f6']);
    await t.jogar('c8f5');
    await t.passar(100);
    await t.tocar('treino-fechar');
    expect(
      t.fim,
      'Muito bom! | 2 linhas · 8 lances seus | 87% | 7 | 0 | 1 | 0',
    );
    // Com o fim aberto, o voltar vai ao estudo.
    await tester.binding.handlePopRoute();
    await t.passar(500);
    await t.passar(500);
    expect(find.text('estudo'), findsOneWidget);
  });

  testWidgets('último lance com comentário: "Seguir", a parada e o fim; dois '
      'toques em "Concluir" fecham só o treino', (tester) async {
    final t = TreinoDeTeste(tester, caroKannDoTreino(comentarioNoFim: true));
    await t.abrir();
    await t.passar(200);
    await t.jogarTodos(_ateNxf6);
    await t.jogar('e7f6');
    await t.tocar('treino-seguir');
    await t.jogar('f8d6');
    await t.tocar('treino-seguir');
    await t.jogarTodos(['g7f6']);
    await t.jogar('c8f5');
    await t.passar(5000);
    expect(find.text('Fim comentado.'), findsOneWidget);
    await t.tocar('treino-seguir');
    expect(t.texto('parada-frase'), 'Treino completo');
    await t.passar(600);
    expect(
      t.fim,
      'Perfeito! | 2 linhas · 8 lances seus | 100% | 8 | 0 | 0 | 0',
    );
    expect(tester.widget(chave('fim-concluir')), isA<FilledButton>());
    await tester.tap(chave('fim-concluir'));
    await tester.tap(chave('fim-concluir'), warnIfMissed: false);
    await t.passar(500);
    await t.passar(500);
    expect(find.text('estudo'), findsOneWidget);
  });

  testWidgets(
    '"Repetir os N": pede só os N, com os lances seguidos do app um a '
    'um; ✕ sem resposta volta ao fim de onde saiu',
    (tester) async {
      final t = TreinoDeTeste(tester, arvore);
      await t.abrir();
      await t.passar(200);
      await t.jogarTodos(['c7c6', 'd7d5', 'd5e4']);
      await t.jogar('e7e6'); // errado
      await t.jogarTodos(['g8f6']);
      await t.jogar('e7f6');
      await t.tocar('treino-seguir');
      await t.tocar('treino-dica');
      await t.jogar('f8d6');
      await t.tocar('treino-fechar');
      const emPausa =
          'Treino em pausa | Parou em 6 de 8 lances seus | 66% | 4 | 1 | 1 | 0';
      expect(t.fim, emPausa);

      // Os 7 lances até o 4. Nxe4: a pausa e um a cada 200 ms (R14c).
      await t.tocar('fim-repetir');
      expect(t.placar, 'Linha 1 de 1 | 0 | 0 | faltam 2 lances');
      await t.passar(590);
      expect(find.byKey(const Key('ficha-0')), findsNothing);
      await t.passar(10);
      for (var i = 1; i < 7; i++) {
        expect(chave('ficha-${i - 1}'), findsOneWidget);
        expect(chave('ficha-$i'), findsNothing);
        expect(t.quemMove, PlayerSide.none);
        expect(
          t.mensagem,
          'Indo até a próxima pergunta. Toque no tabuleiro para pular.',
        );
        await t.passar(200);
      }
      expect(t.mensagem, startsWith('As brancas jogaram 4. Nxe4.'));
      expect(t.quemMove, PlayerSide.black);

      // Com um erro e nenhuma resposta: o mesmo fim, a mesma lista.
      await t.jogar('e7e6');
      await tester.tap(chave('treino-fechar'));
      await tester.tap(chave('treino-fechar'));
      await tester.pump();
      expect(t.fim, emPausa);
      expect(find.text('Faltam 2 lances'), findsOneWidget);
      expect(find.text('Repetir os 2'), findsOneWidget);
      await t.tocarEEsperar('fim-lista');
      expect(find.text('você jogou 4… e6'), findsOneWidget);
      expect(find.text('com dica'), findsOneWidget);

      // Pela lista; dois toques não fecham o fim. Com resposta, o fim é o da
      // repetição.
      await tester.tap(chave('rever-repetir'));
      await tester.tap(chave('rever-repetir'), warnIfMissed: false);
      await t.passar(500);
      await t.passar(3000);
      for (var i = 0; i < 12; i++) {
        await t.passar(200);
      }
      expect(t.mensagem, startsWith('As brancas jogaram 4. Nxe4.'));
      await t.jogar('g8f6');
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(
        t.fim,
        'Treino em pausa | Parou em 1 de 2 lances seus | 100% | 1 | 0 | 0 | 0',
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('voltar de uma repetição sem resposta mantém o "Continuar" do '
      'treino em pausa', (tester) async {
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir();
    await t.passar(200);
    await t.jogar('e7e5');
    await t.jogarTodos(['c7c6']);
    await t.tocar('treino-fechar');
    await t.tocar('fim-repetir');
    await t.passar(600);
    expect(t.mensagem, startsWith('As brancas jogaram 1. e4.'));
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(t.texto('fim-resumo'), 'Parou em 1 de 8 lances seus');
    await t.tocar('fim-continuar');
    expect(t.mensagem, startsWith('As brancas jogaram 2. d4.'));
    expect(t.placar, 'Linha 1 de 2 | 0 | 1 | faltam 7 lances');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('"Rever a linha": repete da inicial, com a ficha acompanhando, '
      'e volta como estava, com a dica e o erro; outro toque para', (
    tester,
  ) async {
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir();
    expect(t.ligado('treino-rever-linha'), isFalse, reason: 'sem lances');
    await t.passar(200);
    await t.jogarTodos(['c7c6']);
    await t.tocar('treino-dica');
    final antes = t.pecas;
    await t.jogar('e7e6');
    final dizia = t.mensagem;

    await t.tocar('treino-rever-linha');
    expect(t.pecas, 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR');
    expect(t.quemMove, PlayerSide.none);
    expect(t.tabuleiro.shapes, isEmpty);
    expect(t.tabuleiro.annotations, isEmpty);
    expect(t.ligado('treino-dica'), isFalse);
    String? destacada() {
      for (var i = 0; i < 3; i++) {
        final texto = tester.widget<Text>(
          find.descendant(of: chave('ficha-$i'), matching: find.byType(Text)),
        );
        if (texto.style!.fontWeight == FontWeight.w600) return texto.data;
      }
      return null;
    }

    expect(destacada(), isNull);
    for (final ficha in ['1. e4', 'c6', '2. d4']) {
      await t.passar(500);
      expect(destacada(), ficha);
    }
    expect(t.quemMove, PlayerSide.none);
    await t.passar(500);
    expect((t.pecas, t.mensagem), (antes, dizia));
    expect(t.quemMove, PlayerSide.black);
    expect(t.tabuleiro.shapes.single, isA<Circle>());
    expect(t.tabuleiro.annotations, isEmpty, reason: 'o ✗ saiu com a peça');

    await t.tocar('treino-rever-linha');
    await t.passar(500);
    await t.tocar('treino-rever-linha');
    expect((t.pecas, t.mensagem), (antes, dizia));
    expect(t.quemMove, PlayerSide.black);
    await t.passar(5000);
    expect(t.pecas, antes);

    // No comentário e no fim da linha também vale; o "Seguir" espera.
    await t.jogarTodos(['d7d5', 'd5e4', 'g8f6']);
    await t.jogar('e7f6');
    await t.tocar('treino-rever-linha');
    expect(t.ligado('treino-seguir'), isFalse);
    await t.tocar('treino-rever-linha');
    expect(find.text(comentarioDoExf6), findsOneWidget);
    await t.tocar('treino-seguir');
    await t.jogar('f8d6');
    expect(t.ligado('treino-rever-linha'), isTrue);
    // Sair revendo.
    await t.tocar('treino-rever-linha');
    await t.tocar('treino-fechar');
    expect(t.texto('fim-titulo'), 'Treino em pausa');
    await t.passar(5000);
    await t.tocar('fim-continuar');
    expect(t.mensagem, startsWith('Linha completa.'));
    expect(t.quemMove, PlayerSide.none);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a escolha da promoção fecha ao rever e ao sair', (tester) async {
    final t = TreinoDeTeste(
      tester,
      arvoreDoPgn(
        lerPgn(
          '[Event "x"]\n\n1. h3 a5 2. h4 a4 3. h5 a3 4. h6 axb2 5. hxg7 '
          'bxa1=Q *\n',
        ),
      ),
    );
    await t.abrir();
    await t.passar(200);
    await t.jogarTodos(['a7a5', 'a5a4', 'a4a3', 'a3b2']);
    final tabuleiro = t.tabuleiro.controller;
    await t.jogar('b2a1');
    expect(tabuleiro.pendingPromotion, isNotNull);
    await t.tocar('treino-rever-linha');
    expect(tabuleiro.pendingPromotion, isNull);
    await t.tocar('treino-rever-linha');
    await t.jogar('b2a1');
    expect(tabuleiro.pendingPromotion, isNotNull);
    await t.tocar('treino-fechar');
    await t.tocar('fim-continuar');
    expect(t.tabuleiro.controller.pendingPromotion, isNull);
    expect(t.quemMove, PlayerSide.black);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('roque: ✗ e ✓ na casa final do rei, tocando na torre ou nela', (
    tester,
  ) async {
    final t = TreinoDeTeste(
      tester,
      arvoreDoPgn(
        lerPgn(
          '[Event "x"]\n\n1. e4 e5 2. Nf3 Nf6 3. Bc4 Bc5 4. d3 d6 5. O-O '
          'O-O *\n',
        ),
      ),
    );
    await t.abrir();
    await t.passar(200);
    await t.jogarTodos(['e7e5', 'g8f6', 'f8c5']);
    await t.jogar('e8h8');
    expect(t.mensagem, startsWith('4… O-O não está'));
    expect(t.tabuleiro.annotations.keys, [Square.g8]);
    await t.jogarTodos(['d7d6']);
    await t.jogar('e8h8');
    expect(t.tabuleiro.annotations.keys, [Square.g8]);
    expect(t.tabuleiro.annotations.values.single.symbol, '✓');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('lance que saiu no estudo aberto pela lista: sai dela e do N; '
      'sem nenhum, ela fecha e o treino deixa de estar em pausa', (
    tester,
  ) async {
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir();
    await t.passar(200);
    await t.jogar('e7e5');
    await t.jogarTodos(['c7c6']);
    await t.tocar('treino-dica');
    await t.jogarTodos(['d7d5']);
    await t.tocar('treino-fechar');
    const numeros =
        'Treino em pausa | Parou em 2 de 8 lances seus | 0% | 0 | 1 | 1 | 0';
    expect(t.fim, numeros);
    await t.tocarEEsperar('fim-lista');
    expect(find.text('Repetir os 2'), findsOneWidget);
    int id(String san) => arvore.lances.singleWhere((l) => l.san == san).id;
    Finder item(String san) => chave('rever-${id(san)}');
    t.noEstudo = () => t.arvore = semOLance(t.arvore, 'd5');
    await t.abrirNoEstudo(id('d5'));
    // O lance saiu: a posição fecha sozinha.
    expect(item('d5'), findsNothing);
    expect(find.text('Repetir o lance'), findsOneWidget);

    // A leitura falha: segue com a árvore que tinha.
    final relatados = <FlutterErrorDetails>[];
    final doTeste = FlutterError.onError;
    FlutterError.onError = relatados.add;
    t.erroAoReler = StateError('disco');
    await t.abrirNoEstudo(id('c6'));
    FlutterError.onError = doTeste;
    expect('${relatados.single.context}', contains('abrirRepertorio'));
    await t.tocarEEsperar('posicao-voltar');
    expect(item('c6'), findsOneWidget);

    t
      ..erroAoReler = null
      ..noEstudo = () => t.arvore = ArvoreDoRepertorio.vazia;
    await t.abrirNoEstudo(id('c6'));
    await t.passar(500);
    await t.passar(500);
    // Não sobrou nenhum: o treino está completo (T16b).
    expect(
      t.fim,
      'Continue treinando | 1 linha · 2 lances seus | 0% | 0 | 1 | 1 | 0',
    );
    for (final c in ['fim-lista', 'fim-repetir', 'fim-continuar']) {
      expect(chave(c), findsNothing, reason: c);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('fechar em cada estado não deixa espera pendente', (
    tester,
  ) async {
    // O flutter_test falha no fim do teste se algum Timer continuar.
    final estados = <String, Future<void> Function(TreinoDeTeste)>{
      'pausa do começo': (t) async {},
      'sua vez': (t) => t.passar(200),
      'acertou': (t) async {
        await t.passar(200);
        await t.jogar('c7c6');
      },
      'revendo': (t) async {
        await t.passar(200);
        await t.tocar('treino-rever-linha');
      },
      'fim recente': (t) async {
        await t.passar(200);
        await t.jogar('c7c6');
        await t.tocar('treino-fechar');
      },
      'lances seguidos': (t) async {
        await t.passar(200);
        await t.jogarTodos(['c7c6']);
        await t.tocar('treino-dica');
        await t.jogar('d7d5');
        await t.tocar('treino-fechar');
        await t.tocar('fim-repetir');
        await t.passar(650);
      },
    };
    for (final MapEntry(key: nome, value: chegar) in estados.entries) {
      final t = TreinoDeTeste(tester, arvore);
      await t.abrir();
      await chegar(t);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.binding.transientCallbackCount, 0, reason: nome);
    }
    // Saindo pelo ✕, a tela ainda está na transição: nada mais anda.
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir();
    await t.passar(50);
    await tester.tap(chave('treino-fechar'));
    await t.passar(200);
    expect(chave('ficha-0'), findsNothing);
    await t.passar(1000);
  });

  testWidgets('360 × 640 dp com a fonte a 1,3: nada estoura, e a mensagem e os '
      'botões ficam na tela; deitado também não estoura', (tester) async {
    // A fonte de teste é quadrada, muito mais larga que a do aparelho: aqui a
    // medida usa a Roboto do Flutter, com outro nome para não vazar.
    await carregarRoboto(tester);
    const tela = Size(360, 640);
    void naTela(TreinoDeTeste t, String c) {
      final r = tester.getRect(chave(c));
      expect(
        (Offset.zero & tela).contains(r.topLeft) &&
            (Offset.zero & tela).contains(r.bottomRight),
        isTrue,
        reason: '$c em $r',
      );
      // Inteiro, e não cortado pela rolagem que segura o estouro.
      if (!c.startsWith('treino-')) return;
      final rolagem = Scrollable.of(tester.element(chave(c))).position;
      expect(rolagem.maxScrollExtent, 0, reason: c);
    }

    final t = TreinoDeTeste(tester, arvore);
    await t.abrir(tamanho: tela, fonte: 1.3, familia: robotoDosTestes);
    await t.passar(200);
    naTela(t, 'treino-mensagem');
    await t.jogarTodos(['c7c6', 'd7d5', 'd5e4']);
    await t.jogar('c8f5');
    naTela(t, 'treino-mensagem');
    await t.jogarTodos(['g8f6']);
    naTela(t, 'treino-mensagem');
    await t.jogar('e7f6');
    naTela(t, 'treino-seguir');
    await t.tocar('treino-seguir');
    await t.jogar('f8d6');
    naTela(t, 'treino-mensagem');
    naTela(t, 'treino-seguir');
    await t.tocar('treino-seguir');
    await t.jogar('e7f6');
    naTela(t, 'treino-mensagem');
    await t.jogarTodos(['g7f6']);
    await t.tocar('treino-fechar');
    naTela(t, 'fim-concluir');
    naTela(t, 'fim-repetir');
    await t.tocarEEsperar('fim-lista');
    naTela(t, 'rever-repetir');
    await t.tocar('rever-voltar');
    await t.passar(500);
    await t.passar(500);
    await t.tocar('fim-continuar');

    tester.view.physicalSize = const Size(640, 360);
    await t.passar(100);
    await t.jogar('c8f5');
    await t.passar(600);
    expect(t.texto('fim-titulo'), 'Muito bom!');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('de uma posição do meio e com as brancas: a pergunta sem lance '
      'antes, e o ⇅ vira o tabuleiro', (tester) async {
    final brancas = arvoreDoPgn(
      lerPgn('[Event "x"]\n\n1. e4 e5 ( 1... c5 2. Nf3 ) 2. Nc3 *\n'),
    );
    final t = TreinoDeTeste(tester, brancas);
    await t.abrir(cor: CorDoRepertorio.brancas);
    expect(t.mensagem, 'Qual é o seu lance?');
    expect(t.tabuleiro.orientation, Side.white);
    expect(t.placar, 'Linha 1 de 2 | 0 | 0 | faltam 3 lances');
    await t.tocar('treino-virar');
    expect(t.tabuleiro.orientation, Side.black);
    await t.jogarTodos(['e2e4']); // o apoio toca com as pretas embaixo
    expect(t.mensagem, 'As pretas jogaram 1… e5. Qual é o seu lance?');
    await tester.pumpWidget(const SizedBox.shrink());

    final pretas = arvore;
    var comeco = LinhaDoEstudo.inicial;
    for (var i = 0; i < 9; i++) {
      comeco = comeco.avancar(pretas);
    }
    final t2 = TreinoDeTeste(tester, pretas);
    await t2.abrir(comeco: comeco);
    expect(t2.mensagem, startsWith('As brancas jogaram 5. Nxf6+.'));
    expect(t2.placar, 'Linha 1 de 2 | 0 | 0 | faltam 4 lances');
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
