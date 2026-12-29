import 'dart:async';

import 'package:flutter/widgets.dart';

import '../dominio/analise_guardada.dart';
import '../dominio/diagnostico.dart';
import '../dominio/erro_do_motor.dart';
import '../dominio/leitura_da_analise.dart';
import '../dominio/medidas_da_partida.dart';
import '../dominio/partida_online.dart';
import '../dominio/tabela_de_niveis.dart';
import '../l10n/app_localizations.dart';
import '../telas/analise_avisos.dart' show canaisDaAnalise;
import 'analise_em_segundo_plano.dart';
import 'arquivo_da_analise.dart';
import 'carregar_tabela_de_niveis.dart';
import 'minhas_partidas.dart';
import 'motor_de_analise.dart';
import 'relatar_erro.dart';
import 'servico_da_analise.dart';
import 'situacao_da_analise.dart';
import 'tela_acesa.dart';
import 'telas_da_analise.dart';

export 'situacao_da_analise.dart';

/// O dono da análise completa (C02b2), um só para o app: o Stockfish vê as
/// partidas de [MinhasPartidas.partidas], da mais nova para a mais velha, e sair
/// da tela não para nada. No main.dart, [AnaliseCompleta.doAparelho]; nos
/// testes, [AnaliseCompleta.emMemoria].
class AnaliseCompleta extends ChangeNotifier {
  AnaliseCompleta.doAparelho({
    required MinhasPartidas partidas,
    required MotorDeAnalise motor,
    required ManterTelaAcesa manterTelaAcesa,
  }) : this(
         partidas: partidas,
         motor: motor,
         arquivo: ArquivoDaAnalise(foraDaTela: MinhasPartidas.noutroIsolate),
         carregarTabela: carregarTabelaDeNiveisDosAssets,
         manterTelaAcesa: manterTelaAcesa,
         servico: ServicoDaAnaliseNoAndroid(
           canaisDaAnalise(lookupAppLocalizations(const Locale('pt'))),
         ),
       );

  /// Sem arquivo (testes e cenários).
  AnaliseCompleta.emMemoria({
    required MinhasPartidas partidas,
    required MotorDeAnalise motor,
    required Future<TabelaDeNiveis> Function() carregarTabela,
    ManterTelaAcesa manterTelaAcesa = _semTela,
    ServicoDaAnalise servico = const SemServicoDaAnalise(),
    AnaliseGuardada guardada = nenhumaAnalise,
  }) : this(
         partidas: partidas,
         motor: motor,
         arquivo: ArquivoDaAnalise(
           foraDaTela: partidas.foraDaTela,
           pasta: null,
         ),
         carregarTabela: carregarTabela,
         manterTelaAcesa: manterTelaAcesa,
         servico: servico,
         guardada: guardada,
       );

  @visibleForTesting
  AnaliseCompleta({
    required this.partidas,
    required this.motor,
    required this.arquivo,
    required this.carregarTabela,
    required ManterTelaAcesa manterTelaAcesa,
    this.servico = const SemServicoDaAnalise(),
    AnaliseGuardada guardada = nenhumaAnalise,
  }) : _telas = TelasDaAnalise(manterTelaAcesa: manterTelaAcesa),
       _vistas = {...guardada.vistas},
       _terminouEm = guardada.terminouEm {
    _fundo = AnaliseEmSegundoPlano(this, servico, aoMudar: _avisar);
    partidas.addListener(_aoMudarAsPartidas);
  }

  static Future<void> _semTela({required bool acesa}) async {}

  /// Entre uma gravação e a próxima, enquanto analisa.
  static const _entreGravacoes = Duration(seconds: 10);

  final MinhasPartidas partidas;
  final MotorDeAnalise motor;
  final ArquivoDaAnalise arquivo;
  final Future<TabelaDeNiveis> Function() carregarTabela;
  final ServicoDaAnalise servico;
  final TelasDaAnalise _telas;
  late final AnaliseEmSegundoPlano _fundo;

  // O que se sabe.

  /// As do arquivo e as de agora, pelo endereço; e as medidas de cada uma,
  /// calculadas uma vez.
  final Map<String, TextoDaVista> _vistas;
  final Map<String, ContagemDasMedidas> _medidas = {};

  /// As partidas que as contas daqui usam: as de [MinhasPartidas.partidas],
  /// depois de [_alinhar].
  List<PartidaOnline> _lista = const [];
  SomaDaAnalise _soma = SomaDaAnalise();
  RatingDaPessoa? _rating;

  int get total => _lista.length;

  /// As vistas entre as [total], também as que ficaram de fora das medidas.
  int get vistas => _quantasVistas;
  int _quantasVistas = 0;
  int get faltam => total - vistas;

  /// Quando a análise terminou pela última vez. Nula se nenhuma das vistas
  /// sobrou: a pessoa trocou de conta, e tudo começa de novo.
  DateTime? get terminouEm => vistas == 0 ? null : _terminouEm;
  DateTime? _terminouEm;

  TabelaDeNiveis? _tabela;
  bool get semTabela => _semTabela;
  bool _semTabela = false;

  /// Os números das telas; nula sem nenhuma partida nas medidas.
  LeituraDaAnalise? get leitura {
    final rating = _rating;
    if (rating == null || _soma.partidas == 0) return null;
    return _leitura ??= LeituraDaAnalise(_soma, rating, _tabela);
  }

  LeituraDaAnalise? _leitura;

  SituacaoDaAnalise get situacao {
    if (!_carregada) return SituacaoDaAnalise.abrindo;
    if (_ligada) return SituacaoDaAnalise.rodando;
    if (total < minimoParaAnalisar) return SituacaoDaAnalise.poucas;
    if (faltam == 0) return SituacaoDaAnalise.pronta;
    if (_falhou) return SituacaoDaAnalise.falhou;
    if (terminouEm != null) return SituacaoDaAnalise.novas;
    return vistas == 0 ? SituacaoDaAnalise.antes : SituacaoDaAnalise.parada;
  }

  bool _carregada = false;
  bool _falhou = false;

  /// Só as partidas inteiras contam, sem as pausas nem a vez das outras telas.
  Duration _gasto = Duration.zero;
  int _medidasNoTempo = 0;
  Duration get tempoQueResta =>
      tempoDaAnalise(faltam: faltam, vistas: _medidasNoTempo, gasto: _gasto);

  // Abrir.

  bool _pedida = false;
  Future<void>? _leituraDoArquivo;
  Future<void>? _abrindoTabela;
  Future<void>? _alinhando;

  /// Muda quando tudo é apagado: o que foi lido antes não vale mais.
  Object _edicao = Object();

  /// O arquivo e a tabela, na 1ª vez que "Minhas partidas" abre. Com as partidas
  /// ainda por ler, espera por elas.
  Future<void> pedir() async {
    _pedida = true;
    if (!partidas.carregado) return;
    await Future.wait([
      _leituraDoArquivo ??= _ler(),
      _abrindoTabela ??= _abrirTabela(),
    ]);
    await _alinhar();
  }

  Future<void> _ler() async {
    final edicao = _edicao;
    final guardada = await arquivo.ler();
    if (!identical(edicao, _edicao)) return;
    _vistas.addAll(guardada.vistas);
    _terminouEm ??= guardada.terminouEm;
  }

  /// Se não abriu, a próxima vez que a tela abre tenta de novo.
  Future<void> _abrirTabela() async {
    try {
      _tabela = await carregarTabela();
      _semTabela = false;
    } catch (erro, pilha) {
      _abrindoTabela = null;
      _semTabela = true;
      relatarErro(erro, pilha, AcaoDoApp.abrirTabelaDeNiveis);
    }
    _leitura = null;
  }

  void _aoMudarAsPartidas() {
    if (!_pedida || !partidas.carregado) return;
    if (!identical(partidas.partidas, _lista)) unawaited(pedir());
  }

  /// Passa a usar as partidas de agora. As já vistas que ainda não têm medidas
  /// são contadas fora da tela.
  Future<void> _alinhar() => _alinhando ??= () async {
    // O resto só depois de [_alinhando] guardar este Future.
    await null;
    try {
      while (!_carregada || !identical(partidas.partidas, _lista)) {
        final lista = partidas.partidas;
        final semMedidas = [
          for (final p in lista)
            if (_vistas.containsKey(p.endereco) &&
                !_medidas.containsKey(p.endereco))
              p,
        ];
        if (semMedidas.isNotEmpty) {
          final contadas = await _medir((
            partidas: semMedidas,
            vistas: {
              for (final p in semMedidas) p.endereco: _vistas[p.endereco]!,
            },
          ));
          for (final PartidaOnline(:endereco) in semMedidas) {
            // Apagada no meio, ou refeita se o texto não serve.
            if (!_vistas.containsKey(endereco)) continue;
            if (contadas[endereco] case final medidas?) {
              _medidas[endereco] = medidas;
            } else {
              _vistas.remove(endereco);
            }
          }
          if (!identical(lista, partidas.partidas)) continue;
        }
        _assumir(lista);
      }
    } finally {
      _alinhando = null;
    }
  }();

  Future<Map<String, ContagemDasMedidas>> _medir(
    ({List<PartidaOnline> partidas, Map<String, TextoDaVista> vistas}) pedido,
  ) async {
    try {
      return await partidas.foraDaTela(medirVistas, pedido);
    } catch (erro, pilha) {
      // Nada do que já foi visto se perde por falta de um isolate.
      relatarErro(erro, pilha, AcaoDoApp.lerAnalise);
      return medirVistas(pedido);
    }
  }

  void _assumir(List<PartidaOnline> lista) {
    _lista = lista;
    _rating = ratingDaPessoa(lista);
    _soma = SomaDaAnalise();
    _quantasVistas = 0;
    for (final partida in lista) {
      if (_medidas[partida.endereco] case final medidas?) {
        _contar(partida, medidas);
      }
    }
    _carregada = true;
    if (_ligada && total < minimoParaAnalisar) {
      _pararDeRodar();
    } else if (_emVista case (:final partida, :final pedido)
        when !lista.any((p) => p.endereco == partida.endereco)) {
      pedido.cancelar();
    }
    // As que faltavam saíram das 300.
    if (!_ligada && vistas > 0 && faltam == 0 && _terminouEm == null) {
      _terminouEm = partidas.agora();
      _porGravar = true;
      _gravar();
    }
    _mudou();
  }

  void _contar(PartidaOnline partida, ContagemDasMedidas medidas) {
    _quantasVistas++;
    if (_vistas[partida.endereco] != deFora) _soma.somar(partida, medidas);
  }

  // Analisar.

  bool _ligada = false;

  /// Só a última rodada começada vale; nula, nenhuma.
  Object? _rodada;
  ({PartidaOnline partida, PedidoDePartida pedido})? _emVista;
  AppLifecycleListener? _ciclo;

  /// "Começar", "Continuar", "Analisar" e "Tentar de novo".
  void comecar() {
    if (!_carregada || _ligada || total < minimoParaAnalisar || faltam == 0) {
      return;
    }
    if (vistas == 0) _terminouEm = null;
    _ligada = true;
    _falhou = false;
    _gravadoEm = partidas.agora();
    // Em segundo plano quem para e volta, se preciso, é o motor; daqui, só
    // guardar.
    _ciclo = AppLifecycleListener(onHide: _gravar);
    unawaited(_rodar(_rodada = Object()));
    _mudou();
  }

  void parar() {
    if (_ligada) _pararDeRodar();
  }

  void _pararDeRodar() {
    _ligada = false;
    _rodada = null;
    final emVista = _emVista;
    _emVista = null;
    emVista?.pedido.cancelar();
    _ciclo?.dispose();
    _ciclo = null;
    _gravar();
    if (!partidas.preferencias.motorLigado) unawaited(motor.desligarSemUso());
    _mudou();
  }

  Future<void> _rodar(Object esta) async {
    try {
      while (identical(esta, _rodada)) {
        final partida = _lista
            .where((p) => !_medidas.containsKey(p.endereco))
            .firstOrNull;
        if (partida == null) {
          _terminouEm = partidas.agora();
          _porGravar = true;
          return _pararDeRodar();
        }
        final TextoDaVista? texto;
        if (chavesDaPartida(partida) case final chaves?) {
          final pedido = motor.avaliarPartida(chaves);
          _emVista = (partida: partida, pedido: pedido);
          texto = await _ver(pedido);
          if (!identical(esta, _rodada)) return;
          _emVista = null;
        } else {
          texto = deFora;
        }
        // Cancelada: saiu das 300.
        if (texto != null) _registrar(partida, texto);
      }
    } catch (erro, pilha) {
      if (!identical(esta, _rodada)) return;
      relatarErro(erro, pilha, AcaoDoApp.analisarPosicao);
      _emVista = null;
      _falhou = true;
      _pararDeRodar();
    }
  }

  Future<TextoDaVista?> _ver(PedidoDePartida pedido) async {
    try {
      final avaliada = await pedido.avaliada;
      if (avaliada == null) return null;
      _gasto += avaliada.gasto;
      _medidasNoTempo++;
      return textoDaVista(avaliada.posicoes);
    } on ErroDoMotor catch (erro) {
      if (erro.codigo != const ErroDoMotor.posicaoRecusada().codigo) rethrow;
      return deFora;
    }
  }

  /// Conta como o arquivo contaria: o que não se lê fica de fora.
  void _registrar(PartidaOnline partida, TextoDaVista texto) {
    final PartidaOnline(:endereco) = partida;
    final medidas = medidasDaVista(partida, texto);
    _vistas[endereco] = medidas == null ? deFora : texto;
    _medidas[endereco] = medidas ?? nenhumaMedida;
    if (_lista.any((p) => p.endereco == endereco)) {
      _contar(partida, _medidas[endereco]!);
    }
    _porGravar = true;
    // Sem Timer. O relógio do aparelho pode andar para trás.
    if (partidas.agora().difference(_gravadoEm!).abs() >= _entreGravacoes) {
      _gravar();
    }
    _mudou();
  }

  // Guardar.

  /// Há resultado que o arquivo ainda não tem.
  bool _porGravar = false;
  DateTime? _gravadoEm;

  /// Sem as que saíram das 300. Com a lista vazia (as partidas ainda por ler, ou
  /// o arquivo delas estragado), nada é gravado.
  void _gravar() {
    if (!_porGravar || _lista.isEmpty) return;
    _porGravar = false;
    _gravadoEm = partidas.agora();
    final ficam = {
      for (final p in [..._lista, ...partidas.partidas]) p.endereco,
    };
    _vistas.removeWhere((endereco, _) => !ficam.contains(endereco));
    _medidas.removeWhere((endereco, _) => !ficam.contains(endereco));
    unawaited(arquivo.gravar((vistas: {..._vistas}, terminouEm: _terminouEm)));
  }

  /// Parte de "Apagar contas e partidas": para, espera a gravação em curso e
  /// apaga o arquivo.
  Future<void> apagar() {
    _porGravar = false;
    _edicao = Object();
    _vistas.clear();
    _medidas.clear();
    _soma = SomaDaAnalise();
    _quantasVistas = 0;
    _terminouEm = null;
    _falhou = false;
    _fundo.tirarAvisos();
    if (_ligada) {
      _pararDeRodar();
    } else {
      _mudou();
    }
    return arquivo.apagar();
  }

  // As telas dela, e o app fora da tela.

  /// O serviço do Android está ligado: a análise segue fora do app (C02b3).
  bool get podeSairDoApp => _fundo.ligado;

  /// A pessoa tocou numa notificação. Quem abre a análise chama [atenderToque].
  bool get toquePorAtender => _fundo.toquePorAtender;
  void atenderToque() => _fundo.atenderToque();

  /// Uma tela dela está na frente das outras.
  bool get naFrente => _telas.naFrente;

  /// [tela], da análise, entrou na frente ou saiu dela. A do aparelho fica acesa
  /// só com uma delas na frente e a análise rodando sem o serviço do Android.
  void telaNaFrente(Object tela, {required bool naFrente}) => _telas.mudar(
    tela,
    naFrente: naFrente,
    aoMudar: () {
      _fundo.naFrente = _telas.naFrente;
      _acenderOuNao();
    },
  );

  void _acenderOuNao() =>
      _telas.acenderOuNao(precisa: _ligada && _fundo.soNaTela);

  void _mudou() {
    _leitura = null;
    _fundo.conferir();
    _avisar();
  }

  void _avisar() {
    _acenderOuNao();
    notifyListeners();
  }

  @override
  void dispose() {
    partidas.removeListener(_aoMudarAsPartidas);
    _pararDeRodar();
    _fundo.fechar();
    super.dispose();
  }
}
