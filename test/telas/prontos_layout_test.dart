// O que cabe na tela e o que o leitor de tela diz nos repertórios prontos
// (R05), com a Roboto: a tela vazia, a lista e o curso.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/importacao_de_repertorio.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/curso_pronto.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/meus_treinos_estados.dart';
import 'package:icheckmate/telas/prontos_curso.dart';
import 'package:icheckmate/telas/prontos_lista.dart';
import 'package:icheckmate/telas/prontos_rodape.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/roboto.dart';
import '../apoio/treino_no_app.dart' show chave;

final _cursos = lerCatalogo(
  File('assets/repertorios/catalogo.json').readAsStringSync(),
);

final _daItaliana = Repertorio(
  id: 1,
  nome: 'Italian Game',
  descricao: '',
  cor: CorDoRepertorio.brancas,
  criadoEm: DateTime(2026),
  atualizadoEm: DateTime(2026),
);

class _Repositorio extends RepositorioDeRepertorios {
  _Repositorio(super.banco, this.ativos);

  final List<Repertorio> ativos;

  @override
  Stream<List<Repertorio>> observarAtivos() => Stream.value(ativos);
}

/// Um só por teste: nada é gravado aqui.
late BancoDoApp _banco;

Future<void> _mostrar(
  WidgetTester tester,
  Widget Function(RepositorioDeRepertorios, ImportacaoDeRepertorio) tela, {
  required Size tamanho,
  double fonte = 1,
  List<Repertorio> ativos = const [],
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = tamanho;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = fonte;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      theme: ThemeData(fontFamily: robotoDosTestes),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: tela(_Repositorio(_banco, ativos), ImportacaoDeRepertorio(_banco)),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _lista(RepositorioDeRepertorios r, ImportacaoDeRepertorio i) =>
    TelaDosProntos(repertorios: r, importacao: i, aoAbrirEstudo: (_) {});

Widget Function(RepositorioDeRepertorios, ImportacaoDeRepertorio) _curso(
  CursoPronto curso,
) =>
    (r, i) => TelaDoCurso(
      curso: curso,
      ativos: null,
      repertorios: r,
      importacao: i,
      aoAbrirEstudo: (_) {},
    );

/// Rola até o fim e confere que [ultimo] ficou inteiro acima de [limite].
Future<void> _rolarAoFim(
  WidgetTester tester,
  Finder ultimo,
  double limite,
) async {
  final rolagem = tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position;
  // A lista mede os cartões à medida que rola: o fim muda.
  for (var antes = -1.0; antes != rolagem.pixels;) {
    antes = rolagem.pixels;
    rolagem.jumpTo(rolagem.maxScrollExtent);
    await tester.pumpAndSettle();
  }
  expect(tester.getRect(ultimo).bottom, lessThanOrEqualTo(limite));
}

void main() {
  setUp(() => _banco = BancoDoApp(NativeDatabase.memory()));
  tearDown(() => _banco.close());

  testWidgets('411 × 850 e 360 × 780: o curso de descrição mais comprida, com '
      'o rodapé inteiro na tela', (tester) async {
    await carregarRoboto(tester);
    final maior = _cursos.reduce(
      (a, b) => a.descricao.length >= b.descricao.length ? a : b,
    );
    expect(maior.id, 'italian');
    for (final tamanho in const [Size(411, 850), Size(360, 780)]) {
      for (final ativos in [
        <Repertorio>[],
        [_daItaliana],
      ]) {
        await _mostrar(tester, _curso(maior), tamanho: tamanho, ativos: ativos);
        expect(
          chave('pronto-abrir'),
          ativos.isEmpty ? findsNothing : findsOneWidget,
        );
        final rodape = tester.getRect(find.byType(RodapeDoCurso));
        expect(rodape.bottom, tamanho.height);
        expect(
          tester.getRect(find.text('Textos: CC BY-SA 4.0')).bottom,
          lessThan(tamanho.height),
        );
        // O conteúdo cabe inteiro, sem rolar.
        expect(
          tester.getRect(find.text(maior.capitulos.last.texto)).bottom,
          lessThan(rodape.top),
        );
        // As linhas dos números, de 22.
        final linhas = [
          for (final t in [
            '323 posições',
            '163 lances seus',
            '220 explicações',
          ])
            tester.getRect(find.text(t, findRichText: true)).center.dy,
        ];
        expect(linhas[1] - linhas[0], 22);
        expect(linhas[2] - linhas[1], 22);
      }
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('360 × 640 com a fonte a 1,3, e deitado: nada estoura, e dá para '
      'rolar até o fim', (tester) async {
    await carregarRoboto(tester);
    // "Queen's Gambit", "King's Indian Defense" e "Scandinavian Defense" têm
    // os textos mais largos.
    for (final (tamanho, fonte) in const [
      (Size(360, 640), 1.3),
      (Size(780, 360), 1.0),
      (Size(640, 360), 1.3),
    ]) {
      await _mostrar(
        tester,
        (_, _) => Scaffold(
          appBar: AppBar(),
          body: SemRepertorios(aoVerProntos: () {}, aoVerPartidas: () {}),
        ),
        tamanho: tamanho,
        fonte: fonte,
      );
      await _rolarAoFim(tester, chave('ver-partidas'), tamanho.height);
      await _mostrar(
        tester,
        _lista,
        tamanho: tamanho,
        fonte: fonte,
        ativos: [_daItaliana],
      );
      expect(chave('pronto-tenho-italian'), findsOneWidget);
      await _rolarAoFim(tester, chave('prontos-credito'), tamanho.height);
      for (final curso in _cursos) {
        await _mostrar(
          tester,
          _curso(curso),
          tamanho: tamanho,
          fonte: fonte,
          ativos: [_daItaliana],
        );
        final rodape = tester.getRect(find.byType(RodapeDoCurso));
        expect(rodape.bottom, tamanho.height);
        await _rolarAoFim(
          tester,
          find.text(curso.capitulos.last.texto),
          rodape.top,
        );
      }
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('em pé, a tela vazia fica no centro', (tester) async {
    await carregarRoboto(tester);
    await _mostrar(
      tester,
      (_, _) => Scaffold(
        body: SemRepertorios(aoVerProntos: () {}, aoVerPartidas: () {}),
      ),
      tamanho: const Size(411, 850),
    );
    final coluna = tester.getRect(
      find
          .descendant(
            of: find.byType(SemRepertorios),
            matching: find.byType(Column),
          )
          .first,
    );
    expect(coluna.center.dy, closeTo(425, 1));
    expect(
      tester.getRect(chave('ver-prontos')).top -
          tester.getRect(find.textContaining('Comece por')).bottom,
      closeTo(20, 5),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('leitor de tela: o cartão é um botão só, e os títulos de seção '
      'são cabeçalhos', (tester) async {
    final leitor = tester.ensureSemantics();
    await _mostrar(
      tester,
      _lista,
      tamanho: const Size(411, 850),
      ativos: [_daItaliana],
    );
    final cartao = tester.getSemantics(chave('pronto-italian'));
    final dados = cartao.getSemanticsData();
    expect(cartao.mergeAllDescendantsIntoThisNode, isTrue);
    expect(dados.flagsCollection.isButton, isTrue);
    expect(dados.hasAction(SemanticsAction.tap), isTrue);
    for (final parte in [
      'Italian Game',
      'Iniciante',
      '323 posições',
      '15 planos',
      'Nos seus treinos',
    ]) {
      expect(dados.label, contains(parte));
    }
    expect(
      tester.getSemantics(find.text('COM AS BRANCAS')).flagsCollection.isHeader,
      isTrue,
    );
    leitor.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
