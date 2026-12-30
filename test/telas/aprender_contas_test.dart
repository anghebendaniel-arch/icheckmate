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
import '../apoio/treino_no_app.dart' show esperar;

void main() {
  late BancoDoApp banco;
  late RepositorioDaArvore arvores;
  late Preferencias preferencias;
  late ContasDeAprender contas;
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
    contas.comecar();
    await esperar(tester);
  }

  Future<void> fechar(WidgetTester tester) async {
    contas.parar();
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(banco.close);
  }

  testWidgets('dois lances guardados no mesmo segundo: a conta mostra os dois; '
      'sem mudança, o mapa é o mesmo', (tester) async {
    await abrir(tester);
    int semLance() => contas
        .abertura(1)!
        .andamento!
        .mapa
        .todas
        .fold(0, (soma, v) => soma + v.semLance);
    final antes = contas.abertura(1)!.andamento!.mapa;
    final faltavam = semLance();
    unawaited(contas.atualizar());
    await esperar(tester);
    expect(contas.abertura(1)!.andamento!.mapa, same(antes));

    for (final linha in ['e4 c6 d4 d5', 'e4 c6 Nf3 d5']) {
      // A gravação espera a consulta aberta pela conta, que anda com o relógio
      // do teste.
      var feito = false;
      unawaited(gravarLinha(arvores, 1, linha).then((_) => feito = true));
      for (var i = 0; i < 200 && !feito; i++) {
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 2)),
        );
      }
      expect(feito, isTrue);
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
}
