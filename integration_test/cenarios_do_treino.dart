// Cenários da T01b: a folha "Treinar", o treino, o fim e a lista (capturas 45
// a 54), a próxima linha do começo (T20, captura 69) e a velocidade guardada
// no arquivo do aparelho. Chamados pelo main() de cenarios_test.dart.
// O repertório tem 8 lances das pretas em 2 linhas, sem bifurcação do
// adversário: o sorteio da sessão não muda nada do que se confere. O treino
// anda por esperas próprias, que o pumpAndSettle não conhece: depois de cada
// lance, espere o texto que só o próximo estado tem, nunca um tempo fixo.
import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';
import 'package:material_ui/material_ui.dart';

import 'apoio_dos_cenarios.dart';

/// Cria o repertório e abre o estudo dele, na posição inicial.
Future<(AppDoCenario, int)> _abrirEstudo(
  WidgetTester tester, {
  Preferencias? preferencias,
}) async {
  final app = await abrirApp(tester, preferencias: preferencias);
  final id = await criarCaroKann(app);
  await esperar(tester, find.text('Caro-Kann'));
  await tester.tap(find.text('Caro-Kann'));
  await esperar(tester, find.text('1. e4')); // a árvore chegou
  return (app, id);
}

void cenariosDoTreino() {
  testWidgets('45-treinar-folha a 49-treino-fim', (tester) async {
    // CT-069, CT-070, CT-072 e CT-073.
    await _abrirEstudo(tester);
    await tocar(tester, 'treinar');
    await esperar(tester, find.textContaining('Ande até uma posição'));
    await tester.tapAt(const Offset(200, 100)); // fora da folha
    await esperarSumir(tester, chave('folha-titulo'));
    await irAoNxf6(tester);
    await tocar(tester, 'treinar');
    await esperar(tester, find.text('2 linhas · 8 lances seus'));
    expect(find.text('De 5. Nxf6+ · 2 linhas · 4 lances'), findsOneWidget);
    // Sem nenhum treino (T08): sem revisão, e tudo é novo.
    expect(find.text('Treine uma vez para a revisão começar.'), findsOneWidget);
    expect(find.text('8 lances que você ainda não treinou'), findsOneWidget);
    await capturarComIcones(tester, '45-treinar-folha');

    await tocar(tester, 'treinar-tudo');
    await aparecer(tester, 'As brancas jogaram 1. e4.');
    await jogarNoTreino(tester, 'c7c6', 'As brancas jogaram 2. d4.');
    await capturar(tester, '46-treino-sua-vez');

    await jogarNoTreino(tester, 'd7d5', 'As brancas jogaram 3. Nc3.');
    await jogarNoTreino(tester, 'd5e4', 'As brancas jogaram 4. Nxe4.');
    await jogarNoTreino(tester, 'c8f5', '4… Bf5 não está neste repertório.');
    expect(textoDe(tester, 'treino-certos'), '3');
    expect(textoDe(tester, 'treino-a-rever'), '1');
    // A peça voltou, e a avaliação não chega: a caixa "…".
    await esperarAVez(tester);
    expect(find.text('…'), findsOneWidget);
    await capturar(tester, '47-treino-fora-do-repertorio');

    await jogarNoTreino(tester, 'g8f6', 'As brancas jogaram 5. Nxf6+.');
    await jogarNoTreino(tester, 'e7f6', 'Seguir');
    expect(find.text(comentarioDoExf6), findsOneWidget);
    await tocar(tester, 'treino-seguir');
    await aparecer(tester, 'As brancas jogaram 6. c3.');
    await jogarNoTreino(tester, 'f8d6', 'Linha completa.');
    expect(find.textContaining('A próxima sai de 5. Nxf6+.'), findsOneWidget);
    await capturar(tester, '48-treino-fim-da-linha');

    await tocar(tester, 'treino-seguir');
    await aparecer(tester, 'As brancas jogaram 5. Nxf6+.');
    await jogarNoTreino(tester, 'g7f6', 'As brancas jogaram 6. Nf3.');
    await jogarNoTreino(tester, 'c8f5', 'Muito bom!');
    expect(find.text('87%'), findsOneWidget);
    expect(find.text('Repetir o lance'), findsOneWidget);
    await capturarComIcones(tester, '49-treino-fim');
  });

  testWidgets('50-treino-dica-escuro a 53-lances-para-rever-escuro', (
    tester,
  ) async {
    // CT-071, CT-072 e CT-073.
    temaEscuro(tester);
    final (app, id) = await _abrirEstudo(tester);
    await irAoNxf6(tester);
    await treinar(tester, 'treinar-daqui');
    await aparecer(tester, 'As brancas jogaram 5. Nxf6+.');
    Chessboard tabuleiro() =>
        tester.widget<Chessboard>(chave('treino-tabuleiro'));
    await tocar(tester, 'treino-dica');
    await aparecer(tester, 'mexa a peça marcada.');
    // Com 2 lances pedidos na posição, a dica é a do principal, o exf6.
    expect(tabuleiro().shapes.single, isA<Circle>());
    await capturar(tester, '50-treino-dica-escuro');
    await tocar(tester, 'treino-dica');
    await aparecer(tester, '5… exf6. Jogue esse lance.');
    expect(tabuleiro().shapes.single, isA<Arrow>());
    await capturar(tester, '51-treino-resposta-escuro');
    await jogarNoTreino(tester, 'e7f6', 'Seguir');
    await capturar(tester, '52-treino-comentario-escuro');

    await tocar(tester, 'treino-seguir');
    await aparecer(tester, 'As brancas jogaram 6. c3.');
    await tocar(tester, 'treino-dica');
    await jogarNoTreino(tester, 'f8d6', 'Linha completa.');
    await tocar(tester, 'treino-seguir');
    await aparecer(tester, 'As brancas jogaram 5. Nxf6+.');
    await jogarNoTreino(tester, 'g7f6', 'As brancas jogaram 6. Nf3.');
    await jogarNoTreino(tester, 'c8g4', '6… Bg4 não está neste repertório.');
    await jogarNoTreino(tester, 'c8f5', 'Ver os 3 lances para rever');
    await tocar(tester, 'fim-lista');
    await esperar(tester, find.text('você jogou 6… Bg4'));
    await capturarComIcones(tester, '53-lances-para-rever-escuro');

    // O 1º é o errado: dele, a posição; e o estudo abre na pergunta, sem
    // "Treinar".
    await tocar(tester, 'rever-${await idDoLance(app, id, 'Bf5')}');
    await esperar(tester, find.text('1 de 3'));
    await tocar(tester, 'posicao-estudo');
    await esperar(tester, chave('estudo-tabuleiro'));
    await esperar(tester, chave('ficha-10'));
    expect(fichas(tester), hasLength(11));
    expect(fichas(tester).last, '6. Nf3');
    expect(chave('treinar'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await esperar(tester, find.text('1 de 3'));
    await tocar(tester, 'posicao-voltar');
    await esperar(tester, chave('rever-repetir'));
  });

  testWidgets('54-treino-interrompido', (tester) async {
    // CT-074.
    await _abrirEstudo(tester);
    await treinar(tester, 'treinar-tudo');
    await aparecer(tester, 'As brancas jogaram 1. e4.');
    await jogarNoTreino(tester, 'c7c6', 'As brancas jogaram 2. d4.');
    await tocar(tester, 'treino-fechar');
    await aparecer(tester, 'Treino em pausa');
    expect(find.text('Parou em 1 de 8 lances seus'), findsOneWidget);
    expect(tester.widget(chave('fim-continuar')), isA<FilledButton>());
    await capturarComIcones(tester, '54-treino-interrompido');

    await tocar(tester, 'fim-continuar');
    await aparecer(tester, 'As brancas jogaram 2. d4.');
    await tocar(tester, 'treino-fechar');
    await aparecer(tester, 'Treino em pausa');
    await tocar(tester, 'fim-concluir');
    await esperar(tester, chave('treinar'));
    await esperarSumir(tester, chave('fim-concluir'));
    expect(fichas(tester), isEmpty, reason: 'onde o estudo estava');
  });

  testWidgets('69-proxima-do-comeco', (tester) async {
    // CT-103 e CT-104. A repetição dura pouco: não é capturada.
    await _abrirEstudo(tester);
    await treinar(tester, 'treinar-tudo');
    await aparecer(tester, 'As brancas jogaram 1. e4.');
    await jogarNoTreino(tester, 'c7c6', 'As brancas jogaram 2. d4.');
    await jogarNoTreino(tester, 'd7d5', 'As brancas jogaram 3. Nc3.');
    await jogarNoTreino(tester, 'd5e4', 'As brancas jogaram 4. Nxe4.');
    await jogarNoTreino(tester, 'g8f6', 'As brancas jogaram 5. Nxf6+.');
    await jogarNoTreino(tester, 'e7f6', 'Seguir');
    await tocar(tester, 'treino-seguir');
    await aparecer(tester, 'As brancas jogaram 6. c3.');
    await jogarNoTreino(tester, 'f8d6', 'Linha completa.');
    expect(find.text('Mudar para o começo'), findsOneWidget);
    await tocar(tester, 'treino-mudar-proxima');
    await aparecer(tester, 'A próxima sai do começo.');
    expect(find.text('Mudar para a bifurcação'), findsOneWidget);
    await capturar(tester, '69-proxima-do-comeco');

    await tocar(tester, 'treino-seguir');
    await aparecer(tester, 'As brancas jogaram 5. Nxf6+.');
    expect(textoDe(tester, 'treino-linha'), 'Linha 2 de 2');
    expect(textoDe(tester, 'treino-faltam'), 'faltam 2 lances');

    await tocar(tester, 'treino-fechar');
    await aparecer(tester, 'Treino em pausa');
    await tocar(tester, 'fim-concluir');
    await esperar(tester, chave('treinar'));
    await esperarSumir(tester, chave('fim-concluir'));
    await tocar(tester, 'treinar');
    await esperar(tester, chave('folha-titulo'));
    bool marcada(String c) => find
        .descendant(of: chave(c), matching: find.byIcon(Icons.check))
        .evaluate()
        .isNotEmpty;
    expect(marcada('proxima-comeco'), isTrue);
    expect(marcada('proxima-bifurcacao'), isFalse);
  });

  testWidgets('velocidade_guardada', (tester) async {
    // CT-075: o preferencias.json da pasta de suporte, como o main.dart. No
    // fim, volta a 1x.
    final primeira = await abrirPreferenciasDoAparelho();
    addTearDown(() async {
      final fim = await abrirPreferenciasDoAparelho()
        ..velocidade = VelocidadeDoTreino.umaVez;
      await fim.gravado;
    });
    primeira.velocidade = VelocidadeDoTreino.umaVez;
    await _abrirEstudo(tester, preferencias: primeira);
    await treinar(tester, 'treinar-tudo');
    await tocar(tester, 'treino-velocidade');
    await tocar(tester, 'treino-velocidade');
    await esperar(tester, find.text('3x'));
    await primeira.gravado;
    await tester.pumpWidget(const SizedBox.shrink());

    final segunda = await abrirPreferenciasDoAparelho();
    expect(segunda.velocidade, VelocidadeDoTreino.tresVezes);
    await _abrirEstudo(tester, preferencias: segunda);
    await treinar(tester, 'treinar-tudo');
    await esperar(tester, find.text('3x'));
  });
}
