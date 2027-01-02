// Cenários de conferir o repertório com o Stockfish (E06): capturas 92 a 98,
// com um motor falso de números fixos, e conferencia_de_verdade, com o nativo e
// a tela acesa real. Chamados pelo main() de cenarios_parte_2_test.dart. Nada é
// digitado; do Android, só a captura (e, no último, o motor e a janela).
import 'package:chessground/chessground.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/conferencias.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/processo_do_stockfish.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/app/tela_acesa.dart';
import 'package:icheckmate/dominio/calor_do_celular.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/conferir_lance.dart';
import 'package:icheckmate/telas/motor_barra.dart';
import 'package:material_ui/material_ui.dart';

import '../test/apoio/arvore_de_teste.dart';
import '../test/apoio/caro_kann_do_treino.dart';
import '../test/apoio/conferencia_de_teste.dart';
import '../test/apoio/medidor_falso.dart';
import '../test/apoio/motor_falso.dart';
import 'apoio_dos_cenarios.dart';
import 'cenarios_do_motor.dart';

/// "Conferir com o Stockfish" no "⋮" do cartão.
Future<void> _abrir(WidgetTester tester, int id) async {
  await esperar(tester, chave('menu-$id'));
  await tocar(tester, 'menu-$id');
  await tocar(tester, 'conferir-$id');
}

Future<void> _voltar(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton).hitTestable());
  await tester.pumpAndSettle();
}

Future<void> _abrirLance(WidgetTester tester, String numerado) async {
  await tester.tap(find.textContaining(numerado));
  await esperar(tester, chave('conferir-tabuleiro'));
}

/// O "Defesas contra e4" e o motor, seguro no 21º lance.
Future<(int, MotorFalso, Preferencias)> _defesas(
  WidgetTester tester, {
  MedidorFalso? medidor,
}) async {
  final motor = motorDaConferencia(segurarDesde: antesDoVigesimoPrimeiro);
  final preferencias = Preferencias.emMemoria();
  final app = await abrirApp(
    tester,
    motor: motor,
    preferencias: preferencias,
    medidor: medidor,
  );
  final id = await criarComArvore(
    app,
    'Defesas contra e4',
    '',
    CorDoRepertorio.pretas,
    defesasContraE4,
  );
  return (id, motor, preferencias);
}

void cenariosDeConferir() {
  testWidgets('92-conferir-antes, 93-conferir-durante, 94-conferir-pronto e '
      '95-conferir-lance', (tester) async {
    // CT-139 a CT-142.
    final (id, motor, preferencias) = await _defesas(tester);
    await _abrir(tester, id);
    await esperarTexto(tester, 'conferir-titulo', '26 lances seus');
    expect(textoDe(tester, 'conferir-tempo'), 'Menos de 1 minuto');
    expect(motor.pedidos, isEmpty);
    await capturar(tester, '92-conferir-antes');

    await tocar(tester, 'conferir-comecar');
    await esperarTexto(tester, 'conferir-titulo', '20 de 26 lances');
    // Com a base de aberturas, que carrega num isolate.
    await esperar(tester, find.textContaining('5… Nd7  '));
    expect(find.textContaining('5… Nfd7'), findsOneWidget);
    await capturar(tester, '93-conferir-durante');

    motor.soltar();
    await esperarTexto(tester, 'conferir-titulo', '5 lances perdem vantagem');
    for (final grupo in ['ERROS GRAVES (1)', 'ERROS (1)', 'IMPRECISÕES (3)']) {
      expect(find.text(grupo), findsOneWidget);
    }
    await capturar(tester, '94-conferir-pronto');

    await _abrirLance(tester, '5… Nfd7');
    expect(find.text('1 de 5'), findsOneWidget);
    expect(find.text('Erro grave · +0.3 → +2.5'), findsOneWidget);
    expect(
      {
        for (final s
            in tester
                .widget<Chessboard>(chave('conferir-tabuleiro'))
                .shapes
                .whereType<Arrow>())
          s.color,
      },
      {corDaSetaDoQuePerde, corDaSetaDoMotor},
    );
    await capturar(tester, '95-conferir-lance');
    await tocar(tester, 'conferir-proximo');
    expect(find.text('2 de 5'), findsOneWidget);
    await tocar(tester, 'conferir-anterior');
    expect(find.text('1 de 5'), findsOneWidget);

    await tocar(tester, 'conferir-abrir-estudo');
    await esperar(tester, chave('motor-linha-0'));
    expect(linhaDoMotorNaTela(tester, 0), startsWith('+0.3 5… h6'));
    expect(
      find.descendant(
        of: chave('motor-linha-0'),
        matching: find.byIcon(Icons.add_circle_outline),
      ),
      findsOneWidget,
    );
    await tocar(tester, 'motor-linha-0');
    await esperar(tester, find.text('5… h6 entrou no repertório'));
    await _voltar(tester);
    await esperar(tester, chave('conferir-tabuleiro'));
    await _voltar(tester);
    await esperarTexto(tester, 'conferir-titulo', '1 lance novo');
    await tocar(tester, 'conferir-novos');
    await esperarTexto(tester, 'conferir-titulo', '5 lances perdem vantagem');
    expect(textoDe(tester, 'conferir-tempo'), startsWith('27 conferidos hoje'));
    expect(preferencias.motorLigado, isFalse);
  });

  testWidgets('177-conferir-pausada-escuro e 96-conferir-parado-escuro', (
    tester,
  ) async {
    // CT-143 e CT-254.
    temaEscuro(tester);
    final medidor = MedidorFalso();
    final (id, motor, _) = await _defesas(tester, medidor: medidor);
    await _abrir(tester, id);
    await tocar(tester, 'conferir-comecar');
    await esperarTexto(tester, 'conferir-titulo', '20 de 26 lances');
    await esperar(tester, find.textContaining('5… Nd7  '));
    await _abrirLance(tester, '5… Nd7');
    expect(find.text('2 de 2'), findsOneWidget);
    await tocar(tester, 'conferir-manter');
    expect(find.text('1 de 1'), findsOneWidget);
    await _voltar(tester);
    medidor.calor.value = CalorDoCelular.quente;
    await esperarTexto(
      tester,
      'conferir-tempo',
      'Pausada: o celular está quente. Volta sozinha quando ele esfriar.',
    );
    expect(textoDe(tester, 'conferir-titulo'), '20 de 26 lances');
    await capturar(tester, '177-conferir-pausada-escuro');
    medidor.calor.value = CalorDoCelular.normal;
    await esperarTexto(tester, 'conferir-tempo', 'Falta menos de 1 minuto');
    await tocar(tester, 'conferir-parar');
    await esperarTexto(tester, 'conferir-titulo', 'Parado em 20 de 26');
    expect(find.text('ERROS GRAVES (1)'), findsOneWidget);
    expect(find.text('MANTIDOS POR VOCÊ (1)'), findsOneWidget);
    expect(find.textContaining('ERROS ('), findsNothing);
    await capturar(tester, '96-conferir-parado-escuro');

    await tester.tap(find.text('Desfazer'));
    await esperar(tester, find.text('ERROS (1)'));
    expect(find.textContaining('MANTIDOS'), findsNothing);
    await _voltar(tester);
    motor.soltar();
    await _abrir(tester, id);
    await esperarTexto(tester, 'conferir-titulo', 'Parado em 20 de 26');
    await tocar(tester, 'conferir-continuar');
    await esperarTexto(tester, 'conferir-titulo', '5 lances perdem vantagem');
  });

  testWidgets('97-conferir-tudo-certo e 98-conferir-como-funciona', (
    tester,
  ) async {
    // CT-144.
    final app = await abrirApp(tester, motor: MotorFalso(responderTudo: true));
    final id = await criarCaroKann(app);
    await _abrir(tester, id);
    await esperarTexto(tester, 'conferir-titulo', '8 lances seus');
    await tocar(tester, 'conferir-comecar');
    await esperar(tester, find.text('Nenhum lance perde vantagem'));
    expect(chave('conferir-titulo'), findsNothing);
    await _voltar(tester);
    await gravarLinha(app.arvores, id, 'e4 c6 d4 d5 e5 Bf5 Nf3 e6');
    // O resumo do cartão relê a árvore.
    await tester.pumpAndSettle();
    await _abrir(tester, id);
    await esperarTexto(tester, 'conferir-titulo', '2 lances novos');
    expect(find.textContaining('8 lances conferidos hoje'), findsOneWidget);
    await capturar(tester, '97-conferir-tudo-certo');
    await tocar(tester, 'conferir-ajuda');
    await esperar(tester, find.text('Como funciona a conferência'));
    await capturar(tester, '98-conferir-como-funciona');
    await tocar(tester, 'conferir-entendi');
    expect(find.text('Como funciona a conferência'), findsNothing);
  });

  testWidgets('conferencia_de_verdade', (tester) async {
    // CT-145. O número da perda depende do aparelho: só o grupo é conferido. O
    // capturador anota o erro e o repassa: um erro reprova o cenário.
    final registro = RegistroDeErros.emMemoria();
    final desinstalar = instalarCapturadorDeErros(registro);
    final pedidos = <bool>[];
    var abertos = 0;
    var fechados = 0;
    final servico = ServicoDoMotor(
      abrir: ({required aoLer, required aoMorrer}) async {
        final processo = await abrirStockfish(aoLer: aoLer, aoMorrer: aoMorrer);
        abertos++;
        return ProcessoVigiado(processo, () => fechados++);
      },
    );
    try {
      final app = await abrirApp(
        tester,
        motor: servico,
        registro: registro,
        conferencias: Conferencias.emMemoria(
          manterTelaAcesa: ({required acesa}) async {
            await manterTelaAcesaNoAparelho(acesa: acesa);
            pedidos.add(acesa);
          },
        ),
      );
      final id = await criarComArvore(
        app,
        'Defesas contra e4',
        '',
        CorDoRepertorio.pretas,
        ['e4 e5 Qh5 g6'],
      );
      await _abrir(tester, id);
      await esperarTexto(tester, 'conferir-titulo', '2 lances seus');
      await tester.tap(chave('conferir-comecar'));
      await ate(
        tester,
        'o fim da conferência',
        () => find.text('1 lance perde vantagem').evaluate().isNotEmpty,
      );
      expect(find.text('ERROS GRAVES (1)'), findsOneWidget);
      expect(find.textContaining('2… g6'), findsOneWidget);
      await _voltar(tester);
      await ate(tester, 'o motor fechado', () => fechados == 1);
      expect(abertos, 1);
      expect(pedidos, [true, false]);
      expect(registro.erros, isEmpty);
    } finally {
      desinstalar();
      await servico.fechar();
    }
  });
}
