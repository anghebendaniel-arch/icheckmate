// parado_de_verdade (TEC-10), sem captura: com o medidor, o canal do processador e
// o Stockfish nativos, o app parado quase não usa o processador, e o Stockfish
// fecha sozinho e abre de novo no pedido seguinte. Chamado pelo main() de
// cenarios_parte_2_test.dart. O rodar.sh faz o Android dizer que o celular está quente
// (cmd thermalservice) e avisa por CALOR_SIMULADO se conseguiu.
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/arquivo_do_medidor.dart';
import 'package:icheckmate/app/canal_do_processador.dart';
import 'package:icheckmate/app/medidor.dart';
import 'package:icheckmate/app/medidor_do_aparelho.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/processo_do_stockfish.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dominio/escolhas_do_motor.dart';
import 'package:icheckmate/dominio/vigia_do_processador.dart';
import 'package:icheckmate/telas/partidas_aba.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multistockfish/multistockfish.dart' show StockfishPhase;

import 'apoio_dos_cenarios.dart';
import 'cenarios_da_montagem.dart';
import 'cenarios_de_aprender.dart';
import 'cenarios_do_motor.dart' show ProcessoVigiado, ate;

const _calorSimulado = bool.fromEnvironment('CALOR_SIMULADO');

/// Do app parado, em porcentagem de um núcleo; o mesmo do rodar.sh.
const _limite = 20;

/// Sem pumpAndSettle: com o Stockfish calculando, a tela não para.
Future<void> _ir(WidgetTester tester, String aba) async {
  await tester.tap(chave('aba-$aba'));
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void cenarioDoAppParado() {
  testWidgets('parado_de_verdade', (tester) async {
    // CT-256, CT-257 e CT-258. Um erro relatado reprova o cenário.
    final registro = RegistroDeErros.emMemoria();
    final desinstalar = instalarCapturadorDeErros(registro);
    ProcessoDoStockfish? ultimo;
    var abertos = 0;
    var fechados = 0;
    final servico = ServicoDoMotor(
      abrir: ({required aoLer, required aoMorrer}) async {
        final processo = await abrirStockfish(aoLer: aoLer, aoMorrer: aoMorrer);
        ultimo = processo;
        abertos++;
        return ProcessoVigiado(processo, () => fechados++);
      },
      semPedido: const Duration(seconds: 3),
    );
    final canal = CanalDoProcessadorDoAndroid();
    final medidor = MedidorDoAparelho(
      motor: servico,
      canal: canal,
      arquivo: ArquivoDoMedidor(pasta: null),
    )..comecar(buscandoPartidas: () => false);
    final antigaPolitica = binding.framePolicy;
    try {
      final inicio = await canal.medir();
      final ids = await comAberturas(
        tester,
        {'Caro-Kann Defense': (_) => 0},
        motor: servico,
        medidor: medidor,
        registro: registro,
        // Ligado: desligado, quem fecha o processo é a própria montagem ao sair.
        preferencias: Preferencias.emMemoria()
          ..motorLigado = true
          ..tempoDoMotor = TempoDeAnalise.cinco,
      );
      for (final aba in [
        'meus-treinos',
        'analise',
        'tabuleiro-livre',
        'configuracoes',
        'aprender',
      ]) {
        await _ir(tester, aba);
      }
      expect(find.byType(AbaDaAnalise, skipOffstage: false), findsOneWidget);

      await tocar(tester, 'aprender-${ids.single}');
      await esperarOsNiveis(tester);
      await tocar(tester, 'aprender-treinar');
      await esperar(tester, chave('relembrar-frase'));
      await relembrar(tester, ['c7c6']);
      await esperar(tester, chave('montagem-lance-novo'));
      await tocarNoPrimeiroMais(tester);
      expect(abertos, greaterThan(0));
      expect(
        medidor.hoje.value.tempos,
        contains(UsoDoMotor.aprender),
        reason: 'o tempo do Stockfish de verdade entra no dia',
      );
      while (chave('aba-aprender').hitTestable().evaluate().isEmpty) {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }

      await ate(
        tester,
        'as contas de Aprender',
        () => textoDe(tester, 'aprender-quanto-${ids.single}').endsWith('%'),
      );
      await ate(tester, 'o Stockfish fechado sozinho', () {
        return fechados == abertos;
      });
      expect(ultimo!.fase, StockfishPhase.exited);
      expect(servico.estado.value, motorFechado);

      // De fábrica, o teste descarta os quadros que o app pede sozinho, e um laço
      // de quadros passaria sem ser visto.
      binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
      await Future<void>.delayed(const Duration(seconds: 10));
      final antes = await canal.medir();
      await Future<void>.delayed(const Duration(seconds: 20));
      final depois = await canal.medir();
      binding.framePolicy = antigaPolitica;
      final porcento = porcentoEntre(antes, depois)!;
      debugPrint(
        'App parado: ${porcento.toStringAsFixed(1)}% de um núcleo em 20 s '
        '(limite: $_limite%).',
      );
      expect(porcento, lessThan(_limite));
      expect(depois.usado, greaterThan(inicio.usado));
      expect(fechados, abertos, reason: 'ninguém pediu o Stockfish');
      debugPrint('Calor lido: ${medidor.calor.value.name}.');
      if (_calorSimulado) {
        expect(medidor.calor.value, CalorDoCelular.quente);
      }

      // Outro pedido: abre de novo, sem outro toque.
      final ateAqui = abertos;
      await _ir(tester, 'tabuleiro-livre');
      await ate(
        tester,
        'o Stockfish aberto de novo',
        () =>
            abertos == ateAqui + 1 &&
            chave('motor-linha-0').evaluate().isNotEmpty,
      );
      expect(registro.erros, isEmpty);
    } finally {
      binding.framePolicy = antigaPolitica;
      desinstalar();
      medidor.fechar();
      await servico.fechar();
    }
  });
}
