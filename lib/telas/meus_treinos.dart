import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/arquivos_do_aparelho.dart';
import '../app/conferencias.dart';
import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../app/relatar_erro.dart';
import '../dados/erros_do_banco.dart';
import '../dados/gravacao_da_montagem.dart';
import '../dados/importacao_de_repertorio.dart';
import '../dados/repositorio_da_arvore.dart';
import '../dados/repositorio_de_repertorios.dart';
import '../dados/repositorio_de_treinos.dart';
import '../dominio/aberturas.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/diagnostico.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'cartao_de_repertorio.dart';
import 'dialogo_de_repertorio.dart';
import 'estudo.dart';
import 'exportar_fluxo.dart';
import 'importar_fluxo.dart';
import 'menu_de_criar.dart';
import 'meus_treinos_estados.dart';
import 'meus_treinos_treinos.dart';
import 'prontos_fluxo.dart';

/// Meus treinos (R01): repertórios em cartões (capa e contagem desde a
/// R02b), pesquisa, filtro por cor, criar, montar com ajuda (R09b), importar
/// (P01b), repertórios prontos (R05), editar, exportar (P04) e mover para a lixeira com DESFAZER. Tocar no
/// cartão, criar, importar ou adicionar um pronto abre o estudo; a faixa da
/// Revisão do dia (T07) abre o treino. Pesquisa e filtro não são guardados.
class TelaMeusTreinos extends StatefulWidget {
  const TelaMeusTreinos({
    super.key,
    required this.repertorios,
    required this.arvores,
    required this.treinos,
    required this.importacao,
    required this.gravacaoDaMontagem,
    required this.escolherArquivo,
    required this.salvarArquivo,
    required this.preferencias,
    required this.motor,
    required this.conferencias,
    required this.carregarAberturas,
    required this.carregarBaseDeLances,
  });

  final RepositorioDeRepertorios repertorios;
  final RepositorioDaArvore arvores;
  final RepositorioDeTreinos treinos;
  final ImportacaoDeRepertorio importacao;
  final GravacaoDaMontagem gravacaoDaMontagem;
  final EscolherArquivo escolherArquivo;
  final SalvarArquivo salvarArquivo;
  final Preferencias preferencias;
  final MotorDeAnalise motor;
  final Conferencias conferencias;
  final Future<BaseDeAberturas> Function() carregarAberturas;
  final Future<BaseDeLances> Function() carregarBaseDeLances;

  @override
  State<TelaMeusTreinos> createState() => _TelaMeusTreinosState();
}

class _TelaMeusTreinosState extends State<TelaMeusTreinos>
    with TreinosDosCartoes {
  late final Stream<List<Repertorio>> _ativos = widget.repertorios
      .observarAtivos()
      .handleError((Object erro, StackTrace pilha) {
        relatarErro(erro, pilha, AcaoDoApp.abrirRepertorios);
        throw _falhaAoAbrir(erro);
      })
      .map((todos) {
        aoChegarLista();
        return todos;
      });

  /// Capa e contagem de cada repertório. Com falha, o erro vai ao capturador
  /// e os cartões ficam sem resumo (posição inicial, só a cor).
  late final Stream<Map<int, ResumoDaArvore>> _resumos = widget.arvores
      .observarResumos()
      .handleError((Object erro, StackTrace pilha) {
        relatarErro(erro, pilha, AcaoDoApp.abrirResumos);
        throw _falhaAoAbrir(erro);
      });

  final TextEditingController _pesquisa = TextEditingController();
  FiltroDeCor _filtro = FiltroDeCor.todos;

  /// O banco é de uma versão mais nova do app (TEC-03): sem "Criar".
  bool _bancoMaisNovo = false;

  /// Chamado na entrega do erro do Stream (fora do build).
  FalhaAoAbrirOBanco _falhaAoAbrir(Object erro) {
    final maisNovo = ehBancoDeVersaoMaior(erro);
    if (maisNovo && !_bancoMaisNovo && mounted) {
      setState(() => _bancoMaisNovo = true);
    }
    return FalhaAoAbrirOBanco(bancoMaisNovo: maisNovo);
  }

  @override
  void dispose() {
    _pesquisa.dispose();
    super.dispose();
  }

  void _avisar(SnackBar aviso) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(aviso);
  }

  void _avisarFalhaAoSalvar(Object erro, StackTrace pilha) {
    relatarErro(erro, pilha, AcaoDoApp.gravarRepertorio);
    if (!mounted) return;
    final textos = AppLocalizations.of(context);
    _avisar(SnackBar(content: Text(textos.naoFoiPossivelSalvar)));
  }

  /// O menu do botão "Criar".
  Future<void> _abrirMenuDeCriar(BuildContext botao) async {
    final opcao = await mostrarMenuDeCriar(botao);
    if (!mounted) return;
    switch (opcao) {
      case OpcaoDeCriar.novoRepertorio:
        await _criar();
      case OpcaoDeCriar.montarComAjuda:
        await montarComAjuda();
      case OpcaoDeCriar.prontos:
        await _abrirProntos();
      case OpcaoDeCriar.importarPgn:
        await _importar();
      case null:
    }
  }

  /// A lista, o curso e o estudo que ele abre são uma tela aberta só: de dentro
  /// da lista, [_abrirEstudo] não faria nada.
  Future<void> _abrirProntos() => abrirPorCima(
    () => abrirRepertoriosProntos(
      context,
      repertorios: widget.repertorios,
      importacao: widget.importacao,
      rotaDoEstudo: rotaDoEstudo,
    ),
  );

  Future<void> _importar() async {
    final id = await importarArquivoPgn(
      context,
      escolher: widget.escolherArquivo,
      importacao: widget.importacao,
    );
    if (id != null && mounted) await _abrirEstudo(id);
  }

  /// Criar grava e abre o estudo do repertório novo (o diálogo não muda).
  Future<void> _criar() async {
    int? criado;
    await mostrarDialogoDeRepertorio(
      context,
      gravar: (nome, descricao, cor) async {
        criado = await widget.repertorios.criar(
          nome: nome,
          descricao: descricao,
          cor: cor,
        );
      },
    );
    final id = criado;
    if (id != null && mounted) await _abrirEstudo(id);
  }

  Future<void> _abrirEstudo(int id) =>
      abrirPorCima(() => Navigator.of(context).push(rotaDoEstudo(id)));

  @override
  Route<void> rotaDoEstudo(int id, {bool treinar = false}) =>
      MaterialPageRoute<void>(
        builder: (_) => TelaDoEstudo(
          repertorioId: id,
          treinarAoAbrir: treinar,
          repertorios: widget.repertorios,
          arvores: widget.arvores,
          treinos: widget.treinos,
          salvarArquivo: widget.salvarArquivo,
          preferencias: widget.preferencias,
          motor: widget.motor,
          conferencias: widget.conferencias,
          carregarAberturas: widget.carregarAberturas,
        ),
      );

  Future<void> _editar(Repertorio r) => mostrarDialogoDeRepertorio(
    context,
    editando: r,
    gravar: (nome, descricao, _) =>
        widget.repertorios.editar(r.id, nome: nome, descricao: descricao),
  );

  /// O cartão não tem a árvore: ela é lida uma vez.
  Future<void> _exportar(Repertorio r) => exportarPgn(
    context,
    nome: r.nome,
    lerArvore: () => widget.arvores.observarArvore(r.id).first,
    salvar: widget.salvarArquivo,
    avisar: (texto) => _avisar(SnackBar(content: Text(texto))),
  );

  Future<void> _moverParaALixeira(Repertorio r) async {
    final textos = AppLocalizations.of(context);
    try {
      await widget.repertorios.moverParaALixeira(r.id);
    } catch (erro, pilha) {
      _avisarFalhaAoSalvar(erro, pilha);
      return;
    }
    if (!mounted) return;
    _avisar(
      SnackBar(
        content: Text(textos.foiParaALixeira(r.nome)),
        duration: const Duration(seconds: 5),
        // Com ação, o padrão do material_ui é não sumir sozinho.
        persist: false,
        action: SnackBarAction(
          label: textos.desfazer,
          onPressed: () => unawaited(_desfazer(r)),
        ),
      ),
    );
  }

  Future<void> _desfazer(Repertorio r) async {
    try {
      await widget.repertorios.desfazerLixeira(r.id);
    } catch (erro, pilha) {
      _avisarFalhaAoSalvar(erro, pilha);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(textos.meusTreinos),
        actions: [
          if (!_bancoMaisNovo)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Builder(
                builder: (botao) => FilledButton.tonalIcon(
                  key: const Key('criar-repertorio'),
                  onPressed: () => unawaited(_abrirMenuDeCriar(botao)),
                  icon: const Icon(Icons.add),
                  label: Text(textos.criar),
                ),
              ),
            ),
        ],
      ),
      // Os resumos por fora: o StreamBuilder deles não é remontado quando a
      // lista troca de vazia para cheia (o Stream só aceita uma escuta).
      body: StreamBuilder<Map<int, ResumoDaArvore>>(
        stream: _resumos,
        builder: (context, resumos) => StreamBuilder<List<Repertorio>>(
          stream: _ativos,
          builder: (context, retrato) {
            if (retrato.error case FalhaAoAbrirOBanco(:final bancoMaisNovo)) {
              return bancoMaisNovo
                  ? const AvisoDeBancoMaisNovo()
                  : TextoNoCentro(textos.naoFoiPossivelAbrir);
            }
            if (retrato.hasError) {
              return TextoNoCentro(textos.naoFoiPossivelAbrir);
            }
            final todos = retrato.data;
            if (todos == null) return const SizedBox.shrink();
            if (todos.isEmpty) {
              return SemRepertorios(
                aoVerProntos: () => unawaited(_abrirProntos()),
              );
            }
            return _lista(context, todos, resumos.data ?? const {});
          },
        ),
      ),
    );
  }

  Widget _lista(
    BuildContext context,
    List<Repertorio> todos,
    Map<int, ResumoDaArvore> resumos,
  ) {
    final textos = AppLocalizations.of(context);
    final achados = filtrarEOrdenar(
      todos,
      cor: _filtro,
      pesquisa: _pesquisa.text,
    );
    final semBusca =
        _filtro == FiltroDeCor.todos && _pesquisa.text.trim().isEmpty;
    final faixa = semBusca ? faixaDaRevisao(todos) : null;
    final antes = faixa == null ? 0 : 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
          child: SearchBar(
            key: const Key('pesquisa'),
            controller: _pesquisa,
            hintText: textos.pesquisar,
            leading: const Icon(Icons.search),
            elevation: const WidgetStatePropertyAll(0),
            constraints: const BoxConstraints(minHeight: 48, maxHeight: 48),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Wrap(
            spacing: 8,
            children: [
              _chip(FiltroDeCor.todos, textos.filtroTodos),
              _chip(FiltroDeCor.brancas, textos.brancas),
              _chip(FiltroDeCor.pretas, textos.pretas),
            ],
          ),
        ),
        Expanded(
          child: achados.isEmpty
              ? TextoNoCentro(textos.nenhumRepertorioEncontrado)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 16),
                  itemCount: achados.length + antes,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    if (faixa != null && i == 0) return faixa;
                    final r = achados[i - antes];
                    return CartaoDeRepertorio(
                      key: ValueKey(r.id),
                      repertorio: r,
                      resumo: resumos[r.id],
                      treinos: switch (treinosDosCartoes) {
                        final lidos? => lidos[r.id] ?? const ResumoDosTreinos(),
                        null => null,
                      },
                      agora: widget.treinos.agora(),
                      aoVerTreinos: () => unawaited(verTreinos(r)),
                      aoConferir: () => unawaited(conferir(r)),
                      aoTocar: () => unawaited(_abrirEstudo(r.id)),
                      aoEditar: () => unawaited(_editar(r)),
                      aoExportar: () => unawaited(_exportar(r)),
                      aoMoverParaALixeira: () =>
                          unawaited(_moverParaALixeira(r)),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _chip(FiltroDeCor filtro, String rotulo) => ChoiceChip(
    key: Key('filtro-${filtro.name}'),
    label: Text(rotulo),
    selected: _filtro == filtro,
    onSelected: (_) => setState(() => _filtro = filtro),
  );
}
