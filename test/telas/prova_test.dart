// A prova e a medalha (R12b) no app inteiro, com motor falso e as bases de
// verdade: o que já foi aprendido entra pelo banco, e a prova é jogada na tela.
// O que ela pergunta: dominio/prova_test.dart; os tempos, o que cabe na tela e a
// gravação com falha: prova_tela_test.dart.
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/dominio/treino.dart' show ResultadoDoLance;
import 'package:icheckmate/telas/aprender_abertura.dart';
import 'package:icheckmate/telas/medalha.dart';
import 'package:icheckmate/telas/prova_controle.dart';
import 'package:icheckmate/telas/prova_corpo.dart';
import 'package:icheckmate/telas/prova_tela.dart';
import 'package:icheckmate/telas/treino.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/aprender_de_teste.dart';
import '../apoio/aprender_no_app.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/treino_no_app.dart' show chave, esperar, jogar, texto, tocar;

final _lances = baseDeLancesDeVerdade();
final _nomes = baseDeAberturasDeVerdade();

/// A Caro-Kann com o Bronze completo, menos [faltam] variantes, na tela dela.
Future<AprenderNoApp> _comOBronze(
  WidgetTester tester, {
  int faltam = 0,
  Set<NivelDaAbertura> provas = const {},
}) async {
  final app = await abrirEmAprender(
    tester,
    base: () async => _lances,
    nomes: _nomes,
    preparar: (banco, preferencias) => prepararEmAprender(
      banco,
      preferencias,
      'Caro-Kann Defense',
      base: _lances,
      aberturas: _nomes,
      feitas: (mapa) => asDoBronze(mapa) - faltam,
      provas: provas,
    ),
  );
  await tocar(tester, 'aba-aprender');
  await tocar(tester, 'aprender-1');
  return app;
}

ControleDaProva _controle(WidgetTester tester) =>
    tester.widget<CorpoDaProva>(find.byType(CorpoDaProva)).controle;

/// Espera a peça do adversário andar (R14c).
Future<void> _ateValer(WidgetTester tester) async {
  while (_controle(tester).fase == FaseDaProva.adversario) {
    await tester.pump(antesDoAdversario);
  }
}

/// Responde o que falta, errando as [erradas] primeiras com "Não sei".
Future<int> _responderTudo(WidgetTester tester, {int erradas = 0}) async {
  var feitas = 0;
  while (find.byType(CorpoDaProva).evaluate().isNotEmpty) {
    await _ateValer(tester);
    feitas < erradas
        ? await tester.tap(chave('prova-nao-sei'))
        : await jogar(
            tester,
            _controle(tester).pergunta.guardados.first.uci,
            tabuleiro: 'prova-tabuleiro',
          );
    feitas++;
    await tester.pump(const Duration(seconds: 2));
    await esperar(tester);
  }
  return feitas;
}

Future<LinhaDeTreino> _ultimo(WidgetTester tester, AprenderNoApp app) async =>
    (await tester.runAsync(
      () =>
          (app.banco.select(app.banco.treinos)
                ..orderBy([(t) => OrderingTerm.desc(t.id)])
                ..limit(1))
              .getSingle(),
    ))!;

bool _ganha(WidgetTester tester, String nivel) => tester
    .widget<Medalha>(
      find.descendant(
        of: chave('prova-$nivel'),
        matching: find.byType(Medalha),
      ),
    )
    .ganha;

void main() {
  testWidgets('falta uma variante: a prova pode ser escolhida, com o botão '
      'apagado', (tester) async {
    final app = await _comOBronze(tester, faltam: 1);
    await verETocar(tester, chave('prova-bronze'));
    expect(texto(tester, 'aprender-nome'), 'Prova da medalha de Bronze');
    expect(find.text('Falta 1 variante para a prova.'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(chave('aprender-fazer-prova')).onPressed,
      isNull,
    );
    expect(_ganha(tester, 'bronze'), isFalse);
    expect(bolinhas(tester).where((b) => b.endsWith('<')), isEmpty);
    await fecharApp(tester, app.banco);
  });

  testWidgets('Bronze completo: a prova é a vez; passar dá a medalha, que fica '
      'no caminho e no trilho, e a Prata abre com a 1ª dela', (tester) async {
    final app = await _comOBronze(tester);
    expect(texto(tester, 'aprender-nome'), 'Prova da medalha de Bronze');
    expect(texto(tester, 'nivel-direita-bronze'), 'Falta a prova');
    expect(find.text('Fazer a prova da medalha de Bronze'), findsOneWidget);
    expect(
      find.text('Aparece quando você ganhar a medalha de Bronze'),
      findsOneWidget,
    );
    expect(chave('nivel-prata'), findsNothing);

    await tocar(tester, 'aprender-fazer-prova');
    final total = _controle(tester).prova.total;
    expect(texto(tester, 'prova-numero'), '1 de $total');
    expect(texto(tester, 'prova-certas'), '0 certas');
    expect(texto(tester, 'prova-repertorio'), 'Caro-Kann Defense');
    await _ateValer(tester);
    expect(texto(tester, 'prova-frase'), endsWith('Qual é o seu lance?'));
    expect(await _responderTudo(tester), total);

    expect(texto(tester, 'prova-titulo'), 'Parabéns!');
    expect(
      texto(tester, 'prova-conquistou'),
      'Você conquistou a medalha de Bronze',
    );
    expect(
      texto(tester, 'prova-nota'),
      '$total de $total na prova · Caro-Kann Defense',
    );
    expect(texto(tester, 'prova-proxima'), 'Próxima: medalha de Prata');
    expect(chave('fim-nao-guardado'), findsNothing);
    final treino = await _ultimo(tester, app);
    expect(
      (treino.tipo.name, treino.desde, treino.pedidos, treino.linhas),
      ('prova', 'latao', total, total),
    );

    await tocar(tester, 'prova-comecar');
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(chave('nivel-prata'), findsOneWidget);
    expect(texto(tester, 'nivel-direita-bronze'), 'Conquistado');
    expect(_ganha(tester, 'bronze'), isTrue);
    expect(
      bolinhas(tester).singleWhere((b) => b.endsWith('<')),
      startsWith('prata '),
    );
    await verETocar(tester, chave('prova-bronze'));
    expect(find.text('Você já ganhou esta medalha.'), findsOneWidget);
    expect(find.text('Fazer de novo'), findsOneWidget);

    await voltar(tester);
    expect(
      tester.widgetList<Medalha>(find.byType(Medalha)).map((m) => m.ganha),
      [
        true,
        ...List.filled(
          tester.widgetList(find.byType(Medalha)).length - 1,
          false,
        ),
      ],
    );
    await fecharApp(tester, app.banco);
  });

  testWidgets('não passar: repetir só os errados volta à abertura; fazer de '
      'novo começa outra prova', (tester) async {
    final app = await _comOBronze(tester);
    await tocar(tester, 'aprender-fazer-prova');
    final total = _controle(tester).prova.total;
    final minimo = _controle(tester).prova.minimo;
    await _responderTudo(tester, erradas: 3);
    expect(texto(tester, 'prova-titulo'), '${total - 3} de $total');
    expect(
      texto(tester, 'prova-nota'),
      'Passa com $minimo. Os lances errados voltam na Revisão do dia.',
    );
    expect(find.text('Repetir os 3 lances'), findsOneWidget);

    await tocar(tester, 'prova-de-novo');
    expect(texto(tester, 'prova-numero'), '1 de $total');
    await _responderTudo(tester, erradas: 3);
    final provas = (await app.treinos(tester))
        .where((t) => t.tipo.name == 'prova');
    expect(provas, hasLength(2));

    await tocar(tester, 'prova-repetir');
    expect(find.byType(TelaDaProva), findsNothing);
    final treino = tester.widget<TelaDoTreino>(find.byType(TelaDoTreino));
    expect(treino.rodada.tipo.name, 'repeticao');
    expect(treino.rodada.sessao.total, 3);
    await voltar(tester);
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(texto(tester, 'aprender-nome'), 'Prova da medalha de Bronze');
    expect(_ganha(tester, 'bronze'), isFalse);
    await fecharApp(tester, app.banco);
  });

  testWidgets('quem já tinha a medalha e refez: ela continua', (tester) async {
    final app = await _comOBronze(tester, provas: {NivelDaAbertura.bronze});
    expect(texto(tester, 'nivel-direita-bronze'), 'Conquistado');
    await verETocar(tester, chave('prova-bronze'));
    await tocar(tester, 'aprender-fazer-prova');
    await _responderTudo(tester, erradas: 99);
    expect(
      texto(tester, 'prova-nota'),
      'A medalha continua sua. Os lances errados voltam na Revisão do dia.',
    );
    expect(tester.widget<Medalha>(find.byType(Medalha)).ganha, isTrue);
    await tocar(tester, 'prova-concluir');
    expect(_ganha(tester, 'bronze'), isTrue);
    await fecharApp(tester, app.banco);
  });

  testWidgets('sair: sem resposta, direto; com alguma, pergunta, e o que foi '
      'respondido fica no banco', (tester) async {
    final app = await _comOBronze(tester);
    await tocar(tester, 'aprender-fazer-prova');
    await tocar(tester, 'prova-fechar');
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect((await _ultimo(tester, app)).tipo.name, 'variante');

    await tocar(tester, 'aprender-fazer-prova');
    await _ateValer(tester);
    // Um lance que não é o guardado: vale como errado.
    final guardado = _controle(tester).pergunta.guardados.first;
    await jogar(
      tester,
      guardado.uci == 'a7a6' ? 'h7h6' : 'a7a6',
      tabuleiro: 'prova-tabuleiro',
    );
    expect(texto(tester, 'prova-frase'), startsWith('Era '));
    await tester.pump(const Duration(seconds: 2));
    await esperar(tester);
    await voltar(tester);
    expect(find.text('Sair da prova?'), findsOneWidget);
    await tocar(tester, 'prova-continuar');
    expect(find.byType(TelaDaProva), findsOneWidget);
    await tocar(tester, 'prova-fechar');
    await tocar(tester, 'prova-sair');
    expect(find.byType(TelaDaAbertura), findsOneWidget);
    expect(_ganha(tester, 'bronze'), isFalse);

    final treino = await _ultimo(tester, app);
    expect((treino.tipo.name, treino.desde), ('prova', 'latao'));
    final resposta = (await tester.runAsync(
      () => (app.banco.select(
        app.banco.respostas,
      )..where((r) => r.treinoId.equals(treino.id))).getSingle(),
    ))!;
    expect(resposta.lanceId, guardado.id);
    expect(resposta.resultado, ResultadoDoLance.errado);
    expect(resposta.jogadoNoLugar, anyOf('a6', 'h6'));
    await fecharApp(tester, app.banco);
  });
}
