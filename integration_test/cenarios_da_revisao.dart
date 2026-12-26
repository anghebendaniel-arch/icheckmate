// Cenários da T07, a Revisão do dia (capturas 87 a 91). Chamados pelo main() de
// cenarios_test.dart.
// Os repertórios e os treinos deles entram no banco ANTES de abrir o app. Nada é
// digitado. Do Android de verdade, só a captura e os ícones. Depois de cada
// lance, espere o texto que só o próximo estado tem; o quadro e o "Próximo" do
// fim vêm do banco: espere os dois antes da foto.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/repertorio.dart';

import '../test/apoio/caro_kann_do_treino.dart';
import '../test/apoio/treinos_de_teste.dart';
import 'apoio_dos_cenarios.dart';

const _defesas = 'Defesas contra e4';
const _ruyLopez = 'Ruy Lopez';

/// O "Ruy Lopez" (4 lances das brancas), treinado há [dias], tudo certo.
Future<int> _criarRuyLopez(BancoDoApp banco, {required int dias}) async {
  final app = repositoriosDe(banco);
  final id = await criarComArvore(app, _ruyLopez, '', CorDoRepertorio.brancas, [
    'e4 e5 Nf3 Nc6 Bb5 a6 Ba4',
  ]);
  final hoje = DateTime.now();
  final quando = dias == 0
      ? hoje
      : DateTime(hoje.year, hoje.month, hoje.day - dias, 20, 30);
  await jogarEGravar(
    RepositorioDeTreinos(banco, agora: () => quando),
    id,
    await app.arvores.observarArvore(id).first,
    CorDoRepertorio.brancas,
  );
  return id;
}

/// Espera o quadro [colunas] ("1 2 5 hoje amanhã em 3 dias").
Future<void> _esperarQuadro(WidgetTester tester, String colunas) =>
    esperarTexto(tester, 'fim-voltas', 'Quando estes lances voltam $colunas');

/// `tocar` não rola a tela.
Future<void> _tocarNoFim(WidgetTester tester, String opcao) async {
  await tester.ensureVisible(chave(opcao));
  await tester.pumpAndSettle();
  await tocar(tester, opcao);
}

void cenariosDaRevisao() {
  testWidgets('87-revisao-do-dia a 89-fim-da-revisao', (tester) async {
    // CT-132, CT-133, CT-134 e CT-135.
    final banco = BancoDoApp(NativeDatabase.memory());
    final app = repositoriosDe(banco);
    final defesas = await criarComArvore(
      app,
      _defesas,
      '',
      CorDoRepertorio.pretas,
      defesasContraE4,
    );
    await gravarHistoricoDasDefesas(
      banco,
      defesas,
      await app.arvores.observarArvore(defesas).first,
      DateTime.now(),
    );
    final ruyLopez = await _criarRuyLopez(banco, dias: 1);
    await abrirApp(tester, banco: banco);
    await esperar(tester, find.text('12 lances em 2 repertórios'));
    expect(textoDe(tester, 'cartao-revisao-$defesas'), '8 na revisão do dia');
    expect(textoDe(tester, 'cartao-revisao-$ruyLopez'), '4 na revisão do dia');
    await capturarComIcones(tester, '87-revisao-do-dia');

    await tocar(tester, 'revisao-ajuda');
    await esperar(tester, find.text('Como funciona a Revisão do dia'));
    expect(find.text('120'), findsOneWidget);
    await capturarComIcones(tester, '88-como-funciona');
    await _tocarNoFim(tester, 'revisao-entendi');
    await esperarSumir(tester, chave('revisao-entendi'));

    await tocar(tester, 'revisao-treinar');
    // O 1… c6 também está na revisão: a pergunta é a da 1ª posição.
    await aparecer(tester, 'As brancas jogaram 1. e4.');
    expect(find.text(_defesas), findsOneWidget);
    expect(textoDe(tester, 'treino-linha'), 'Linha 1 de 2');
    expect(textoDe(tester, 'treino-faltam'), 'faltam 8 lances');
    for (final (uci, depois) in const [
      ('c7c6', 'As brancas jogaram 2. d4.'),
      ('d7d5', 'As brancas jogaram 3. e5.'),
      ('c6c5', '3… c5 não está neste repertório.'),
      ('c8f5', 'As brancas jogaram 4. Nf3.'),
      ('e7e6', 'As brancas jogaram 5. Be2.'),
      ('b8d7', 'As brancas jogaram 6. O-O.'),
      ('g8e7', 'As brancas jogaram 7. Nbd2.'),
      ('h7h6', 'Linha completa.'),
    ]) {
      await jogarNoTreino(tester, uci, depois);
    }
    await tocar(tester, 'treino-seguir');
    await aparecer(tester, 'As brancas jogaram 3. d4.');
    await jogarNoTreino(tester, 'c5d4', 'Muito bom!');
    await _esperarQuadro(tester, '1 2 5 hoje amanhã em 3 dias');
    await esperar(tester, chave('fim-proximo'));
    expect(textoDe(tester, 'fim-porcentagem'), '87%');
    expect(find.text('Próximo: Ruy Lopez'), findsOneWidget);
    expect(find.text('Mais 4 lances na revisão do dia'), findsOneWidget);
    await capturarComIcones(tester, '89-fim-da-revisao');

    await tocar(tester, 'fim-repetir');
    await aparecer(tester, 'As brancas jogaram 3. e5.');
    await jogarNoTreino(tester, 'c8f5', 'Perfeito!');
    await esperar(tester, chave('fim-proximo'));
    await _tocarNoFim(tester, 'fim-proximo');
    await esperar(tester, find.text(_ruyLopez));
    await esperarTexto(tester, 'treino-faltam', 'faltam 4 lances');
    for (final (uci, depois) in const [
      ('e2e4', 'As pretas jogaram 1… e5.'),
      ('g1f3', 'As pretas jogaram 2… Nc6.'),
      ('f1b5', 'As pretas jogaram 3… a6.'),
      ('b5a4', 'Perfeito!'),
    ]) {
      await jogarNoTreino(tester, uci, depois, pretasEmbaixo: false);
    }
    await _esperarQuadro(tester, '4 em 3 dias');
    expect(chave('fim-proximo'), findsNothing);
    await tocar(tester, 'fim-concluir');
    await esperar(tester, find.text('Revisão em dia'));
    expect(find.text('3 lances voltam amanhã'), findsOneWidget);
    expect(find.text('Meus treinos'), findsWidgets);
  });

  testWidgets('90-revisao-em-dia-escuro e 91-folha-em-dia-escuro', (
    tester,
  ) async {
    // CT-136.
    temaEscuro(tester);
    final banco = BancoDoApp(NativeDatabase.memory());
    final id = await _criarRuyLopez(banco, dias: 0);
    await abrirApp(tester, banco: banco);
    await esperar(tester, find.text('Revisão em dia'));
    expect(find.text('4 lances voltam amanhã'), findsOneWidget);
    expect(textoDe(tester, 'cartao-revisao-$id'), '4 voltam amanhã');
    await capturarComIcones(tester, '90-revisao-em-dia-escuro');

    await tester.tap(find.text(_ruyLopez));
    await esperar(tester, find.text('1. e4')); // a árvore chegou
    await tocar(tester, 'treinar');
    await esperar(
      tester,
      find.text('Nada para revisar hoje. 4 lances voltam amanhã.'),
    );
    await capturarComIcones(tester, '91-folha-em-dia-escuro');
  });
}
