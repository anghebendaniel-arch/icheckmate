// Os lances para rever no app inteiro (T22), com banco em memória, motor falso e
// uma base de lances pequena: guardar e desfazer sem mexer no que havia, o
// treino antigo e "Montar daqui com ajuda", ida e volta. As telas uma a uma:
// treino_posicao_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/telas/montagem_o_que_falta.dart';
import 'package:icheckmate/telas/montagem_rating.dart';
import 'package:icheckmate/telas/montagem_tela.dart';
import 'package:icheckmate/telas/treino.dart';
import 'package:icheckmate/telas/treino_antigo.dart';
import 'package:icheckmate/telas/treino_lista.dart';
import 'package:icheckmate/telas/treino_posicao.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/ritmo_da_montagem.dart';
import '../apoio/treino_no_app.dart';
import '../apoio/treinos_de_teste.dart';

/// Depois de 1. e4 c5: 2. Nf3 e 2. Nc3.
BaseDeLances _base() => baseDeLancesPequena(const {
  'e4 c5': {'Nf3': 700, 'Nc3': 300},
  'e4 c5 Nf3': {'d6': 500, 'Nc6': 200},
  'e4 c5 Nc3': {'Nc6': 300},
});

/// Todas as linhas de todas as tabelas.
Future<Map<String, List<Map<String, Object?>>>> _linhas(
  WidgetTester tester,
  BancoDoApp banco,
) async => (await tester.runAsync(
  () async => {
    for (final tabela in banco.allTables)
      tabela.actualTableName: [
        for (final linha
            in await banco
                .customSelect(
                  'SELECT rowid, * FROM ${tabela.actualTableName} ORDER BY rowid',
                )
                .get())
          linha.data,
      ],
  },
))!;

/// Sem o "mudou em" do repertório, que toda gravação atualiza.
Map<String, List<Map<String, Object?>>> _semAData(
  Map<String, List<Map<String, Object?>>> linhas,
) => {
  for (final MapEntry(:key, :value) in linhas.entries)
    key: [
      for (final linha in value) {...linha}..remove('atualizado_em'),
    ],
};

bool _existe(Type tela) =>
    find.byType(tela, skipOffstage: false).evaluate().isNotEmpty;

void main() {
  setUp(montarSemEspera);

  testWidgets('treino antigo: as etiquetas chegam uma a uma; guardar só '
      'acrescenta, e DESFAZER deixa o banco como estava; sair desliga o '
      'motor', (tester) async {
    telaDeCelular(tester);
    final (banco, id, arvore) = await bancoComCaroKann(tester);
    await tester.runAsync(
      () => gravarTreino(
        RepositorioDeTreinos(banco),
        id,
        arvore,
        'c6 d5 dxe4 Nf6 exf6 Bd6 gxf6 Bf5',
        errados: {'c6': 'c5', 'Nf6': 'Bf5'},
        comDica: {'exf6'},
      ),
    );
    final motor = MotorFalso(segurar: true);
    await abrirAppDeTeste(tester, banco: banco, motor: motor);
    await esperar(tester);
    final antes = await _linhas(tester, banco);
    await tocar(tester, 'menu-$id');
    await tocar(tester, 'treinos-$id');
    await tocar(tester, 'treino-antigo-1');
    expect(find.byType(TelaDoTreinoAntigo), findsOneWidget);
    expect(motor.pedidos, isEmpty);
    await tocar(tester, 'fim-lista');
    expect(find.text('…'), findsNWidgets(2));
    expect(find.textContaining('MARCADOS'), findsNothing);
    motor.mandar(const [(30, 'c7c5')], terminou: true);
    await esperar(tester);
    expect(find.text('…'), findsOneWidget);
    expect(find.text('Também é bom'), findsOneWidget);
    motor.mandar(const [(30, 'c8f5')], terminou: true);
    await esperar(tester);
    expect(find.text('Também é bom'), findsNWidgets(2));

    final c6 = arvore.lances.singleWhere((l) => l.san == 'c6').id;
    await tocar(tester, 'rever-$c6');
    await tester.tap(chave('posicao-guardar'));
    await esperar(tester);
    expect(find.text('1… c5 guardado.'), findsOneWidget);
    final guardado = await _linhas(tester, banco);
    final lances = guardado['lances']!;
    expect(lances, hasLength(antes['lances']!.length + 1));
    expect(lances.take(lances.length - 1), antes['lances']);
    expect(lances.last['san'], 'c5');
    for (final tabela in antes.keys) {
      expect(
        _semAData(guardado)[tabela]!.take(antes[tabela]!.length),
        _semAData(antes)[tabela],
        reason: tabela,
      );
    }
    // Pelo cartão também há a montagem.
    expect(chave('posicao-montar'), findsOneWidget);

    await tester.tap(find.text('DESFAZER'));
    await esperar(tester);
    expect(_semAData(await _linhas(tester, banco)), _semAData(antes));
    expect(chave('posicao-guardar'), findsOneWidget);

    expect(motor.vezesDesligado, 0);
    await tocar(tester, 'posicao-voltar');
    await tocar(tester, 'rever-voltar');
    await tocar(tester, 'fim-concluir');
    expect(_existe(TelaDoTreinoAntigo), isFalse);
    expect(motor.vezesDesligado, 1);
    await fecharApp(tester, banco);
  });

  testWidgets('do lance guardado, "Montar daqui com ajuda": voltar do rating e '
      'do que falta, X, "Parar aqui" e o fim da etapa caem na mesma posição, '
      'com o treino embaixo', (tester) async {
    final preferencias = Preferencias.emMemoria();
    telaDeCelular(tester);
    final (banco, _, arvore) = await bancoComCaroKann(tester);
    await abrirAppDeTeste(
      tester,
      banco: banco,
      motor: MotorFalso(responderTudo: true),
      preferencias: preferencias,
      baseDeLances: () async => _base(),
    );
    await esperar(tester);
    await tester.tap(find.text('Caro-Kann'));
    await esperar(tester);
    await tocar(tester, 'treinar');
    await tocar(tester, 'treinar-tudo');
    await tester.pump(const Duration(milliseconds: 600));
    await jogar(tester, 'c7c5');
    await esperar(tester);
    await tocar(tester, 'treino-marcar');
    await jogar(tester, 'c7c6');
    await tocar(tester, 'treino-fechar');
    expect(find.text('1 marcado por você'), findsOneWidget);
    await tocar(tester, 'fim-lista');
    final c6 = arvore.lances.singleWhere((l) => l.san == 'c6').id;
    await tocar(tester, 'rever-$c6');
    await tocar(tester, 'posicao-guardar');

    void naPosicao() {
      expect(find.byType(TelaDaPosicaoParaRever), findsOneWidget);
      for (final tela in [TelaDeRever, TelaDoTreino]) {
        expect(_existe(tela), isTrue, reason: '$tela');
      }
      for (final tela in [TelaDoRating, TelaDoQueFalta, TelaDaMontagem]) {
        expect(_existe(tela), isFalse, reason: '$tela');
      }
      expect(find.text('✓ Guardado'), findsOneWidget);
      expect(find.text('DESFAZER'), findsNothing);
    }

    Future<void> voltar() async {
      await tester.binding.handlePopRoute();
      await esperar(tester);
      naPosicao();
    }

    expect(find.text('DESFAZER'), findsOneWidget);
    await tester.tap(chave('posicao-montar'));
    await tester.tap(chave('posicao-montar'), warnIfMissed: false);
    await esperar(tester);
    expect(
      find.byType(TelaDoRating, skipOffstage: false),
      findsOneWidget,
      reason: 'dois toques: uma só',
    );
    await voltar();
    await tocar(tester, 'posicao-montar');
    await tocar(tester, 'rating-comecar');
    expect(find.byType(TelaDoQueFalta), findsOneWidget);
    expect(find.text('Pretas, a partir de 1. e4 c5'), findsOneWidget);
    await voltar();
    await tocar(tester, 'posicao-montar');
    await tocar(tester, 'falta-comecar');
    expect(find.byType(TelaDaMontagem), findsOneWidget);
    await voltar();
    for (final botao in ['montagem-sair', 'montagem-parar']) {
      await tocar(tester, 'posicao-montar');
      await tocar(tester, 'falta-comecar');
      await tocar(tester, botao);
      naPosicao();
    }

    // Até o fim da etapa, sempre a 1ª sugestão.
    await tocar(tester, 'posicao-montar');
    await tocar(tester, 'falta-comecar');
    for (var i = 0; i < 30 && chave('montagem-fim').evaluate().isEmpty; i++) {
      await tester.tap(find.byIcon(Icons.add).first);
      await esperar(tester);
    }
    expect(chave('montagem-fim'), findsOneWidget);
    expect(find.text('Voltar ao treino'), findsOneWidget);
    expect(chave('montagem-treinar'), findsNothing);
    expect(chave('montagem-ver-estudo'), findsNothing);
    await tocar(tester, 'montagem-voltar');
    naPosicao();

    // O treino continua onde estava, e o que se montou está no repertório.
    await tocar(tester, 'posicao-voltar');
    await tocar(tester, 'rever-voltar');
    expect(find.text('1 marcado por você'), findsOneWidget);
    expect(texto(tester, 'fim-resumo'), 'Parou em 1 de 8 lances seus');
    final lances = (await _linhas(tester, banco))['lances']!;
    expect(lances.length, greaterThan(arvore.lances.length + 1));
    expect([
      for (final l in lances.take(arvore.lances.length)) l['id'],
    ], [for (final l in arvore.lances) l.id]..sort());
    await fecharApp(tester, banco);
  });
}
