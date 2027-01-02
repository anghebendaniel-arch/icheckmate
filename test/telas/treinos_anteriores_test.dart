// Os treinos guardados no app inteiro, com banco em memória (T06, T13, T17,
// T18): o cartão, o "⋮", "Treinos anteriores", o treino antigo e a repetição
// dele.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/telas/treino_lista.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/treino_antigo.dart';
import 'package:icheckmate/telas/treinos_anteriores.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/caro_kann_do_treino.dart';
import '../apoio/ritmo_do_resultado.dart';
import '../apoio/roboto.dart';
import '../apoio/treino_no_app.dart';
import '../apoio/treinos_de_teste.dart';

/// Às [hora]:[minuto] de [dias] dias atrás, pelo calendário.
DateTime _ha(int dias, int hora, int minuto) {
  final hoje = DateTime.now();
  return DateTime(hoje.year, hoje.month, hoje.day - dias, hora, minuto);
}

/// Os 2 treinos dos cenários do emulador: anteontem, os 8 lances, 3 a rever;
/// ontem, desde 5. Nxf6+, 4 lances, 1 a rever.
Future<(BancoDoApp, int)> _abrirComDoisTreinos(
  WidgetTester tester, {
  BaseDeAberturas? base,
}) async {
  telaDeCelular(tester);
  final (banco, id, arvore) = await bancoComCaroKann(tester);
  await tester.runAsync(() async {
    await gravarTreino(
      RepositorioDeTreinos(banco, agora: () => _ha(2, 22, 40)),
      id,
      arvore,
      'c6 d5 dxe4 Nf6 exf6 Bd6 gxf6 Bf5',
      errados: {'Nf6': 'Bf5', 'Bd6': 'Be7'},
      comDica: {'exf6'},
    );
    await gravarTreino(
      RepositorioDeTreinos(banco, agora: () => _ha(1, 21, 10)),
      id,
      arvore,
      'exf6 Bd6 gxf6 Bf5',
      errados: {'Bd6': 'Be7'},
      comeco: linhaAte(arvore, 'Nxf6+'),
    );
    await RepositorioDeRepertorios(banco)
        .criar(nome: 'Vazio', descricao: '', cor: CorDoRepertorio.brancas);
  });
  await abrirAppDeTeste(tester, banco: banco, base: base);
  await esperar(tester);
  return (banco, id);
}

bool _itemLigado(WidgetTester tester, String nome) =>
    tester.widget<PopupMenuItem<Object?>>(chave(nome)).enabled;

/// Fecha o menu aberto.
Future<void> _fecharMenu(WidgetTester tester) async {
  await tester.tapAt(const Offset(10, 700));
  await tester.pumpAndSettle();
}

/// Os 4 contadores do fim.
List<String> _contadores(WidgetTester tester) => [
  for (final c in ['certo', 'errado', 'dica', 'resposta'])
    texto(tester, 'fim-$c'),
];

void main() {
  setUp(resultadoSemEspera);
  late FlutterExceptionHandler? tratador;
  setUp(() => tratador = FlutterError.onError);
  tearDown(() => FlutterError.onError = tratador);

  testWidgets('treinar, sair no meio e voltar: o cartão e o "⋮" contam o '
      'treino; "Continuar" não cria outro, e "Repetir" muda só os certos', (
    tester,
  ) async {
    final (banco, id) = await abrirEstudo(tester);
    await tocar(tester, 'estudo-menu');
    expect(_itemLigado(tester, 'estudo-treinos'), isFalse);
    await _fecharMenu(tester);
    await tocar(tester, 'treinar');
    await tocar(tester, 'treinar-tudo');
    await tester.pump(const Duration(milliseconds: 600));
    await jogar(tester, 'e7e5');
    await jogar(tester, 'c7c6');
    await tester.pump(const Duration(milliseconds: 600));
    await tocar(tester, 'treino-fechar');
    await tocar(tester, 'fim-continuar');
    await tester.pump(const Duration(milliseconds: 600));
    await jogar(tester, 'd7d5');
    await tocar(tester, 'treino-fechar');
    expect(texto(tester, 'fim-resumo'), 'Parou em 2 de 8 lances seus');
    expect(chave('fim-nao-guardado'), findsNothing);
    await tocar(tester, 'fim-concluir');
    await tocar(tester, 'estudo-menu');
    expect(_itemLigado(tester, 'estudo-treinos'), isTrue);
    await _fecharMenu(tester);
    await tester.tap(find.byType(BackButton));
    await esperar(tester);
    expect(texto(tester, 'cartao-treinos-$id'), '1 treino · último hoje');
    expect(texto(tester, 'cartao-certos-$id'), '1 certo · 1 a rever');

    // Pelo estudo: a lista, o treino e a repetição.
    await tester.tap(find.text('Caro-Kann'));
    await esperar(tester);
    await tocar(tester, 'estudo-menu');
    await tocar(tester, 'estudo-treinos');
    expect(texto(tester, 'depois-do-nome'), ' · 1 treino');
    await tester.tap(find.text('Repertório inteiro'));
    await esperar(tester);
    expect(texto(tester, 'fim-titulo'), 'Treino interrompido');
    expect(texto(tester, 'fim-resumo'), 'Parou em 2 de 8 lances seus');
    expect(chave('fim-continuar'), findsNothing);
    await tocar(tester, 'fim-repetir');
    await tester.pump(const Duration(milliseconds: 600));
    await jogar(tester, 'c7c6');
    await tester.pump(const Duration(milliseconds: 600));
    await esperar(tester);
    expect(texto(tester, 'fim-titulo'), 'Perfeito!');
    expect(chave('fim-grafico'), findsNothing, reason: 'só há 1 treino');
    await tocar(tester, 'fim-concluir');
    expect(find.byType(TelaDoTreinoAntigo), findsOneWidget);
    expect(_contadores(tester), ['1', '1', '0', '0']);
    await tocar(tester, 'treino-antigo-voltar');
    expect(texto(tester, 'depois-do-nome'), ' · 1 treino');
    await tocar(tester, 'treinos-voltar');
    await tester.tap(find.byType(BackButton));
    await esperar(tester);
    expect(texto(tester, 'cartao-treinos-$id'), '1 treino · último hoje');
    expect(texto(tester, 'cartao-certos-$id'), '2 certos · 0 a rever');
    await fecharApp(tester, banco);
  });

  testWidgets('cartão → lista → treino antigo → lances para rever → estudo e '
      'de volta, com dois toques em cada um; repetir não muda os números', (
    tester,
  ) async {
    final (banco, id) = await _abrirComDoisTreinos(tester);
    expect(texto(tester, 'cartao-treinos-$id'), '2 treinos · último ontem');
    expect(texto(tester, 'cartao-certos-$id'), '6 certos · 2 a rever');
    // Sem lances, nada do treino no outro cartão; o item dele fica apagado.
    expect(chave('cartao-treinos-${id + 1}'), findsNothing);
    await tocar(tester, 'menu-${id + 1}');
    expect(_itemLigado(tester, 'treinos-${id + 1}'), isFalse);
    await _fecharMenu(tester);

    await tocar(tester, 'menu-$id');
    await tester.tap(chave('treinos-$id'));
    await tester.tap(chave('treinos-$id'), warnIfMissed: false);
    await esperar(tester);
    expect(find.byType(TelaDeTreinosAnteriores), findsOneWidget);
    expect(texto(tester, 'depois-do-nome'), ' · 2 treinos');
    List<String> linha(int treino) => [
      for (final t in tester.widgetList<Text>(
        find.descendant(
          of: chave('treino-antigo-$treino'),
          matching: find.byType(Text),
        ),
      ))
        t.data!,
    ];
    expect(linha(2), [
      '75%',
      'Ontem, 21:10',
      'Desde 5. Nxf6+',
      '4 lances',
      '1 a rever',
    ]);
    expect(linha(1).first, '62%');
    expect(linha(1).skip(2), ['Repertório inteiro', '8 lances', '3 a rever']);
    expect(
      tester.getTopLeft(chave('treino-antigo-2')).dy,
      lessThan(tester.getTopLeft(chave('treino-antigo-1')).dy),
    );

    await tester.tap(chave('treino-antigo-1'));
    await tester.tap(chave('treino-antigo-1'), warnIfMissed: false);
    await esperar(tester);
    expect(find.byType(TelaDoTreinoAntigo), findsOneWidget);
    expect(texto(tester, 'fim-titulo'), 'Bom treino!');
    expect(_contadores(tester), ['5', '2', '1', '0']);
    expect(texto(tester, 'fim-data'), endsWith(', 22:40'));
    expect(chave('fim-dias'), findsNothing);
    expect(chave('fim-grafico'), findsNothing);
    expect(find.text('Repetir os 3'), findsOneWidget);

    await tocar(tester, 'fim-lista');
    expect(texto(tester, 'depois-do-nome'), endsWith(', 22:40'));
    expect(find.text('você jogou 4… Bf5'), findsOneWidget);
    expect(find.text('você jogou 6… Be7'), findsOneWidget);
    final nf6 = await idDe(tester, banco, 'Nf6');
    await tocar(tester, 'rever-$nf6');
    await tocar(tester, 'posicao-estudo');
    expect(chave('ficha-6'), findsOneWidget);
    expect(chave('ficha-7'), findsNothing);
    await tocar(tester, 'estudo-menu');
    expect(chave('estudo-treinos'), findsNothing);
    await _fecharMenu(tester);
    // Apagado no estudo, o Nf6 leva o resto: sobra a lista vazia, que fecha.
    await tocar(tester, 'apagar-$nf6');
    await tocar(tester, 'confirmar-apagar');
    await tester.tap(find.byType(BackButton).last);
    await esperar(tester);
    expect(find.byType(TelaDoTreinoAntigo), findsOneWidget);
    expect(chave('fim-repetir'), findsNothing);
    expect(_contadores(tester), ['5', '2', '1', '0']);
    // Dois toques em "Concluir" fecham só o treino antigo.
    await tester.tap(chave('fim-concluir'));
    await tester.tap(chave('fim-concluir'), warnIfMissed: false);
    await esperar(tester);
    expect(find.byType(TelaDeTreinosAnteriores), findsOneWidget);
    await tester.tap(chave('treinos-voltar'));
    await tester.tap(chave('treinos-voltar'), warnIfMissed: false);
    await esperar(tester);
    expect(texto(tester, 'cartao-treinos-$id'), '2 treinos · último ontem');
    expect(texto(tester, 'cartao-certos-$id'), '3 certos · 0 a rever');
    await fecharApp(tester, banco);
  });

  testWidgets('o fim com os dias e o gráfico; a barra abre o treino antigo por '
      'cima, e sair da repetição dele sem resposta volta a ele', (
    tester,
  ) async {
    final (banco, id) = await _abrirComDoisTreinos(tester);
    await tester.tap(find.text('Caro-Kann'));
    await esperar(tester);
    await tocar(tester, 'treinar');
    await tocar(tester, 'treinar-tudo');
    await tester.pump(const Duration(milliseconds: 600));
    await jogar(tester, 'c7c6');
    await tocar(tester, 'treino-fechar');
    expect(texto(tester, 'fim-dias'), '3 dias seguidos');
    expect(chave('barra-3'), findsOneWidget);
    await tocar(tester, 'barra-3');
    expect(find.byType(TelaDoTreinoAntigo), findsNothing);
    await tester.tap(chave('barra-1'));
    await tester.tap(chave('barra-1'), warnIfMissed: false);
    await esperar(tester);
    expect(texto(tester, 'fim-porcentagem'), '62%');
    await tocar(tester, 'fim-repetir');
    await tester.pump(const Duration(milliseconds: 600));
    await tocar(tester, 'treino-fechar');
    expect(find.byType(TelaDoTreinoAntigo), findsOneWidget);
    expect(texto(tester, 'fim-porcentagem'), '62%');
    await tester.binding.handlePopRoute();
    await esperar(tester);
    expect(texto(tester, 'fim-resumo'), 'Parou em 1 de 8 lances seus');
    await tocar(tester, 'fim-concluir');
    await tester.tap(find.byType(BackButton));
    await esperar(tester);
    expect(texto(tester, 'cartao-treinos-$id'), '3 treinos · último hoje');
    await fecharApp(tester, banco);
  });

  testWidgets('treino antigo → ramo mais fraco: sair sem resposta volta a ele; '
      'com respostas, é um treino do ramo na lista, e o fim antigo dele não o '
      'oferece', (tester) async {
    final (banco, id) = await _abrirComDoisTreinos(
      tester,
      base: aberturasDoCaroKann,
    );
    await tocar(tester, 'menu-$id');
    await tocar(tester, 'treinos-$id');
    await tocar(tester, 'treino-antigo-1');
    expect(find.text('Tartakower Variation · 2 para rever'), findsOneWidget);
    expect(chave('fim-continuar'), findsNothing);
    await tester.tap(chave('fim-ramo'));
    await tester.tap(chave('fim-ramo'), warnIfMissed: false);
    await esperar(tester);
    expect(texto(tester, 'treino-faltam'), 'faltam 2 lances');
    await tocar(tester, 'treino-fechar');
    expect(find.byType(TelaDoTreinoAntigo), findsOneWidget);
    expect(texto(tester, 'fim-porcentagem'), '62%');

    await tocar(tester, 'fim-ramo');
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 600));
    }
    for (final uci in ['e7f6', 'f8d6']) {
      await tocar(tester, 'treino-dica');
      await jogar(tester, uci);
      await tester.pump(const Duration(milliseconds: 600));
    }
    await esperar(tester);
    expect(texto(tester, 'fim-dica'), '2');
    expect(chave('fim-ramo'), findsNothing);
    await tocar(tester, 'fim-concluir');
    await tocar(tester, 'treino-antigo-voltar');
    expect(find.text('Ramo: Tartakower Variation'), findsOneWidget);
    await tocar(tester, 'treino-antigo-3');
    expect(find.text('Repetir os 2'), findsOneWidget);
    expect(chave('fim-ramo'), findsNothing);
    await fecharApp(tester, banco);
  });

  testWidgets('com falha no banco: o cartão perde só as linhas do treino, as '
      'telas dizem que não abriram, e a gravação avisa no fim', (tester) async {
    final (banco, id) = await _abrirComDoisTreinos(tester);
    final acoes = <AcaoDoApp>[];
    FlutterError.onError = (d) => acoes.add((d as DetalhesDoErroDoApp).acao);
    Future<void> sql(String comando) =>
        tester.runAsync(() => banco.customStatement(comando));

    await tocar(tester, 'menu-$id');
    await sql('ALTER TABLE treinos RENAME TO fora');
    await tocar(tester, 'treinos-$id');
    expect(find.text('Não foi possível abrir os treinos.'), findsOneWidget);
    expect(acoes, [AcaoDoApp.abrirTreinos]);
    await tocar(tester, 'treinos-voltar');
    expect(acoes, hasLength(2));
    expect(find.text('Caro-Kann'), findsOneWidget);
    expect(find.textContaining('posições'), findsOneWidget);
    expect(chave('cartao-treinos-$id'), findsNothing);
    await tocar(tester, 'menu-$id');
    expect(_itemLigado(tester, 'treinos-$id'), isFalse);
    await _fecharMenu(tester);

    await sql('ALTER TABLE fora RENAME TO treinos');
    await sql(
      'CREATE TRIGGER falha BEFORE INSERT ON respostas '
      "BEGIN SELECT RAISE(ABORT, 'disco cheio'); END",
    );
    acoes.clear();
    await tester.tap(find.text('Caro-Kann'));
    await esperar(tester);
    await tocar(tester, 'treinar');
    await tocar(tester, 'treinar-tudo');
    await tester.pump(const Duration(milliseconds: 600));
    await jogar(tester, 'c7c6');
    await tocar(tester, 'treino-fechar');
    expect(
      texto(tester, 'fim-nao-guardado'),
      'Não foi possível guardar este treino.',
    );
    expect(acoes.toSet(), {AcaoDoApp.gravarTreino});
    expect(chave('barra-2'), findsOneWidget, reason: 'o gráfico não depende');
    await tocar(tester, 'fim-concluir');
    await tester.tap(find.byType(BackButton));
    await esperar(tester);
    expect(texto(tester, 'cartao-treinos-$id'), '2 treinos · último ontem');
    await fecharApp(tester, banco);
  });

  testWidgets(
    'a data de outro ano, com a fonte a 1,3, quebra a linha em vez de '
    'estourar',
    (tester) async {
      await carregarRoboto(tester);
      final dia = DateTime(2026, 12, 31);
      const depois = ' · quinta-feira, 31 de dezembro de 2026, 22:40';
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(fontFamily: robotoDosTestes),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 360,
                child: MediaQuery.withClampedTextScaling(
                  minScaleFactor: 1.3,
                  maxScaleFactor: 1.3,
                  child: LinhaDoRepertorio(
                    repertorio: Repertorio(
                      id: 1,
                      nome: 'Caro-Kann com todas as variantes do Avanço',
                      descricao: '',
                      cor: CorDoRepertorio.pretas,
                      criadoEm: dia,
                      atualizadoEm: dia,
                    ),
                    depois: depois,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final linha = tester.getRect(find.byType(LinhaDoRepertorio));
      final data = tester.getRect(chave('depois-do-nome'));
      expect(data.right, lessThanOrEqualTo(linha.right - 16));
      expect(data.height, greaterThan(30), reason: 'duas linhas');
    },
  );

  testWidgets('360 × 640 dp com a fonte a 1,3: cartão, lista e treino antigo '
      'sem estouro, com os botões na tela', (tester) async {
    await carregarRoboto(tester);
    final (banco, id) = await _abrirComDoisTreinos(tester);
    const tela = Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = tela;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // Um estouro falharia o teste sozinho. O nome comprido corta, e a
    // contagem fica.
    await tester.runAsync(
      () => RepositorioDeRepertorios(banco).editar(
        id,
        nome: 'Caro-Kann com todas as variantes do Avanço e da Clássica',
        descricao: 'Tartakower e Clássica',
      ),
    );
    await esperar(tester);
    // A faixa da revisão fica acima do cartão (T07).
    await tester.scrollUntilVisible(
      chave('cartao-certos-$id'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(chave('menu-$id'));
    await tester.pumpAndSettle();
    await tocar(tester, 'menu-$id');
    await tocar(tester, 'treinos-$id');
    expect(tester.getRect(chave('depois-do-nome')).right, lessThan(360));
    await tocar(tester, 'treino-antigo-1');
    for (final c in ['fim-concluir', 'fim-repetir']) {
      expect(
        (Offset.zero & tela).contains(tester.getRect(chave(c)).bottomRight),
        isTrue,
        reason: c,
      );
    }
    await tester.scrollUntilVisible(
      chave('fim-lista'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tocar(tester, 'fim-lista');
    expect(tester.getRect(chave('depois-do-nome')).right, lessThan(360));
    await fecharApp(tester, banco);
  });
}
