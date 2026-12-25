import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';

Finder _chave(String chave) => find.byKey(Key(chave));

bool _confirmarLigado(WidgetTester tester) =>
    tester.widget<FilledButton>(_chave('confirmar-dialogo')).enabled;

/// Grava direto no banco, fora do relógio falso do teste.
Future<int> _gravar(
  WidgetTester tester,
  BancoDoApp banco,
  String nome,
  CorDoRepertorio cor, {
  String descricao = '',
}) async {
  final id = await tester.runAsync(
    () =>
        RepositorioDeRepertorios(banco)
            .criar(nome: nome, descricao: descricao, cor: cor),
  );
  await tester.pumpAndSettle();
  return id!;
}

/// Toca e dá tempo ao banco de gravar e avisar o Stream.
Future<void> _tocarEGravar(WidgetTester tester, Finder alvo) async {
  await tester.tap(alvo);
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pump();
}

/// Dá tempo ao banco de avisar os Streams (o estudo lê o repertório e a
/// árvore).
Future<void> _esperarBanco(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

/// Nomes dos cartões na ordem da tela.
List<String> _nomesNaTela(WidgetTester tester) {
  final cartoes = find.byWidgetPredicate(
    (w) =>
        w is InkWell &&
        (w.key is ValueKey<String>) &&
        (w.key! as ValueKey<String>).value.startsWith('cartao-'),
  );
  return [
    for (final e in cartoes.evaluate())
      (find
                  .descendant(
                    of: find.byWidget(e.widget),
                    matching: find.byType(Text),
                  )
                  .evaluate()
                  .first
                  .widget
              as Text)
          .data!,
  ];
}

void main() {
  testWidgets('sem repertórios: tela vazia', (tester) async {
    final banco = await abrirAppDeTeste(tester);
    expect(find.text('Meus treinos'), findsWidgets);
    expect(find.text('Nenhum repertório ainda'), findsOneWidget);
    expect(
      find.text(
        'Comece por um repertório pronto, com planos e explicações, ou toque '
        'em “Criar” para montar o seu ou importar um arquivo PGN.',
      ),
      findsOneWidget,
    );
    expect(find.text('Ver repertórios prontos'), findsOneWidget);
    expect(_chave('pesquisa'), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('"Criar" desligado com nome vazio ou só com espaços; Cancelar '
      'não grava', (tester) async {
    final banco = await abrirAppDeTeste(tester);
    await tester.tap(_chave('criar-repertorio'));
    await tester.pumpAndSettle();
    await tester.tap(_chave('menu-novo-repertorio'));
    await tester.pumpAndSettle();
    expect(find.text('Novo repertório'), findsOneWidget);
    expect(find.text('Até 200 caracteres'), findsOneWidget);
    expect(_confirmarLigado(tester), isFalse);

    await tester.enterText(_chave('campo-nome'), '    ');
    await tester.pump();
    expect(_confirmarLigado(tester), isFalse);

    await tester.enterText(_chave('campo-nome'), 'a' * 70);
    await tester.pump();
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).first)
          .controller
          .text,
      'a' * 60,
    );
    expect(_confirmarLigado(tester), isTrue);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Novo repertório'), findsNothing);
    expect(find.text('Nenhum repertório ainda'), findsOneWidget);
    await fecharApp(tester, banco);
  });

  testWidgets('criar → editar → lixeira → desfazer', (tester) async {
    final banco = await abrirAppDeTeste(tester);

    // Criar: Caro-Kann, de pretas.
    await tester.tap(_chave('criar-repertorio'));
    await tester.pumpAndSettle();
    await tester.tap(_chave('menu-novo-repertorio'));
    await tester.pumpAndSettle();
    await tester.enterText(_chave('campo-nome'), '  Caro-Kann ');
    await tester.enterText(_chave('campo-descricao'), 'Tartakower e Clássica');
    await tester.tap(_chave('cor-pretas'));
    await tester.pump();
    await _tocarEGravar(tester, _chave('confirmar-dialogo'));
    await _esperarBanco(tester);
    expect(find.text('Novo repertório'), findsNothing);

    // "Criar" abre o estudo do repertório novo (R02b); ← volta.
    expect(_chave('estudo-tabuleiro'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Caro-Kann'), findsOneWidget);
    expect(find.text('Tartakower e Clássica'), findsOneWidget);
    expect(find.text('Pretas · nenhum lance ainda'), findsOneWidget);

    // Tocar no cartão abre o estudo (R02b); ← volta.
    final id = (await tester.runAsync(
      () => RepositorioDeRepertorios(banco).observarAtivos().first,
    ))!.single.id;
    await tester.tap(_chave('cartao-$id'));
    await _esperarBanco(tester);
    expect(_chave('estudo-tabuleiro'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(_chave('estudo-tabuleiro'), findsNothing);

    // Editar: sem a escolha de cor; "Salvar".
    await tester.tap(_chave('menu-$id'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar nome e descrição'));
    await tester.pumpAndSettle();
    expect(find.text('Editar repertório'), findsOneWidget);
    expect(_chave('cor-pretas'), findsNothing);
    expect(find.text('Salvar'), findsOneWidget);
    await tester.enterText(_chave('campo-nome'), 'Caro-Kann Clássica');
    await tester.enterText(_chave('campo-descricao'), '');
    await _tocarEGravar(tester, _chave('confirmar-dialogo'));
    await tester.pumpAndSettle();
    expect(find.text('Caro-Kann Clássica'), findsOneWidget);
    expect(find.text('Tartakower e Clássica'), findsNothing);

    // Lixeira e desfazer.
    await tester.tap(_chave('menu-$id'));
    await tester.pumpAndSettle();
    await _tocarEGravar(tester, find.text('Mover para a lixeira'));
    await tester.pumpAndSettle();
    expect(_chave('cartao-$id'), findsNothing);
    expect(find.text('Nenhum repertório ainda'), findsOneWidget);
    expect(
      find.text('“Caro-Kann Clássica” foi para a lixeira'),
      findsOneWidget,
    );

    await _tocarEGravar(tester, find.text('DESFAZER'));
    await tester.pumpAndSettle();
    expect(_chave('cartao-$id'), findsOneWidget);
    expect(find.text('Caro-Kann Clássica'), findsOneWidget);
    await fecharApp(tester, banco);
  });

  testWidgets('o aviso da lixeira some sozinho depois de 5 s', (tester) async {
    final banco = await abrirAppDeTeste(tester);
    final id = await _gravar(tester, banco, 'Caro', CorDoRepertorio.pretas);
    await tester.tap(_chave('menu-$id'));
    await tester.pumpAndSettle();
    await _tocarEGravar(tester, find.text('Mover para a lixeira'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('DESFAZER'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('DESFAZER'), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('ordem, filtro por cor e pesquisa', (tester) async {
    final banco = await abrirAppDeTeste(tester);
    await _gravar(
      tester,
      banco,
      'Índia do Rei',
      CorDoRepertorio.pretas,
      descricao: 'Contra d4, c4 e Nf3',
    );
    await _gravar(tester, banco, 'Caro-Kann', CorDoRepertorio.pretas);
    await _gravar(
      tester,
      banco,
      'Abert. Inglesa',
      CorDoRepertorio.brancas,
      descricao: 'Sistema com g3 e Bg2 contra tudo',
    );
    expect(_nomesNaTela(tester), [
      'Abert. Inglesa',
      'Caro-Kann',
      'Índia do Rei',
    ]);

    await tester.tap(_chave('filtro-pretas'));
    await tester.pumpAndSettle();
    expect(_nomesNaTela(tester), ['Caro-Kann', 'Índia do Rei']);

    await tester.enterText(_chave('pesquisa'), ' india ');
    await tester.pumpAndSettle();
    expect(_nomesNaTela(tester), ['Índia do Rei']);

    await tester.tap(_chave('filtro-brancas'));
    await tester.pumpAndSettle();
    expect(_nomesNaTela(tester), isEmpty);
    expect(find.text('Nenhum repertório encontrado.'), findsOneWidget);

    await tester.tap(_chave('filtro-todos'));
    await tester.enterText(_chave('pesquisa'), 'BG2');
    await tester.pumpAndSettle();
    expect(_nomesNaTela(tester), ['Abert. Inglesa']);
    await fecharApp(tester, banco);
  });

  testWidgets('o "voltar" do Android no diálogo fecha sem gravar', (
    tester,
  ) async {
    final banco = await abrirAppDeTeste(tester);
    await tester.tap(_chave('criar-repertorio'));
    await tester.pumpAndSettle();
    await tester.tap(_chave('menu-novo-repertorio'));
    await tester.pumpAndSettle();
    await tester.enterText(_chave('campo-nome'), 'Caro');
    await tester.pump();
    final voltar = SystemChannels.navigation.codec.encodeMethodCall(
      const MethodCall('popRoute'),
    );
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.navigation.name,
      voltar,
      (_) {},
    );
    await tester.pumpAndSettle();
    expect(find.text('Novo repertório'), findsNothing);
    expect(find.text('Nenhum repertório ainda'), findsOneWidget);
    await fecharApp(tester, banco);
  });
}
