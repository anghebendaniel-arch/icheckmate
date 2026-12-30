// O dono da comparação das partidas com os repertórios (C03): quando refaz, o
// que vale quando refaz duas vezes e o que acontece quando não dá certo.
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/app/comparacao_das_partidas.dart';
import 'package:icheckmate/app/minhas_partidas.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/app/registro_de_erros.dart';
import 'package:icheckmate/app/relatar_erro.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/diagnostico.dart';
import 'package:icheckmate/dominio/partida_online.dart';
import 'package:icheckmate/dominio/saidas_do_repertorio.dart';

import '../apoio/partidas_com_repertorio.dart';
import '../apoio/partidas_no_app.dart'
    show aberturasDeVerdade, criarRepertorios, guardadasDe;
import '../apoio/partidas_online_de_teste.dart';

/// Uma árvore que não abre, ou que só abre quando o teste deixa.
class _Arvores extends RepositorioDaArvore {
  _Arvores(super.banco);

  bool falha = false;
  Completer<void>? segurar;
  int leituras = 0;

  @override
  Stream<ArvoreDoRepertorio> observarArvore(int id) async* {
    leituras++;
    if (falha) throw StateError('disco');
    await segurar?.future;
    yield* super.observarArvore(id);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late BancoDoApp banco;
  late _Arvores arvores;
  late RegistroDeErros registro;
  late RedeFalsa rede;
  late MinhasPartidas partidas;
  late ComparacaoDasPartidasAberta dono;
  late bool contaFalha;
  late void Function() desligar;
  late Map<String, int> ids;

  Future<void> preparar(List<PartidaOnline> lista) async {
    banco = BancoDoApp(NativeDatabase.memory());
    ids = await criarRepertorios(banco, const [
      caroKannDasPartidas,
      italianaDasPartidas,
    ]);
    arvores = _Arvores(banco);
    registro = RegistroDeErros.emMemoria();
    desligar = instalarCapturadorDeErros(registro);
    rede = RedeFalsa();
    contaFalha = false;
    partidas = MinhasPartidas.emMemoria(
      preferencias: Preferencias.emMemoria()
        ..guardarContas({SiteDePartidas.chessCom: contaDeExemplo}),
      abrirConexao: rede.abrir,
      agora: hojeDosTestes,
      guardadas: guardadasDe(lista),
      foraDaTela: <P, R>(conta, pedido) async {
        if (contaFalha && pedido is PedidoDaComparacao) {
          throw StateError('sem memória');
        }
        return conta(pedido);
      },
    );
    await partidas.carregar((
      aberturas: () async => aberturasDeVerdade,
      lances: () async => throw StateError('não usa'),
    ));
    dono = ComparacaoDasPartidasAberta(
      partidas: partidas,
      repertorios: RepositorioDeRepertorios(banco),
      arvores: arvores,
    );
    registro.limpar();
  }

  tearDown(() async {
    dono.parar();
    desligar();
    await banco.close();
  });

  Future<void> pronto() async {
    while (dono.refazendo) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  test('compara ao começar, e só com o que está fora da lixeira', () async {
    await preparar(partidasComRepertorio());
    dono.comecar();
    expect((dono.refazendo, dono.retrato, dono.falhou), (true, null, false));
    await pronto();
    expect(dono.retrato!.comparacao.saidas, hasLength(quantasPassam));
    await RepositorioDeRepertorios(banco)
        .moverParaALixeira(ids[italianaDasPartidas.nome]!);
    final antes = dono.retrato;
    unawaited(dono.refazer());
    // As telas seguem com a anterior.
    expect((dono.refazendo, identical(dono.retrato, antes)), (true, true));
    await pronto();
    expect(dono.retrato!.comparacao.saidas.map((s) => s.repertorioId).toSet(), {
      ids[caroKannDasPartidas.nome],
    });
  });

  test('refazer duas vezes: vale só a última, e avisa uma vez', () async {
    await preparar(partidasComRepertorio());
    dono.comecar();
    await pronto();
    var avisos = 0;
    dono.addListener(() => avisos++);
    final segura = arvores.segurar = Completer();
    final primeira = dono.refazer();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    arvores.segurar = null;
    await arvores.gravarLance(
      ids[caroKannDasPartidas.nome]!,
      dono.retrato!.aba(QuemSaiu.voce).repetidas.first.linha.last.destino,
      'c8f5',
    );
    await dono.refazer();
    final certa = dono.retrato;
    expect(avisos, 1);
    segura.complete();
    await primeira;
    expect(avisos, 1);
    expect(identical(dono.retrato, certa), isTrue);
    expect(dono.refazendo, isFalse);
  });

  test('uma busca que termina refaz; depois de parar, nada', () async {
    await preparar(partidasComRepertorio());
    dono.comecar();
    await pronto();
    final nova = partida(
      lances: 'e4 c6 d4 d5 e5 Bf5',
      cor: caroKannDasPartidas.cor,
      data: DateTime.utc(2026, 12, 26, 15),
    );
    rede.porNoChessCom([...partidasComRepertorio(), nova]);
    await partidas.atualizar();
    await pronto();
    expect(dono.retrato!.comparacao.saidas, hasLength(quantasPassam + 1));
    dono.parar();
    final leituras = arvores.leituras;
    final ultimo = dono.retrato;
    await dono.refazer();
    expect(arvores.leituras, leituras);
    expect(dono.retrato, same(ultimo), reason: 'a aba o mostra na volta');
  });

  test('ao voltar, refaz sempre: o anterior fica, se as partidas são as '
      'mesmas; se mudaram, some', () async {
    await preparar(partidasComRepertorio());
    dono.comecar();
    await pronto();
    final antigo = dono.retrato;
    dono
      ..parar()
      ..comecar();
    expect((dono.refazendo, identical(dono.retrato, antigo)), (true, true));
    await pronto();
    expect(identical(dono.retrato, antigo), isFalse);

    dono.parar();
    rede.porNoChessCom([
      ...partidasComRepertorio(),
      partida(lances: 'e4 c6', data: DateTime.utc(2026, 12, 26, 15)),
    ]);
    await partidas.atualizar();
    expect(dono.retrato, isNotNull, reason: 'parada, nada muda');
    dono.comecar();
    expect((dono.refazendo, dono.retrato), (true, null));
    await pronto();
    expect(dono.retrato, isNotNull);
  });

  test('com duas telas, só para quando a última sai', () async {
    await preparar(partidasComRepertorio());
    dono
      ..comecar()
      ..comecar()
      ..parar();
    await pronto();
    expect(dono.retrato, isNotNull);
    final leituras = arvores.leituras;
    await dono.refazer();
    expect(arvores.leituras, greaterThan(leituras));
  });

  test('uma árvore que não abre e a conta que falha: no Diagnóstico, e a '
      'anterior fica', () async {
    await preparar(partidasComRepertorio());
    arvores.falha = true;
    dono.comecar();
    await pronto();
    expect((dono.falhou, dono.retrato), (true, null));
    expect(
      registro.erros[AreaDoDiagnostico.partidas],
      isNull,
      reason: 'é da área dos repertórios',
    );
    arvores.falha = false;
    await dono.refazer();
    expect(dono.falhou, isFalse);
    final certa = dono.retrato;
    contaFalha = true;
    await dono.refazer();
    expect((dono.falhou, identical(dono.retrato, certa)), (true, true));
    expect(
      registro.erros[AreaDoDiagnostico.partidas]!.acao,
      AcaoDoApp.compararComRepertorio,
    );
  });

  test('sem partidas, nem lê as árvores', () async {
    await preparar(const []);
    dono.comecar();
    expect((dono.refazendo, dono.retrato), (false, null));
    expect(arvores.leituras, 0);
  });
}
