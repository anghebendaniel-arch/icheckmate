// Cenários da R08a: o plano no estudo e no treino (capturas 64 a 67). Chamados
// pelo main() de cenarios_test.dart; o do PGN está em cenarios_de_exportar.dart.
// O repertório é o de cenarios_de_escolher.dart. Do Android, usam só o toque no
// tabuleiro e a captura; nada é digitado. Depois de cada lance, espere o texto
// que só o próximo estado tem.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import '../test/apoio/arvore_com_planos.dart';
import '../test/apoio/arvore_de_teste.dart';
import '../test/apoio/caro_kann_do_treino.dart';
import 'apoio_dos_cenarios.dart';

const _nome = 'Defesas contra e4';

/// O banco com o repertório já entra pronto; abre o app e o estudo e vai ao
/// 7… a6 (com [comPlano], a posição de onde ele sai).
Future<(AppDoCenario, int)> _abrirNoA6(
  WidgetTester tester, {
  bool comPlano = false,
}) async {
  final banco = BancoDoApp(NativeDatabase.memory());
  final app = repositoriosDe(banco);
  final id = await criarComArvore(
    app,
    _nome,
    '',
    CorDoRepertorio.pretas,
    defesasContraE4,
  );
  if (comPlano) {
    await gravarLinhaComPlano(app.arvores, id, linhaComPlano);
    await gravarLinha(app.arvores, id, '$linhaAntesDoPlano h3');
  }
  await abrirApp(tester, banco: banco);
  await esperar(tester, find.text(_nome));
  await tester.tap(find.text(_nome));
  await esperar(tester, find.text('1. e4')); // a árvore chegou
  await tocar(tester, 'estudo-fim');
  if (comPlano) await tocar(tester, 'ficha-13'); // o ⏭ vai ao fim do plano
  expect(fichas(tester).last, 'a6');
  // O nome da posição vem da base de aberturas.
  await esperar(tester, find.textContaining('Italian Game'));
  return (app, id);
}

Future<void> _passo(WidgetTester tester, String uci, String contagem) async {
  await jogar(
    tester,
    uci.substring(0, 2),
    uci.substring(2, 4),
    tabuleiro: 'estudo-tabuleiro',
    pretasEmbaixo: true,
  );
  await esperarTexto(tester, 'plano-contagem', contagem);
}

Future<ArvoreDoRepertorio> _arvore((AppDoCenario, int) app) =>
    app.$1.arvores.observarArvore(app.$2).first;

void cenariosDoPlano() {
  testWidgets('64-anotar-plano, 65-anotando-plano e 67-treino-plano', (
    tester,
  ) async {
    // CT-093, CT-094 e CT-096.
    final app = await _abrirNoA6(tester);
    expect(chave('plano'), findsNothing);
    await esperar(tester, find.text('Anotar plano'));
    await capturar(tester, '64-anotar-plano');

    await tocar(tester, 'anotar-plano');
    await esperarTexto(
      tester,
      'plano-contagem',
      'As brancas esperam. Nenhum passo ainda.',
    );
    await _passo(tester, 'c5a7', 'As brancas esperam. 1 passo.');
    await _passo(tester, 'h7h6', 'As brancas esperam. 2 passos.');
    expect(fichas(tester).skip(13), ['a6', '8.', 'Ba7', '9.', 'h6']);
    await capturar(tester, '65-anotando-plano');

    await tocar(tester, 'plano-desfazer');
    await esperarTexto(
      tester,
      'plano-contagem',
      'As brancas esperam. 1 passo.',
    );
    // O passo saiu do banco e da árvore da tela antes do próximo toque.
    await esperarSumir(tester, chave('ficha-16'));
    await _passo(tester, 'h7h6', 'As brancas esperam. 2 passos.');
    await _passo(tester, 'f8e8', 'As brancas esperam. 3 passos.');
    await _passo(tester, 'c8e6', 'As brancas esperam. 4 passos.');
    await tocar(tester, 'plano-concluir');
    await esperar(tester, find.text('4 passos'));
    expect(textoDe(tester, 'plano-passos'), 'Ba7 → h6 → Re8 → Be6');
    expect(fichas(tester).last, 'a6');
    expect(chave('anotar-plano'), findsNothing);
    final arvore = await _arvore(app);
    expect(arvore.lances.where((l) => l.ehEspera), hasLength(4));

    await tocar(tester, 'treinar');
    await aparecer(tester, '1 linha · 4 lances');
    await tocar(tester, 'treinar-daqui');
    await aparecer(tester, 'Plano, passo 1 de 4.');
    await jogarNoTreino(tester, 'c5a7', 'Plano, passo 2 de 4.');
    expect(textoDe(tester, 'treino-faltam'), 'faltam 3 lances');
    await capturar(tester, '67-treino-plano');
    await jogarNoTreino(tester, 'h7h6', 'Plano, passo 3 de 4.');
    await jogarNoTreino(tester, 'f8e8', 'Plano, passo 4 de 4.');
    await jogarNoTreino(tester, 'c8e6', 'Perfeito!');
    expect(textoDe(tester, 'fim-resumo'), '1 linha · 4 lances seus');
  });

  testWidgets('66-plano-no-estudo-escuro', (tester) async {
    // CT-095.
    temaEscuro(tester);
    final app = await _abrirNoA6(tester, comPlano: true);
    await esperar(tester, find.text('4 passos'));
    await esperar(tester, find.text('8. h3'));
    List<String> lances(ArvoreDoRepertorio arvore) =>
        [for (final l in arvore.lances) '${l.id} ${l.san} ${l.ordem}']..sort();
    final antes = lances(await _arvore(app));
    await capturar(tester, '66-plano-no-estudo-escuro');

    await tocar(tester, 'apagar-plano');
    await esperar(
      tester,
      find.text('Apagar este plano e tudo o que vem depois dele?'),
    );
    await tocar(tester, 'confirmar-apagar');
    await esperar(tester, find.text('O plano saiu do repertório'));
    await esperarSumir(tester, chave('plano'));
    expect(find.text('8. h3'), findsOneWidget);
    await tester.tap(find.text('DESFAZER'));
    await esperar(tester, find.text('4 passos'));
    expect(textoDe(tester, 'plano-passos'), 'Ba7 → h6 → Re8 → Be6');
    expect(lances(await _arvore(app)), antes);
  });
}
