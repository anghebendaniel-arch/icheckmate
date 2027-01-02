// Cenários do repertório nas partidas (C03): capturas 128 a 136 e 152, com um
// repertório de pretas, um de brancas e partidas inventadas
// (test/apoio/partidas_com_repertorio.dart), e o motor falso. Chamados pelo
// main() de cenarios_parte_2_test.dart. Nenhum acessa a internet nem abre o navegador; a
// comparação roda noutro isolate, como no app.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/telas/saidas_item.dart';
import 'package:icheckmate/telas/saidas_lista.dart';
import 'package:material_ui/material_ui.dart';

import '../test/apoio/arvore_de_teste.dart';
import '../test/apoio/motor_falso.dart';
import '../test/apoio/partidas_com_repertorio.dart';
import '../test/apoio/partidas_online_de_teste.dart';
import 'apoio_dos_cenarios.dart';
import 'cenarios_da_montagem.dart' show comRating, tocarNoPrimeiroMais;
import 'cenarios_do_motor.dart' show ate;

/// Abre o app no resumo, com a comparação pronta. Devolve as páginas que o
/// navegador abriria.
Future<List<Uri>> _abrirOResumo(WidgetTester tester) async {
  final banco = BancoDoApp(NativeDatabase.memory());
  final app = repositoriosDe(banco);
  for (final (:nome, :cor, :linhas) in [
    caroKannDasPartidas,
    italianaDasPartidas,
  ]) {
    final id = await app.repertorios.criar(nome: nome, descricao: '', cor: cor);
    for (final linha in linhas) {
      await gravarLinha(app.arvores, id, linha);
    }
  }
  final preferencias = comRating(FaixaDeRating.de1400a1599)
    ..guardarContas({SiteDePartidas.chessCom: contaDeExemplo});
  final paginas = <Uri>[];
  await abrirApp(
    tester,
    banco: banco,
    preferencias: preferencias,
    motor: MotorFalso(responderTudo: true),
    abrirPagina: (pagina) async => paginas.add(pagina),
    partidas: MinhasPartidas.emMemoria(
      preferencias: preferencias,
      abrirConexao: RedeFalsa().abrir,
      agora: hojeDosTestes,
      guardadas: {
        SiteDePartidas.chessCom: PartidasDaConta(
          nome: contaDeExemplo,
          partidas: partidasComRepertorio(),
        ),
      },
      foraDaTela: MinhasPartidas.noutroIsolate,
    ),
  );
  await esperar(tester, find.text(italianaDasPartidas.nome));
  await tocar(tester, 'aba-analise');
  await esperar(tester, chave('quantas-passaram'));
  return paginas;
}

Future<void> _tocarRolando(WidgetTester tester, String nome) async {
  // A lista só monta o que está perto da tela.
  if (chave(nome).evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      chave(nome),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).hitTestable().last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
  }
  await tester.ensureVisible(chave(nome));
  await tester.pumpAndSettle();
  await tocar(tester, nome);
}

Future<void> _voltar(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Future<void> _abrirO1o(WidgetTester tester) async {
  await tester.tap(find.byType(ItemDaSaida).hitTestable().first);
  await esperar(tester, chave('posicao-tabuleiro'));
}

void cenariosDasSaidas() {
  testWidgets('128-repertorio-nas-partidas, 129-voce-saiu-lista e '
      '130-voce-saiu-posicao', (tester) async {
    // CT-179.
    await _abrirOResumo(tester);
    // Do alto do cartão, para a barra e os três números caberem.
    await Scrollable.ensureVisible(
      tester.element(chave('cartao-do-repertorio')),
    );
    await tester.pumpAndSettle();
    expect(chave('saiu-ninguem').hitTestable(), findsOneWidget);
    expect(
      [
        for (final quem in ['voce', 'adversario', 'ninguem'])
          int.parse(textoDe(tester, 'saiu-$quem')),
      ].reduce((a, b) => a + b),
      quantasPassam,
    );
    await capturar(tester, '128-repertorio-nas-partidas');

    await _tocarRolando(tester, 'ver-as-posicoes');
    await esperar(tester, find.text('Também é bom'));
    await capturar(tester, '129-voce-saiu-lista');
    await _abrirO1o(tester);
    await capturar(tester, '130-voce-saiu-posicao');

    // Depois das capturas, CT-180 e CT-181.
    await tocar(tester, 'posicao-guardar');
    await esperar(tester, find.text('✓ Guardado'));
    await tester.tap(find.text('DESFAZER'));
    await esperar(tester, chave('posicao-guardar'));
    await tocar(tester, 'posicao-treinar');
    await esperar(tester, chave('treino-tabuleiro'));
    await _voltar(tester);
    await esperar(tester, chave('posicao-treinar'));
  });

  testWidgets('131-adversario-saiu-lista, 132-adversario-saiu-posicao e '
      '133-as-partidas', (tester) async {
    final paginas = await _abrirOResumo(tester);
    await _tocarRolando(tester, 'ver-as-posicoes');
    await tocar(tester, 'ver-adversario');
    await capturar(tester, '131-adversario-saiu-lista');
    await _abrirO1o(tester);
    await capturar(tester, '132-adversario-saiu-posicao');
    await _tocarRolando(tester, 'ver-as-partidas');
    await esperar(tester, chave('partidas-da-posicao'));
    await capturar(tester, '133-as-partidas');
    await tester.tap(find.byIcon(Icons.open_in_new).first);
    await tester.pumpAndSettle();
    expect(paginas, hasLength(1));
    await _voltar(tester);

    // CT-182.
    await tocar(tester, 'posicao-montar');
    await esperar(tester, chave('falta-comecar'));
    await tocar(tester, 'falta-comecar');
    await esperar(tester, chave('montagem-pergunta'));
    for (var i = 0; i < 30 && chave('montagem-fim').evaluate().isEmpty; i++) {
      await tocarNoPrimeiroMais(tester);
    }
    expect(find.text('Voltar às partidas'), findsOneWidget);
    await tocar(tester, 'montagem-voltar');
    await ate(
      tester,
      'a lista sem a posição',
      () =>
          find.byType(TelaDasSaidas).evaluate().isNotEmpty &&
          find.text('4. dxc5').evaluate().isEmpty,
    );
  });

  testWidgets('134-onde-demorou e 135-demorou-posicao', (tester) async {
    // CT-184.
    await _abrirOResumo(tester);
    await _tocarRolando(tester, 'ver-demoras');
    await esperar(tester, find.byType(ItemDaSaida));
    await capturar(tester, '134-onde-demorou');
    await _abrirO1o(tester);
    await capturar(tester, '135-demorou-posicao');
  });

  testWidgets('136-fora-do-repertorio-escuro', (tester) async {
    temaEscuro(tester);
    await _abrirOResumo(tester);
    await _tocarRolando(tester, 'ver-as-posicoes');
    await esperar(tester, find.text('Também é bom'));
    await capturar(tester, '136-fora-do-repertorio-escuro');

    // Depois da captura, CT-185.
    await _voltar(tester);
    await _tocarRolando(tester, 'ver-todas-aberturas');
    await _tocarRolando(tester, 'abertura-Caro-Kann Defense');
    await tocar(tester, 'fora-do-repertorio');
    expect(
      textoDe(tester, 'so-as-partidas-de'),
      'Só as partidas de Caro-Kann Defense',
    );
  });

  testWidgets('152-fora-do-repertorio-na-abertura', (tester) async {
    await _abrirOResumo(tester);
    await _tocarRolando(tester, 'ver-todas-aberturas');
    await _tocarRolando(tester, 'abertura-Caro-Kann Defense');
    await esperar(tester, chave('fora-do-repertorio'));
    expect(find.textContaining('Fora do repertório ('), findsOneWidget);
    await capturar(tester, '152-fora-do-repertorio-na-abertura');
  });
}
