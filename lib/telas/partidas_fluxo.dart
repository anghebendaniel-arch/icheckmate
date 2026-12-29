// O caminho de "Minhas partidas" (C02a): as contas ou o resumo, as aberturas,
// uma abertura e, dela, o estudo ou a montagem. Tudo por cima de Meus treinos.
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/analise_completa.dart';
import '../app/comparacao_das_partidas.dart';
import '../app/minhas_partidas.dart';
import '../app/motor_de_analise.dart';
import '../app/pagina_no_navegador.dart';
import '../app/preferencias.dart';
import '../app/relatar_erro.dart';
import '../dados/repositorio_da_arvore.dart';
import '../dados/repositorio_de_repertorios.dart';
import '../dominio/aberturas.dart';
import '../dominio/aberturas_das_partidas.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/conta_do_comeco.dart';
import '../dominio/diagnostico.dart';
import '../dominio/medidas_da_partida.dart';
import '../dominio/rating_dos_adversarios.dart';
import '../dominio/repertorio.dart';
import '../dominio/repertorio_da_abertura.dart';
import '../l10n/app_localizations.dart';
import 'analise_detalhe.dart';
import 'analise_tela.dart';
import 'campos_do_repertorio.dart';
import 'montagem_fluxo.dart';
import 'partidas_abertura.dart';
import 'partidas_aberturas.dart';
import 'partidas_contas.dart';
import 'partidas_resumo.dart';
import 'treinos_fluxo.dart';

/// O botão de uma abertura. [abrir] nulo: apagado. Termina quando a pessoa está
/// de volta.
typedef BotaoDaAbertura = ({
  bool treina,
  Future<void> Function(BuildContext)? abrir,
});

class FluxoDasPartidas {
  FluxoDasPartidas({
    required this.partidas,
    required this.analise,
    required this.repertorios,
    required this.arvores,
    required this.preferencias,
    required this.montagem,
    required this.carregarBaseDeLances,
    required this.carregarAberturas,
    required this.motor,
    required this.rotaDoEstudo,
    required this.fluxoDosTreinos,
    required this.abrirPagina,
  });

  final MinhasPartidas partidas;
  final AnaliseCompleta analise;
  final RepositorioDeRepertorios repertorios;
  final RepositorioDaArvore arvores;
  final Preferencias preferencias;
  final FluxoDaMontagem montagem;
  final Future<BaseDeLances> Function() carregarBaseDeLances;
  final Future<BaseDeAberturas> Function() carregarAberturas;
  final MotorDeAnalise motor;
  final Route<void> Function(int id, {required bool treinar}) rotaDoEstudo;

  /// O estudo, o treino, guardar e a montagem de um repertório (C03).
  final FluxoDosTreinos Function(Repertorio) fluxoDosTreinos;

  /// O navegador, para a partida no site (C03).
  final AbrirPagina abrirPagina;

  /// As partidas comparadas com os repertórios (C03): trabalha enquanto a
  /// [TelaDasPartidas] está aberta.
  late final comparacao = ComparacaoDasPartidasAberta(
    partidas: partidas,
    repertorios: repertorios,
    arvores: arvores,
  );

  /// A [TelaDasPartidas] deste fluxo.
  Route<void>? _rota;
  bool get naFrente => _rota?.isCurrent ?? false;

  /// O toque numa notificação da análise (C02b3): a [TelaDasPartidas] a abre, uma
  /// vez, assim que souber se há partidas.
  final analisePedida = ValueNotifier(false);

  /// [porCima]: também com outra tela aberta por cima da de [context].
  Future<void> abrir(BuildContext context, {bool porCima = false}) async {
    if (!porCima && !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    await Navigator.of(context).push(
      _rota = MaterialPageRoute<void>(
        builder: (_) => TelaDasPartidas(fluxo: this),
      ),
    );
  }

  /// Por cima do resumo: terminada a busca, fecha, e ele já é o novo.
  void abrirContas(BuildContext context) =>
      unawaited(abrirContasDe(context, partidas));

  void abrirAberturas(BuildContext context) {
    if (partidas.analise case final analise?) {
      unawaited(
        abrirTela(context, TelaDasAberturas(fluxo: this, analise: analise)),
      );
    }
  }

  /// A análise completa e uma medida dela (C02b2).
  void abrirAnalise(BuildContext context) =>
      unawaited(abrirTela(context, TelaDaAnalise(fluxo: this)));
  void abrirMedida(BuildContext context, MedidaDaPartida medida) =>
      unawaited(abrirTela(context, TelaDaMedida(fluxo: this, medida: medida)));

  void abrirAbertura(
    BuildContext context,
    AberturaJogada abertura,
    double media,
  ) => unawaited(
    abrirTela(
      context,
      TelaDaAbertura(fluxo: this, abertura: abertura, media: media),
    ),
  );

  /// Dois toques rápidos abrem uma tela só.
  static Future<void> abrirTela(BuildContext context, Widget tela) async {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => tela));
  }

  /// "Treinar", se algum repertório treina a posição da abertura; senão,
  /// "Montar com ajuda".
  Future<BotaoDaAbertura> decidir(AberturaJogada abertura) async {
    if (await _queTreina(abertura) case final repertorio?) {
      return (
        treina: true,
        abrir: (BuildContext context) =>
            Navigator.of(context)
                .push(rotaDoEstudo(repertorio.id, treinar: true)),
      );
    }
    return (treina: false, abrir: await _montar(abertura));
  }

  /// Se a leitura falha, vale "Montar com ajuda".
  Future<Repertorio?> _queTreina(AberturaJogada abertura) async {
    try {
      return repertorioDaAbertura({
        for (final r in await repertorios.observarAtivos().first)
          if (r.cor == abertura.cor)
            r: await arvores.observarArvore(r.id).first,
      }, abertura.chave);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirRepertorio);
      return null;
    }
  }

  /// Nulo nos mesmos casos em que "Começar de outra posição" apaga "Começar",
  /// sem uma linha que se possa guardar ou sem a base.
  Future<Future<void> Function(BuildContext)?> _montar(
    AberturaJogada abertura,
  ) async {
    final linha = abertura.linha;
    if (linha == null) return null;
    final BaseDeLances base;
    try {
      base = await carregarBaseDeLances();
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirBaseDeLances);
      return null;
    }
    final comeco = ComecoDaMontagem(
      nome: nomeSugerido(abertura.nomeDaPosicao, linha.map((l) => l.san)),
      cor: abertura.cor,
      lances: linha,
    );
    final consulta = ConsultaDaBase(
      base,
      preferencias.ratingDosAdversarios ?? ratingDeFabrica,
    );
    final conta = contarOComeco(consulta, linha, abertura.cor);
    if (conta.pergunta == null || !nomeValido(comeco.nome)) return null;
    return (BuildContext context) => montagem.daPosicao(context, comeco, base);
  }
}

/// As contas por cima de outra tela, que fecham quando a busca dá certo. `true`:
/// fecharam assim.
Future<bool> abrirContasDe(
  BuildContext context,
  MinhasPartidas partidas,
) async {
  if (!(ModalRoute.of(context)?.isCurrent ?? false)) return false;
  return await Navigator.of(context).push(
        MaterialPageRoute<bool>(
          builder: (context) => TelaDasContas(
            partidas: partidas,
            aoTerminar: () => fecharRota(context, true),
          ),
        ),
      ) ??
      false;
}

/// "Minhas partidas" aberta de Meus treinos: sem partidas guardadas, as contas;
/// com partidas, o resumo. As contas viram o resumo só quando a busca dá certo
/// em todos os sites pedidos.
class TelaDasPartidas extends StatefulWidget {
  const TelaDasPartidas({super.key, required this.fluxo});

  final FluxoDasPartidas fluxo;

  @override
  State<TelaDasPartidas> createState() => _TelaDasPartidasState();
}

class _TelaDasPartidasState extends State<TelaDasPartidas> {
  MinhasPartidas get _partidas => widget.fluxo.partidas;

  /// Nulo enquanto o arquivo é lido.
  bool? _noResumo;

  @override
  void initState() {
    super.initState();
    _escolher();
    _partidas.addListener(_aoMudar);
    widget.fluxo.analisePedida.addListener(_abrirAnalise);
    _abrirAnalise();
    widget.fluxo.comparacao.comecar();
  }

  @override
  void dispose() {
    _partidas.removeListener(_aoMudar);
    widget.fluxo.analisePedida.removeListener(_abrirAnalise);
    widget.fluxo.comparacao.parar();
    super.dispose();
  }

  void _escolher() {
    if (_partidas.carregado) _noResumo ??= _partidas.partidas.isNotEmpty;
  }

  void _aoMudar() {
    if (_noResumo != null) return;
    setState(_escolher);
    _abrirAnalise();
  }

  /// Sem partidas, ficam as contas, e o pedido não vale mais.
  void _abrirAnalise() {
    final FluxoDasPartidas(:analisePedida, :abrirAnalise) = widget.fluxo;
    if (!analisePedida.value || _noResumo == null) return;
    analisePedida.value = false;
    if (!_noResumo!) return;
    // Depois do 1º quadro do resumo.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) abrirAnalise(context);
      })
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => switch (_noResumo) {
    null => Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).minhasPartidas)),
    ),
    true => ResumoDasPartidas(fluxo: widget.fluxo),
    false => TelaDasContas(
      partidas: _partidas,
      aoTerminar: () => setState(() => _noResumo = true),
    ),
  };
}
