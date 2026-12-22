import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dados/erros_do_banco.dart';
import '../dados/repositorio_da_arvore.dart';
import '../dados/repositorio_de_repertorios.dart';
import '../dominio/aberturas.dart';
import '../dominio/diagnostico.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'cartao_de_repertorio.dart';
import 'dialogo_de_repertorio.dart';
import 'estudo.dart';

/// Meus treinos (R01): repertórios em cartões (capa e contagem desde a
/// R02b), pesquisa, filtro por cor, criar, editar e mover para a lixeira com
/// DESFAZER. Tocar no cartão, ou criar, abre o estudo. Pesquisa e filtro não
/// são guardados.
class TelaMeusTreinos extends StatefulWidget {
  const TelaMeusTreinos({
    super.key,
    required this.repertorios,
    required this.arvores,
    required this.carregarAberturas,
  });

  final RepositorioDeRepertorios repertorios;
  final RepositorioDaArvore arvores;
  final Future<BaseDeAberturas> Function() carregarAberturas;

  @override
  State<TelaMeusTreinos> createState() => _TelaMeusTreinosState();
}

class _TelaMeusTreinosState extends State<TelaMeusTreinos> {
  late final Stream<List<Repertorio>> _ativos = widget.repertorios
      .observarAtivos()
      .handleError((Object erro, StackTrace pilha) {
        relatarErro(erro, pilha, AcaoDoApp.abrirRepertorios);
        throw _falhaAoAbrir(erro);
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
  _FalhaAoAbrir _falhaAoAbrir(Object erro) {
    final maisNovo = ehBancoDeVersaoMaior(erro);
    if (maisNovo && !_bancoMaisNovo && mounted) {
      setState(() => _bancoMaisNovo = true);
    }
    return _FalhaAoAbrir(bancoMaisNovo: maisNovo);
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

  /// Um estudo aberto por vez (dois toques rápidos no cartão abrem um só).
  bool _estudoAberto = false;

  Future<void> _abrirEstudo(int id) async {
    if (_estudoAberto) return;
    _estudoAberto = true;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    try {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TelaDoEstudo(
            repertorioId: id,
            repertorios: widget.repertorios,
            arvores: widget.arvores,
            carregarAberturas: widget.carregarAberturas,
          ),
        ),
      );
    } finally {
      _estudoAberto = false;
    }
  }

  Future<void> _editar(Repertorio r) => mostrarDialogoDeRepertorio(
    context,
    editando: r,
    gravar: (nome, descricao, _) =>
        widget.repertorios.editar(r.id, nome: nome, descricao: descricao),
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
              child: FilledButton.tonalIcon(
                key: const Key('criar-repertorio'),
                onPressed: () => unawaited(_criar()),
                icon: const Icon(Icons.add),
                label: Text(textos.criar),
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
            if (retrato.error case _FalhaAoAbrir(:final bancoMaisNovo)) {
              return bancoMaisNovo
                  ? const _BancoMaisNovo()
                  : _TextoNoCentro(textos.naoFoiPossivelAbrir);
            }
            if (retrato.hasError) {
              return _TextoNoCentro(textos.naoFoiPossivelAbrir);
            }
            final todos = retrato.data;
            if (todos == null) return const SizedBox.shrink();
            if (todos.isEmpty) return const _Vazio();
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
              ? _TextoNoCentro(textos.nenhumRepertorioEncontrado)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 16),
                  itemCount: achados.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final r = achados[i];
                    return CartaoDeRepertorio(
                      key: ValueKey(r.id),
                      repertorio: r,
                      resumo: resumos[r.id],
                      aoTocar: () => unawaited(_abrirEstudo(r.id)),
                      aoEditar: () => unawaited(_editar(r)),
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

/// O banco não abriu (repertórios ou resumos): o erro já foi ao
/// Diagnóstico. [bancoMaisNovo]: o arquivo é de uma versão mais nova do app.
class _FalhaAoAbrir implements Exception {
  const _FalhaAoAbrir({required this.bancoMaisNovo});

  final bool bancoMaisNovo;
}

/// Banco gravado por uma versão mais nova do app: "Atualize o iCheckmate".
class _BancoMaisNovo extends StatelessWidget {
  const _BancoMaisNovo();

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.system_update,
              size: 44,
              color: tema.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              textos.atualizeOICheckmate,
              key: const Key('banco-mais-novo'),
              style: const TextStyle(fontSize: 20),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              textos.bancoMaisNovo,
              style: TextStyle(
                fontSize: 15,
                color: tema.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _TextoNoCentro extends StatelessWidget {
  const _TextoNoCentro(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        texto,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    ),
  );
}

/// Sem repertórios fora da lixeira.
class _Vazio extends StatelessWidget {
  const _Vazio();

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Opacity(
              opacity: 0.55,
              child: MiniTabuleiro(lado: 120, cor: CorDoRepertorio.brancas),
            ),
            const SizedBox(height: 16),
            Text(
              textos.nenhumRepertorioAinda,
              style: tema.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              textos.toqueEmCriar,
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
