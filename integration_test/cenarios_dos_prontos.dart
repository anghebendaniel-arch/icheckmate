// Cenários dos repertórios prontos (R05): capturas 79 a 85. Chamados pelo
// main() de cenarios_test.dart; a licença (86) fica no cenário 10/11 e o menu,
// no 29. Do Android, usam o toque, a rolagem, a captura e os assets do APK;
// nada é digitado. O curso é lido num isolate: espere o widget com `esperar`.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/prontos_lista.dart';
import 'package:material_ui/material_ui.dart';

import 'apoio_dos_cenarios.dart';

/// Os 3 passos do plano depois do 13. Ng3 da Italian Game, com o comentário de
/// cada um.
const _passos = [
  ('f3h4', 'Plano: ataque na ala do rei.'),
  ('h4f5', 'Ocupa f5, com ataque a g7 e h6.'),
  ('d1f3', 'A dama se junta ao ataque.'),
];

Future<void> _voltar(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

void cenariosDosProntos() {
  testWidgets('79-vazio-com-prontos, 80-repertorios-prontos, 81-curso, '
      '82-curso-no-estudo e 83-curso-no-treino', (tester) async {
    // CT-120, CT-121 e CT-122.
    final app = await abrirApp(tester);
    await esperar(tester, chave('ver-prontos'));
    await capturar(tester, '79-vazio-com-prontos');

    await tocar(tester, 'ver-prontos');
    await esperar(tester, chave('pronto-italian'));
    expect(find.text('COM AS BRANCAS'), findsOneWidget);
    await capturar(tester, '80-repertorios-prontos');

    await tocar(tester, 'pronto-italian');
    await esperar(tester, find.text('163 lances seus'));
    for (final numero in ['323 posições', '220 explicações', '15 planos']) {
      expect(find.text(numero), findsOneWidget);
    }
    await capturar(tester, '81-curso');

    await tester.tap(chave('pronto-adicionar'));
    await tester.pump();
    await esperar(tester, chave('estudo-tabuleiro'));
    await esperar(tester, find.text('LANCES GUARDADOS'));
    await esperar(tester, find.text('1. e4')); // a árvore chegou
    await tocar(tester, 'estudo-fim');
    for (var i = 0; i < 3; i++) {
      await tocar(tester, 'estudo-voltar');
    }
    expect(fichas(tester).last, '13. Ng3');
    expect(textoDe(tester, 'plano-passos'), 'Nh4 → Nhf5 → Qf3');
    expect(find.text('3 passos'), findsOneWidget);
    expect(find.text('O cavalo chega a g3 e mira f5 e h5.'), findsOneWidget);
    // O nome da posição vem da base de aberturas.
    await esperarTexto(tester, 'estudo-nome-1', 'C54 Italian Game');
    await capturar(tester, '82-curso-no-estudo');

    await treinar(tester, 'treinar-daqui');
    for (final (i, (uci, comentario)) in _passos.indexed) {
      await aparecer(tester, 'Plano, passo ${i + 1} de 3.');
      await jogarNoTreino(tester, uci, comentario, pretasEmbaixo: false);
      if (i == 2) await capturar(tester, '83-curso-no-treino');
      await tocar(tester, 'treino-seguir');
    }
    await aparecer(tester, 'Perfeito!');
    await tocar(tester, 'fim-concluir');
    await esperar(tester, chave('estudo-tabuleiro'));
    await _voltar(tester);
    await esperar(tester, find.text('Brancas · 323 posições'));
    expect(find.text('Do OpenRep (CC BY-SA 4.0), traduzido.'), findsOneWidget);
    expect(find.byType(TelaDosProntos, skipOffstage: false), findsNothing);
    expect(await app.repertorios.observarAtivos().first, hasLength(1));
  });

  testWidgets('84-prontos-fim-escuro e 85-curso-ja-tenho-escuro', (
    tester,
  ) async {
    // CT-123.
    temaEscuro(tester);
    final app = await abrirApp(tester);
    await criarComArvore(app, 'Caro-Kann Defense', '', CorDoRepertorio.pretas, [
      'e4 c6 d4 d5',
    ]);
    await esperar(tester, find.text('Caro-Kann Defense'));
    await tocar(tester, 'criar-repertorio');
    await tocar(tester, 'menu-prontos');
    await esperar(tester, chave('pronto-italian'));
    await tester.scrollUntilVisible(
      chave('prontos-credito'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(TelaDosProntos),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await esperar(tester, chave('pronto-tenho-caro-kann'));
    await capturar(tester, '84-prontos-fim-escuro');

    await tester.ensureVisible(chave('pronto-caro-kann'));
    await tester.pumpAndSettle();
    await tocar(tester, 'pronto-caro-kann');
    await esperar(
      tester,
      find.text('Você já tem este repertório em Meus treinos.'),
    );
    await capturar(tester, '85-curso-ja-tenho-escuro');

    await tocar(tester, 'pronto-abrir');
    await esperar(tester, chave('estudo-tabuleiro'));
    await _voltar(tester);
    await esperar(tester, find.text('Pretas · 4 posições'));
    expect(find.byType(TelaDosProntos, skipOffstage: false), findsNothing);
    expect(await app.repertorios.observarAtivos().first, hasLength(1));
  });
}
