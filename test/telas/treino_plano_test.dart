// A tela do treino com planos (R08a) e as correções da T16b: a mensagem do
// plano, a espera sem mexer no tabuleiro, "Rever a linha", a pausa com o
// repertório mudado, "Continuar" depois do ramo, a folga da "Dica" e o aviso
// de treino não guardado. As regras: treino_com_plano_test.dart e
// continuar_test.dart.
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino_antigo.dart';
import 'package:icheckmate/dominio/treino_feito.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/arvore_com_planos.dart';
import '../apoio/caro_kann_do_treino.dart';
import '../apoio/roboto.dart';
import '../apoio/tela_do_treino_de_teste.dart';

/// Até a 1ª pergunta do Caro-Kann, com erro nela, e o 2… d5: 2 de 8.
Future<void> _parar(TreinoDeTeste t) async {
  await t.passar(200);
  await t.jogar('e7e5');
  await t.jogarTodos(['c7c6', 'd7d5']);
  await t.tocarEEsperar('treino-fechar');
}

/// O texto da mensagem sem a bandeira.
String _mensagem(TreinoDeTeste t) => t.mensagem.replaceAll('\uFFFC', '').trim();

void main() {
  late FlutterExceptionHandler? tratador;
  setUp(() => tratador = FlutterError.onError);
  tearDown(() => FlutterError.onError = tratador);

  final plano = arvoreComPlanos([linhaComPlano]);

  testWidgets('o app joga a espera com a pausa, sem mexer no tabuleiro, e '
      'pergunta o passo; o último lance de verdade continua marcado', (
    tester,
  ) async {
    final t = TreinoDeTeste(tester, plano);
    await t.abrir(comeco: linhaDe(plano, linhaAntesDoPlano));
    final pecas = t.pecas;
    expect(t.quemMove, PlayerSide.none, reason: 'a pausa antes da espera');
    await t.passar(600);
    expect(t.quemMove, PlayerSide.black);
    expect(t.pecas, pecas);
    expect(
      _mensagem(t),
      'Plano, passo 1 de 4. As brancas esperam. Qual é o seu lance?',
    );
    expect(
      find.descendant(
        of: chave('treino-mensagem'),
        matching: find.byIcon(Icons.flag_outlined),
      ),
      findsOneWidget,
    );
    expect(t.tabuleiro.controller.game.lastMove, Move.parse('a7a6'));

    await t.jogarTodos(['c5a7']);
    expect(_mensagem(t), startsWith('Plano, passo 2 de 4. As brancas esper'));
    expect(t.tabuleiro.controller.game.lastMove, Move.parse('c5a7'));
    await t.jogar('f8e8');
    expect(_mensagem(t), startsWith('9… Re8 não está neste repertório.'));

    // "Rever a linha": 14 lances, a espera com o Ba7 e a outra espera, que
    // não gasta um passo do relógio.
    await t.tocar('treino-rever-linha');
    for (var i = 0; i < 15; i++) {
      expect(t.quemMove, PlayerSide.none, reason: 'passo $i');
      await t.passar(500);
    }
    await t.passar(500);
    expect(t.quemMove, PlayerSide.black);
    expect(_mensagem(t), startsWith('9… Re8 não está neste repertório.'));

    await t.jogarTodos(['h7h6', 'f8e8', 'c8e6']);
    await t.passar(600);
    expect(t.texto('fim-resumo'), '1 linha · 4 lances seus');
    expect(t.texto('fim-errado'), '1');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a mensagem do plano cabe em 360 × 640 dp com a fonte a 1,3', (
    tester,
  ) async {
    await carregarRoboto(tester);
    final t = TreinoDeTeste(tester, plano);
    await t.abrir(
      comeco: linhaDe(plano, linhaAntesDoPlano),
      tamanho: const Size(360, 640),
      fonte: 1.3,
      familia: robotoDosTestes,
    );
    await t.passar(600);
    expect(_mensagem(t), startsWith('Plano, passo 1 de 4.'));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('em pausa, lance apagado no estudo: o fim já mostra a conta '
      'nova, e "Continuar" segue no mesmo treino gravado', (tester) async {
    final t = TreinoDeTeste(tester, caroKannDoTreino());
    await t.abrir();
    await _parar(t);
    expect(t.texto('fim-resumo'), 'Parou em 2 de 8 lances seus');
    await t.tocarEEsperar('fim-lista');
    final c6 = t.arvore.lances.singleWhere((l) => l.san == 'c6');
    // O 5… gxf6 e o 6… Bf5 saem.
    t.noEstudo = () => t.arvore = semOLance(t.arvore, 'gxf6');
    await t.abrirNoEstudo(c6.id);
    await t.tocarEEsperar('posicao-voltar');
    await t.tocarEEsperar('rever-voltar');
    expect(t.texto('fim-resumo'), 'Parou em 2 de 6 lances seus');
    expect(t.treinos.gravadores.single.pedidos, 8, reason: 'só na próxima');

    await t.tocar('fim-continuar');
    await t.passar(600);
    expect(t.mensagem, startsWith('As brancas jogaram 3. Nc3.'));
    expect(t.placar, 'Linha 1 de 1 | 1 | 1 | faltam 4 lances');
    await t.jogarTodos(['d5e4']);
    expect(t.treinos.gravadores.single.pedidos, 6);
    expect(t.treinos.gravadores.single.gravadas, hasLength(3));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('no fim completo do ramo, "Continuar" volta ao treino em pausa '
      'de onde ele saiu, sem os lances respondidos nele', (tester) async {
    final t = TreinoDeTeste(tester, caroKannDoTreino());
    await t.abrir(base: aberturasDoCaroKann);
    await t.passar(200);
    await t.jogarTodos(['c7c6', 'd7d5', 'd5e4', 'g8f6']);
    await t.tocar('treino-dica');
    await t.jogar('e7f6');
    await t.tocar('treino-seguir');
    await t.tocar('treino-dica');
    await t.jogar('f8d6');
    await t.passar(600);
    await t.tocarEEsperar('treino-fechar');
    expect(t.texto('fim-resumo'), 'Parou em 6 de 8 lances seus');
    await t.tocar('fim-ramo');
    for (var i = 0; i < 25 && t.quemMove == PlayerSide.none; i++) {
      await t.passar(200);
    }
    await t.jogar('e7f6');
    await t.tocar('treino-seguir');
    await t.jogarTodos(['f8d6']);
    expect(t.texto('fim-titulo'), 'Perfeito!');
    expect(tester.widget(chave('fim-continuar')), isA<FilledButton>());
    await t.tocar('fim-continuar');
    expect(t.placar, endsWith('faltam 2 lances'));
    expect(
      [for (final g in t.treinos.gravadores) (g.tipo, g.gravadas.length)],
      [(TipoDeTreino.repertorioInteiro, 6), (TipoDeTreino.ramoMaisFraco, 2)],
    );
    // O treino estava no fim da 1ª linha: volta a ela.
    await t.passar(200);
    expect(chave('treino-seguir'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('dois toques rápidos em "Continuar" não pedem a "Dica"; 300 ms '
      'depois, ela vale', (tester) async {
    final t = TreinoDeTeste(tester, caroKannDoTreino());
    await t.abrir();
    await _parar(t);
    await t.tocar('fim-continuar');
    await t.passar(200);
    expect(t.ligado('treino-dica'), isTrue, reason: 'não muda de aparência');
    await t.tocar('treino-dica');
    expect(t.tabuleiro.shapes, isEmpty);
    expect(t.mensagem, startsWith('As brancas jogaram 3. Nc3.'));
    await t.passar(100);
    await t.tocar('treino-dica');
    expect(t.tabuleiro.shapes.single, isA<Circle>());
    // Sair dentro da folga: o flutter_test falha se algum Timer continuar.
    await t.tocarEEsperar('treino-fechar');
    await t.tocar('fim-continuar');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('"Não foi possível guardar" sai na volta de um treino do '
      'gráfico, se a resposta pendente já foi gravada', (tester) async {
    FlutterError.onError = (d) {
      if (d is! DetalhesDoErroDoApp) tratador?.call(d);
    };
    final t = TreinoDeTeste(tester, caroKannDoTreino());
    t.treinos
      ..erroAoGravar = StateError('disco cheio')
      ..historico = (
        diasSeguidos: 1,
        treinos: [
          for (final id in [30, 20])
            TreinoGuardado(
              id: id,
              tipo: TipoDeTreino.repertorioInteiro,
              comeco: const [],
              desde: null,
              primeiraRespostaEm: DateTime(2026, 12, id - 10),
              numeros: const NumerosDoFim(
                certos: 1,
                errados: 0,
                comDica: 0,
                viuAResposta: 0,
                total: 1,
                linhas: 1,
              ),
            ),
        ],
      );
    await t.abrir();
    await _parar(t);
    expect(chave('fim-nao-guardado'), findsOneWidget);
    await t.tocar('barra-1');
    await t.passar(100);
    // O treino aberto por lá gravou, e levou junto o que faltava deste.
    t.treinos.erroAoGravar = null;
    await tester.runAsync(t.treinos.gravadores.single.gravarOQueFalta);
    t.treinos.voltarDoAntigo();
    await t.passar(100);
    expect(chave('fim-nao-guardado'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
