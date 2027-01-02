// Cenários da análise completa das partidas (C02b2): capturas 142 a 151, 175 e
// 176 (o sinal e a pausa por calor, TEC-10), com o motor e o medidor falsos, partidas inventadas (test/apoio/analise_de_teste.dart) e uma
// tabela de teste; e analise_de_verdade, sem captura, com o Stockfish nativo e a
// tabela de verdade; e servico_de_verdade (C02b3), sem captura, com o serviço do
// Android que segue com o app fora da tela. Nas capturas ele é falso, e está
// ligado. Chamados pelo main() de cenarios_parte_2_test.dart. Do Android, usam
// só o toque, o voltar, a captura, o Stockfish e o serviço; nada é digitado.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/analise_completa.dart';
import 'package:icheckmate/app/arquivo_da_analise.dart';
import 'package:icheckmate/app/carregar_tabela_de_niveis.dart';
import 'package:icheckmate/app/medidor.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/motor_de_analise.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/processo_do_stockfish.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/app/servico_da_analise.dart';
import 'package:icheckmate/dominio/analise_guardada.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/escolhas_do_motor.dart';
import 'package:icheckmate/dominio/medidas_da_partida.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/analise_linha.dart';
import 'package:material_ui/material_ui.dart';

import '../test/apoio/analise_de_teste.dart';
import '../test/apoio/esperado_do_stockfish.dart';
import '../test/apoio/medidor_falso.dart';
import '../test/apoio/motor_falso.dart';
import '../test/apoio/partidas_do_stockfish.dart';
import '../test/apoio/partidas_online_de_teste.dart';
import '../test/apoio/servico_da_analise_falso.dart';
import '../test/apoio/tabela_de_niveis_de_teste.dart';
import 'apoio_dos_cenarios.dart';
import 'cenarios_da_montagem.dart' show comRating;
import 'cenarios_do_motor.dart' show ProcessoVigiado, ate;

/// As de [partidas], de cada site, com a conta de exemplo.
MinhasPartidas _comEstas(
  List<PartidaOnline> partidas,
  Preferencias preferencias,
) {
  final guardadas = {
    for (final site in SiteDePartidas.values)
      if (partidas.any((p) => p.site == site))
        site: PartidasDaConta(
          nome: contaDeExemplo,
          partidas: partidas.where((p) => p.site == site).toList(),
        ),
  };
  preferencias.guardarContas({
    for (final site in guardadas.keys) site: contaDeExemplo,
  });
  return MinhasPartidas.emMemoria(
    preferencias: preferencias,
    abrirConexao: RedeFalsa().abrir,
    agora: hojeDosTestes,
    guardadas: guardadas,
    foraDaTela: MinhasPartidas.noutroIsolate,
  );
}

/// Com um repertório criado, abre a aba Análise.
Future<void> _abrirAAba(WidgetTester tester, AppDoCenario app) async {
  final id = await app.repertorios.criar(
    nome: 'Abert. Inglesa',
    descricao: '',
    cor: CorDoRepertorio.brancas,
  );
  await esperar(tester, chave('cartao-$id'));
  await tocar(tester, 'aba-analise');
}

/// O resumo das 120 partidas inventadas; o motor falso para depois de
/// [segurarDepoisDe] delas.
Future<MotorFalso> _abrirOResumo(
  WidgetTester tester, {
  int? segurarDepoisDe,
  MedidorFalso? medidor,
}) async {
  final oMedidor = medidor ?? MedidorFalso();
  final preferencias = comRating(FaixaDeRating.de1400a1599);
  final motor = MotorFalso(
    responderTudo: true,
    centipeoes: centipeoesInventados,
    partidasAteSegurar: segurarDepoisDe,
  );
  final partidas = _comEstas(partidasDaAnalise(), preferencias);
  final app = await abrirApp(
    tester,
    preferencias: preferencias,
    motor: motor,
    partidas: partidas,
    analise: AnaliseCompleta.emMemoria(
      partidas: partidas,
      motor: motor,
      carregarTabela: () async => tabelaDaAnalise,
      servico: ServicoDaAnaliseFalso(),
      calor: oMedidor.calor,
    ),
    medidor: oMedidor,
  );
  await _abrirAAba(tester, app);
  // Os cálculos, noutro isolate, com as bases de verdade.
  await esperar(tester, chave('cartao-do-resultado'));
  await esperar(tester, chave('nenhuma-passou'));
  return motor;
}

/// "Começar" ou "Continuar", até o fim.
Future<void> _ateOFim(WidgetTester tester, String botao) async {
  await tocar(tester, botao);
  await ate(
    tester,
    'o fim da análise',
    // Um texto de várias partes: `textoDe` não o lê.
    () => find.textContaining('analisadas hoje').evaluate().isNotEmpty,
  );
  await tester.pumpAndSettle();
}

Future<void> _tocarRolando(WidgetTester tester, String nome) async {
  await tester.ensureVisible(chave(nome));
  await tester.pumpAndSettle();
  await tocar(tester, nome);
}

/// Os de [icone] nas linhas do cartão das medidas.
Finder _simbolos(IconData icone) => find.descendant(
  of: find.byType(LinhaDaMedida),
  matching: find.byIcon(icone),
);

Future<void> _voltar(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void cenariosDaAnalise() {
  testWidgets('142-analise-cartao, 143-analise-comecar, 144-analise-no-meio, '
      '175-sinal-no-analisar, 176-analise-pausada, 145-analise-pronta, 146-analise-pronta-embaixo e '
      '150-analise-cartao-pronto', (tester) async {
    // CT-196 (sem o Tabuleiro livre), CT-197 (sem fechar), CT-198, CT-253 e
    // CT-254.
    final medidor = MedidorFalso();
    final motor = await _abrirOResumo(
      tester,
      segurarDepoisDe: 40,
      medidor: medidor,
    );
    expect(chave('cartao-da-analise').hitTestable(), findsOneWidget);
    await capturar(tester, '142-analise-cartao');

    await tocar(tester, 'cartao-da-analise');
    await esperar(tester, chave('analise-comecar'));
    await capturar(tester, '143-analise-comecar');

    await tocar(tester, 'analise-comecar');
    await ate(
      tester,
      '40 partidas prontas',
      () =>
          chave('analise-parar').evaluate().isNotEmpty &&
          textoDe(tester, 'analise-titulo') == '40 de 120 partidas',
    );
    expect([
      for (final medida in MedidaDaPartida.values)
        if (chave('regua-${medida.name}').evaluate().isNotEmpty) medida,
    ], isNotEmpty);
    expect(find.text('poucas partidas'), findsWidgets);
    expect(find.textContaining('Pode sair do app.'), findsOneWidget);
    await capturar(tester, '144-analise-no-meio');

    await _voltar(tester);
    await tocar(tester, 'aba-aprender');
    await esperar(tester, chave('aprender-primeira'));
    expect(textoDe(tester, 'sinal-da-analise'), '33%');
    await capturar(tester, '175-sinal-no-analisar');
    await tocar(tester, 'aba-analise');
    await tocar(tester, 'cartao-da-analise');
    medidor.calor.value = CalorDoCelular.quente;
    await esperarTexto(
      tester,
      'analise-tempo',
      'Pausada: o celular está quente. Volta sozinha quando ele esfriar.',
    );
    expect(textoDe(tester, 'analise-titulo'), '40 de 120 partidas');
    await capturar(tester, '176-analise-pausada');
    medidor.calor.value = CalorDoCelular.normal;
    await esperar(tester, find.textContaining('Pode sair do app.'));

    await tocar(tester, 'analise-parar');
    expect(textoDe(tester, 'analise-titulo'), 'Parado em 40 de 120 partidas');
    expect(chave('sinal-da-analise'), findsNothing);
    motor.partidasAteSegurar = null;
    await _ateOFim(tester, 'analise-continuar');
    // Uma frase ruim e pelo menos uma boa, e os três símbolos no cartão.
    for (final icone in [Icons.trending_up, Icons.check, Icons.trending_down]) {
      expect(_simbolos(icone), findsWidgets);
    }
    await capturar(tester, '145-analise-pronta');

    await Scrollable.ensureVisible(tester.element(chave('grupo-momentos')));
    await tester.pumpAndSettle();
    await capturar(tester, '146-analise-pronta-embaixo');

    await _voltar(tester);
    await capturar(tester, '150-analise-cartao-pronto');
  });

  testWidgets('147-analise-abertura, 148-analise-converter e '
      '149-analise-como-funciona', (tester) async {
    // CT-199.
    await _abrirOResumo(tester);
    await tocar(tester, 'cartao-da-analise');
    await esperar(tester, chave('analise-comecar'));
    await _ateOFim(tester, 'analise-comecar');
    await _tocarRolando(tester, 'medida-abertura');
    expect(chave('medida-brancas'), findsOneWidget);
    expect(chave('medida-pretas'), findsOneWidget);
    await capturar(tester, '147-analise-abertura');
    await _voltar(tester);
    await _tocarRolando(tester, 'medida-converter');
    await capturar(tester, '148-analise-converter');
    await _voltar(tester);
    await tocar(tester, 'analise-ajuda');
    await capturar(tester, '149-analise-como-funciona');
  });

  testWidgets('151-analise-escuro', (tester) async {
    temaEscuro(tester);
    await _abrirOResumo(tester);
    await tocar(tester, 'cartao-da-analise');
    await esperar(tester, chave('analise-comecar'));
    await _ateOFim(tester, 'analise-comecar');
    await capturar(tester, '151-analise-escuro');
  });

  testWidgets('analise_de_verdade', (tester) async {
    // CT-196, sem captura: o Stockfish nativo dá, posição por posição, os
    // números da ferramenta de níveis, também com o do Tabuleiro livre ligado no
    // meio. Um erro relatado reprova o cenário.
    final registro = RegistroDeErros.emMemoria();
    final desinstalar = instalarCapturadorDeErros(registro);
    var abertos = 0;
    var fechados = 0;
    final servico = ServicoDoMotor(
      abrir: ({required aoLer, required aoMorrer}) async {
        final processo = await abrirStockfish(aoLer: aoLer, aoMorrer: aoMorrer);
        abertos++;
        return ProcessoVigiado(processo, () => fechados++);
      },
    );
    final pasta = Directory.systemTemp.createTempSync('analise');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final preferencias = Preferencias.emMemoria()
      ..tempoDoMotor = TempoDeAnalise.cinco;
    final partidas = _comEstas(partidasDoStockfish, preferencias);
    final analise = AnaliseCompleta(
      partidas: partidas,
      motor: servico,
      arquivo: ArquivoDaAnalise(
        foraDaTela: MinhasPartidas.noutroIsolate,
        pasta: () async => pasta,
      ),
      carregarTabela: carregarTabelaDeNiveisDosAssets,
      manterTelaAcesa: ({required acesa}) async {},
    );
    try {
      final app = await abrirApp(
        tester,
        motor: servico,
        registro: registro,
        preferencias: preferencias,
        partidas: partidas,
        analise: analise,
      );
      await _abrirAAba(tester, app);
      await esperar(tester, chave('cartao-da-analise'));
      await tocar(tester, 'cartao-da-analise');
      await esperar(tester, chave('analise-comecar'));
      await tester.tap(chave('analise-comecar'));
      await ate(tester, '4 partidas prontas', () => analise.vistas >= 4);

      await _voltar(tester);
      await _voltar(tester);
      await abrirTabuleiroLivre(tester);
      expect(analise.faltam, greaterThan(0));
      await tester.tap(chave('motor'));
      await ate(
        tester,
        'a 1ª linha do Tabuleiro livre',
        () => chave('motor-linha-0').evaluate().isNotEmpty,
      );
      await tester.tap(chave('motor'));
      await tester.pump();
      expect(analise.situacao, SituacaoDaAnalise.rodando);
      final antes = analise.vistas;
      expect(antes, lessThan(partidasDoStockfish.length));
      // Uma de cada vez: 60 s para cada partida.
      for (var n = antes + 1; n <= partidasDoStockfish.length; n++) {
        await ate(tester, 'a partida $n', () => analise.vistas >= n);
      }
      expect(analise.situacao, SituacaoDaAnalise.pronta);
      expect(analise.semTabela, isFalse);
      // Com o motor das telas desligado, o processo que só ela usava fecha.
      await ate(tester, 'o motor fechado', () => fechados == abertos);

      var guardada = nenhumaAnalise;
      final arquivo = File('${pasta.path}/$nomeDoArquivoDaAnalise');
      await ate(tester, 'o arquivo', arquivo.existsSync);
      for (var i = 0; i < 100 && guardada.terminouEm == null; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        guardada = analiseDoJson(await arquivo.readAsString());
      }
      expect(guardada.vistas, hasLength(partidasDoStockfish.length));
      for (final (n, partida) in partidasDoStockfish.indexed) {
        final vistas = posicoesDoTexto(guardada.vistas[partida.endereco]!);
        final esperadas = posicoesDoTexto(esperadoDoStockfish[n]);
        expect(vistas, hasLength(esperadas.length), reason: 'partida $n');
        for (final (i, vista) in vistas.indexed) {
          expect(
            (vista.avaliacao, vista.linha.firstOrNull),
            (esperadas[i].avaliacao, esperadas[i].linha.firstOrNull),
            reason: 'partida $n, posição $i',
          );
        }
      }
      expect(registro.erros, isEmpty);
    } finally {
      desinstalar();
      await servico.fechar();
    }
  });

  testWidgets('servico_de_verdade', (tester) async {
    // CT-213, sem captura: o serviço do Android liga, atualiza e desliga. Sem
    // pedir a permissão, e com o app na tela: fora dela não há quadros, e o
    // cenário travaria.
    const servico = ServicoDaAnaliseNoAndroid((
      andamento: 'Andamento da análise',
      pronta: 'Análise pronta',
    ));
    AndamentoDaAnalise com(int vistas) => (
      titulo: 'Analisando as suas partidas',
      texto: '$vistas de 300',
      vistas: vistas,
      total: 300,
      parar: 'Parar',
      parou: (titulo: 'A análise parou em $vistas de 300', texto: ''),
    );
    // O Android tira o serviço da lista um instante depois.
    Future<void> parado() async {
      for (var i = 0; i < 50; i++) {
        if (await servico.situacao() == 'parado') return;
        await tester.pump(const Duration(milliseconds: 100));
      }
      fail('o serviço não parou');
    }

    await tester.pumpWidget(const SizedBox.shrink());
    addTearDown(servico.desligar);
    await parado();
    expect(await servico.ligar(com(1)), isTrue);
    expect(await servico.situacao(), 'em_primeiro_plano');
    await servico.atualizar(com(2));
    expect(await servico.situacao(), 'em_primeiro_plano');
    await servico.desligar();
    await parado();
    // Depois de parar, atualizar não o traz de volta.
    await servico.atualizar(com(3));
    await parado();

    // Liga e desliga em seguida, antes de o Android responder.
    final ligando = servico.ligar(com(4));
    await servico.desligar();
    expect(await ligando, isFalse);
    await parado();
  });
}
