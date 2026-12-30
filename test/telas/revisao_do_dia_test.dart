// A Revisão do dia em Meus treinos (T07), com o banco em memória e o relógio do
// teste: a faixa, o cartão, "Treinar", "Próximo" e a releitura dos cartões. O
// fim com os treinos em memória: revisao_no_fim_test.dart.
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/conferencias.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/gravacao_da_montagem.dart';
import 'package:icheckmate/dados/importacao_de_repertorio.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/velocidade_do_treino.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/meus_treinos.dart';
import 'package:icheckmate/telas/treino.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/arvore_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/partidas_no_app.dart';
import '../apoio/ritmo_do_resultado.dart';
import '../apoio/roboto.dart';
import '../apoio/treino_no_app.dart';
import '../apoio/treinos_de_teste.dart';

/// Conta as leituras dos cartões, que o "Próximo" também usa.
class _Treinos extends RepositorioDeTreinos {
  _Treinos(super.banco, {super.agora});
  int leituras = 0;

  @override
  Future<Map<int, ResumoDosTreinos>> lerResumos() {
    leituras++;
    return super.lerResumos();
  }
}

class _Mesa {
  _Mesa(this.tester);

  final WidgetTester tester;
  final banco = BancoDoApp(NativeDatabase.memory());
  DateTime agora = DateTime(2026, 12, 25, 21);
  late final treinos = _Treinos(banco, agora: () => agora);
  late final repertorios = RepositorioDeRepertorios(banco);
  late final arvores = RepositorioDaArvore(banco);

  /// Um repertório das pretas; com [sans], treinado agora.
  Future<int> criar(String nome, String linha, {String? sans}) async =>
      (await tester.runAsync(() async {
        final id = await repertorios.criar(
          nome: nome,
          descricao: '',
          cor: CorDoRepertorio.pretas,
        );
        await gravarLinha(arvores, id, linha);
        final arvore = await arvores.observarArvore(id).first;
        if (sans != null) await gravarTreino(treinos, id, arvore, sans);
        return id;
      }))!;

  Future<void> abrir({double fonte = 1}) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(fonte)),
          child: child!,
        ),
        home: TelaMeusTreinos(
          repertorios: repertorios,
          arvores: arvores,
          treinos: treinos,
          importacao: ImportacaoDeRepertorio(banco),
          gravacaoDaMontagem: GravacaoDaMontagem(banco),
          escolherArquivo: () async => null,
          salvarArquivo: (_, _) async => false,
          abrirPagina: (_) async {},
          preferencias: Preferencias.emMemoria()
            ..velocidade = VelocidadeDoTreino.duasVezes,
          motor: MotorFalso(),
          conferencias: Conferencias.emMemoria(),
          partidas: MinhasPartidas.emMemoria(
            preferencias: Preferencias.emMemoria(),
          ),
          analise: analiseVazia(),
          carregarAberturas: () async => baseDeTeste,
          carregarBaseDeLances: () async => baseDeLancesDeTeste,
          aoEscolherAnalise: () {},
        ),
      ),
    );
    await esperar(tester);
  }

  /// Joga cada lance e espera o app responder.
  Future<void> jogarTodos(List<String> ucis) async {
    await tester.pump(const Duration(milliseconds: 600));
    for (final uci in ucis) {
      await jogar(tester, uci);
      await tester.pump(const Duration(milliseconds: 600));
    }
    await esperar(tester);
  }

  Future<void> renomear(String de, String para) => tester.runAsync(
    () => banco.customStatement('ALTER TABLE $de RENAME TO $para'),
  );
}

Finder _naFaixa(String texto) =>
    find.descendant(of: chave('revisao-faixa'), matching: find.text(texto));

void main() {
  setUp(resultadoSemEspera);
  late FlutterExceptionHandler? tratador;
  final acoes = <AcaoDoApp>[];
  setUp(() {
    tratador = FlutterError.onError;
    acoes.clear();
  });
  tearDown(() => FlutterError.onError = tratador);
  void capturarErros() =>
      FlutterError.onError = (d) => acoes.add((d as DetalhesDoErroDoApp).acao);

  testWidgets('"Treinar" abre o repertório com mais lances; "Próximo" troca de '
      'repertório, e os cartões só são relidos no fim do último, uma '
      'vez', (tester) async {
    telaDeCelular(tester);
    final m = _Mesa(tester);
    final india = await m.criar('Índia', 'd4 Nf6', sans: 'Nf6');
    final caro = await m.criar('Caro', 'e4 c6 d4 d5', sans: 'c6 d5');
    final novo = await m.criar('Alekhine', 'e4 Nf6');
    m.agora = DateTime(2026, 12, 26, 9);
    await m.abrir();
    expect(_naFaixa('Revisão do dia'), findsOneWidget);
    expect(_naFaixa('3 lances em 2 repertórios'), findsOneWidget);
    expect(texto(tester, 'cartao-revisao-$caro'), '2 na revisão do dia');
    expect(texto(tester, 'cartao-revisao-$india'), '1 na revisão do dia');
    expect(chave('cartao-revisao-$novo'), findsNothing);
    expect(m.treinos.leituras, 1);

    // Dois toques no "?" abrem uma explicação só.
    await tester.tap(chave('revisao-ajuda'));
    await tester.tap(chave('revisao-ajuda'), warnIfMissed: false);
    await esperar(tester);
    expect(find.text('120'), findsOneWidget);
    await tester.ensureVisible(chave('revisao-entendi'));
    await tocar(tester, 'revisao-entendi');
    expect(chave('revisao-entendi'), findsNothing);

    await tester.tap(chave('revisao-treinar'));
    await tester.tap(chave('revisao-treinar'), warnIfMissed: false);
    await esperar(tester);
    expect(find.byType(TelaDoTreino, skipOffstage: false), findsOneWidget);
    expect(find.text('Caro'), findsOneWidget);
    expect(texto(tester, 'treino-faltam'), 'faltam 2 lances');
    await m.jogarTodos(['c7c6', 'd7d5']);
    expect(texto(tester, 'fim-titulo'), 'Perfeito!');
    expect(
      find.descendant(
        of: chave('fim-voltas'),
        matching: find.text('em 3 dias'),
      ),
      findsOneWidget,
    );
    expect(find.text('Próximo: Índia'), findsOneWidget);
    expect(find.text('Mais 1 lance na revisão do dia'), findsOneWidget);
    expect(m.treinos.leituras, 2, reason: 'a do "Próximo"');

    await tester.tap(chave('fim-proximo'));
    await tester.tap(chave('fim-proximo'), warnIfMissed: false);
    await esperar(tester);
    expect(find.byType(TelaDoTreino, skipOffstage: false), findsOneWidget);
    expect(find.text('Índia'), findsOneWidget);
    expect(texto(tester, 'treino-faltam'), 'falta 1 lance');
    expect(m.treinos.leituras, 2, reason: 'a troca não é a volta');

    await m.jogarTodos(['g8f6']);
    expect(chave('fim-voltas'), findsOneWidget);
    expect(chave('fim-proximo'), findsNothing);
    expect(m.treinos.leituras, 3);
    await tocar(tester, 'fim-concluir');
    expect(find.byType(TelaDoTreino, skipOffstage: false), findsNothing);
    expect(m.treinos.leituras, 4);
    expect(_naFaixa('Revisão em dia'), findsOneWidget);
    expect(_naFaixa('3 lances voltam em 3 dias'), findsOneWidget);
    expect(chave('revisao-treinar'), findsNothing);
    expect(texto(tester, 'cartao-revisao-$caro'), '2 voltam em 3 dias');
    expect(texto(tester, 'cartao-revisao-$india'), '1 volta em 3 dias');

    // Meus treinos ficou livre: o cartão abre.
    await tester.tap(find.text('Caro'));
    await esperar(tester);
    expect(chave('estudo-tabuleiro'), findsOneWidget);
    await fecharApp(tester, m.banco);
  });

  testWidgets('voltar ao app no outro dia muda a faixa e o cartão, sem ler o '
      'banco; o filtro e a pesquisa escondem a faixa; na lixeira, o repertório '
      'sai da soma, e o DESFAZER o devolve', (tester) async {
    telaDeCelular(tester);
    final m = _Mesa(tester);
    await m.criar('Índia', 'd4 Nf6', sans: 'Nf6');
    final caro = await m.criar('Caro', 'e4 c6 d4 d5', sans: 'c6 d5');
    await m.abrir();
    expect(_naFaixa('3 lances voltam amanhã'), findsOneWidget);
    expect(texto(tester, 'cartao-revisao-$caro'), '2 voltam amanhã');
    m.agora = DateTime(2026, 12, 26, 8);
    for (final estado in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(estado);
    }
    await tester.pump();
    expect(_naFaixa('3 lances em 2 repertórios'), findsOneWidget);
    expect(texto(tester, 'cartao-revisao-$caro'), '2 na revisão do dia');
    expect(m.treinos.leituras, 1);

    await tocar(tester, 'filtro-pretas');
    expect(chave('revisao-faixa'), findsNothing);
    await tocar(tester, 'filtro-todos');
    await tester.enterText(find.byType(EditableText), 'caro');
    await esperar(tester);
    expect(chave('revisao-faixa'), findsNothing);
    await tester.enterText(find.byType(EditableText), '');
    await esperar(tester);
    expect(chave('revisao-faixa'), findsOneWidget);

    await tocar(tester, 'menu-$caro');
    await tester.tap(find.text('Mover para a lixeira'));
    await esperar(tester);
    expect(_naFaixa('1 lance em 1 repertório'), findsOneWidget);
    await tester.tap(find.text('DESFAZER'));
    await esperar(tester);
    expect(_naFaixa('3 lances em 2 repertórios'), findsOneWidget);
    expect(m.treinos.leituras, 1);
    await fecharApp(tester, m.banco);
  });

  testWidgets('sem nenhum treino, ou com a leitura que falha, não há '
      'faixa', (tester) async {
    final m = _Mesa(tester);
    await m.criar('Caro', 'e4 c6');
    await m.abrir();
    expect(find.text('Ainda não treinado'), findsOneWidget);
    expect(chave('revisao-faixa'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    capturarErros();
    await m.renomear('respostas', 'fora');
    await m.abrir();
    expect(find.text('Caro'), findsOneWidget);
    expect(chave('revisao-faixa'), findsNothing);
    expect(acoes, [AcaoDoApp.abrirTreinos]);
    FlutterError.onError = tratador;
    await fecharApp(tester, m.banco);
  });

  testWidgets('no toque da faixa: a leitura que falha avisa e nada abre; sem '
      'lance a pedir, nada abre e os cartões são relidos', (tester) async {
    telaDeCelular(tester);
    final m = _Mesa(tester);
    final caro = await m.criar('Caro', 'e4 c6', sans: 'c6');
    m.agora = DateTime(2026, 12, 26, 9);
    await m.abrir();
    capturarErros();
    // Só a árvore falha: a releitura dos cartões funciona.
    await m.renomear('posicoes', 'fora');
    await tocar(tester, 'revisao-treinar');
    expect(find.text('Não foi possível abrir os treinos.'), findsOneWidget);
    expect(find.byType(TelaDoTreino, skipOffstage: false), findsNothing);
    expect(acoes, contains(AcaoDoApp.abrirTreinos));
    await m.renomear('fora', 'posicoes');
    FlutterError.onError = tratador;
    await tester.pumpWidget(const SizedBox.shrink());
    await m.abrir();
    expect(texto(tester, 'cartao-revisao-$caro'), '1 na revisão do dia');

    // As respostas somem por fora: a faixa ainda não sabe.
    final antes = m.treinos.leituras;
    await tester.runAsync(
      () => m.banco.customStatement('DELETE FROM respostas'),
    );
    await tocar(tester, 'revisao-treinar');
    expect(find.byType(TelaDoTreino, skipOffstage: false), findsNothing);
    expect(m.treinos.leituras, antes + 1);
    expect(chave('revisao-faixa'), findsNothing);
    await fecharApp(tester, m.banco);
  });

  testWidgets('360 × 640 dp com a fonte a 1,3: a faixa, nos dois estados, e '
      '"Como funciona" sem estouro', (tester) async {
    await carregarRoboto(tester);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.reset);
    final m = _Mesa(tester);
    await m.criar('Caro', 'e4 c6 d4 d5', sans: 'c6 d5');
    await m.criar('Índia', 'd4 Nf6', sans: 'Nf6');
    await m.abrir(fonte: 1.3);
    expect(_naFaixa('3 lances voltam amanhã'), findsOneWidget);
    m.agora = DateTime(2026, 12, 26, 9);
    await tester.pumpWidget(const SizedBox.shrink());
    await m.abrir(fonte: 1.3);
    expect(_naFaixa('3 lances em 2 repertórios'), findsOneWidget);
    await tocar(tester, 'revisao-ajuda');
    await tester.ensureVisible(chave('revisao-entendi'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(chave('revisao-entendi')).bottom,
      lessThanOrEqualTo(640),
    );
    await tocar(tester, 'revisao-entendi');
    await fecharApp(tester, m.banco);
  });
}
