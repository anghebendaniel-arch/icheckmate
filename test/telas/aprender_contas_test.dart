// As contas da aba Aprender (R14): vão em fatias, um pedido novo descarta a que
// está no meio, e o mapa só é refeito quando a árvore ou a faixa muda. Num
// testWidgets porque a conta espera o fim de cada quadro.
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/aprender_contas.dart';

import '../apoio/arvore_de_teste.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/treino_no_app.dart' show esperar, gravarComATela;

void main() {
  late BancoDoApp banco;
  late RepositorioDaArvore arvores;
  late Preferencias preferencias;
  late ContasDeAprender contas;
  final tela = Object();
  final nomes = baseDeAberturasDeVerdade();

  Future<void> abrir(WidgetTester tester) async {
    final agora = DateTime(2026, 12, 30, 10);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() async {
      banco = BancoDoApp(NativeDatabase.memory());
      // O relógio parado: duas gravações no mesmo segundo.
      arvores = RepositorioDaArvore(banco, agora: () => agora);
      final repertorios = RepositorioDeRepertorios(banco, agora: () => agora);
      final id = await repertorios.criar(
        nome: 'Caro-Kann',
        descricao: '',
        cor: CorDoRepertorio.pretas,
      );
      await gravarLinha(arvores, id, 'e4 c6');
      preferencias = Preferencias.emMemoria()
        ..ratingDosAdversarios = FaixaDeRating.de1400a1599
        ..aprender(id, const ['e2e4', 'c7c6']);
      contas = ContasDeAprender(
        repertorios: repertorios,
        arvores: arvores,
        treinos: RepositorioDeTreinos(banco),
        preferencias: preferencias,
        carregarBaseDeLances: () async => baseDaCaroKann(),
        carregarAberturas: () async => nomes,
      );
    });
    contas
      ..mudarAVista(tela, aVista: true)
      ..comecar();
    await esperar(tester);
  }

  // A hora parada, a do [abrir].
  Future<void> gravar(WidgetTester tester, String linha) => gravarComATela(
    tester,
    banco,
    1,
    linha,
    agora: () => DateTime(2026, 12, 30, 10),
  );

  int semLance() => contas
      .abertura(1)!
      .andamento!
      .mapa
      .todas
      .fold(0, (soma, v) => soma + v.semLance);

  Future<void> fechar(WidgetTester tester) async {
    contas.parar();
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(banco.close);
  }

  testWidgets('dois lances guardados no mesmo segundo: a conta mostra os dois; '
      'sem mudança, o mapa é o mesmo', (tester) async {
    await abrir(tester);
    final antes = contas.abertura(1)!.andamento!.mapa;
    final faltavam = semLance();
    unawaited(contas.atualizar());
    await esperar(tester);
    expect(contas.abertura(1)!.andamento!.mapa, same(antes));

    for (final linha in ['e4 c6 d4 d5', 'e4 c6 Nf3 d5']) {
      await gravar(tester, linha);
      unawaited(contas.atualizar());
      await esperar(tester);
    }
    expect(semLance(), faltavam - 2);
    await fechar(tester);
  });

  testWidgets('a faixa muda no meio da conta: vale só a nova', (tester) async {
    await abrir(tester);
    final faixas = <FaixaDeRating>{};
    contas.addListener(() {
      if (contas.abertura(1)?.andamento case final a?) {
        faixas.add(a.mapa.montagem.consulta.faixa);
      }
    });
    preferencias.ratingDosAdversarios = FaixaDeRating.de1600a1799;
    await tester.pump();
    preferencias.ratingDosAdversarios = FaixaDeRating.de1800a1999;
    // Sem a conta nova, a de outra faixa não fica na tela.
    expect(contas.abertura(1)!.andamento, isNull);
    await esperar(tester);
    expect(faixas, {FaixaDeRating.de1800a1999});
    await fechar(tester);
  });

  const dezLances = [
    'e4 c6 d4 d5',
    'e4 c6 Nf3 d5',
    'e4 c6 Nc3 d5',
    'e4 c6 d3 d5',
    'e4 c6 c4 d5',
    'e4 c6 d4 d5 e5 Bf5',
    'e4 c6 d4 d5 exd5 cxd5',
    'e4 c6 d4 d5 Nc3 dxe4',
    'e4 c6 d4 d5 Nd2 dxe4',
    'e4 c6 Nf3 d5 e5 Bg4',
  ];

  testWidgets('dez lances guardados com Aprender escondido: nenhuma conta; ao '
      'aparecer, uma só, com todos (TEC-10)', (tester) async {
    await abrir(tester);
    final mapas = <Object>[];
    contas.addListener(() {
      final mapa = contas.abertura(1)?.andamento?.mapa;
      if (mapa != null && !mapas.contains(mapa)) mapas.add(mapa);
    });
    final faltavam = semLance();
    contas.mudarAVista(tela, aVista: false);
    var avisos = 0;
    void contar() => avisos++;
    contas.addListener(contar);
    for (final linha in dezLances) {
      await gravar(tester, linha);
      await esperar(tester);
    }
    expect(avisos, greaterThan(0), reason: 'a lista continua se atualizando');
    contas.removeListener(contar);
    expect(mapas, hasLength(1), reason: 'só o de antes');
    expect(semLance(), faltavam);

    contas.mudarAVista(tela, aVista: true);
    await esperar(tester);
    expect(mapas, hasLength(2));
    expect(semLance(), lessThan(faltavam - 2));

    // Sem nada novo, aparecer de novo não conta.
    final antes = contas.abertura(1)!.andamento!.mapa;
    contas
      ..mudarAVista(tela, aVista: false)
      ..mudarAVista(tela, aVista: true);
    await esperar(tester);
    expect(contas.abertura(1)!.andamento!.mapa, same(antes));
    await fechar(tester);
  });

  testWidgets('escondido, o "atualizar" de quem espera por ele conta até o '
      'fim, também com outro pedido no meio (TEC-10)', (tester) async {
    await abrir(tester);
    final faltavam = semLance();
    contas.mudarAVista(tela, aVista: false);
    await gravar(tester, 'e4 c6 d4 d5');
    int? vistoPelo1o;
    int? vistoPelo2o;
    unawaited(contas.atualizar().then((_) => vistoPelo1o = semLance()));
    await tester.pump();
    // O 2º faz a conta do 1º parar no meio: o 1º espera pelos números dele.
    unawaited(contas.atualizar().then((_) => vistoPelo2o = semLance()));
    await esperar(tester);
    expect((vistoPelo1o, vistoPelo2o), (faltavam - 1, faltavam - 1));

    // Já contou: aparecer não refaz.
    final mapa = contas.abertura(1)!.andamento!.mapa;
    contas.mudarAVista(tela, aVista: true);
    await esperar(tester);
    expect(contas.abertura(1)!.andamento!.mapa, same(mapa));
    await fechar(tester);
  });

  testWidgets('escondido, o rating novo espera a tela aparecer (TEC-10)', (
    tester,
  ) async {
    await abrir(tester);
    contas.mudarAVista(tela, aVista: false);
    preferencias.ratingDosAdversarios = FaixaDeRating.de1600a1799;
    await esperar(tester);
    FaixaDeRating faixa() =>
        contas.abertura(1)!.andamento!.mapa.montagem.consulta.faixa;
    expect(faixa(), FaixaDeRating.de1400a1599);
    contas.mudarAVista(tela, aVista: true);
    await esperar(tester);
    expect(faixa(), FaixaDeRating.de1600a1799);
    await fechar(tester);
  });
}
