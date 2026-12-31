// O treino aberto por Aprender (R14c): o trilho, as faixas, o cartão "Agora,
// testar", "Corrigir" e a velocidade; e o app indo até a pergunta, em todos os
// treinos. O caminho inteiro, no app: aprender_test.dart.
import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/etapas_da_sessao.dart';
import 'package:icheckmate/dominio/proxima_linha.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';
import 'package:icheckmate/telas/etapas_trilho.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/caro_kann_do_treino.dart';
import '../apoio/roboto.dart';
import '../apoio/tela_do_treino_de_teste.dart';

const _nome = 'Advance Variation';
final _inteira = EtapaDaSessao.daSessao(escolhe: true, relembra: true);

Future<void> _abrir(
  TreinoDeTeste t, {
  int? guardados,
  List<EtapaDaSessao>? etapas,
  Size tamanho = const Size(411, 850),
  double fonte = 1,
  bool escuro = false,
}) => t.abrir(
  tipo: TipoDeTreino.variante,
  rotulo: _nome,
  deAprender: TreinoDeAprender(
    etapas: etapas ?? _inteira,
    guardados: guardados,
  ),
  tamanho: tamanho,
  fonte: fonte,
  escuro: escuro,
  familia: robotoDosTestes,
);

EtapaDaSessao _atual(WidgetTester tester) =>
    tester.widget<TrilhoDasEtapas>(find.byType(TrilhoDasEtapas)).atual;

/// A 1ª linha, com um erro antes do lance [errar].
Future<void> _ateOFim(TreinoDeTeste t, {required String errar}) async {
  for (final uci in ['c7c6', 'd7d5', 'd5e4', 'g8f6', 'e7f6', 'f8d6']) {
    for (var i = 0; i < 20 && t.quemMove == PlayerSide.none; i++) {
      await t.passar(200);
    }
    if (uci == errar) await t.jogar('a7a6');
    await t.jogar(uci);
    if (uci == 'e7f6') await t.tocar('treino-seguir');
    await t.passar(700);
  }
}

void main() {
  final arvore = caroKannDoTreino();

  testWidgets('o cartão "Agora, testar" segura o treino até o "Começar"; '
      'girar não o repete', (tester) async {
    final t = TreinoDeTeste(tester, arvore);
    await _abrir(t, guardados: 3);
    expect(_atual(tester), EtapaDaSessao.testar);
    expect(t.texto('treino-tipo'), _nome);
    expect(find.text('Agora, testar'), findsOneWidget);
    expect(t.texto('agora-guardados'), 'Você guardou 3 lances novos.');
    expect(t.texto('agora-quantos'), '2 linhas, 8 lances seus.');
    await t.passar(10000);
    await tester.tapAt(const Offset(200, 160));
    await t.passar(3000);
    expect(chave('ficha-0'), findsNothing);
    expect(t.quemMove, PlayerSide.none);
    expect(t.ligado('treino-dica'), isFalse);
    for (final c in ['treino-rever-linha', 'motor']) {
      expect(
        tester
            .widget<IconButton>(
              find.descendant(
                of: chave(c),
                matching: find.byType(IconButton),
                matchRoot: true,
              ),
            )
            .onPressed,
        isNull,
        reason: c,
      );
    }

    await t.tocar('agora-comecar');
    expect(chave('agora-testar'), findsNothing);
    await t.passar(900);
    expect(
      t.mensagem,
      'De memória. As brancas jogaram 1. e4. Qual é o seu lance?',
    );
    expect(chave('faixa-testar'), findsOneWidget);
    expect(t.quemMove, PlayerSide.black);

    // Lance errado e dica: a mensagem de sempre, sem faixa.
    await t.jogar('e7e5');
    expect(chave('faixa-testar'), findsNothing);
    tester.view.physicalSize = const Size(850, 411);
    await tester.pump();
    tester.view.physicalSize = const Size(411, 850);
    await tester.pump();
    expect(chave('agora-testar'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('sair do cartão: direto, porque nada foi respondido; sem '
      'guardados, a frase deles some', (tester) async {
    final t = TreinoDeTeste(tester, arvore);
    await _abrir(t, guardados: 0);
    expect(chave('agora-testar'), findsOneWidget);
    expect(chave('agora-guardados'), findsNothing);
    await t.tocarEEsperar('treino-fechar');
    expect(find.text('estudo'), findsOneWidget);
    expect(t.treinos.gravadores.every((g) => g.gravadas.isEmpty), isTrue);
  });

  testWidgets(
    '"Corrigir 1 lance": o trilho, o nome da variante e a corrida, que '
    'pula os primeiros, anda um a um e aceita o toque',
    (tester) async {
      final t = TreinoDeTeste(tester, arvore);
      await _abrir(t, etapas: EtapaDaSessao.daSessao(escolhe: false));
      expect(chave('agora-testar'), findsNothing);
      await _ateOFim(t, errar: 'f8d6');
      await t.tocar('treino-fechar');
      expect(find.byType(TrilhoDasEtapas), findsNothing);
      expect(find.text('Corrigir 1 lance'), findsOneWidget);
      await t.tocarEEsperar('fim-lista');
      expect(find.text('Corrigir 1 lance'), findsOneWidget);
      await t.tocarEEsperar('rever-voltar');

      await t.tocar('fim-repetir');
      expect(_atual(tester), EtapaDaSessao.corrigir);
      expect(t.texto('treino-tipo'), _nome);
      const indo =
          'Indo até o lance para corrigir. Toque no tabuleiro para pular.';
      expect(t.mensagem, indo);
      expect(chave('faixa-corrigir'), findsOneWidget);
      await t.passar(890);
      expect(chave('ficha-0'), findsNothing);
      // 11 lances: os 3 primeiros de uma vez, e os outros a cada 250 ms.
      await t.passar(20);
      expect(chave('ficha-2'), findsOneWidget);
      expect(chave('ficha-3'), findsNothing);
      expect(t.tabuleiro.settings.animationDuration.inMilliseconds, 166);
      await t.passar(250);
      expect(chave('ficha-3'), findsOneWidget);
      expect(chave('ficha-4'), findsNothing);
      expect(t.quemMove, PlayerSide.none);

      await t.tocar('treino-pular');
      const pergunta =
          'Para corrigir. As brancas jogaram 6. c3. Tente de novo.';
      expect(t.mensagem, pergunta);
      expect(chave('treino-pular'), findsNothing);
      expect(t.quemMove, PlayerSide.black);
      // Nada ficou andando.
      await t.passar(3000);
      expect(t.mensagem, pergunta);
      expect(chave('ficha-10'), findsOneWidget);
      expect(chave('ficha-11'), findsNothing);

      await t.jogar('a7a6');
      await t.jogar('f8d6');
      await t.passar(900);
      expect(find.text('Corrigir 1 lance'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('sem toque, a corrida chega sozinha, com o último lance na '
      'velocidade escolhida; sair no meio não deixa espera', (tester) async {
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir();
    await _ateOFim(t, errar: 'f8d6');
    await t.tocar('treino-fechar');
    // Fora de Aprender, como antes.
    expect(find.byType(TrilhoDasEtapas), findsNothing);
    expect(find.text('Repetir o lance'), findsOneWidget);
    await t.tocar('fim-repetir');
    expect(
      t.mensagem,
      'Indo até a próxima pergunta. Toque no tabuleiro para pular.',
    );
    await t.passar(600);
    for (var i = 3; i < 10; i++) {
      expect(chave('ficha-$i'), findsNothing);
      await t.passar(200);
    }
    expect(chave('ficha-9'), findsOneWidget);
    expect(chave('ficha-10'), findsNothing);
    expect(t.tabuleiro.settings.animationDuration.inMilliseconds, 400);
    await t.passar(200);
    expect(t.mensagem, 'As brancas jogaram 6. c3. Qual é o seu lance?');

    // De novo, saindo no meio.
    await t.tocarEEsperar('treino-fechar');
    await t.tocar('fim-repetir');
    await t.passar(700);
    await t.tocarEEsperar('treino-fechar');
    await t.passar(3000);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('o toque também pula "Repetindo até…"', (tester) async {
    final t = TreinoDeTeste(tester, arvore);
    t.preferencias.proximaLinha = ProximaLinha.comeco;
    await t.abrir();
    await _ateOFim(t, errar: '');
    await t.tocar('treino-seguir');
    expect(t.mensagem, startsWith('Repetindo até'));
    await t.tocar('treino-pular');
    expect(t.quemMove, PlayerSide.black);
    expect(t.mensagem, startsWith('As brancas jogaram 5. Nxf6+.'));
    await t.passar(3000);
    expect(t.mensagem, startsWith('As brancas jogaram 5. Nxf6+.'));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a velocidade de Aprender é outra: começa em 1x, e o botão muda '
      'só a dela, também na repetição de uma prova', (tester) async {
    final t = TreinoDeTeste(tester, arvore);
    for (final etapas in [_inteira, <EtapaDaSessao>[]]) {
      t.preferencias.velocidadeDeAprender = VelocidadeDoTreino.umaVez;
      await _abrir(t, etapas: etapas);
      expect(
        find.byType(TrilhoDasEtapas),
        etapas.isEmpty ? findsNothing : findsOneWidget,
      );
      expect(find.text('1x'), findsOneWidget);
      await t.tocar('treino-velocidade');
      await t.tocar('treino-velocidade');
      expect(find.text('3x'), findsOneWidget);
      expect(t.preferencias.velocidadeDeAprender, VelocidadeDoTreino.tresVezes);
      expect(t.preferencias.velocidade, VelocidadeDoTreino.duasVezes);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    await t.abrir();
    expect(find.text('2x'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('o leitor de tela diz a etapa', (tester) async {
    final leitor = tester.ensureSemantics();
    final t = TreinoDeTeste(tester, arvore);
    await _abrir(t);
    expect(find.bySemanticsLabel('Etapa 3 de 4: Testar'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    leitor.dispose();
  });

  for (final escuro in [false, true]) {
    testWidgets('320 × 640 com a letra a 2,0 e a tela deitada, '
        '${escuro ? 'escuro' : 'claro'}: nada estoura', (tester) async {
      await carregarRoboto(tester);
      final t = TreinoDeTeste(tester, arvore);
      for (final (tamanho, fonte) in [
        (const Size(320, 640), 2.0),
        (const Size(320, 640), 1.0),
        (const Size(850, 411), 1.0),
      ]) {
        await _abrir(
          t,
          guardados: 3,
          tamanho: tamanho,
          fonte: fonte,
          escuro: escuro,
        );
        final trilho = tester.getRect(chave('trilho'));
        expect(trilho.left, 8);
        expect(trilho.right, tamanho.width - 8);
        // Sem caber, só a de agora tem nome.
        expect(
          find.descendant(of: chave('trilho'), matching: find.byType(Text)),
          tamanho.width == 320 ? findsOneWidget : findsNWidgets(4),
        );
        // Os traços ocupam a sobra: a última etapa fica na borda.
        expect(
          tester.getRect(chave('etapa-corrigir')).right,
          closeTo(trilho.right - 7.6, 1),
        );
        await tester.ensureVisible(chave('agora-comecar'));
        await t.tocar('agora-comecar');
        await t.passar(900);
        expect(t.mensagem, startsWith('De memória.'));
        expect(tester.getRect(chave('trilho')), trilho);
        expect(
          tester.getSize(chave('treino-tabuleiro')).width,
          greaterThan(90),
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }

  testWidgets('na tela do emulador, o trilho não encolhe o tabuleiro', (
    tester,
  ) async {
    await carregarRoboto(tester);
    final t = TreinoDeTeste(tester, arvore);
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
    double lado() => tester.getSize(chave('treino-tabuleiro')).width;
    await t.abrir(tamanho: const Size(411, 914), familia: robotoDosTestes);
    final antes = lado();
    await tester.pumpWidget(const SizedBox.shrink());
    await _abrir(t, tamanho: const Size(411, 914));
    expect((antes, lado()), (411, 411));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
