import 'package:material_ui/material_ui.dart';

import '../app/arquivos_do_aparelho.dart';
import '../app/conferencias.dart';
import '../app/analise_completa.dart';
import '../app/minhas_partidas.dart';
import '../app/motor_de_analise.dart';
import '../app/pagina_no_navegador.dart';
import '../app/preferencias.dart';
import '../app/registro_de_erros.dart';
import '../app/versao.dart';
import '../dados/gravacao_da_montagem.dart';
import '../dados/importacao_de_repertorio.dart';
import '../dados/repositorio_da_arvore.dart';
import '../dados/repositorio_de_repertorios.dart';
import '../dados/repositorio_de_treinos.dart';
import '../dominio/aberturas.dart';
import '../dominio/base_de_lances.dart';
import 'aprender_aba.dart';
import 'aprender_fluxo.dart';
import 'barra_de_baixo.dart';
import 'configuracoes.dart';
import 'meus_treinos.dart';
import 'meus_treinos_acoes.dart';
import 'partidas_aba.dart';
import 'partidas_fluxo.dart';
import 'tabuleiro_livre.dart';

/// Barra de baixo com Aprender · Treinar · Analisar · Tabuleiro · Ajustar
/// (R14c); o app abre em Treinar.
/// As telas ficam montadas (IndexedStack), as de Aprender e Analisar depois da 1ª
/// vez: trocar de botão não perde o estado.
/// O "voltar" fora de Treinar volta para ela; em Treinar, fecha.
class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({
    super.key,
    required this.repertorios,
    required this.arvores,
    required this.treinos,
    required this.importacao,
    required this.gravacaoDaMontagem,
    required this.escolherArquivo,
    required this.salvarArquivo,
    required this.abrirPagina,
    required this.carregarAberturas,
    required this.carregarBaseDeLances,
    required this.lerVersao,
    required this.registro,
    required this.preferencias,
    required this.motor,
    required this.conferencias,
    required this.partidas,
    required this.analise,
  });

  final RepositorioDeRepertorios repertorios;
  final RepositorioDaArvore arvores;
  final RepositorioDeTreinos treinos;
  final ImportacaoDeRepertorio importacao;
  final GravacaoDaMontagem gravacaoDaMontagem;
  final EscolherArquivo escolherArquivo;
  final SalvarArquivo salvarArquivo;
  final AbrirPagina abrirPagina;
  final Future<BaseDeAberturas> Function() carregarAberturas;
  final Future<BaseDeLances> Function() carregarBaseDeLances;
  final LeitorDeVersao lerVersao;
  final RegistroDeErros registro;
  final Preferencias preferencias;
  final MotorDeAnalise motor;
  final Conferencias conferencias;
  final MinhasPartidas partidas;
  final AnaliseCompleta analise;

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  AbaDoApp _aba = AbaDoApp.meusTreinos;

  /// Meus treinos sabe abrir o estudo, o treino e a montagem: os caminhos das
  /// abas Aprender e Analisar vêm de lá.
  final _treinos = GlobalKey<AcoesDosCartoes>();

  /// Nulo até a pessoa escolher a aba Aprender pela 1ª vez: antes, a base de
  /// lances não é lida nem os níveis são contados (R14).
  FluxoDeAprender? _aprender;

  /// Nulo até a pessoa escolher a aba Análise pela 1ª vez: antes, ela não é
  /// montada nem calcula nada (C02d).
  FluxoDasPartidas? _partidas;

  void _escolher(AbaDoApp aba) {
    if (aba == _aba) return;
    FocusManager.instance.primaryFocus?.unfocus(); // fecha o teclado
    setState(() {
      _aba = aba;
      if (aba == AbaDoApp.aprender) {
        _aprender ??= _treinos.currentState!.fluxoDeAprender;
      }
      if (aba == AbaDoApp.analise) {
        _partidas ??= _treinos.currentState!.fluxoDasPartidas;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _aba == AbaDoApp.meusTreinos,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _escolher(AbaDoApp.meusTreinos);
      },
      child: Scaffold(
        // No Tabuleiro livre só a janela de colar abre o teclado: o tabuleiro
        // atrás dela não encolhe (P05). O Scaffold dele também desliga.
        resizeToAvoidBottomInset: _aba != AbaDoApp.tabuleiroLivre,
        body: IndexedStack(
          index: _aba.index,
          // Na ordem de [AbaDoApp].
          children: [
            if (_aprender case final fluxo?)
              AbaDeAprender(fluxo: fluxo, escolhida: _aba == AbaDoApp.aprender)
            else
              const SizedBox.shrink(),
            TelaMeusTreinos(
              key: _treinos,
              repertorios: widget.repertorios,
              arvores: widget.arvores,
              treinos: widget.treinos,
              importacao: widget.importacao,
              gravacaoDaMontagem: widget.gravacaoDaMontagem,
              escolherArquivo: widget.escolherArquivo,
              salvarArquivo: widget.salvarArquivo,
              abrirPagina: widget.abrirPagina,
              preferencias: widget.preferencias,
              motor: widget.motor,
              conferencias: widget.conferencias,
              partidas: widget.partidas,
              analise: widget.analise,
              carregarAberturas: widget.carregarAberturas,
              carregarBaseDeLances: widget.carregarBaseDeLances,
              aoEscolherAnalise: () => _escolher(AbaDoApp.analise),
            ),

            if (_partidas case final fluxo?)
              AbaDaAnalise(fluxo: fluxo, escolhida: _aba == AbaDoApp.analise)
            else
              const SizedBox.shrink(),
            TelaTabuleiroLivre(
              carregarAberturas: widget.carregarAberturas,
              motor: widget.motor,
              preferencias: widget.preferencias,
            ),
            TelaConfiguracoes(
              lerVersao: widget.lerVersao,
              abrirPagina: widget.abrirPagina,
              registro: widget.registro,
              preferencias: widget.preferencias,
              partidas: widget.partidas,
              analise: widget.analise,
            ),
          ],
        ),
        bottomNavigationBar: BarraDeBaixo(aba: _aba, aoEscolher: _escolher),
      ),
    );
  }
}
