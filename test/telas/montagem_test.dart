// "Montar com ajuda" no app inteiro (R09b), com motor falso e uma base de lances
// pequena: o caminho das telas, o que cada uma mostra e o que fica no banco. O
// andamento sem tela: montagem_controle_test.dart.
import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show NormalMove, Side;
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/telas/conferir_lance.dart';
import 'package:icheckmate/telas/estudo.dart';
import 'package:icheckmate/telas/estudo_vista.dart';
import 'package:icheckmate/telas/meus_treinos.dart';
import 'package:icheckmate/telas/montagem_escolher.dart';
import 'package:icheckmate/telas/montagem_rating.dart';
import 'package:icheckmate/telas/montagem_sugestoes.dart';
import 'package:icheckmate/telas/montagem_tela.dart';
import 'package:icheckmate/telas/motor_barra.dart';
import 'package:material_ui/material_ui.dart';

import '../apoio/app_de_teste.dart';
import '../apoio/arvore_de_teste.dart';
import '../apoio/lances_de_teste.dart';
import '../apoio/motor_falso.dart';
import '../apoio/roboto.dart';
import '../apoio/treino_no_app.dart'
    show chave, esperar, jogar, telaDeCelular, tocar;

final _aberturas = BaseDeAberturas.deTsv(const [
  "B00\tKing's Pawn Game\t1. e4",
  'B10\tCaro-Kann Defense\t1. e4 c6',
  'B12\tCaro-Kann Defense: Advance Variation\t1. e4 c6 2. d4 d5 3. e5',
  'B12\tCaro-Kann Defense: Advance Variation, Botvinnik-Carls Defense\t'
      '1. e4 c6 2. d4 d5 3. e5 c5',
]);

String _c(String sans) => chaveDepoisDe('e4 c6 $sans');

MotorFalso _motor() => MotorFalso(
  responderTudo: true,
  respostas: {
    _c('d4'): [(0, 'd7d5')],
    _c('d4 a6'): [(100, 'd1d3')],
    _c('d4 d5 e5'): [(20, 'c6c5')],
  },
);

class _App {
  _App(this.banco, this.motor, this.preferencias);

  final BancoDoApp banco;
  final MotorFalso motor;
  final Preferencias preferencias;
}

Future<_App> _abrir(
  WidgetTester tester, {
  MotorFalso? motor,
  Preferencias? preferencias,
  Future<BaseDeLances> Function()? base,
}) async {
  if (tester.view.physicalSize.width > 1080) telaDeCelular(tester);
  motor ??= _motor();
  preferencias ??= Preferencias.emMemoria()
    ..ratingDosAdversarios = FaixaDeRating.de1400a1699;
  final banco = await abrirAppDeTeste(
    tester,
    base: _aberturas,
    motor: motor,
    preferencias: preferencias,
    baseDeLances: base ?? () async => baseDaCaroKann(),
  );
  await esperar(tester);
  return _App(banco, motor, preferencias);
}

Future<void> _abrirALista(WidgetTester tester) async {
  await tocar(tester, 'criar-repertorio');
  await tocar(tester, 'menu-montar-com-ajuda');
}

/// Até a 1ª pergunta da Caro-Kann.
Future<void> _montar(WidgetTester tester) async {
  await _abrirALista(tester);
  if (find.text('1. e4 c6 · <1%').evaluate().isEmpty) {
    await tocar(tester, 'montagem-pretas');
  }
  await tester.ensureVisible(chave('abertura-e4 c6'));
  await tocar(tester, 'abertura-e4 c6');
}

String _texto(WidgetTester tester, String nome) {
  final texto = tester.widget<Text>(chave(nome));
  return texto.data ?? texto.textSpan!.toPlainText();
}

Set<(String, Color)> _setas(WidgetTester tester) => {
  for (final forma
      in tester.widget<Chessboard>(chave('montagem-tabuleiro')).shapes)
    if (forma case Arrow(:final orig, :final dest, :final color))
      (NormalMove(from: orig, to: dest).uci, color),
};

/// Os ícones da linha do lance, na ordem.
List<IconeDaSugestao> _icones(WidgetTester tester, String uci) => [
  for (final e in tester.widgetList<EtiquetaDaSugestao>(
    find.descendant(
      of: chave('sugestao-$uci'),
      matching: find.byType(EtiquetaDaSugestao),
    ),
  ))
    e.tipo,
];

Future<int> _repertorios(WidgetTester tester, _App app) async =>
    (await tester.runAsync(
      () async => (await app.banco.select(app.banco.repertorios).get()).length,
    ))!;

bool _podeTocar(WidgetTester tester, String nome) =>
    tester.widget<ButtonStyleButton>(chave(nome)).enabled;

void main() {
  testWidgets('da lista ao fim da etapa, e daí ao treino', (tester) async {
    final app = await _abrir(tester, preferencias: Preferencias.emMemoria());
    await _abrirALista(tester);
    expect(find.text('Escolha a abertura'), findsOneWidget);
    // Na 1ª vez, brancas.
    expect(find.text('MAIS JOGADAS COM 1. e4'), findsOneWidget);
    expect(find.text('London System'), findsOneWidget);
    await tocar(tester, 'montagem-pretas');
    expect(find.text('MAIS JOGADAS CONTRA 1. e4'), findsOneWidget);
    expect(find.text('London System'), findsNothing);
    await tocar(tester, 'abertura-e4 c6');

    // O rating, só na 1ª vez.
    expect(find.byType(TelaDoRating), findsOneWidget);
    expect(find.text('Pretas, com 1. e4 c6'), findsOneWidget);
    expect(
      tester.widget<ChoiceChip>(chave('rating-1400-1700')).selected,
      isTrue,
    );
    await tocar(tester, 'rating-1700-2000');
    expect(app.preferencias.ratingDosAdversarios, isNull);
    await tocar(tester, 'rating-comecar');
    expect(app.preferencias.ratingDosAdversarios, FaixaDeRating.de1700a1999);

    // A pergunta.
    expect(find.byType(TelaDaMontagem), findsOneWidget);
    expect(_texto(tester, 'montagem-guardados'), 'Nenhum lance guardado');
    expect(_texto(tester, 'montagem-etapa'), startsWith('etapa 1 · uns '));
    expect(
      _texto(tester, 'montagem-pergunta'),
      'As brancas jogaram 2. d4 (50% das partidas). Escolha a sua resposta ou '
      'jogue outra no tabuleiro.',
    );
    expect(
      tester.widget<Chessboard>(chave('montagem-tabuleiro')).orientation,
      Side.black,
    );
    expect(_podeTocar(tester, 'montagem-voltar'), isFalse);
    expect(_icones(tester, 'd7d5'), IconeDaSugestao.values);
    expect(_icones(tester, 'g7g6'), isEmpty);
    expect(_setas(tester), {
      ('d7d5', corDaSetaDoMotor),
      ('g7g6', const Color(0x781565C0)),
    });

    await tocar(tester, 'guardar-d7d5');
    expect(_texto(tester, 'montagem-guardados'), '1 lance seu guardado');
    expect(find.text('Advance Variation'), findsOneWidget);
    // O 3… c5 muda a variante; o 3… Bf5 segue na de agora.
    expect(
      find.text('Advance Variation, Botvinnik-Carls Defense'),
      findsOneWidget,
    );
    expect(find.text('segue na Advance Variation'), findsWidgets);

    // Até o fim, sempre a 1ª sugestão; uma, pulada.
    await tocar(tester, 'montagem-pular');
    for (var i = 0; i < 20; i++) {
      if (chave('montagem-fim').evaluate().isNotEmpty) break;
      await tester.tap(
        find
            .descendant(
              of: find.byType(SugestoesDaMontagem),
              matching: find.byIcon(Icons.add),
            )
            .first,
      );
      await esperar(tester);
    }
    expect(find.text('Etapa 1 pronta'), findsOneWidget);
    expect(
      find.text(
        'Você já tem resposta para o que aparece em 1 de cada 20 partidas ou '
        'mais, entre adversários de 1700 a 2000.',
      ),
      findsOneWidget,
    );
    expect(find.text('1 pulado'), findsOneWidget);
    expect(find.textContaining('Continuar: etapa 2, uns '), findsOneWidget);

    // O estudo com a folha "Treinar", no lugar da montagem.
    await tocar(tester, 'montagem-treinar');
    expect(find.byType(TelaDoEstudo), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(app.motor.vezesDesligado, greaterThan(0));
    expect(app.motor.abertos, isEmpty);
    await tester.binding.handlePopRoute();
    await esperar(tester);
    expect(find.byType(BottomSheet), findsNothing);
    await tester.binding.handlePopRoute();
    await esperar(tester);
    expect(find.byType(TelaDaMontagem), findsNothing);
    expect(find.text('Caro-Kann Defense'), findsOneWidget, reason: 'o cartão');

    // Na 2ª vez: o lado lembrado, e sem a pergunta do rating.
    await _abrirALista(tester);
    expect(find.text('MAIS JOGADAS CONTRA 1. e4'), findsOneWidget);
    await tocar(tester, 'abertura-e4 c6');
    expect(find.byType(TelaDaMontagem), findsOneWidget);
    await tocar(tester, 'montagem-sair');
    expect(find.byType(TelaMeusTreinos), findsOneWidget);
    expect(await _repertorios(tester, app), 1);
    await fecharApp(tester, app.banco);
  });

  testWidgets('"Continuar" abre a etapa 2, e "Ver no estudo", o estudo sem a '
      'folha', (tester) async {
    final app = await _abrir(tester);
    await _montar(tester);
    Future<void> ateOFim() async {
      for (var i = 0; i < 30; i++) {
        if (chave('montagem-fim').evaluate().isNotEmpty) return;
        await tester.tap(
          find
              .descendant(
                of: find.byType(SugestoesDaMontagem),
                matching: find.byIcon(Icons.add),
              )
              .first,
        );
        await esperar(tester);
      }
    }

    await ateOFim();
    await tocar(tester, 'montagem-continuar');
    expect(_texto(tester, 'montagem-etapa'), startsWith('etapa 2 · uns '));
    await ateOFim();
    expect(find.text('Etapa 2 pronta'), findsOneWidget);
    expect(find.textContaining('1 de cada 50'), findsOneWidget);
    await tocar(tester, 'montagem-ver-estudo');
    expect(find.byType(TelaDoEstudo), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    await fecharApp(tester, app.banco);
  });

  testWidgets('a busca da lista', (tester) async {
    final app = await _abrir(tester);
    await _abrirALista(tester);
    await tocar(tester, 'montagem-pretas');
    await tester.enterText(find.byType(EditableText).last, 'GRUN');
    await esperar(tester);
    expect(find.text('Grünfeld Defense'), findsOneWidget);
    expect(find.text('MAIS JOGADAS CONTRA 1. e4'), findsNothing);
    await tester.enterText(find.byType(EditableText).last, 'zzz');
    await esperar(tester);
    expect(find.text('Nenhuma abertura com esse nome.'), findsOneWidget);
    await fecharApp(tester, app.banco);
  });

  testWidgets('a base que não abre: a mensagem, o Diagnóstico e uma nova '
      'tentativa na próxima vez', (tester) async {
    final registro = RegistroDeErros.emMemoria();
    final tratador = FlutterError.onError;
    FlutterError.onError = (_) {};
    final desinstalar = instalarCapturadorDeErros(registro);
    var vezes = 0;
    final app = await _abrir(
      tester,
      base: () async => ++vezes == 1
          ? throw const FormatException('cortada')
          : baseDaCaroKann(),
    );
    await _abrirALista(tester);
    desinstalar();
    FlutterError.onError = tratador;
    expect(
      find.text('Não foi possível abrir a base de lances.'),
      findsOneWidget,
    );
    expect(
      registro.erros[AreaDoDiagnostico.aberturas]?.acao,
      AcaoDoApp.abrirBaseDeLances,
    );
    await tester.binding.handlePopRoute();
    await esperar(tester);
    await _abrirALista(tester);
    expect(find.byType(TelaDeEscolherAbertura), findsOneWidget);
    expect(find.text('London System'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await esperar(tester);
    await _abrirALista(tester);
    expect(vezes, 2, reason: 'aberta, fica na memória');
    await fecharApp(tester, app.banco);
  });

  testWidgets('lance ruim no tabuleiro: o aviso, as setas e nada '
      'gravado', (tester) async {
    final app = await _abrir(tester);
    await _montar(tester);
    await jogar(tester, 'a7a6', tabuleiro: 'montagem-tabuleiro');
    await esperar(tester);
    expect(chave('montagem-lance-ruim'), findsOneWidget);
    expect(find.text('2… a6'), findsOneWidget);
    expect(find.text('o seu lance · <1%'), findsOneWidget);
    expect(find.text('Imprecisão · perde 1.0'), findsOneWidget);
    expect(find.text('teoria e o mais jogado · 90%'), findsOneWidget);
    expect(find.text('Nada foi gravado ainda.'), findsOneWidget);
    expect(chave('montagem-pular'), findsNothing);
    expect(_setas(tester), {
      ('d7d5', corDaSetaDoMotor),
      ('a7a6', corDaSetaDoQuePerde),
    });
    await tocar(tester, 'escolher-outro');
    expect(find.byType(SugestoesDaMontagem), findsOneWidget);
    expect(await _repertorios(tester, app), 0);

    await jogar(tester, 'a7a6', tabuleiro: 'montagem-tabuleiro');
    await esperar(tester);
    await tocar(tester, 'guardar-mesmo-assim');
    expect(_texto(tester, 'montagem-guardados'), '1 lance seu guardado');
    await fecharApp(tester, app.banco);
  });

  testWidgets('voltar: o ✓ e a janela com os três botões', (tester) async {
    final app = await _abrir(tester);
    await _montar(tester);
    await tocar(tester, 'guardar-d7d5');
    await tocar(tester, 'guardar-c8f5');
    await tocar(tester, 'montagem-voltar');
    expect(_texto(tester, 'montagem-pergunta'), contains('3. e5 (40%'));
    expect(
      find.descendant(
        of: chave('sugestao-c8f5'),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    expect(_setas(tester), contains(('c8f5', corDasSetas)));

    await tocar(tester, 'guardar-c6c5');
    expect(find.text('Você já guardou 3… Bf5'), findsOneWidget);
    expect(find.text('Quer guardar 3… c5 também ou trocar?'), findsOneWidget);
    expect(find.text('Trocar apaga 3… Bf5.'), findsOneWidget);
    await tocar(tester, 'cancelar-a-troca');
    expect(_texto(tester, 'montagem-guardados'), '2 lances seus guardados');

    await tocar(tester, 'guardar-c6c5');
    await tocar(tester, 'guardar-os-dois');
    expect(_texto(tester, 'montagem-guardados'), '3 lances seus guardados');

    await tocar(tester, 'montagem-voltar');
    await tocar(tester, 'montagem-voltar');
    expect(_texto(tester, 'montagem-pergunta'), contains('2. d4'));
    await tocar(tester, 'guardar-g7g6');
    expect(
      find.text('Trocar apaga 2… d5 e os 2 lances seus que vêm depois dele.'),
      findsOneWidget,
    );
    expect(find.text('Trocar por 2… g6'), findsOneWidget);
    await tocar(tester, 'trocar-por');
    expect(_texto(tester, 'montagem-guardados'), '1 lance seu guardado');
    await fecharApp(tester, app.banco);
  });

  testWidgets('sem o Stockfish: o aviso, e os lances sem a caixa da '
      'avaliação', (tester) async {
    final tratador = FlutterError.onError;
    FlutterError.onError = (_) {};
    final app = await _abrir(tester, motor: MotorFalso(falhar: true));
    await _montar(tester);
    FlutterError.onError = tratador;
    expect(
      find.text('Sem o Stockfish agora: as sugestões não foram conferidas.'),
      findsOneWidget,
    );
    expect(find.byType(CaixaDaAvaliacao), findsNothing);
    expect(
      tester
          .widget<IconButton>(
            find.descendant(
              of: chave('sugestao-g7g6'),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNotNull,
    );
    await fecharApp(tester, app.banco);
  });

  testWidgets('enquanto o motor não responde: "…", "+" apagado e, com um lance '
      'jogado, os botões de baixo e o X valem', (tester) async {
    final app = await _abrir(tester, motor: MotorFalso(segurar: true));
    await _montar(tester);
    expect(find.text('…'), findsNWidgets(2));
    expect(
      tester
          .widget<IconButton>(
            find.descendant(
              of: chave('sugestao-d7d5'),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );
    await jogar(tester, 'a7a6', tabuleiro: 'montagem-tabuleiro');
    await esperar(tester);
    expect(_podeTocar(tester, 'montagem-pular'), isTrue);
    expect(_podeTocar(tester, 'montagem-parar'), isTrue);
    await tocar(tester, 'montagem-pular');
    expect(_texto(tester, 'montagem-pergunta'), contains('2. Nf3'));
    await jogar(tester, 'a7a6', tabuleiro: 'montagem-tabuleiro');
    await esperar(tester);
    await tocar(tester, 'montagem-sair');
    expect(find.byType(TelaDaMontagem), findsNothing);
    app.motor.soltar();
    await esperar(tester);
    expect(await _repertorios(tester, app), 0);
    await fecharApp(tester, app.banco);
  });

  testWidgets('sair sem guardar nada não cria repertório: X, voltar do Android '
      'e "Parar aqui"', (tester) async {
    final app = await _abrir(tester);
    for (final sair in <Future<void> Function()>[
      () => tocar(tester, 'montagem-sair'),
      () async {
        await tester.binding.handlePopRoute();
        await esperar(tester);
      },
      () => tocar(tester, 'montagem-parar'),
    ]) {
      final antes = app.motor.vezesDesligado;
      await _montar(tester);
      expect(find.byType(TelaDaMontagem), findsOneWidget);
      await sair();
      expect(find.byType(TelaDaMontagem), findsNothing);
      expect(find.byType(TelaDeEscolherAbertura), findsNothing);
      expect(app.motor.vezesDesligado, antes + 1);
    }
    expect(await _repertorios(tester, app), 0);
    await fecharApp(tester, app.banco);
  });

  testWidgets('"Parar aqui" com um lance guardado abre o estudo, e o ← dele '
      'cai em Meus treinos', (tester) async {
    final app = await _abrir(tester);
    await _montar(tester);
    await tocar(tester, 'guardar-d7d5');
    await tocar(tester, 'montagem-parar');
    expect(find.byType(TelaDoEstudo), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    await tester.binding.handlePopRoute();
    await esperar(tester);
    expect(find.byType(TelaDoEstudo), findsNothing);
    expect(find.byType(TelaDaMontagem), findsNothing);
    final ativos = await tester.runAsync(
      () => RepositorioDeRepertorios(app.banco).observarAtivos().first,
    );
    expect(ativos!.single.nome, 'Caro-Kann Defense');
    await fecharApp(tester, app.banco);
  });

  testWidgets('falha ao gravar: o aviso, e a pergunta continua', (
    tester,
  ) async {
    final tratador = FlutterError.onError;
    FlutterError.onError = (_) {};
    final app = await _abrir(tester);
    await _montar(tester);
    await tester.runAsync(
      () => app.banco.customStatement(
        'CREATE TRIGGER recusa BEFORE INSERT ON lances '
        "BEGIN SELECT RAISE(ABORT, 'recusado'); END",
      ),
    );
    await tocar(tester, 'guardar-d7d5');
    FlutterError.onError = tratador;
    expect(
      find.text('Não foi possível salvar. Tente de novo.'),
      findsOneWidget,
    );
    expect(_texto(tester, 'montagem-pergunta'), contains('2. d4'));
    expect(_texto(tester, 'montagem-guardados'), 'Nenhum lance guardado');
    await fecharApp(tester, app.banco);
  });

  testWidgets('Configurações: o rating dos adversários', (tester) async {
    final app = await _abrir(tester, preferencias: Preferencias.emMemoria());
    await tocar(tester, 'aba-configuracoes');
    expect(find.text('Ainda não escolhido'), findsOneWidget);
    await tocar(tester, 'rating-dos-adversarios');
    expect(find.text('2000+'), findsOneWidget);
    await tocar(tester, 'rating-ate-1400');
    expect(find.text('até 1400, no Lichess'), findsOneWidget);
    expect(app.preferencias.ratingDosAdversarios, FaixaDeRating.ate1399);
    await fecharApp(tester, app.banco);
  });

  group('o que cabe na tela', () {
    Future<_App> abrirCom(
      WidgetTester tester, {
      required Size tela,
      double fonte = 1,
      BaseDeLances? base,
      Preferencias? preferencias,
    }) async {
      await carregarRoboto(tester);
      tester.view.physicalSize = tela;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = fonte;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      return _abrir(
        tester,
        base: base == null ? null : () async => base,
        preferencias: preferencias,
      );
    }

    void dentroDaTela(WidgetTester tester, Finder alvo) {
      final tela = tester.view.physicalSize;
      final r = tester.getRect(alvo);
      expect(r.left, greaterThanOrEqualTo(0));
      expect(r.right, lessThanOrEqualTo(tela.width));
      expect(r.bottom, lessThanOrEqualTo(tela.height));
    }

    testWidgets(
      '320 × 640 com a letra em 1,3: nada estoura, e o rodapé fica na '
      'tela',
      (tester) async {
        final app = await abrirCom(
          tester,
          tela: const Size(320, 640),
          fonte: 1.3,
          preferencias: Preferencias.emMemoria(),
        );
        await _abrirALista(tester);
        await tocar(tester, 'montagem-pretas');
        await tester.ensureVisible(chave('abertura-e4 c6'));
        await tocar(tester, 'abertura-e4 c6');
        dentroDaTela(tester, chave('rating-comecar'));
        await tocar(tester, 'rating-comecar');
        for (final botao in ['voltar', 'pular', 'parar']) {
          dentroDaTela(tester, chave('montagem-$botao'));
        }
        final tabuleiro = tester.getSize(chave('montagem-tabuleiro'));
        expect(tabuleiro.width, inInclusiveRange(160, 319));
        await jogar(tester, 'a7a6', tabuleiro: 'montagem-tabuleiro');
        await esperar(tester);
        dentroDaTela(tester, chave('escolher-outro'));
        dentroDaTela(tester, chave('guardar-mesmo-assim'));
        await tocar(tester, 'guardar-mesmo-assim');
        await tocar(tester, 'montagem-voltar');
        await jogar(tester, 'd7d5', tabuleiro: 'montagem-tabuleiro');
        await esperar(tester);
        dentroDaTela(tester, chave('cancelar-a-troca'));
        await tocar(tester, 'guardar-os-dois');
        while (chave('montagem-fim').evaluate().isEmpty) {
          await tocar(tester, 'montagem-pular');
        }
        expect(tester.takeException(), isNull);
        await fecharApp(tester, app.banco);
      },
    );

    testWidgets('deitado, as sugestões ficam ao lado do tabuleiro', (
      tester,
    ) async {
      final app = await abrirCom(tester, tela: const Size(740, 411));
      await _montar(tester);
      final tabuleiro = tester.getRect(chave('montagem-tabuleiro'));
      final linha = tester.getRect(chave('sugestao-d7d5'));
      expect(linha.left, greaterThanOrEqualTo(tabuleiro.right));
      dentroDaTela(tester, chave('sugestao-d7d5'));
      await fecharApp(tester, app.banco);
    });

    testWidgets(
      'num celular comum, o tabuleiro vai de lado a lado, e as quatro '
      'linhas aparecem sem rolar',
      (tester) async {
        final app = await abrirCom(
          tester,
          tela: const Size(411, 914),
          base: baseDeLancesPequena(const {
            'e4 c6': {'d4': 1000},
            'e4 c6 d4': {'d5': 400, 'g6': 200, 'e6': 200, 'd6': 100, 'a6': 100},
          }),
        );
        await _montar(tester);
        expect(tester.getSize(chave('montagem-tabuleiro')).width, 411);
        final rodape = tester.getRect(chave('montagem-pular'));
        for (final uci in ['d7d5', 'e7e6', 'g7g6']) {
          expect(
            tester.getRect(chave('sugestao-$uci')).bottom,
            lessThanOrEqualTo(rodape.top),
            reason: uci,
          );
        }
        await tocar(tester, 'montagem-mais');
        expect(chave('montagem-mais'), findsNothing);
        await fecharApp(tester, app.banco);
      },
    );
  });
}
