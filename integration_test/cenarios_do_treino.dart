// Cenários da T01b: a folha "Treinar", o treino, o fim e a lista (capturas 45
// a 54), e a velocidade guardada no arquivo do aparelho. Chamados pelo main()
// de cenarios_test.dart.
// O repertório tem 8 lances das pretas em 2 linhas, sem bifurcação do
// adversário: o sorteio da sessão não muda nada do que se confere. O treino
// anda por esperas próprias, que o pumpAndSettle não conhece: depois de cada
// lance, espere o texto que só o próximo estado tem, nunca um tempo fixo.
import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';
import 'package:icheckmate/telas/icone_do_treino.dart';
import 'package:material_ui/material_ui.dart';

import 'apoio_dos_cenarios.dart';

const _comentario =
    'Aceito os peões dobrados em troca de peças ativas e roque rápido.';

/// Cria o repertório e abre o estudo dele, na posição inicial.
Future<(AppDoCenario, int)> _abrirEstudo(
  WidgetTester tester, {
  Preferencias? preferencias,
}) async {
  final app = await abrirApp(tester, preferencias: preferencias);
  final id = await criarComArvore(
    app,
    'Caro-Kann',
    '',
    CorDoRepertorio.pretas,
    [
      'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ exf6 c3 Bd6',
      'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Nf6 Nxf6+ gxf6 Nf3 Bf5',
    ],
  );
  await app.arvores.gravarComentario(
    await idDoLance(app, id, 'exf6'),
    _comentario,
  );
  await esperar(tester, find.text('Caro-Kann'));
  await tester.tap(find.text('Caro-Kann'));
  await esperar(tester, find.text('1. e4')); // a árvore chegou
  return (app, id);
}

Future<void> _tocar(WidgetTester tester, String c) async {
  await tester.tap(chave(c));
  await tester.pumpAndSettle();
}

/// O » até o 5. Nxf6+, a única bifurcação.
Future<void> _irAoNxf6(WidgetTester tester) async {
  await _tocar(tester, 'estudo-bifurcacao-proxima');
  expect(fichas(tester).last, '5. Nxf6+');
}

/// Abre a folha e escolhe [opcao].
Future<void> _treinar(WidgetTester tester, String opcao) async {
  await _tocar(tester, 'treinar');
  await esperar(tester, chave('folha-titulo'));
  await _tocar(tester, opcao);
  await esperar(tester, chave('treino-tabuleiro'));
}

/// Joga pelas pretas e espera [depois], um texto que só o próximo estado tem.
Future<void> _jogar(WidgetTester tester, String uci, String depois) async {
  await jogar(
    tester,
    uci.substring(0, 2),
    uci.substring(2, 4),
    tabuleiro: 'treino-tabuleiro',
    pretasEmbaixo: true,
  );
  await _aparecer(tester, depois);
}

Future<void> _aparecer(WidgetTester tester, String texto) =>
    esperar(tester, find.textContaining(texto));

Future<void> _capturarComIcones(WidgetTester tester, String nome) async {
  final contexto = tester.element(find.byType(Scaffold).last);
  for (final icone in IconeDoTreino.values) {
    await precacheImage(icone.imagem, contexto);
  }
  await tester.pump();
  await capturar(tester, nome);
}

void cenariosDoTreino() {
  testWidgets('45-treinar-folha a 49-treino-fim', (tester) async {
    // CT-069, CT-070, CT-072 e CT-073.
    await _abrirEstudo(tester);
    await _tocar(tester, 'treinar');
    await esperar(tester, find.textContaining('Ande até uma posição'));
    await tester.tapAt(const Offset(200, 100)); // fora da folha
    await esperarSumir(tester, chave('folha-titulo'));
    await _irAoNxf6(tester);
    await _tocar(tester, 'treinar');
    await esperar(tester, find.text('2 linhas · 8 lances seus'));
    expect(find.text('De 5. Nxf6+ · 2 linhas · 4 lances'), findsOneWidget);
    await _capturarComIcones(tester, '45-treinar-folha');

    await _tocar(tester, 'treinar-tudo');
    await _aparecer(tester, 'As brancas jogaram 1. e4.');
    await _jogar(tester, 'c7c6', 'As brancas jogaram 2. d4.');
    await capturar(tester, '46-treino-sua-vez');

    await _jogar(tester, 'd7d5', 'As brancas jogaram 3. Nc3.');
    await _jogar(tester, 'd5e4', 'As brancas jogaram 4. Nxe4.');
    await _jogar(tester, 'c8f5', '4… Bf5 não está neste repertório.');
    expect(textoDe(tester, 'treino-certos'), '3');
    expect(textoDe(tester, 'treino-a-rever'), '1');
    await capturar(tester, '47-treino-fora-do-repertorio');

    await _jogar(tester, 'g8f6', 'As brancas jogaram 5. Nxf6+.');
    await _jogar(tester, 'e7f6', 'Seguir');
    expect(find.text(_comentario), findsOneWidget);
    await _tocar(tester, 'treino-seguir');
    await _aparecer(tester, 'As brancas jogaram 6. c3.');
    await _jogar(tester, 'f8d6', 'Linha completa.');
    expect(find.textContaining('A próxima sai de 5. Nxf6+.'), findsOneWidget);
    await capturar(tester, '48-treino-fim-da-linha');

    await _tocar(tester, 'treino-seguir');
    await _aparecer(tester, 'As brancas jogaram 5. Nxf6+.');
    await _jogar(tester, 'g7f6', 'As brancas jogaram 6. Nf3.');
    await _jogar(tester, 'c8f5', 'Muito bom!');
    expect(find.text('87%'), findsOneWidget);
    expect(find.text('Repetir o lance'), findsOneWidget);
    await _capturarComIcones(tester, '49-treino-fim');
  });

  testWidgets('50-treino-dica-escuro a 53-lances-para-rever-escuro', (
    tester,
  ) async {
    // CT-071, CT-072 e CT-073.
    temaEscuro(tester);
    final (app, id) = await _abrirEstudo(tester);
    await _irAoNxf6(tester);
    await _treinar(tester, 'treinar-daqui');
    await _aparecer(tester, 'As brancas jogaram 5. Nxf6+.');
    Chessboard tabuleiro() =>
        tester.widget<Chessboard>(chave('treino-tabuleiro'));
    await _tocar(tester, 'treino-dica');
    await _aparecer(tester, 'mexa a peça marcada.');
    // Com 2 lances pedidos na posição, a dica é a do principal, o exf6.
    expect(tabuleiro().shapes.single, isA<Circle>());
    await capturar(tester, '50-treino-dica-escuro');
    await _tocar(tester, 'treino-dica');
    await _aparecer(tester, '5… exf6. Jogue esse lance.');
    expect(tabuleiro().shapes.single, isA<Arrow>());
    await capturar(tester, '51-treino-resposta-escuro');
    await _jogar(tester, 'e7f6', 'Seguir');
    await capturar(tester, '52-treino-comentario-escuro');

    await _tocar(tester, 'treino-seguir');
    await _aparecer(tester, 'As brancas jogaram 6. c3.');
    await _tocar(tester, 'treino-dica');
    await _jogar(tester, 'f8d6', 'Linha completa.');
    await _tocar(tester, 'treino-seguir');
    await _aparecer(tester, 'As brancas jogaram 5. Nxf6+.');
    await _jogar(tester, 'g7f6', 'As brancas jogaram 6. Nf3.');
    await _jogar(tester, 'c8g4', '6… Bg4 não está neste repertório.');
    await _jogar(tester, 'c8f5', 'Ver os 3 lances para rever');
    await _tocar(tester, 'fim-lista');
    await esperar(tester, find.text('você jogou 6… Bg4'));
    await _capturarComIcones(tester, '53-lances-para-rever-escuro');

    // O 1º é o errado: o estudo abre na pergunta dele, sem "Treinar".
    await _tocar(tester, 'rever-${await idDoLance(app, id, 'Bf5')}');
    await esperar(tester, chave('estudo-tabuleiro'));
    await esperar(tester, chave('ficha-10'));
    expect(fichas(tester), hasLength(11));
    expect(fichas(tester).last, '6. Nf3');
    expect(chave('treinar'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await esperar(tester, chave('rever-repetir'));
  });

  testWidgets('54-treino-interrompido', (tester) async {
    // CT-074.
    await _abrirEstudo(tester);
    await _treinar(tester, 'treinar-tudo');
    await _aparecer(tester, 'As brancas jogaram 1. e4.');
    await _jogar(tester, 'c7c6', 'As brancas jogaram 2. d4.');
    await _tocar(tester, 'treino-fechar');
    await _aparecer(tester, 'Treino em pausa');
    expect(find.text('Parou em 1 de 8 lances seus'), findsOneWidget);
    expect(tester.widget(chave('fim-continuar')), isA<FilledButton>());
    await _capturarComIcones(tester, '54-treino-interrompido');

    await _tocar(tester, 'fim-continuar');
    await _aparecer(tester, 'As brancas jogaram 2. d4.');
    await _tocar(tester, 'treino-fechar');
    await _aparecer(tester, 'Treino em pausa');
    await _tocar(tester, 'fim-concluir');
    await esperar(tester, chave('treinar'));
    await esperarSumir(tester, chave('fim-concluir'));
    expect(fichas(tester), isEmpty, reason: 'onde o estudo estava');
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
    await _treinar(tester, 'treinar-tudo');
    await _tocar(tester, 'treino-velocidade');
    await _tocar(tester, 'treino-velocidade');
    await esperar(tester, find.text('3x'));
    await primeira.gravado;
    await tester.pumpWidget(const SizedBox.shrink());

    final segunda = await abrirPreferenciasDoAparelho();
    expect(segunda.velocidade, VelocidadeDoTreino.tresVezes);
    await _abrirEstudo(tester, preferencias: segunda);
    await _treinar(tester, 'treinar-tudo');
    await esperar(tester, find.text('3x'));
  });
}
