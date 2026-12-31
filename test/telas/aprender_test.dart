// A aba Aprender (R14) no app inteiro, com motor falso e uma base de lances
// pequena: criar pela "＋ Abertura", montar e treinar uma variante, parar no meio
// e passar de uma aba para a outra. As contas dos níveis, sem tela:
// niveis_da_abertura_test.dart; o que cabe na tela: aprender_layout_test.dart.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/icheckmate_app.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/telas/aprender_abertura.dart';
import 'package:icheckmate/telas/aprender_bolinha.dart';
import 'package:icheckmate/telas/estudo.dart';
import 'package:icheckmate/telas/montagem_rating.dart';
import 'package:icheckmate/telas/montagem_tela.dart';
import 'package:icheckmate/telas/treino.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/aprender_no_app.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/treino_no_app.dart' show chave, esperar, jogar, texto, tocar;

void main() {
  testWidgets('sem escolher a aba, nem a base é lida nem os níveis contados', (
    tester,
  ) async {
    var leituras = 0;
    final app = await abrirEmAprender(
      tester,
      linhas: ['e4 c6'],
      emAprender: partidaDaCaroKann,
      base: () async {
        leituras++;
        return baseDaCaroKann();
      },
    );
    expect(leituras, 0);
    expect(find.text('Meu', skipOffstage: false), findsNothing);
    await tocar(tester, 'aba-aprender');
    expect(leituras, 1);
    expect(find.text('Meu'), findsOneWidget);
    expect(texto(tester, 'aprender-quanto-1'), '0%');
    expect(find.text('Por começar'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('o app abre em Aprender: sem abertura, a base não é lida; a 1ª '
      'que entra a lê (R14e)', (tester) async {
    var leituras = 0;
    final app = await abrirEmAprender(
      tester,
      linhas: ['e4 c6'],
      abaInicial: ICheckmateApp.abaDeFabrica,
      base: () async {
        leituras++;
        return baseDaCaroKann();
      },
    );
    expect(find.text('O que você quer aprender?'), findsOneWidget);
    expect(leituras, 0);
    // Ir e voltar também não.
    await tocar(tester, 'aba-meus-treinos');
    await voltar(tester);
    expect(find.text('O que você quer aprender?'), findsOneWidget);
    expect(leituras, 0);
    app.preferencias.aprender(1, partidaDaCaroKann);
    await esperar(tester);
    expect(leituras, 1);
    expect(texto(tester, 'aprender-quanto-1'), '0%');
    await fecharApp(tester, app.banco);
  });

  testWidgets('abrir o app com aberturas não espera a conta: a lista logo, com '
      '"…", e os números depois (R14e)', (tester) async {
    final base = Completer<BaseDeLances>();
    final app = await abrirEmAprender(
      tester,
      linhas: ['e4 c6'],
      emAprender: partidaDaCaroKann,
      abaInicial: ICheckmateApp.abaDeFabrica,
      base: () => base.future,
    );
    expect(find.text('Meu'), findsOneWidget);
    expect(texto(tester, 'aprender-quanto-1'), '…');
    base.complete(baseDaCaroKann());
    await esperar(tester);
    expect(texto(tester, 'aprender-quanto-1'), '0%');
    await fecharApp(tester, app.banco);
  });

  testWidgets('＋ Abertura: nasce em Aprender, monta e treina a variante, e a '
      'bolinha fecha com a próxima escolhida', (tester) async {
    final app = await abrirEmAprender(tester);
    await tocar(tester, 'aba-aprender');
    expect(find.text('O que você quer aprender?'), findsOneWidget);
    await criarACaroKann(tester);

    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(texto(tester, 'aprender-cor'), 'Pretas');
    expect(app.preferencias.aprendendo.value, {1: partidaDaCaroKann});
    expect(app.preferencias.comecoDaMontagem(1), partidaDaCaroKann);
    expect(bolinhas(tester), [
      // A do livro primeiro; os nomes que faltam são do app (R14e).
      'bronze Advance Variation <',
      'bronze Cavalo em f3',
      'bronze Cavalo em c3',
      'bronze Peão em d4',
      'bronze Exchange Variation',
    ]);
    // O livrinho: na bolinha dela, na legenda e para o leitor de tela.
    Finder livrinho(int i) => find.descendant(
      of: chave('variante-bronze-$i'),
      matching: find.byIcon(Icons.menu_book),
    );
    expect(livrinho(0), findsOneWidget);
    expect(livrinho(1), findsNothing);
    expect(find.text('está no livro; estas vêm primeiro'), findsOneWidget);
    for (final rotulo in [
      RegExp(r'^Advance Variation, 20%, .*, por fazer, está no livro$'),
      RegExp(r'^Cavalo em f3, 30%, .*, por fazer$'),
    ]) {
      expect(find.bySemanticsLabel(rotulo), findsOneWidget);
    }
    expect(chave('aprender-sem-nome'), findsNothing);
    await verETocar(tester, chave('variante-bronze-1'));
    expect(texto(tester, 'aprender-nome'), 'Cavalo em f3');
    expect(texto(tester, 'aprender-sem-nome'), '2. Nf3 · nome dado pelo app');
    expect(
      find.text('Aparece em 30 de cada 100 partidas desta abertura.'),
      findsOneWidget,
    );
    expect(find.text('Profundidade 2: vai até o lance 3.'), findsOneWidget);
    expect(chave('nivel-coberto-prata'), findsOneWidget);

    await verETocar(tester, chave('variante-bronze-0'));
    expect(texto(tester, 'aprender-nome'), 'Advance Variation');
    expect(find.text('Lances mais comuns:'), findsOneWidget);
    await tocar(tester, 'aprender-treinar');
    expect(find.byType(TelaDaMontagem), findsOneWidget);
    // Nova: o app ensina o 1… c6 (R14e).
    expect(chave('faixa-aprender'), findsOneWidget);
    expect(chave('etapa-relembrar'), findsNothing);
    await relembrar(tester, ['c7c6']);
    expect(find.text('Advance Variation · faltam uns 2'), findsOneWidget);
    expect(await guardarTudo(tester), 2);

    // O treino no lugar da montagem, do lance 1, com o nome da variante.
    expect(find.byType(TelaDoTreino), findsOneWidget);
    expect(texto(tester, 'treino-tipo'), 'Advance Variation');
    expect(texto(tester, 'agora-guardados'), 'Você guardou 2 lances novos.');
    expect(texto(tester, 'agora-quantos'), '1 linha, 3 lances seus.');
    await comecarOTeste(tester);
    // O 3… c5 é o do Stockfish falso: no empate, vem antes do 3… Bf5 (R14c).
    for (final uci in ['c7c6', 'd7d5', 'c6c5']) {
      await responderNoTreino(tester, uci);
    }
    await voltar(tester);
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(bolinhas(tester).take(3), [
      'bronze Advance Variation ✓',
      'bronze Cavalo em f3 <',
      'bronze Cavalo em c3',
    ]);
    final treino = (await app.treinos(tester)).single;
    expect(treino.tipo.name, 'variante');
    expect(treino.desde, 'Advance Variation');

    // Feita: direto ao treino, com o botão "Treinar de novo".
    await verETocar(tester, chave('variante-bronze-0'));
    expect(find.text('Você já treinou esta variante.'), findsOneWidget);
    expect(find.text('Treinar de novo'), findsOneWidget);
    await tocar(tester, 'aprender-treinar');
    expect(find.byType(TelaDoTreino), findsOneWidget);
    await voltar(tester);

    // A seguinte: o 1… c6 já foi testado, e agora é de memória (R14e).
    await verETocar(tester, chave('variante-bronze-1'));
    await tocar(tester, 'aprender-treinar');
    expect(find.text('Cavalo em f3 · relembrando'), findsOneWidget);
    expect(chave('etapa-relembrar'), findsOneWidget);
    expect(chave('relembrar-mostrar'), findsOneWidget);
    expect(
      texto(tester, 'relembrar-frase'),
      'Relembre. As brancas jogaram 1. e4. Jogue o lance que você já sabe.',
    );
    await voltar(tester);

    await voltar(tester);
    expect(find.byType(TelaDaAbertura), findsNothing);
    expect(texto(tester, 'aprender-quanto-1'), isNot('0%'));
    expect(find.textContaining('1 de '), findsOneWidget);

    // De novo pela mesma linha: abre a que já existe.
    await criarACaroKann(tester);
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(app.preferencias.aprendendo.value.keys, [1]);
    await fecharApp(tester, app.banco);
  });

  testWidgets(
    'sem rating, a pergunta tem o título da aba; nada fala em etapa',
    (tester) async {
      final app = await abrirEmAprender(tester, comRating: false);
      await criarACaroKann(tester);
      expect(find.byType(TelaDoRating), findsOneWidget);
      expect(find.widgetWithText(AppBar, 'Aprender'), findsOneWidget);
      expect(find.text('Montar com ajuda'), findsNothing);
      await fecharApp(tester, app.banco);
    },
  );

  testWidgets(
    'parar no meio da montagem: volta à tela com o que foi guardado',
    (tester) async {
      final app = await abrirEmAprender(
        tester,
        linhas: ['e4 c6'],
        emAprender: partidaDaCaroKann,
      );
      await tocar(tester, 'aba-aprender');
      await tocar(tester, 'aprender-1');
      await tester.tap(chave('variante-bronze-0'));
      await esperar(tester);
      await tocar(tester, 'aprender-treinar');
      await relembrar(tester, ['c7c6']);
      await tester.tap(chave('guardar-d7d5'));
      await esperar(tester);
      expect(find.text('Advance Variation · falta 1'), findsOneWidget);
      await voltar(tester);
      expect(find.byType(TelaDaAbertura), findsOneWidget);
      expect(find.byType(TelaDoTreino), findsNothing);
      expect(await app.treinos(tester), isEmpty);
      expect(bolinhas(tester).where((b) => b.contains('✓')), isEmpty);
      // Falta só a 3ª: a montagem abre nela.
      await tester.tap(find.text('Advance Variation').first);
      await esperar(tester);
      await tocar(tester, 'aprender-treinar');
      await relembrar(tester, ['c7c6', 'd7d5']);
      expect(find.text('Advance Variation · falta 1'), findsOneWidget);
      // Pulada, há o 2… d5 para treinar.
      await tocar(tester, 'montagem-pular');
      expect(find.byType(TelaDoTreino), findsOneWidget);
      await fecharApp(tester, app.banco);
    },
  );

  testWidgets('errar um e concluir deixa por fazer; errar de novo no treino '
      'seguinte fecha a bolinha, e o lance fica na Revisão do dia', (
    tester,
  ) async {
    final app = await abrirEmAprender(
      tester,
      linhas: ['e4 c6 d4 d5 e5 Bf5'],
      emAprender: partidaDaCaroKann,
    );
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-1');
    Future<void> treinar() async {
      await verETocar(tester, chave('variante-bronze-0'));
      expect(texto(tester, 'aprender-nome'), 'Advance Variation');
      await tocar(tester, 'aprender-treinar');
      expect(find.byType(TelaDaMontagem), findsNothing);
      expect(find.byType(TelaDoTreino), findsOneWidget);
    }

    await treinar();
    for (final uci in ['c7c6', 'g7g6', 'd7d5', 'c8f5']) {
      await responderNoTreino(tester, uci);
    }
    await verETocar(tester, chave('fim-concluir'));
    expect(bolinhas(tester)[0], 'bronze Advance Variation <');

    // 3… Bf5 já foi: o treino pede só até 2… d5, que falta.
    await treinar();
    await responderNoTreino(tester, 'c7c6');
    await responderNoTreino(tester, 'g7g6');
    await responderNoTreino(tester, 'd7d5');
    expect(chave('fim-repetir'), findsOneWidget);
    await voltar(tester);
    expect(bolinhas(tester)[0], 'bronze Advance Variation ✓');
    await voltar(tester);
    await tocar(tester, 'aba-meus-treinos');
    // Nenhum repertório em Treinar: a tela vazia, com a revisão em cima.
    expect(find.text('Revisão do dia'), findsOneWidget);
    expect(chave('ver-prontos'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('errar e errar de novo na repetição: feita', (tester) async {
    final app = await abrirEmAprender(
      tester,
      linhas: ['e4 c6 d4 d5 e5 Bf5'],
      emAprender: partidaDaCaroKann,
    );
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-1');
    await verETocar(tester, chave('variante-bronze-0'));
    await tocar(tester, 'aprender-treinar');
    for (final uci in ['c7c6', 'g7g6', 'd7d5', 'c8f5']) {
      await responderNoTreino(tester, uci);
    }
    await verETocar(tester, chave('fim-repetir'));
    await responderNoTreino(tester, 'c7c6');
    if (chave('fim-titulo').evaluate().isEmpty) {
      await responderNoTreino(tester, 'g7g6');
      await responderNoTreino(tester, 'd7d5');
    }
    await voltar(tester);
    expect(bolinhas(tester)[0], 'bronze Advance Variation ✓');
    await fecharApp(tester, app.banco);
  });

  testWidgets('pular tudo, sem lance a treinar, volta à tela da abertura', (
    tester,
  ) async {
    final app = await abrirEmAprender(
      tester,
      linhas: ['e4 c6'],
      emAprender: partidaDaCaroKann,
    );
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-1');
    await tocar(tester, 'aprender-treinar');
    await relembrar(tester, ['c7c6']);
    await tocar(tester, 'montagem-pular');
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(find.byType(TelaDoTreino), findsNothing);
    await fecharApp(tester, app.banco);
  });

  testWidgets('passar de aba e voltar, a lixeira e o DESFAZER', (tester) async {
    final app = await abrirEmAprender(tester, linhas: ['e4 c6 d4 d5']);
    await tocar(tester, 'menu-1');
    await tocar(tester, 'passar-1');
    expect(find.text('Agora está em Aprender.'), findsOneWidget);
    expect(find.text('Meu'), findsNothing);
    // A mesma linha de "Montar com ajuda".
    expect(app.preferencias.aprendendo.value, {1: partidaDaCaroKann});

    await tocar(tester, 'aba-aprender');
    expect(find.text('Meu'), findsOneWidget);
    await tocar(tester, 'menu-1');
    expect(chave('montar-1'), findsNothing);
    for (final item in ['treinos', 'conferir', 'editar', 'exportar']) {
      expect(chave('$item-1'), findsOneWidget);
    }
    await tocar(tester, 'lixeira-1');
    expect(find.text('Meu'), findsNothing);
    await tester.tap(find.text('DESFAZER'));
    await esperar(tester);
    expect(find.text('Meu'), findsOneWidget);

    await tocar(tester, 'menu-1');
    await tocar(tester, 'passar-1');
    expect(find.text('Agora está em Treinar.'), findsOneWidget);
    expect(find.text('Meu'), findsNothing);
    await tocar(tester, 'aba-meus-treinos');
    expect(find.text('Meu'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('a faixa trocada com a aba montada refaz a conta; um nível '
      'coberto se descobre com um toque', (tester) async {
    final app = await abrirEmAprender(
      tester,
      linhas: ['e4 c6'],
      emAprender: partidaDaCaroKann,
      base: () async => baseDeLancesPequena(const {
        'e4 c6': {'d4': 900, 'Nf3': 70},
        'e4 c6 d4': {'d5': 900},
        'e4 c6 Nf3': {'d5': 70},
      }),
    );
    await tocar(tester, 'aba-aprender');
    app.preferencias.ratingDosAdversarios = FaixaDeRating.de1600a1799;
    await esperar(tester);
    expect(texto(tester, 'aprender-quanto-1'), '0%');
    await tocar(tester, 'aprender-1');
    expect(bolinhas(tester), hasLength(1));
    await tocar(tester, 'aprender-ajuda');
    expect(find.text('Como funcionam as medalhas'), findsOneWidget);
    await verETocar(tester, chave('medalhas-entendi'));
    expect(find.text('Como funcionam as medalhas'), findsNothing);
    await tocar(tester, 'nivel-coberto-prata');
    expect(bolinhas(tester), hasLength(2));
    await tocar(tester, 'aprender-estudo');
    expect(find.byType(TelaDoEstudo), findsOneWidget);
    await voltar(tester);
    expect(bolinhas(tester), hasLength(2));
    await fecharApp(tester, app.banco);
  });

  testWidgets('poucas partidas e a base que não abre: o aviso no lugar dos '
      'níveis', (tester) async {
    final semPartidas = await abrirEmAprender(
      tester,
      linhas: ['a3 a6'],
      emAprender: const ['a2a3', 'a7a6'],
    );
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-1');
    expect(find.textContaining('Poucas partidas'), findsOneWidget);
    expect(chave('aprender-estudo'), findsOneWidget);
    await fecharApp(tester, semPartidas.banco);

    final registro = RegistroDeErros.emMemoria();
    final tratador = FlutterError.onError;
    FlutterError.onError = (_) {};
    final desinstalar = instalarCapturadorDeErros(registro);
    final semBase = await abrirEmAprender(
      tester,
      linhas: ['e4 c6'],
      emAprender: partidaDaCaroKann,
      base: () async => throw const FormatException('estragada'),
    );
    await tocar(tester, 'aba-aprender');
    expect(find.text('Meu'), findsOneWidget);
    expect(registro.erros.keys, contains(AreaDoDiagnostico.aberturas));
    await tocar(tester, 'aprender-1');
    expect(find.byType(BolinhaDaVariante), findsNothing);
    expect(find.text('Não foi possível abrir a base de lances.'), findsWidgets);
    desinstalar();
    FlutterError.onError = tratador;
    await fecharApp(tester, semBase.banco);
  });

  testWidgets('de outra posição: sem falar em etapa, nasce em Aprender com a '
      'linha jogada', (tester) async {
    final app = await abrirEmAprender(tester);
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-nova');
    await tocar(tester, 'montagem-pretas');
    await tester.ensureVisible(chave('montagem-outra-posicao'));
    await tocar(tester, 'montagem-outra-posicao');
    for (final uci in partidaDaCaroKann) {
      await jogar(tester, uci, tabuleiro: 'outra-tabuleiro');
      await esperar(tester);
    }
    final partidas = tester
        .widget<Text>(chave('outra-partidas'))
        .textSpan!
        .toPlainText();
    expect(partidas, endsWith('na sua faixa'));
    await tocar(tester, 'outra-comecar');
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(app.preferencias.aprendendo.value, {1: partidaDaCaroKann});
    // Um caminho só: o voltar cai na aba.
    await voltar(tester);
    expect(find.widgetWithText(AppBar, 'Aprenda aberturas'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('sem posições, "Passar para Aprender" fica apagado', (
    tester,
  ) async {
    final app = await abrirEmAprender(tester, semPosicoes: true);
    await tocar(tester, 'menu-1');
    expect(
      tester.widget<PopupMenuItem<Object?>>(chave('passar-1')).enabled,
      isFalse,
    );
    await fecharApp(tester, app.banco);
  });

  testWidgets('"Treinos anteriores" diz a variante treinada', (tester) async {
    final app = await abrirEmAprender(
      tester,
      linhas: ['e4 c6 d4 d5 e5 Bf5'],
      emAprender: partidaDaCaroKann,
    );
    await tocar(tester, 'aba-aprender');
    await tocar(tester, 'aprender-1');
    await verETocar(tester, chave('variante-bronze-0'));
    await tocar(tester, 'aprender-treinar');
    await responderNoTreino(tester, 'c7c6');
    await tocar(tester, 'treino-fechar');
    await verETocar(tester, chave('fim-concluir'));
    // No meio do treino, nada se perde: a bolinha segue por fazer.
    expect(bolinhas(tester)[0], 'bronze Advance Variation <');
    await voltar(tester);
    await tocar(tester, 'menu-1');
    await tocar(tester, 'treinos-1');
    expect(find.text('Variante: Advance Variation'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });
}
