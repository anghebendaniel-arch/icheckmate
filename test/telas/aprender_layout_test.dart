// O que cabe nas telas de Aprender (R14) e do Livro (R17), com a Roboto e as bases de verdade:
// 320 de largura e a letra a 2,0, nos dois temas.
import 'package:chessground/chessground.dart';
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/conferencias.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/gravacao_da_montagem.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/andamento_da_abertura.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/conta_dos_niveis.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/aprender_ajuda.dart';
import 'package:icheckmate/telas/aprender_aba.dart';
import 'package:icheckmate/telas/aprender_bolinha.dart';
import 'package:icheckmate/telas/aprender_cartao.dart';
import 'package:icheckmate/telas/aprender_contas.dart';
import 'package:icheckmate/telas/aprender_fluxo.dart';
import 'package:icheckmate/telas/aprender_nivel.dart';
import 'package:icheckmate/telas/aprender_prova.dart';
import 'package:icheckmate/telas/aprender_trilho.dart';
import 'package:icheckmate/telas/aprender_variante.dart';
import 'package:icheckmate/telas/medida_do_texto.dart';
import 'package:icheckmate/telas/montagem_fluxo.dart';
import 'package:icheckmate/telas/montagem_textos.dart';
import 'package:icheckmate/telas/treino_tipo.dart';
import 'package:icheckmate/telas/treinos_fluxo.dart';
import 'package:icheckmate/telas/medalha.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/lances_de_teste.dart';
import '../apoio/montagem_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/niveis_de_teste.dart' show andamentoCompleto;
import '../apoio/ritmo_da_montagem.dart';
import '../apoio/roboto.dart';
import '../apoio/treino_no_app.dart' show chave, esperar, jogar, tocar;

final _lances = baseDeLancesDeVerdade();
final _nomes = baseDeAberturasDeVerdade();

MapaDosNiveis _mapa(String abertura) {
  final escolhida = aberturaDeNome(abertura);
  final arvore = ArvoreDoRepertorio.vazia.comLances(escolhida.lances);
  return ContaDosNiveis(
    MontagemDoRepertorio(
      consulta: ConsultaDaBase(_lances, FaixaDeRating.de1400a1599),
      linha: escolhida.lances,
      cor: escolhida.cor,
      antes: arvore,
    ),
    arvore,
    aberturas: _nomes,
  ).deUmaVez();
}

Future<void> _mostrar(
  WidgetTester tester,
  Widget tela, {
  double largura = 320,
  double fonte = 2,
  double altura = 640,
  Brightness brilho = Brightness.light,
}) async {
  await carregarRoboto(tester);
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(largura, altura);
  tester.platformDispatcher.textScaleFactorTestValue = fonte;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(fontFamily: robotoDosTestes, brightness: brilho),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      home: Scaffold(body: tela),
    ),
  );
  await tester.pumpAndSettle();
}

/// O caminho da aba, sem o estudo nem o "⋮".
FluxoDeAprender _fluxo(
  BancoDoApp banco,
  Preferencias preferencias,
  BuildContext Function() contexto,
) {
  final motor = MotorFalso(responderTudo: true);
  final repertorios = RepositorioDeRepertorios(banco);
  final arvores = RepositorioDaArvore(banco);
  final treinos = RepositorioDeTreinos(banco);
  void nada() {}
  final montagem = FluxoDaMontagem(
    gravacao: GravacaoDaMontagem(banco),
    preferencias: preferencias,
    partidas: MinhasPartidas.emMemoria(preferencias: preferencias),
    motor: motor,
    carregarAberturas: () async => _nomes,
    carregarBaseDeLances: () async => _lances,
    rotaDoEstudo: (_, {required treinar}) => throw StateError('não abre'),
  );
  return FluxoDeAprender(
    contas: ContasDeAprender(
      repertorios: repertorios,
      arvores: arvores,
      treinos: treinos,
      preferencias: preferencias,
      carregarBaseDeLances: () async => _lances,
      carregarAberturas: () async => _nomes,
    ),
    montagem: montagem,
    gravacao: GravacaoDaMontagem(banco),
    abrirPorCima: (abrir) => abrir(),
    rotaDoEstudo: (_) => throw StateError('não abre'),
    fluxoDosTreinos: (r) => FluxoDosTreinos(
      contexto(),
      repertorio: r,
      repertorios: repertorios,
      arvores: arvores,
      treinos: treinos,
      salvarArquivo: (_, _) async => false,
      preferencias: preferencias,
      motor: motor,
      conferencias: Conferencias.emMemoria(),
      carregarAberturas: () async => _nomes,
      montarDaqui: null,
    ),
    acoesDe: (_) => (
      verTreinos: nada,
      montar: nada,
      conferir: nada,
      editar: nada,
      exportar: nada,
      passar: nada,
      moverParaALixeira: nada,
    ),
  );
}

/// Um nível como a tela da abertura o mostra.
Widget _nivel(AndamentoDaAbertura andamento, NivelDaAbertura nivel) =>
    SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: CartaoDoNivel(
        nivel,
        andamento: andamento,
        escolhida: VarianteEscolhida(andamento.mapa.variantes[nivel]!.first),
        chaveDaEscolhida: GlobalKey(),
        aoEscolher: (_) {},
      ),
    );

/// Nenhum texto passa da largura da célula, nenhuma bolinha encosta na outra.
void _conferirAsBolinhas(WidgetTester tester, double largura) {
  final caixas = [
    for (final e in find.byType(BolinhaDaVariante).evaluate())
      tester.getRect(find.byElementPredicate((x) => identical(x, e))),
  ];
  for (final (i, a) in caixas.indexed) {
    expect(a.left, greaterThanOrEqualTo(10));
    expect(a.right, lessThanOrEqualTo(largura - 10));
    for (final b in caixas.skip(i + 1)) {
      expect(a.deflate(0.1).overlaps(b), isFalse);
    }
  }
}

void main() {
  for (final brilho in Brightness.values) {
    testWidgets('320 com a letra a 2,0, ${brilho.name}: os cinco níveis da '
        'Caro-Kann, sem partir palavra nem passar da borda', (tester) async {
      final andamento = AndamentoDaAbertura(
        _mapa('Caro-Kann Defense'),
        const {},
      );
      for (final nivel in andamento.mapa.niveis) {
        await _mostrar(tester, _nivel(andamento, nivel), brilho: brilho);
        _conferirAsBolinhas(tester, 320);
        expect(
          find.byType(BolinhaDaVariante),
          findsNWidgets(andamento.mapa.variantes[nivel]!.length),
        );
        for (final v in andamento.mapa.variantes[nivel]!) {
          final contexto = tester.element(find.byType(CartaoDoNivel));
          final textos = AppLocalizations.of(contexto);
          final minima = larguraMinimaDaBolinha(contexto, textos, v);
          final nome = nomeDaVariante(textos, v);
          expect(minima, lessThan(270), reason: nome);
          for (final palavra in nome.split(' ')) {
            final paragrafo = tester.renderObject<RenderParagraph>(
              find.descendant(
                of: find.text(nome).first,
                matching: find.byType(RichText),
              ),
            );
            final span = TextSpan(text: palavra, style: paragrafo.text.style);
            expect(
              medirTexto(contexto, span).width,
              lessThanOrEqualTo(minima),
              reason: palavra,
            );
          }
        }
      }
    });
  }

  testWidgets('412 com a letra comum: quatro por fileira, em serpentina, e o '
      'maior nível da Alekhine', (tester) async {
    final andamento = AndamentoDaAbertura(_mapa('Caro-Kann Defense'), const {});
    await _mostrar(
      tester,
      _nivel(andamento, NivelDaAbertura.ouro),
      largura: 412,
      fonte: 1,
    );
    _conferirAsBolinhas(tester, 412);
    Offset onde(int i) => tester.getTopLeft(chave('variante-ouro-$i'));
    final naPrimeira = [
      for (var i = 0; i < 7; i++)
        if (onde(i).dy == onde(0).dy) i,
    ];
    expect(naPrimeira, hasLength(greaterThanOrEqualTo(3)));
    // A 2ª fileira começa embaixo da última da 1ª.
    final ultima = naPrimeira.last;
    expect(onde(ultima + 1).dx, onde(ultima).dx);
    expect(onde(ultima + 1).dy, greaterThan(onde(ultima).dy));
    expect(onde(ultima + 2).dx, lessThan(onde(ultima + 1).dx));

    final alekhine = AndamentoDaAbertura(_mapa('Alekhine Defense'), const {});
    final maior = alekhine.mapa.niveis.reduce(
      (a, b) =>
          alekhine.mapa.variantes[a]!.length >
              alekhine.mapa.variantes[b]!.length
          ? a
          : b,
    );
    expect(alekhine.mapa.variantes[maior]!.length, greaterThanOrEqualTo(14));
    await _mostrar(tester, _nivel(alekhine, maior), largura: 412, fonte: 1);
    _conferirAsBolinhas(tester, 412);
  });

  testWidgets('o cartão de baixo no máximo na metade da altura, com o botão '
      'sempre à vista', (tester) async {
    final andamento = AndamentoDaAbertura(_mapa('Caro-Kann Defense'), const {});
    await _mostrar(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320),
          child: CartaoDaVariante(
            andamento.mapa.todas.first,
            andamento: andamento,
            aoTreinar: () {},
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(CartaoDaVariante)).height, 320);
    final botao = tester.getRect(chave('aprender-treinar'));
    expect(botao.bottom, lessThanOrEqualTo(640));
    expect(botao.height, greaterThanOrEqualTo(46));
  });

  testWidgets('o cartão de baixo com a prova, a 320 com a letra a 2,0', (
    tester,
  ) async {
    final andamento = AndamentoDaAbertura(_mapa('Caro-Kann Defense'), const {});
    for (final medalhas in [
      <NivelDaAbertura>{},
      {NivelDaAbertura.diamante},
    ]) {
      await _mostrar(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: CartaoDaProva(
              NivelDaAbertura.diamante,
              andamento: AndamentoDaAbertura(
                andamento.mapa,
                const {},
                medalhas: medalhas,
              ),
              aoFazer: () {},
            ),
          ),
        ),
      );
      expect(find.text('Prova da medalha de Diamante'), findsOneWidget);
      expect(
        tester.getRect(chave('aprender-fazer-prova')).bottom,
        lessThanOrEqualTo(640),
      );
      expect(find.text('Faltam 7 variantes para a prova.'), findsOneWidget);
    }
  });

  testWidgets('"Como funcionam as medalhas", a 320 com a letra a 2,0', (
    tester,
  ) async {
    await _mostrar(tester, const AjudaDasMedalhas());
    expect(
      find.text(
        'Treine as variantes do nível e faça a prova: até 12 posições, sem '
        'dica. Passa com 80% de acerto.',
      ),
      findsOneWidget,
    );
    for (final texto in [
      'variantes de 1 em 10 partidas, até o lance 6 ou mais',
      '1 em 20, até o lance 7 ou mais',
      '1 em 50, até o lance 8 ou mais',
      '1 em 100, até o lance 9 ou mais',
      '1 em 200, até o lance 10 ou mais',
    ]) {
      expect(find.text(texto), findsOneWidget);
    }
    expect(
      tester.widgetList<Medalha>(find.byType(Medalha)).map((m) => m.nivel),
      NivelDaAbertura.values,
    );
    expect(
      find.textContaining('A medalha é sua para sempre. Para não esquecer'),
      findsOneWidget,
    );
    await tester.ensureVisible(chave('medalhas-entendi'));
  });

  testWidgets('o cartão da lista e o nível coberto a 320 com a letra a 2,0; o '
      'trilho enche até a parte feita do atual', (tester) async {
    final mapa = _mapa('Caro-Kann Defense');
    final andamento = AndamentoDaAbertura(mapa, const {});
    final agora = DateTime(2026, 12, 30);
    void nada() {}
    await _mostrar(
      tester,
      SingleChildScrollView(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            CartaoDeAprender(
              (
                repertorio: Repertorio(
                  id: 1,
                  nome: 'Caro-Kann Defense: Advance Variation, Short Variation',
                  descricao: '',
                  cor: CorDoRepertorio.pretas,
                  criadoEm: agora,
                  atualizadoEm: agora,
                ),
                partida: mapa.montagem.comeco.caminho,
                andamento: andamento,
                temTreinos: false,
              ),
              acoes: (
                verTreinos: nada,
                montar: nada,
                conferir: nada,
                editar: nada,
                exportar: nada,
                passar: nada,
                moverParaALixeira: nada,
              ),
              aoTocar: nada,
            ),
            NivelCoberto(
              NivelDaAbertura.ouro,
              depoisDe: NivelDaAbertura.prata,
              aoTocar: nada,
            ),
          ],
        ),
      ),
    );
    expect(
      find.text('Aparece quando você ganhar a medalha de Prata'),
      findsOneWidget,
    );
    expect(TrilhoDosNiveis.cheios(andamento), 0);
    // Até a última ganha, em sequência, mais a parte feita do atual: as cinco do
    // Prata, e a prova conta como mais uma.
    AndamentoDaAbertura com(Set<NivelDaAbertura> medalhas) => andamentoCompleto(
      _lances,
      _nomes,
      partida: 'e4 c6',
      ate: NivelDaAbertura.prata,
      medalhas: medalhas,
    );
    const platina = NivelDaAbertura.platina;
    expect(TrilhoDosNiveis.cheios(com({platina})), 3 / 4);
    expect(
      TrilhoDosNiveis.cheios(com({NivelDaAbertura.bronze, platina})),
      1 + 5 / 6,
    );
    expect(TrilhoDosNiveis.cheios(com({...NivelDaAbertura.values})), 5);
  });

  for (final brilho in Brightness.values) {
    testWidgets('a lista e a tela da abertura a 320 com a letra a 2,0, '
        '${brilho.name}: nada estoura, e tudo se alcança rolando', (
      tester,
    ) async {
      final banco = BancoDoApp(NativeDatabase.memory());
      final preferencias = Preferencias.emMemoria()
        ..ratingDosAdversarios = FaixaDeRating.de1400a1599;
      const nomes = ['Caro-Kann Defense', 'London System', 'Italian Game'];
      await tester.runAsync(() async {
        for (final nome in nomes) {
          final abertura = aberturaDeNome(nome);
          final criado = await GravacaoDaMontagem(banco)
              .comecar(nome: nome, cor: abertura.cor, lances: abertura.lances);
          preferencias.aprender(criado.id, [
            for (final l in abertura.lances) l.uci,
          ]);
        }
      });
      late BuildContext contexto;
      final fluxo = _fluxo(banco, preferencias, () => contexto);
      await _mostrar(
        tester,
        Builder(
          builder: (context) {
            contexto = context;
            return AbaDeAprender(fluxo: fluxo, escolhida: true);
          },
        ),
        brilho: brilho,
      );
      for (var i = 0; i < 10 && find.text('0%').evaluate().isEmpty; i++) {
        await esperar(tester);
      }
      expect(find.text('Aberturas de brancas'), findsOneWidget);
      final botao = tester.getRect(chave('aprender-nova'));
      final titulo = tester.getRect(find.text('Aprenda aberturas'));
      expect(botao.right, lessThanOrEqualTo(320));
      expect(titulo.right, lessThanOrEqualTo(botao.left));
      await tester.scrollUntilVisible(find.text('Defesas de pretas'), 200);

      await tester.ensureVisible(chave('aprender-1'));
      await tester.pumpAndSettle();
      await tocar(tester, 'aprender-1');
      final mapa = fluxo.contas.abertura(1)!.andamento!.mapa;
      expect(mapa.todas, hasLength(36));
      // Aberto no Bronze, com o cartão de baixo até a metade.
      final cartao = tester.getRect(find.byType(CartaoDaVariante));
      expect(cartao.bottom, 640);
      expect(cartao.height, lessThanOrEqualTo(320));
      for (final nivel in NivelDaAbertura.values.skip(1)) {
        await tester.ensureVisible(chave('nivel-coberto-${nivel.name}'));
        await tester.pumpAndSettle();
        await tocar(tester, 'nivel-coberto-${nivel.name}');
      }
      final ultima = mapa.variantes[NivelDaAbertura.diamante]!.length - 1;
      await tester.ensureVisible(chave('variante-diamante-$ultima'));
      await tester.pumpAndSettle();
      await tocar(tester, 'variante-diamante-$ultima');
      expect(
        tester.getRect(chave('variante-diamante-$ultima')).bottom,
        lessThanOrEqualTo(
          tester.getRect(find.byType(CartaoDaVariante)).top + 1,
        ),
      );

      // "Treinar" (R14b): do lance 1 até a faixa do lance novo.
      montarSemEspera();
      await tocar(tester, 'aprender-treinar');
      while (chave('relembrar-frase').evaluate().isNotEmpty) {
        // Abertura nova: a seta já está à vista (R14e).
        final seta =
            tester.widget<Chessboard>(chave('montagem-tabuleiro')).shapes.single
                as Arrow;
        await jogar(
          tester,
          '${seta.orig.name}${seta.dest.name}',
          tabuleiro: 'montagem-tabuleiro',
        );
        await esperar(tester);
      }
      expect(chave('montagem-lance-novo'), findsOneWidget);
      expect(
        tester.getRect(chave('montagem-lance-novo')).right,
        lessThanOrEqualTo(320),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(banco.close);
    });
  }

  for (final (como, largura, altura, fonte, brilho) in [
    ('320 com a letra a 2,0, claro', 320.0, 640.0, 2.0, Brightness.light),
    ('320 com a letra a 2,0, escuro', 320.0, 640.0, 2.0, Brightness.dark),
    ('deitado', 780.0, 360.0, 1.0, Brightness.light),
    ('412 com a letra comum', 412.0, 915.0, 1.0, Brightness.light),
  ]) {
    testWidgets('o Livro (R17), $como: fechado, aberto e no lance novo', (
      tester,
    ) async {
      final banco = BancoDoApp(NativeDatabase.memory());
      final preferencias = Preferencias.emMemoria()
        ..ratingDosAdversarios = FaixaDeRating.de1400a1599;
      await tester.runAsync(() async {
        final abertura = aberturaDeNome('London System');
        final criado = await GravacaoDaMontagem(banco).comecar(
          nome: 'London System',
          cor: abertura.cor,
          lances: abertura.lances,
        );
        preferencias.aprender(criado.id, [
          for (final l in abertura.lances) l.uci,
        ]);
      });
      late BuildContext contexto;
      final fluxo = _fluxo(banco, preferencias, () => contexto);
      await _mostrar(
        tester,
        Builder(
          builder: (context) {
            contexto = context;
            return AbaDeAprender(fluxo: fluxo, escolhida: true);
          },
        ),
        largura: largura,
        altura: altura,
        fonte: fonte,
        brilho: brilho,
      );
      for (var i = 0; i < 10 && find.text('0%').evaluate().isEmpty; i++) {
        await esperar(tester);
      }
      Future<void> verETocar(String c) async {
        await tester.ensureVisible(chave(c));
        await tester.pumpAndSettle();
        await tocar(tester, c);
      }

      await verETocar('aprender-1');
      await verETocar('aba-livro');
      for (var i = 0; i < 2000 && fluxo.contas.livro.livro(1) == null; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await esperar(tester);
      // O pé não cobre a tela toda, e os dois jeitos de sair se alcançam.
      expect(find.text('O Livro abre com o Bronze'), findsOneWidget);
      await tester.ensureVisible(chave('livro-continuar'));
      await verETocar('livro-abrir');

      final livro = fluxo.contas.livro.livro(1)!;
      for (final v in livro.variantes) {
        final linha = chave('livro-${v.nomeNaTela}');
        await tester.ensureVisible(linha);
        await tester.pumpAndSettle();
        await tester.tap(linha);
        await tester.pumpAndSettle();
        final onde = tester.getRect(linha);
        expect(onde.left, greaterThanOrEqualTo(0));
        expect(onde.right, lessThanOrEqualTo(largura));
        final botao = tester.getRect(chave('livro-aprender'));
        expect(botao.bottom, lessThanOrEqualTo(altura));
        expect(botao.top, greaterThanOrEqualTo(altura / 2));
      }

      montarSemEspera();
      await tocar(tester, 'livro-aprender');
      while (chave('relembrar-frase').evaluate().isNotEmpty) {
        final seta =
            tester.widget<Chessboard>(chave('montagem-tabuleiro')).shapes.single
                as Arrow;
        await jogar(
          tester,
          '${seta.orig.name}${seta.dest.name}',
          tabuleiro: 'montagem-tabuleiro',
        );
        await esperar(tester);
      }
      expect(
        tester.getRect(chave('montagem-lance-novo')).right,
        lessThanOrEqualTo(largura),
      );
      // Some quando não cabe ao lado das etiquetas.
      expect(
        find.text('dos mestres'),
        fonte == 2 ? findsNothing : findsWidgets,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(banco.close);
    });
  }

  test('os nomes dos níveis, com a chave que a prova grava', () async {
    final textos = await AppLocalizations.delegate.load(const Locale('pt'));
    expect(
      [
        for (final n in NivelDaAbertura.values)
          // Como em "Treinos anteriores".
          textoDoTipoDeTreino(textos, TipoDeTreino.prova, n.chaveGravada),
      ],
      [
        'Prova da medalha de Bronze',
        'Prova da medalha de Prata',
        'Prova da medalha de Ouro',
        'Prova da medalha de Platina',
        'Prova da medalha de Diamante',
      ],
    );
    // Uma chave que não é de nenhum.
    expect(
      textoDoTipoDeTreino(textos, TipoDeTreino.prova, 'diamante'),
      'Prova',
    );
  });

  test('a chance por extenso', () async {
    final textos = await AppLocalizations.delegate.load(const Locale('pt'));
    expect(
      [
        for (final c in [1.0, 0.19, 0.02, 0.0083, 0.005])
          textoDaChance(textos, c),
      ],
      [
        'Aparece em todas as partidas desta abertura.',
        'Aparece em 19 de cada 100 partidas desta abertura.',
        'Aparece em 2 de cada 100 partidas desta abertura.',
        'Aparece em 1 de cada 120 partidas desta abertura.',
        'Aparece em 1 de cada 200 partidas desta abertura.',
      ],
    );
  });
}
