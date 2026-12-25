import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/cursos_prontos.dart';
import '../app/relatar_erro.dart';
import '../dados/importacao_de_repertorio.dart';
import '../dados/repositorio_de_repertorios.dart';
import '../dominio/curso_pronto.dart';
import '../dominio/diagnostico.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'cartao_de_repertorio.dart';
import 'meus_treinos_estados.dart';
import 'prontos_cartao.dart';
import 'prontos_curso.dart';

/// "Repertórios prontos" (R05), em tela cheia: os cursos do catálogo, os de
/// brancas antes dos de pretas. Tocar num deles abre a tela do curso.
class TelaDosProntos extends StatefulWidget {
  const TelaDosProntos({
    super.key,
    required this.repertorios,
    required this.importacao,
    required this.aoAbrirEstudo,
  });

  final RepositorioDeRepertorios repertorios;
  final ImportacaoDeRepertorio importacao;

  /// Abre o estudo do repertório no lugar da lista e do curso.
  final void Function(int id) aoAbrirEstudo;

  @override
  State<TelaDosProntos> createState() => _EstadoDosProntos();
}

class _EstadoDosProntos extends State<TelaDosProntos> {
  /// Um Stream só da lista: o de Meus treinos só aceita uma escuta. Se o banco
  /// não abre, a lista fica sem as marcas, e o erro já vai ao Diagnóstico por
  /// Meus treinos.
  late final Stream<List<Repertorio>> _ativos = widget.repertorios
      .observarAtivos();

  /// Nulo enquanto lê.
  List<CursoPronto>? _cursos;
  bool _leu = false;
  bool _falhou = false;

  /// Uma tela de curso por vez (dois toques rápidos abrem uma só).
  bool _cursoAberto = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_leu) return;
    _leu = true;
    unawaited(_ler());
  }

  Future<void> _ler() async {
    try {
      final cursos = await carregarCatalogo(DefaultAssetBundle.of(context));
      if (mounted) setState(() => _cursos = cursos);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirProntos);
      if (mounted) setState(() => _falhou = true);
    }
  }

  Future<void> _abrirCurso(CursoPronto curso, List<Repertorio>? ativos) async {
    if (_cursoAberto) return;
    _cursoAberto = true;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TelaDoCurso(
          curso: curso,
          ativos: ativos,
          repertorios: widget.repertorios,
          importacao: widget.importacao,
          aoAbrirEstudo: widget.aoAbrirEstudo,
        ),
      ),
    );
    _cursoAberto = false;
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(textos.repertoriosProntos),
      ),
      body: SafeArea(
        child: switch (_cursos) {
          _ when _falhou => TextoNoCentro(textos.erroAoAbrirProntos),
          null => const SizedBox.shrink(),
          final cursos => StreamBuilder<List<Repertorio>>(
            stream: _ativos,
            builder: (context, retrato) => _lista(cursos, retrato.data),
          ),
        },
      ),
    );
  }

  Widget _lista(List<CursoPronto> cursos, List<Repertorio>? ativos) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final apoio = TextStyle(
      fontSize: 13.5,
      height: 19 / 13.5,
      color: cores.onSurfaceVariant,
    );
    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextoComDestaque(
            textos.apresentacaoDosProntos(textos.planosEmDestaque),
            destaque: textos.planosEmDestaque,
            estilo: apoio,
            estiloDoDestaque: TextStyle(
              fontWeight: FontWeight.w600,
              color: cores.onSurface,
            ),
          ),
        ),
        for (final cor in CorDoRepertorio.values) ...[
          _titulo(cor),
          for (final curso in cursos.where((c) => c.cor == cor))
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
              child: CartaoDoCurso(
                curso: curso,
                jaTem: repertorioDoCurso(curso, ativos ?? const []) != null,
                aoTocar: () => unawaited(_abrirCurso(curso, ativos)),
              ),
            ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 18, color: cores.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  textos.creditoDosProntos,
                  key: const Key('prontos-credito'),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: cores.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _titulo(CorDoRepertorio cor) {
    final textos = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          BolinhaDaCor(cor: cor),
          const SizedBox(width: 8),
          Expanded(
            child: TituloDosProntos(switch (cor) {
              CorDoRepertorio.brancas => textos.comAsBrancas,
              CorDoRepertorio.pretas => textos.comAsPretas,
            }),
          ),
        ],
      ),
    );
  }
}
