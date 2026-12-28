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
import '../l10n/app_localizations.dart';
import 'configuracoes.dart';
import 'meus_treinos.dart';
import 'tabuleiro_livre.dart';

/// Barra de baixo com Meus treinos · Tabuleiro livre · Configurações. As 3
/// telas ficam montadas (IndexedStack): trocar de botão não perde o estado.
/// O "voltar" fora de Meus treinos volta para ela; em Meus treinos, fecha.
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
  int _aba = 0;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return PopScope(
      canPop: _aba == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _aba = 0);
      },
      child: Scaffold(
        // No Tabuleiro livre só a janela de colar abre o teclado: o tabuleiro
        // atrás dela não encolhe (P05). O Scaffold dele também desliga.
        resizeToAvoidBottomInset: _aba != 1,
        body: IndexedStack(
          index: _aba,
          children: [
            TelaMeusTreinos(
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
            ),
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
        bottomNavigationBar: NavigationBar(
          selectedIndex: _aba,
          onDestinationSelected: (aba) => setState(() => _aba = aba),
          destinations: [
            NavigationDestination(
              key: const Key('aba-meus-treinos'),
              icon: const Icon(Icons.menu_book_outlined),
              selectedIcon: const Icon(Icons.menu_book),
              label: textos.meusTreinos,
            ),
            NavigationDestination(
              key: const Key('aba-tabuleiro-livre'),
              icon: const Icon(Icons.grid_on_outlined),
              selectedIcon: const Icon(Icons.grid_on),
              label: textos.tabuleiroLivre,
            ),
            NavigationDestination(
              key: const Key('aba-configuracoes'),
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings),
              label: textos.configuracoes,
            ),
          ],
        ),
      ),
    );
  }
}
