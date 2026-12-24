// Cenários da T08 (com T11, T16 e T19): a folha com "A rever", "Novos" e o
// tamanho, o fim pelo tamanho com "Continuar" e o ramo mais fraco (capturas 60
// a 63). Chamados pelo main() de cenarios_test.dart.
// O repertório tem 26 lances das pretas em 4 linhas, sem bifurcação do
// adversário: o sorteio da sessão não muda nada. Ele e o treino de ontem entram
// no banco ANTES de abrir o app, como em cenarios_dos_treinos.dart. Nada é
// digitado. Depois de cada lance, espere o texto que só o próximo estado tem.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';
import 'package:material_ui/material_ui.dart';

import '../test/apoio/caro_kann_do_treino.dart';
import '../test/apoio/treinos_de_teste.dart';
import 'apoio_dos_cenarios.dart';

const _nome = 'Defesas contra e4';

/// Abre o app e o estudo do repertório, na posição inicial. [treinado]: com o
/// treino de ontem, às 21:10: tamanho 20, 21 lances, 3 a rever.
Future<void> _abrirEstudo(
  WidgetTester tester, {
  bool treinado = false,
  Preferencias? preferencias,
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
  if (treinado) {
    final hoje = DateTime.now();
    final ontem = DateTime(hoje.year, hoje.month, hoje.day - 1, 21, 10);
    await jogarEGravar(
      RepositorioDeTreinos(banco, agora: () => ontem),
      id,
      await app.arvores.observarArvore(id).first,
      CorDoRepertorio.pretas,
      tamanho: 20,
      errados: {'3… cxd4': 'g8f6', '3… Bf5': 'c6c5'},
      comDica: {'5… Nd7'},
    );
  }
  await abrirApp(tester, banco: banco, preferencias: preferencias);
  await esperar(tester, find.text(_nome));
  await tester.tap(find.text(_nome));
  await esperar(tester, find.text('1. e4')); // a árvore chegou
}

/// O 1º treino gravado tem o id 1.
void _conferirLinha(WidgetTester tester, int id, List<String> textos) {
  final linha = textoDe(tester, 'treino-antigo-$id');
  for (final texto in textos) {
    expect(linha, contains(texto));
  }
}

void cenariosDeEscolher() {
  testWidgets('60-treinar-folha-completa a 62-treinos-anteriores-tipos', (
    tester,
  ) async {
    // CT-085, CT-086, CT-087 e CT-090.
    await _abrirEstudo(tester, treinado: true);
    await tocar(tester, 'treinar');
    await esperar(tester, find.text('4 linhas · 26 lances seus'));
    expect(find.text('3 lances errados ou com ajuda'), findsOneWidget);
    expect(find.text('5 lances que você ainda não treinou'), findsOneWidget);
    expect(
      find.descendant(
        of: chave('tamanho-50'),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    await capturarComIcones(tester, '60-treinar-folha-completa');

    await tocar(tester, 'treinar-rever');
    await aparecer(tester, 'As brancas jogaram 3. d4.');
    expect(textoDe(tester, 'treino-linha'), 'Linha 1 de 2');
    expect(textoDe(tester, 'treino-faltam'), 'faltam 3 lances');
    await capturar(tester, '61-a-rever');
    await jogarNoTreino(tester, 'c5d4', 'Linha completa.');
    await tocar(tester, 'treino-seguir');
    await aparecer(tester, 'As brancas jogaram 3. e5.');
    await jogarNoTreino(tester, 'c8f5', 'As brancas jogaram 5. Be2.');
    await jogarNoTreino(tester, 'b8d7', 'Perfeito!');
    expect(textoDe(tester, 'fim-resumo'), '2 linhas · 3 lances seus');
    await tocar(tester, 'fim-concluir');
    await esperarSumir(tester, chave('fim-concluir'));

    await tocar(tester, 'treinar');
    await esperar(tester, find.text('Nada para rever.'));
    await tocar(tester, 'treinar-novos');
    await aparecer(tester, 'As brancas jogaram 1. e4.');
    expect(textoDe(tester, 'treino-faltam'), 'faltam 5 lances');
    await tocar(tester, 'treino-fechar');
    await esperarSumir(tester, chave('treino-tabuleiro'));

    await tocar(tester, 'estudo-menu');
    await esperar(tester, chave('estudo-treinos'));
    await tocar(tester, 'estudo-treinos');
    await esperar(tester, chave('treino-antigo-2'));
    _conferirLinha(tester, 2, ['100%', 'A rever', '3 lances', '0 a rever']);
    _conferirLinha(tester, 1, [
      '85%',
      'Ontem, 21:10',
      'Repertório inteiro',
      '21 lances',
      '3 a rever',
    ]);
    await capturar(tester, '62-treinos-anteriores-tipos');
  });

  testWidgets('63-fim-pelo-tamanho-escuro', (tester) async {
    // CT-088, CT-089 e CT-098.
    temaEscuro(tester);
    await _abrirEstudo(
      tester,
      preferencias: Preferencias.emMemoria()
        ..velocidade = VelocidadeDoTreino.tresVezes,
    );
    await tocar(tester, 'treinar');
    await esperar(tester, chave('tamanho-20'));
    await tocar(tester, 'tamanho-20');
    await tocar(tester, 'treinar-tudo');
    for (final (i, linha) in const [
      [
        ('e7e5', '2. Nf3.'),
        ('b8c6', '3. Bc4.'),
        ('f8c5', '4. c3.'),
        ('g8f6', '5. d3.'),
        ('d7d6', '6. O-O.'),
        ('e8g8', '7. Re1.'),
        ('a7a6', 'Linha completa.'),
      ],
      [
        ('c7c5', '2. Nf3.'),
        ('d7d6', '3. d4.'),
        ('g8f6', '3… Nf6 não está neste repertório.'),
        ('c5d4', '4. Nxd4.'),
        ('g8f6', '5. Nc3.'),
        ('a7a6', '6. Be3.'),
        ('e7e5', '7. Nb3.'),
        ('c8e6', 'Linha completa.'),
      ],
      [
        ('c7c6', '2. d4.'),
        ('d7d5', '3. e5.'),
        ('c6c5', '3… c5 não está neste repertório.'),
        ('c8f5', '4. Nf3.'),
        ('e7e6', '5. Be2.'),
        ('b8d7', '6. O-O.'),
        ('g8e7', '7. Nbd2.'),
        ('h7h6', 'Muito bom!'),
      ],
    ].indexed) {
      if (i > 0) await tocar(tester, 'treino-seguir');
      await aparecer(tester, 'As brancas jogaram 1. e4.');
      for (final (uci, depois) in linha) {
        if (uci == 'b8d7') {
          await tocar(tester, 'treino-dica');
          await aparecer(tester, 'mexa a peça marcada.');
        }
        await jogarNoTreino(
          tester,
          uci,
          // "2. Nf3." é o lance do app; o resto já é a mensagem inteira.
          RegExp(r'^\d+\. ').hasMatch(depois)
              ? 'As brancas jogaram $depois'
              : depois,
        );
      }
    }
    // O ramo vem da base de aberturas.
    await esperar(tester, chave('fim-ramo'));
    expect(textoDe(tester, 'fim-porcentagem'), '85%');
    expect(textoDe(tester, 'fim-resumo'), '3 linhas · 21 lances seus');
    for (final texto in [
      'Faltam 5 lances do repertório',
      'Advance Variation · 2 para rever',
      'Ver os 3 lances para rever',
      'Repetir os 3',
    ]) {
      expect(find.text(texto), findsOneWidget);
    }
    await capturarComIcones(tester, '63-fim-pelo-tamanho-escuro');

    await tocar(tester, 'fim-continuar');
    await aparecer(tester, 'As brancas jogaram 1. e4.');
    expect(textoDe(tester, 'treino-faltam'), 'faltam 5 lances');
    await tocar(tester, 'treino-fechar');
    await esperar(tester, find.text('Faltam 5 lances do repertório'));
    await tocar(tester, 'fim-ramo');
    await aparecer(tester, 'As brancas jogaram 3. e5.');
    expect(textoDe(tester, 'treino-faltam'), 'faltam 5 lances');
    // CT-098: no fim do ramo, "Continuar" volta ao treino do começo.
    for (final (uci, depois) in const [
      ('c8f5', 'As brancas jogaram 4. Nf3.'),
      ('e7e6', 'As brancas jogaram 5. Be2.'),
      ('b8d7', 'As brancas jogaram 6. O-O.'),
      ('g8e7', 'As brancas jogaram 7. Nbd2.'),
      ('h7h6', 'Perfeito!'),
    ]) {
      await jogarNoTreino(tester, uci, depois);
    }
    expect(textoDe(tester, 'fim-resumo'), '1 linha · 5 lances seus');
    expect(tester.widget(chave('fim-continuar')), isA<FilledButton>());
    expect(find.text('Faltam 5 lances do repertório'), findsNothing);
    await tocar(tester, 'fim-continuar');
    await aparecer(tester, 'As brancas jogaram 1. e4.');
    expect(textoDe(tester, 'treino-faltam'), 'faltam 5 lances');
  });
}
