// O fim da Revisão do dia (T07), com os treinos em memória: o quadro "Quando
// estes lances voltam" e o "Próximo". Com o banco: revisao_do_dia_test.dart.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/datas_do_treino.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/revisao_do_dia.dart';
import 'package:icheckmate/dominio/situacao_dos_lances.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/caro_kann_do_treino.dart';
import '../apoio/roboto.dart';
import '../apoio/tela_do_treino_de_teste.dart';

const _falhou = 'Não foi possível abrir os treinos.';

void main() {
  final arvore = arvoreDasLinhas(['e4 c6 d4 d5 Nc3 dxe4']);
  late FlutterExceptionHandler? tratador;
  final acoes = <AcaoDoApp>[];
  setUp(() {
    tratador = FlutterError.onError;
    acoes.clear();
  });
  tearDown(() => FlutterError.onError = tratador);
  void capturarErros() =>
      FlutterError.onError = (d) => acoes.add((d as DetalhesDoErroDoApp).acao);

  final outro = Repertorio(
    id: 2,
    nome: 'Índia do Rei com um nome comprido demais para uma linha só',
    descricao: '',
    cor: CorDoRepertorio.pretas,
    criadoEm: DateTime(2026),
    atualizadoEm: DateTime(2026),
  );

  /// Com o prazo que cada lance teria depois do treino: [voltas] em dias; 0,
  /// sem degrau.
  TreinoDeTeste mesa(WidgetTester tester, Map<String, int> voltas) {
    final t = TreinoDeTeste(tester, arvore);
    final hoje = numeroDoDia(t.treinos.agora);
    t.treinos
      ..situacao = SituacaoDosLances({
        for (final l in arvore.lances)
          if (voltas[l.san] case final dias?)
            l.id: dias == 0
                ? const PrazoDoLance.semDegrau()
                : PrazoDoLance(6, hoje + dias),
      })
      ..proxima = (repertorio: outro, lances: 8);
    return t;
  }

  /// Os textos do quadro, depois do título.
  List<String> quadro(WidgetTester tester) => [
    for (final t in tester.widgetList<Text>(
      find.descendant(of: chave('fim-voltas'), matching: find.byType(Text)),
    ))
      t.data!,
  ].skip(1).toList();

  testWidgets('em pausa, o quadro só com os respondidos e sem "Próximo"; '
      'completo, os dois; na repetição, só o "Próximo"; "Repetir" e a lista '
      'não mudam', (tester) async {
    final t = mesa(tester, {'c6': 1, 'd5': 0, 'dxe4': 3});
    await t.abrir(tipo: TipoDeTreino.revisaoDoDia);
    await t.passar(200);
    await t.jogarTodos(['c7c6']);
    await t.tocarEEsperar('treino-fechar');
    expect(quadro(tester), ['1', 'amanhã']);
    expect(chave('fim-proximo'), findsNothing);

    await t.tocar('fim-continuar');
    await t.passar(600);
    await t.jogar('d7d6');
    await t.jogarTodos(['d7d5', 'd5e4']);
    await t.passar(500);
    expect(t.texto('fim-titulo'), 'Bom treino!');
    expect(quadro(tester), ['1', '1', '1', 'hoje', 'amanhã', 'em 3 dias']);
    expect(chave('fim-lista'), findsOneWidget);
    expect(
      tester.getTopLeft(chave('fim-voltas')).dy,
      lessThan(tester.getTopLeft(chave('fim-lista')).dy),
    );
    expect(
      tester.getTopLeft(chave('fim-lista')).dy,
      lessThan(tester.getTopLeft(chave('fim-proximo')).dy),
    );
    expect(find.text('Mais 8 lances na revisão do dia'), findsOneWidget);

    await t.tocar('fim-repetir');
    // O app joga o 1. e4, o 1… c6 e o 2. d4.
    for (var i = 0; i < 4; i++) {
      await t.passar(600);
    }
    await t.jogarTodos(['d7d5']);
    await t.passar(500);
    expect(t.texto('fim-titulo'), 'Perfeito!');
    expect(chave('fim-voltas'), findsNothing);
    expect(chave('fim-proximo'), findsOneWidget);
  });

  testWidgets('outro tipo de treino: nem lê', (tester) async {
    final t = mesa(tester, {'c6': 1});
    await t.abrir();
    await t.passar(200);
    await t.jogarTodos(['c7c6', 'd7d5', 'd5e4']);
    await t.passar(500);
    expect(t.texto('fim-titulo'), 'Perfeito!');
    expect(t.treinos.leiturasDaRevisao, 0);
    expect(chave('fim-voltas'), findsNothing);
    expect(chave('fim-proximo'), findsNothing);
  });

  testWidgets('a leitura que falha tira o quadro e o "Próximo"; sem gravar, '
      'sai só o quadro', (tester) async {
    capturarErros();
    final t = mesa(tester, {'c6': 1, 'd5': 1, 'dxe4': 1});
    t.treinos.erroNaRevisao = StateError('banco');
    await t.abrir(tipo: TipoDeTreino.revisaoDoDia);
    await t.passar(200);
    await t.jogarTodos(['c7c6', 'd7d5', 'd5e4']);
    await t.passar(500);
    expect(t.texto('fim-titulo'), 'Perfeito!');
    expect(chave('fim-voltas'), findsNothing);
    expect(chave('fim-proximo'), findsNothing);
    expect(acoes, [AcaoDoApp.abrirTreinos, AcaoDoApp.abrirTreinos]);
    await t.tocarEEsperar('fim-concluir');

    t.treinos
      ..erroNaRevisao = null
      ..erroAoGravar = StateError('disco cheio');
    await t.abrir(tipo: TipoDeTreino.revisaoDoDia);
    await t.passar(200);
    await t.jogarTodos(['c7c6', 'd7d5', 'd5e4']);
    await t.passar(500);
    expect(chave('fim-nao-guardado'), findsOneWidget);
    expect(chave('fim-voltas'), findsNothing);
    expect(chave('fim-proximo'), findsOneWidget);
    FlutterError.onError = tratador;
  });

  testWidgets('"Próximo" que falha avisa, e o fim continua utilizável; sem '
      'lance a pedir, a opção some, e ele também continua', (tester) async {
    capturarErros();
    final t = mesa(tester, {'c6': 0, 'd5': 1, 'dxe4': 1});
    await t.abrir(tipo: TipoDeTreino.revisaoDoDia);
    await t.passar(200);
    await t.jogar('c7c5');
    await t.jogarTodos(['c7c6', 'd7d5', 'd5e4']);
    await t.passar(500);

    var pedidos = 0;
    var resposta = Completer<bool>();
    t.treinos.abrirProxima = (r) {
      expect(r.id, 2);
      pedidos++;
      return resposta.future;
    };
    await t.tocar('fim-proximo');
    await t.tocar('fim-proximo');
    await t.tocar('fim-lista'); // durante a leitura, nada mais abre
    await t.passar(500);
    expect(pedidos, 1);
    expect(find.text('Lances para rever'), findsNothing);
    resposta.completeError(StateError('banco'));
    await t.passar(500);
    expect(find.text(_falhou), findsOneWidget);
    expect(acoes, [AcaoDoApp.abrirTreinos]);
    await t.tocarEEsperar('fim-lista');
    expect(find.text('Lances para rever'), findsOneWidget);
    await t.tocarEEsperar('rever-voltar');

    resposta = Completer<bool>()..complete(false);
    await t.tocar('fim-proximo');
    await t.passar(500);
    expect(pedidos, 2);
    expect(find.text(_falhou), findsNothing);
    expect(chave('fim-proximo'), findsNothing);
    expect(chave('fim-voltas'), findsOneWidget);
    await t.tocar('fim-repetir');
    await t.passar(600);
    expect(t.texto('treino-faltam'), 'falta 1 lance');
    FlutterError.onError = tratador;
  });

  testWidgets('360 × 640 dp com a fonte a 1,3: 5 colunas, a última "ou mais", '
      'e o nome comprido em 1 linha, sem estouro', (tester) async {
    await carregarRoboto(tester);
    final seis = arvoreDasLinhas([
      'e4 c6 d4 d5 Nc3 dxe4 Nxe4 Bf5 Ng3 Bg6 h4 h6',
    ]);
    final t = TreinoDeTeste(tester, seis);
    final hoje = numeroDoDia(t.treinos.agora);
    const dias = [0, 1, 3, 7, 14, 30];
    final pretas = [
      for (final san in ['c6', 'd5', 'dxe4', 'Bf5', 'Bg6', 'h6'])
        seis.lances.singleWhere((l) => l.san == san).id,
    ];
    t.treinos
      ..situacao = SituacaoDosLances({
        for (final (i, id) in pretas.indexed)
          id: PrazoDoLance(6, hoje + dias[i]),
      })
      ..proxima = (repertorio: outro, lances: 1);
    await t.abrir(
      tipo: TipoDeTreino.revisaoDoDia,
      tamanho: const Size(360, 640),
      fonte: 1.3,
      familia: 'Roboto',
    );
    await t.passar(200);
    await t.jogarTodos(['c7c6', 'd7d5', 'd5e4', 'c8f5', 'f5g6', 'h7h6']);
    await t.passar(500);
    expect(quadro(tester).take(5), ['1', '1', '1', '1', '2']);
    expect(quadro(tester).last, 'em 14 dias ou mais');
    await tester.drag(chave('fim-voltas'), const Offset(0, -300));
    await t.passar(500);
    final nome = tester.renderObject<RenderBox>(
      find.textContaining('Próximo: Índia'),
    );
    expect(nome.size.height, lessThan(30));
    expect(find.text('Mais 1 lance na revisão do dia'), findsOneWidget);
  });
}
