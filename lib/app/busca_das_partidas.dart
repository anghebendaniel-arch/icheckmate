import '../dominio/busca_de_partidas.dart';
import '../dominio/diagnostico.dart';
import '../dominio/erro_da_rede.dart';
import '../dominio/leitura_de_partidas.dart';
import '../dominio/partida_online.dart';
import '../dominio/partidas_do_chess_com.dart';
import '../dominio/partidas_do_lichess.dart';
import 'arquivo_das_partidas.dart' show ForaDaTela;
import 'rede_das_partidas.dart';
import 'relatar_erro.dart';

/// A pessoa tocou em "Cancelar": nada do que chegou vale.
class BuscaCancelada implements Exception {
  const BuscaCancelada();
}

/// O que uma busca trouxe. [certas]: o que fica guardado de cada site que deu
/// certo, já junto com o que havia.
typedef FimDaBusca = ({
  PartidasGuardadas certas,
  int novas,
  List<AvisoDaBusca> avisos,
});

/// Uma busca, do toque ao fim dos dois sites (C02a). Nada é gravado aqui.
class BuscaDasPartidas {
  BuscaDasPartidas({
    required this.pedidas,
    required this.guardadas,
    required AbrirConexao abrirConexao,
    required this.foraDaTela,
    required this.aoAndar,
  }) : _conexao = abrirConexao();

  /// O nome de usuário em cada site, já conferido.
  final Map<SiteDePartidas, String> pedidas;
  final PartidasGuardadas guardadas;
  final ForaDaTela foraDaTela;
  final void Function(AndamentoDaBusca) aoAndar;
  final ConexaoDasPartidas _conexao;
  bool _cancelada = false;

  /// Fecha a conexão na hora: o pedido em curso termina com erro, que [buscar]
  /// espera e descarta.
  void cancelar() {
    _cancelada = true;
    _conexao.fechar();
  }

  /// Lança [BuscaCancelada] se a busca já não vale.
  void conferir() {
    if (_cancelada) throw const BuscaCancelada();
  }

  Future<FimDaBusca> buscar() async {
    final certas = <SiteDePartidas, PartidasDaConta>{};
    final avisos = <AvisoDaBusca>[];
    var novas = 0;
    try {
      for (final MapEntry(key: site, value: conta) in pedidas.entries) {
        AvisoDaBusca aviso(TipoDeAviso tipo) =>
            (tipo: tipo, site: site, conta: conta);
        try {
          final (:partidas, novas: doSite) = await _buscarNo(site, conta);
          conferir();
          if (partidas.isEmpty) {
            avisos.add(aviso(TipoDeAviso.nenhumaServe));
          } else {
            certas[site] = PartidasDaConta(nome: conta, partidas: partidas);
            novas += doSite;
          }
        } on _NomeNaoExiste {
          avisos.add(aviso(TipoDeAviso.nomeNaoExiste));
        } catch (erro, pilha) {
          conferir(); // o erro de uma conexão fechada pelo "Cancelar"
          relatarErro(erro, pilha, AcaoDoApp.buscarPartidas);
          avisos.add(aviso(_avisoDe(erro)));
        }
      }
    } finally {
      _conexao.fechar();
    }
    if (avisos.isEmpty && novas == 0) {
      avisos.add((tipo: TipoDeAviso.nenhumaNova, site: null, conta: null));
    }
    return (certas: certas, novas: novas, avisos: avisos);
  }

  static TipoDeAviso _avisoDe(Object erro) => switch (erro) {
    ErroDaRede(codigo: ErroDaRede.semInternet) => TipoDeAviso.semInternet,
    ErroDaRede(codigo: ErroDaRede.muitosPedidos) => TipoDeAviso.esperar,
    _ => TipoDeAviso.falhou,
  };

  Future<({List<PartidaOnline> partidas, int novas})> _buscarNo(
    SiteDePartidas site,
    String conta,
  ) async {
    aoAndar((site: site, mes: null, partidas: null, parte: 0));
    final guardada = guardadas[site];
    final ja = guardada != null && mesmaConta(guardada.nome, conta)
        ? guardada.partidas
        : const <PartidaOnline>[];
    final chegaram = switch (site) {
      SiteDePartidas.chessCom => await _doChessCom(conta, ja.firstOrNull),
      SiteDePartidas.lichess => await _doLichess(conta, ja.firstOrNull),
    };
    return juntarPartidas(ja, chegaram);
  }

  /// [pedir] a lista de um nome: 404 é o nome que não existe.
  Future<T> _doNome<T>(Future<T> Function() pedir) async {
    try {
      return await pedir();
    } on ErroDaRede catch (erro) {
      if (erro.codigo == const ErroDaRede.status(404).codigo) {
        throw const _NomeNaoExiste();
      }
      rethrow;
    }
  }

  /// Um mês de cada vez, esperando a resposta. [maisNova]: a guardada, ao
  /// atualizar.
  Future<List<PartidaOnline>> _doChessCom(
    String conta,
    PartidaOnline? maisNova,
  ) async {
    final lista = await _doNome(() => _conexao.mesesDoChessCom(conta));
    final meses = mesesALer(
      await foraDaTela(lerMesesDoChessCom, lista),
      ate: maisNova == null ? null : ultimoMesAAtualizar(maisNova),
    );
    final partidas = <PartidaOnline>[];
    final soma = _Soma();
    for (final (i, mes) in meses.indexed) {
      conferir();
      if (partidas.length >= limiteDePartidas) break;
      final tem = partidas.length;
      aoAndar((
        site: SiteDePartidas.chessCom,
        mes: mes.mes,
        partidas: maisNova == null ? tem : null,
        parte: maisNova == null ? tem / limiteDePartidas : i / meses.length,
      ));
      try {
        final bytes = await _conexao.mesDoChessCom(mes.endereco);
        conferir();
        final lido = await foraDaTela(lerMesDoChessCom, (
          bytes: bytes,
          nome: conta,
        ));
        soma.somar(lido);
        partidas.addAll(lido.partidas);
      } on ErroDaRede catch (erro) {
        if (!erro.naoExiste) rethrow; // só o mês sumiu: o seguinte
      }
    }
    soma.conferir();
    return partidas;
  }

  Future<List<PartidaOnline>> _doLichess(
    String conta,
    PartidaOnline? maisNova,
  ) async {
    void andar(int linhas) => aoAndar((
      site: SiteDePartidas.lichess,
      mes: null,
      partidas: maisNova == null ? linhas : null,
      parte: linhas >= limiteDePartidas ? 1 : linhas / limiteDePartidas,
    ));
    var avisadas = 0;
    andar(0);
    final bytes = await _doNome(
      () => _conexao.partidasDoLichess(
        conta,
        desde: maisNova == null ? null : desdeQuando(maisNova),
        aoChegar: (linhas) {
          if (_cancelada || linhas < avisadas + 10) return;
          andar(avisadas = linhas);
        },
      ),
    );
    conferir();
    final lido = await foraDaTela(lerPartidasDoLichess, (
      bytes: bytes,
      nome: conta,
    ));
    (_Soma()..somar(lido)).conferir();
    return lido.partidas;
  }
}

class _NomeNaoExiste implements Exception {
  const _NomeNaoExiste();
}

/// As contas da busca inteira de um site.
class _Soma {
  int _passaram = 0;
  int _lidas = 0;

  void somar(LeituraDePartidas leitura) {
    _passaram += leitura.passaram;
    _lidas += leitura.lidas;
  }

  /// Nenhuma das que passaram no filtro se lê: o site mudou a resposta.
  void conferir() {
    if (_passaram > 0 && _lidas == 0) {
      throw const ErroDaRede(ErroDaRede.respostaInvalida);
    }
  }
}
