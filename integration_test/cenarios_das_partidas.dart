// Cenários de "Minhas partidas" (C02a): capturas 120 a 127 e 153, com a rede falsa e
// partidas inventadas, e pasta_sem_backup, com o canal de verdade. Chamados pelo
// main() de cenarios_parte_2_test.dart. Nenhum acessa a internet; as contas e a leitura
// rodam noutro isolate, como no app.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/arquivo_das_partidas.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/pasta_sem_backup.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/tabela_do_rating.dart';
import 'package:material_ui/material_ui.dart';

import '../test/apoio/motor_falso.dart';
import '../test/apoio/partidas_online_de_teste.dart';
import 'apoio_dos_cenarios.dart';
import 'cenarios_da_montagem.dart' show comRating;
import 'cenarios_do_motor.dart' show ate;

const _chessCom = SiteDePartidas.chessCom;
const _caro = 'abertura-Caro-Kann Defense';

PartidasGuardadas _guardadas() => {
  _chessCom: PartidasDaConta(
    nome: contaDeExemplo,
    partidas: partidasDeExemplo(),
  ),
};

/// O app com um repertório de brancas, que não treina as aberturas de pretas.
Future<(RedeFalsa, MinhasPartidas)> _abrir(
  WidgetTester tester, {
  PartidasGuardadas guardadas = const {},
}) async {
  final rede = RedeFalsa();
  final Preferencias preferencias = comRating(FaixaDeRating.de1400a1599)
    ..guardarContas({
      for (final MapEntry(key: site, value: conta) in guardadas.entries)
        site: conta.nome,
    });
  final partidas = MinhasPartidas.emMemoria(
    preferencias: preferencias,
    abrirConexao: rede.abrir,
    agora: hojeDosTestes,
    guardadas: guardadas,
    foraDaTela: MinhasPartidas.noutroIsolate,
  );
  final app = await abrirApp(
    tester,
    preferencias: preferencias,
    motor: MotorFalso(responderTudo: true),
    partidas: partidas,
  );
  final id = await app.repertorios.criar(
    nome: 'Abert. Inglesa',
    descricao: '',
    cor: CorDoRepertorio.brancas,
  );
  await esperar(tester, chave('cartao-$id'));
  return (rede, partidas);
}

Future<void> _abrirOResumo(WidgetTester tester) async {
  await tocar(tester, 'aba-analise');
  // Os cálculos, noutro isolate, com as bases de verdade.
  await esperar(tester, chave('cartao-do-resultado'));
  await _compararam(tester);
}

/// O repertório não tem lances: o cartão dele fica no quadro E (C03).
Future<void> _compararam(WidgetTester tester) =>
    esperar(tester, chave('nenhuma-passou'));

Future<void> _rolarOResumo(WidgetTester tester, String c) async {
  await tester.scrollUntilVisible(
    chave(c),
    200,
    scrollable: find
        .descendant(
          of: chave('resumo-das-partidas'),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

Future<void> _voltar(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

/// O texto do botão da abertura; nulo enquanto as árvores são lidas.
String? _botao(WidgetTester tester) {
  final botao = chave('botao-da-abertura');
  if (tester.widget<FilledButton>(botao).onPressed == null) return null;
  return tester
      .widget<Text>(find.descendant(of: botao, matching: find.byType(Text)))
      .data;
}

void cenariosDasPartidas() {
  testWidgets('120-contas-das-partidas, 121-buscando-partidas e '
      '122-minhas-partidas', (tester) async {
    // CT-171 e CT-172.
    final (rede, partidas) = await _abrir(tester);
    rede.porNoChessCom(partidasDeExemplo());
    await tocar(tester, 'aba-analise');
    await digitar(tester, chave('conta-chess_com'), contaDeExemplo);
    await fecharTeclado(tester);
    // CT-216: em cima da barra, com os quatro botões.
    expect(chave('buscar-partidas').hitTestable(), findsOneWidget);
    expect(find.byType(BackButton).hitTestable(), findsNothing);
    await capturar(tester, '120-contas-das-partidas');

    final novembro = enderecoDoMes(2026, 11);
    rede.segurar[novembro] = Completer();
    await tocar(tester, 'buscar-partidas');
    await esperar(tester, find.textContaining('Novembro · '));
    await capturar(tester, '121-buscando-partidas');

    await tocar(tester, 'cancelar-busca');
    await esperar(tester, chave('buscar-partidas'));
    expect(partidas.total, 0);
    rede.segurar.clear();
    await tocar(tester, 'buscar-partidas');
    await esperar(tester, chave('cartao-do-resultado'));
    await _compararam(tester);
    expect(find.text('57%'), findsOneWidget);
    await capturar(tester, '122-minhas-partidas');
  });

  testWidgets('153-rating-em-configuracoes, 123-minhas-partidas-embaixo, '
      '124-suas-aberturas e 125-uma-abertura', (tester) async {
    // CT-214, CT-174 e CT-175.
    await _abrir(tester, guardadas: _guardadas());
    await tocar(tester, 'aba-configuracoes');
    await rolarConfiguracoes(tester, 'rating-dos-adversarios');
    await tocar(tester, 'rating-dos-adversarios');
    expect(find.byType(LinhaDoRating), findsNWidgets(7));
    expect(chave('rating-a-sua').hitTestable(), findsOneWidget);
    await capturar(tester, '153-rating-em-configuracoes');
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    await _abrirOResumo(tester);
    await _rolarOResumo(tester, 'cartao-das-derrotas');
    await tester.drag(chave('resumo-das-partidas'), const Offset(0, -600));
    await capturar(tester, '123-minhas-partidas-embaixo');

    await tester.drag(chave('resumo-das-partidas'), const Offset(0, 3000));
    await tester.pumpAndSettle();
    await _rolarOResumo(tester, 'ver-todas-aberturas');
    await tester.ensureVisible(chave('ver-todas-aberturas'));
    await tester.pumpAndSettle();
    await tocar(tester, 'ver-todas-aberturas');
    expect(textoDe(tester, 'sua-media'), contains('de pretas: 58%'));
    await capturar(tester, '124-suas-aberturas');

    await tocar(tester, _caro);
    await ate(
      tester,
      'o botão aceso',
      () => _botao(tester) == 'Montar com ajuda',
    );
    await capturar(tester, '125-uma-abertura');

    await tocar(tester, 'botao-da-abertura');
    await esperar(tester, chave('montagem-pergunta'));
    await _voltar(tester);
    await ate(
      tester,
      'o botão de novo',
      () => _botao(tester) == 'Montar com ajuda',
    );
  });

  testWidgets('126-nome-nao-existe', (tester) async {
    // CT-173.
    final (_, partidas) = await _abrir(tester);
    await tocar(tester, 'aba-analise');
    await digitar(tester, chave('conta-chess_com'), 'nome_que_nao_existe');
    await fecharTeclado(tester);
    await tocar(tester, 'buscar-partidas');
    await esperar(tester, find.text('Não existe esse nome no Chess.com.'));
    expect(partidas.contas, isEmpty);
    await capturar(tester, '126-nome-nao-existe');
  });

  testWidgets('127-minhas-partidas-escuro', (tester) async {
    // Depois da captura, CT-176.
    temaEscuro(tester);
    final (_, partidas) = await _abrir(tester, guardadas: _guardadas());
    await _abrirOResumo(tester);
    await capturar(tester, '127-minhas-partidas-escuro');

    await _voltar(tester);
    await tocar(tester, 'aba-configuracoes');
    await rolarConfiguracoes(tester, 'apagar-partidas');
    await tocar(tester, 'apagar-partidas');
    await tocar(tester, 'apagar-partidas-sim');
    await esperar(tester, find.text('Nenhuma conta'));
    expect((partidas.total, partidas.contas.length), (0, 0));
    // CT-218.
    await tocar(tester, 'aba-analise');
    expect(
      tester.widget<TextField>(chave('conta-chess_com')).controller!.text,
      isEmpty,
    );
    expect(chave('resumo-das-partidas'), findsNothing);
  });

  testWidgets('pasta_sem_backup', (tester) async {
    // CT-177, sem captura: o canal e o arquivo de verdade.
    final pasta = await pastaSemBackupDoAparelho();
    expect(pasta.path, endsWith('no_backup'));
    final arquivo = ArquivoDasPartidas(
      foraDaTela: MinhasPartidas.noutroIsolate,
    );
    addTearDown(arquivo.apagar);
    await arquivo.gravar(_guardadas());
    final lidas = await arquivo.ler();
    expect(lidas[_chessCom]!.nome, contaDeExemplo);
    expect(lidas[_chessCom]!.partidas, hasLength(76));
    await arquivo.apagar();
    expect(await arquivo.ler(), isEmpty);
  });
}
