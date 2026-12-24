// O que a tela do treino faz com os treinos guardados (T06, T17), com um
// gravador em memória: quem grava cada resposta, a falha, os dias seguidos e o
// gráfico. Com o banco de verdade: treinos_anteriores_test.dart.
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino_antigo.dart';
import 'package:icheckmate/dominio/treino_feito.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/caro_kann_do_treino.dart';
import '../apoio/roboto.dart';
import '../apoio/tela_do_treino_de_teste.dart';
import '../apoio/treinos_falsos.dart';

TreinoGuardado _treino(int id, int certos, int errados) => TreinoGuardado(
  id: id,
  tipo: TipoDeTreino.repertorioInteiro,
  comeco: const [],
  desde: null,
  primeiraRespostaEm: DateTime(2026, 12, 20),
  numeros: NumerosDoFim(
    certos: certos,
    errados: errados,
    comDica: 0,
    viuAResposta: 0,
    total: certos + errados,
    linhas: 2,
  ),
);

/// Os ids e os lances gravados por [g].
List<String> _gravadas(GravadorFalso g) => [
  for (final r in g.gravadas) '${r.lance.san} ${r.resultado.name}',
];

void main() {
  final arvore = caroKannDoTreino();
  late FlutterExceptionHandler? tratador;
  setUp(() => tratador = FlutterError.onError);
  tearDown(() => FlutterError.onError = tratador);

  testWidgets('cada resposta vai na hora; "Continuar" segue no mesmo treino; '
      '"Repetir" abre outro, que é repetição; o fim relê o histórico sempre '
      'que abre', (tester) async {
    final t = TreinoDeTeste(tester, arvore);
    await t.abrir();
    await t.passar(200);
    // Pergunta aberta com erro não é resposta.
    await t.jogar('e7e5');
    expect(t.treinos.gravadores, isEmpty);
    await t.jogar('c7c6');
    expect(_gravadas(t.treinos.gravadores.single), ['c6 errado']);
    await t.passar(600);
    await t.tocarEEsperar('treino-fechar');
    expect(t.treinos.leituras, 1);
    await t.tocar('fim-continuar');
    await t.jogarTodos(['d7d5']);
    final primeiro = t.treinos.gravadores.single;
    expect(primeiro.tipo, TipoDeTreino.repertorioInteiro);
    expect(_gravadas(primeiro), ['c6 errado', 'd5 certo']);
    await t.tocarEEsperar('treino-fechar');
    expect(t.treinos.leituras, 2);

    // Repetição sem resposta: volta ao fim anterior, que é relido.
    await t.tocar('fim-repetir');
    await t.passar(600);
    await t.tocarEEsperar('treino-fechar');
    expect(t.texto('fim-resumo'), 'Parou em 2 de 8 lances seus');
    expect(t.treinos.leituras, 3);
    expect(t.treinos.gravadores, hasLength(1));

    await t.tocar('fim-repetir');
    await t.passar(600);
    await t.jogarTodos(['c7c6']);
    await t.passar(600);
    expect(t.texto('fim-titulo'), 'Perfeito!');
    expect(t.treinos.gravadores, hasLength(2));
    final repeticao = t.treinos.gravadores.last;
    expect(repeticao.tipo, TipoDeTreino.repeticao);
    expect(repeticao.rodada.comeco.naInicial, isTrue);
    expect(_gravadas(repeticao), ['c6 certo']);
    expect(_gravadas(primeiro), hasLength(2));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('gravação que falha: o treino segue, o erro é relatado e o fim '
      'avisa; quando volta a gravar, o aviso sai e a data aparece', (
    tester,
  ) async {
    final acoes = <AcaoDoApp>[];
    FlutterError.onError = (d) => acoes.add((d as DetalhesDoErroDoApp).acao);
    final t = TreinoDeTeste(tester, arvore);
    t.treinos.erroAoGravar = StateError('disco cheio');
    await t.abrir();
    await t.passar(200);
    await t.jogar('e7e5');
    await t.jogarTodos(['c7c6', 'd7d5']);
    expect(t.placar, 'Linha 1 de 2 | 1 | 1 | faltam 6 lances');
    await t.tocarEEsperar('treino-fechar');
    // As 2 respostas e a última tentativa, ao abrir o fim.
    expect(acoes, [for (var i = 0; i < 3; i++) AcaoDoApp.gravarTreino]);
    expect(
      t.texto('fim-nao-guardado'),
      'Não foi possível guardar este treino.',
    );
    expect(t.treinos.leituras, 1, reason: 'o fim não depende da gravação');
    await t.tocarEEsperar('fim-lista');
    expect(chave('depois-do-nome'), findsNothing);
    await t.tocarEEsperar('rever-voltar');

    t.treinos.erroAoGravar = null;
    await t.tocar('fim-continuar');
    await t.jogarTodos(['d5e4']);
    expect(_gravadas(t.treinos.gravadores.single), [
      'c6 errado',
      'd5 certo',
      'dxe4 certo',
    ]);
    await t.tocarEEsperar('treino-fechar');
    expect(chave('fim-nao-guardado'), findsNothing);
    expect(acoes, hasLength(3));
    await t.tocarEEsperar('fim-lista');
    expect(t.texto('depois-do-nome'), ' · hoje, 14:32');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('os dias e o gráfico: a coluna do treino da tela não faz nada, e '
      'as outras abrem o treino, um por vez; com falha ao ler, ficam de '
      'fora', (tester) async {
    final semantica = tester.ensureSemantics();
    final acoes = <AcaoDoApp>[];
    final t = TreinoDeTeste(tester, arvore);
    // O gravador falso dá o id 1 ao treino da tela.
    t.treinos.historico = (
      diasSeguidos: 5,
      treinos: [_treino(1, 1, 0), _treino(30, 48, 14), _treino(20, 1, 1)],
    );
    await t.abrir();
    await t.passar(200);
    await t.jogarTodos(['c7c6']);
    await t.tocarEEsperar('treino-fechar');
    expect(t.texto('fim-dias'), '5 dias seguidos');
    expect(
      tester.getSemantics(chave('barra-2')),
      matchesSemantics(
        label: 'Treino 2: 48 certos, 14 a rever',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(chave('barra-3')).label,
      'Treino 3: 1 certo, 0 a rever',
    );
    tester.semantics.performAction(
      find.semantics.byLabel(RegExp('Treino 1:')),
      SemanticsAction.tap,
    );
    await t.passar(100);
    expect(t.treinos.abertos.map((x) => x.id), [20]);
    final leituras = t.treinos.leituras;
    t.treinos.voltarDoAntigo();
    await t.passar(100);
    expect(t.treinos.leituras, leituras + 1, reason: 'pode haver um novo');
    await t.tocar('barra-3');
    expect(t.treinos.abertos, hasLength(1));
    // O canto da coluna, longe da barra, também vale; dois toques abrem um.
    final coluna = tester.getRect(chave('barra-2'));
    await tester.tapAt(coluna.topLeft + const Offset(2, 2));
    await tester.tapAt(coluna.topLeft + const Offset(2, 2));
    await t.passar(100);
    expect(t.treinos.abertos.map((x) => x.id), [20, 30]);
    t.treinos.voltarDoAntigo();
    await t.passar(100);

    FlutterError.onError = (d) => acoes.add((d as DetalhesDoErroDoApp).acao);
    t.treinos.erroAoLer = StateError('leitura');
    await t.tocar('fim-continuar');
    await t.tocarEEsperar('treino-fechar');
    expect(acoes, [AcaoDoApp.abrirTreinos]);
    expect(chave('fim-dias'), findsNothing);
    expect(chave('fim-grafico'), findsNothing);
    expect(t.texto('fim-resumo'), 'Parou em 1 de 8 lances seus');

    // 1 dia e 1 treino: nem etiqueta nem gráfico.
    t.treinos
      ..erroAoLer = null
      ..historico = (diasSeguidos: 1, treinos: [_treino(1, 1, 0)]);
    await t.tocar('fim-continuar');
    await t.tocarEEsperar('treino-fechar');
    expect(chave('fim-dias'), findsNothing);
    expect(chave('fim-grafico'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    semantica.dispose();
  });

  testWidgets('360 × 640 dp com a fonte a 1,3: o fim com tudo não estoura, e '
      'os botões ficam na tela', (tester) async {
    await carregarRoboto(tester);
    FlutterErrorDetails? estouro;
    FlutterError.onError = (d) {
      if (d is! DetalhesDoErroDoApp) estouro ??= d;
    };
    final t = TreinoDeTeste(tester, arvore);
    t.treinos
      ..erroAoGravar = StateError('disco cheio')
      ..historico = (
        diasSeguidos: 365,
        treinos: [for (var i = 120; i > 0; i--) _treino(i, i % 7, i % 3)],
      );
    const tela = Size(360, 640);
    await t.abrir(tamanho: tela, fonte: 1.3, familia: robotoDosTestes);
    await t.passar(200);
    await t.jogar('e7e5');
    await t.jogarTodos(['c7c6']);
    await t.tocarEEsperar('treino-fechar');
    for (final c in ['fim-concluir', 'fim-repetir']) {
      expect(
        (Offset.zero & tela).contains(tester.getRect(chave(c)).bottomRight),
        isTrue,
        reason: c,
      );
    }
    await tester.scrollUntilVisible(
      chave('barra-120'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(chave('barra-111'), findsOneWidget);
    expect(chave('barra-110'), findsNothing);
    expect(estouro, isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
