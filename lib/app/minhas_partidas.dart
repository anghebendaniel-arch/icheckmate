import 'dart:async';

import 'package:flutter/foundation.dart';

import '../dominio/aberturas.dart';
import '../dominio/analise_das_partidas.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/busca_de_partidas.dart';
import '../dominio/diagnostico.dart';
import '../dominio/partida_online.dart';
import 'arquivo_das_partidas.dart';
import 'busca_das_partidas.dart';
import 'preferencias.dart';
import 'rede_das_partidas.dart';
import 'relatar_erro.dart';
import 'versao.dart';

/// Os carregadores das bases que estão no ICheckmateApp: uma cópia só na memória.
typedef BasesDasPartidas = ({
  Future<BaseDeAberturas> Function() aberturas,
  Future<BaseDeLances> Function() lances,
});

/// O dono das partidas online e da busca delas (C02a), um só para o app: sair da
/// tela não para nada. Avisa Meus treinos, as telas das partidas e
/// Configurações. No main.dart, [MinhasPartidas.doAparelho]; nos testes,
/// [MinhasPartidas.emMemoria].
class MinhasPartidas extends ChangeNotifier {
  /// [preferencias]: as mesmas do app, onde ficam os nomes de usuário.
  MinhasPartidas.doAparelho({
    required Preferencias preferencias,
    required LeitorDeVersao lerVersao,
  }) : this(
         preferencias: preferencias,
         abrirConexao: () => ConexaoDeVerdade(lerVersao: lerVersao),
         arquivo: ArquivoDasPartidas(foraDaTela: noutroIsolate),
         foraDaTela: noutroIsolate,
         agora: DateTime.now,
       );

  /// Sem arquivo e, sem [abrirConexao], sem rede (testes e cenários). Nos testes
  /// de tela, as contas rodam na própria linha: o relógio deles é falso.
  MinhasPartidas.emMemoria({
    required Preferencias preferencias,
    AbrirConexao? abrirConexao,
    DateTime Function() agora = DateTime.now,
    PartidasGuardadas guardadas = const {},
    ForaDaTela foraDaTela = naMesmaLinha,
  }) : this(
         preferencias: preferencias,
         abrirConexao:
             abrirConexao ?? () => throw UnsupportedError('sem rede no teste'),
         arquivo: ArquivoDasPartidas.emMemoria(),
         foraDaTela: foraDaTela,
         agora: agora,
         guardadas: guardadas,
       );

  @visibleForTesting
  MinhasPartidas({
    required this.preferencias,
    required this.abrirConexao,
    required this.arquivo,
    required this.foraDaTela,
    required this.agora,
    this._guardadas = const {},
  });

  /// O do app e o dos cenários do emulador.
  static Future<R> noutroIsolate<Q, R>(R Function(Q) conta, Q pedido) =>
      compute(conta, pedido);

  final Preferencias preferencias;
  final AbrirConexao abrirConexao;
  final ArquivoDasPartidas arquivo;
  final ForaDaTela foraDaTela;

  /// O relógio do aparelho; fixo nos testes, por causa do ano nas datas.
  final DateTime Function() agora;

  PartidasGuardadas _guardadas;
  Future<void>? _leitura;
  BasesDasPartidas? _bases;

  /// O arquivo já foi lido.
  bool get carregado => _carregado;
  bool _carregado = false;

  /// Uma vez, quando o app abre. O nome do arquivo tem de ser o das
  /// preferências: num celular novo, os nomes voltam pelo backup, e as partidas
  /// não.
  Future<void> carregar(BasesDasPartidas bases) {
    _bases = bases;
    return _leitura ??= () async {
      final lidas = {..._guardadas, ...await arquivo.ler()};
      final contas = preferencias.contas;
      _trocar({
        for (final MapEntry(key: site, value: conta) in lidas.entries)
          if (mesmaConta(contas[site] ?? '', conta.nome)) site: conta,
      });
      _carregado = true;
      notifyListeners();
    }();
  }

  /// Os nomes de usuário que já deram certo.
  Map<SiteDePartidas, String> get contas => preferencias.contas;

  /// As que as telas usam: as mais novas dos dois sites juntos.
  List<PartidaOnline> get partidas => _partidas;
  List<PartidaOnline> _partidas = const [];

  /// Todas as do aparelho.
  int get total =>
      _guardadas.values.fold(0, (soma, c) => soma + c.partidas.length);

  void _trocar(PartidasGuardadas novas) {
    _guardadas = novas;
    _partidas = asMaisNovas(novas.values.expand((c) => c.partidas));
    _analise = null;
  }

  // Os cálculos.

  AnaliseDasPartidas? _analise;
  Future<void>? _analisando;

  /// A das [partidas]; nula enquanto não chega.
  AnaliseDasPartidas? get analise => _analise;

  /// Calcula, se ainda falta: uma vez por conjunto de partidas. Se uma base não
  /// abriu, abrir a tela de novo tenta outra vez.
  Future<void> pedirAnalise() => _analisando ??= () async {
    try {
      while (_partidas.isNotEmpty && !_completa(_analise)) {
        final de = _partidas;
        final feita = await _analisar(de);
        // Uma busca pode ter trocado as partidas no meio.
        if (!identical(de, _partidas)) continue;
        _analise = feita;
        notifyListeners();
        break;
      }
    } finally {
      _analisando = null;
    }
  }();

  static bool _completa(AnaliseDasPartidas? a) =>
      a != null && a.aberturas != null && a.comTeoria;

  Future<AnaliseDasPartidas> _analisar(List<PartidaOnline> partidas) async =>
      foraDaTela(analisarPartidas, (
        partidas: partidas,
        aberturas: await _base(_bases!.aberturas, AcaoDoApp.carregarAberturas),
        lances: await _base(_bases!.lances, AcaoDoApp.abrirBaseDeLances),
      ));

  static Future<T?> _base<T>(
    Future<T> Function() carregar,
    AcaoDoApp acao,
  ) async {
    try {
      return await carregar();
    } catch (erro, pilha) {
      relatarErro(erro, pilha, acao);
      return null;
    }
  }

  // A busca.

  BuscaDasPartidas? _busca;
  bool get buscando => _busca != null;

  /// Nulo sem busca.
  AndamentoDaBusca? get andamento => _andamento;
  AndamentoDaBusca? _andamento;

  /// Os da última busca: ficam até a seguinte.
  List<AvisoDaBusca> get avisos => _avisos;
  List<AvisoDaBusca> _avisos = const [];

  /// Os nomes da busca em curso ou da que falhou, para a tela das contas.
  Map<SiteDePartidas, String>? get tentadas => _tentadas;
  Map<SiteDePartidas, String>? _tentadas;

  /// Quantas buscas já deram certo em todos os sites pedidos: a tela das contas
  /// fecha quando este número muda.
  int get buscasCertas => _buscasCertas;
  int _buscasCertas = 0;

  /// A última busca que deu certo não trouxe nenhuma partida nova.
  bool get nenhumaNova => _avisos.any((a) => a.tipo == TipoDeAviso.nenhumaNova);

  /// Uma busca por vez: durante uma, não faz nada. [pedidas]: nomes já limpos e
  /// válidos, só dos campos preenchidos. Termina quando a busca acaba; a
  /// cancelada, quando o pedido que estava no meio termina.
  Future<void> buscar(Map<SiteDePartidas, String> pedidas) async {
    if (buscando || !_carregado || pedidas.isEmpty) return;
    await _buscar({
      for (final site in SiteDePartidas.values) site: ?pedidas[site],
    });
  }

  /// As mesmas contas de novo.
  Future<void> atualizar() => buscar(contas);

  Future<void> _buscar(Map<SiteDePartidas, String> pedidas) async {
    final busca = _busca = BuscaDasPartidas(
      pedidas: pedidas,
      guardadas: _guardadas,
      abrirConexao: abrirConexao,
      foraDaTela: foraDaTela,
      aoAndar: (andamento) {
        _andamento = andamento;
        notifyListeners();
      },
    );
    _avisos = const [];
    _tentadas = pedidas;
    try {
      final fim = await busca.buscar();
      await _guardar(busca, fim);
    } on BuscaCancelada {
      return; // [cancelar] já arrumou tudo
    } catch (erro, pilha) {
      if (!identical(_busca, busca)) return;
      relatarErro(erro, pilha, AcaoDoApp.buscarPartidas);
      _avisos = [(tipo: TipoDeAviso.falhou, site: null, conta: null)];
    }
    _busca = null;
    _andamento = null;
    notifyListeners();
  }

  /// Uma gravação só, com o que deu certo. A análise das partidas novas vem
  /// antes, e "Cancelar" ainda vale durante ela.
  Future<void> _guardar(BuscaDasPartidas busca, FimDaBusca fim) async {
    final (:certas, novas: _, :avisos) = fim;
    if (certas.isNotEmpty) {
      final pedidas = busca.pedidas;
      final novas = depoisDaBusca(
        _guardadas,
        pedidas: pedidas.keys.toSet(),
        certas: certas,
      );
      final partidas = asMaisNovas(novas.values.expand((c) => c.partidas));
      final analise = await _analisar(partidas);
      busca.conferir();
      final contasDeAntes = contas;
      _trocar(novas);
      _partidas = partidas;
      _analise = analise;
      // O arquivo antes dos nomes: se o app fechar entre os dois, os nomes não
      // batem, e valem as contas sem partidas.
      unawaited(arquivo.gravar(novas));
      preferencias.guardarContas({
        for (final site in SiteDePartidas.values)
          site:
              ?certas[site]?.nome ??
              (pedidas.containsKey(site) ? contasDeAntes[site] : null),
      });
    }
    _avisos = avisos;
    if (certas.length == busca.pedidas.length) {
      _tentadas = null;
      _buscasCertas++;
    }
  }

  /// Na hora, e nada do que chegou vale, também o site que já tinha terminado.
  void cancelar() {
    final busca = _busca;
    if (busca == null) return;
    busca.cancelar();
    _busca = null;
    _andamento = null;
    _tentadas = null;
    notifyListeners();
  }

  /// A tela das contas fechou: os nomes que falharam não voltam a ela.
  void esquecerTentadas() {
    if (!buscando) _tentadas = null;
  }

  /// Quantas vezes a pessoa apagou tudo: a aba Análise volta às contas, com os
  /// campos vazios, quando este número muda.
  int get vezesApagadas => _vezesApagadas;
  int _vezesApagadas = 0;

  /// Os nomes, as partidas e os avisos. Busca em curso é cancelada antes.
  Future<void> apagar() async {
    cancelar();
    _vezesApagadas++;
    _avisos = const [];
    _tentadas = null;
    _trocar(const {});
    preferencias.guardarContas(const {});
    notifyListeners();
    await arquivo.apagar();
  }
}
