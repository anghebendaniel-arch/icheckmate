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
import 'prontos_cartao.dart';
import 'prontos_rodape.dart';
import 'tela_bloqueada.dart';

/// Um repertório pronto (R05), em tela cheia: o que ele tem e, no rodapé,
/// "Adicionar aos meus treinos" ou, se a pessoa já o tem, abrir o dela.
class TelaDoCurso extends StatefulWidget {
  const TelaDoCurso({
    super.key,
    required this.curso,
    required this.ativos,
    required this.repertorios,
    required this.importacao,
    required this.aoAbrirEstudo,
  });

  final CursoPronto curso;

  /// O que a lista já sabia dos repertórios da pessoa (nulo: o banco ainda não
  /// tinha respondido). A tela continua acompanhando.
  final List<Repertorio>? ativos;
  final RepositorioDeRepertorios repertorios;
  final ImportacaoDeRepertorio importacao;
  final void Function(int id) aoAbrirEstudo;

  @override
  State<TelaDoCurso> createState() => _EstadoDoCurso();
}

class _EstadoDoCurso extends State<TelaDoCurso> {
  late final Stream<List<Repertorio>> _ativos = widget.repertorios
      .observarAtivos();

  UsoDoCurso _uso = UsoDoCurso.livre;

  /// O repertório da pessoa no toque em "Adicionar" ou em "Abrir o que já
  /// tenho". Dali em diante o rodapé não segue mais o banco: o repertório novo
  /// chega pelo Stream antes de o estudo cobrir a tela.
  Repertorio? _noToque;
  bool _falhou = false;

  Future<void> _adicionar(Repertorio? jaTem) async {
    // Dois toques antes do próximo quadro: o botão ainda parece ligado.
    if (_uso != UsoDoCurso.livre) return;
    setState(() {
      _uso = UsoDoCurso.adicionando;
      _noToque = jaTem;
      _falhou = false;
    });
    final textos = AppLocalizations.of(context);
    final int id;
    try {
      id = await semSerCoberta(
        () => adicionarCurso(
          widget.curso,
          origem: DefaultAssetBundle.of(context),
          importacao: widget.importacao,
          descricao: switch (widget.curso.origem) {
            OrigemDoCurso.openRep => textos.descricaoDoOpenRep,
            OrigemDoCurso.iCheckmate => textos.descricaoDoICheckmate,
          },
        ),
      );
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.adicionarPronto);
      if (!mounted) return;
      setState(() {
        _uso = UsoDoCurso.livre;
        _falhou = true;
      });
      return;
    }
    if (mounted) widget.aoAbrirEstudo(id);
  }

  void _abrir(Repertorio meu) {
    if (_uso != UsoDoCurso.livre) return;
    setState(() {
      _uso = UsoDoCurso.abrindo;
      _noToque = meu;
    });
    widget.aoAbrirEstudo(meu.id);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _uso != UsoDoCurso.adicionando,
      child: Scaffold(
        appBar: AppBar(
          leading: const BackButton(),
          title: Text(widget.curso.nome, overflow: TextOverflow.ellipsis),
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _ConteudoDoCurso(widget.curso),
                ),
              ),
              StreamBuilder<List<Repertorio>>(
                stream: _ativos,
                initialData: widget.ativos,
                builder: (context, retrato) {
                  final jaTem = _uso == UsoDoCurso.livre
                      ? repertorioDoCurso(
                          widget.curso,
                          retrato.data ?? const [],
                        )
                      : _noToque;
                  return RodapeDoCurso(
                    origem: widget.curso.origem,
                    jaTem: jaTem != null,
                    uso: _uso,
                    falhou: _falhou,
                    aoAdicionar: () => unawaited(_adicionar(jaTem)),
                    aoAbrir: () {
                      if (jaTem != null) _abrir(jaTem);
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// O que rola: capa, números, descrição e capítulos.
class _ConteudoDoCurso extends StatelessWidget {
  const _ConteudoDoCurso(this.curso);

  final CursoPronto curso;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CapaDoCurso(curso: curso, lado: 140),
            const SizedBox(width: 14),
            Expanded(child: _numeros(context)),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          curso.descricao,
          style: TextStyle(
            fontSize: 14,
            height: 20 / 14,
            color: cores.onSurface,
          ),
        ),
        const SizedBox(height: 20),
        TituloDosProntos(textos.oQueTemDentro),
        for (final (:titulo, :texto) in curso.capitulos) ...[
          const SizedBox(height: 10),
          Text(
            titulo,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: cores.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            texto,
            style: TextStyle(fontSize: 13, color: cores.onSurfaceVariant),
          ),
        ],
      ],
    );
  }

  Widget _numeros(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final estilo = TextStyle(fontSize: 14, color: cores.onSurface);
    Widget numero(String texto, int n) => TextoComDestaque(
      texto,
      destaque: '$n',
      estilo: estilo,
      estiloDoDestaque: const TextStyle(fontWeight: FontWeight.w500),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final linha in [
          Row(
            children: [
              BolinhaDaCor(cor: curso.cor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(switch (curso.cor) {
                  CorDoRepertorio.brancas => textos.brancasCom(curso.lances),
                  CorDoRepertorio.pretas => textos.pretasContra(curso.lances),
                }, style: estilo),
              ),
            ],
          ),
          EtiquetaDoNivel(curso.nivel),
          numero(textos.contagemDePosicoes(curso.posicoes), curso.posicoes),
          numero(
            textos.contagemDeLancesSeus(curso.lancesDaPessoa),
            curso.lancesDaPessoa,
          ),
          numero(
            textos.contagemDeExplicacoes(curso.explicacoes),
            curso.explicacoes,
          ),
          Row(
            children: [
              Icon(Icons.flag_outlined, size: 16, color: cores.primary),
              const SizedBox(width: 5),
              Expanded(
                child: numero(
                  textos.contagemDePlanos(curso.planos),
                  curso.planos,
                ),
              ),
            ],
          ),
        ])
          // Mais alta só com a fonte grande ou o texto em 2 linhas.
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 22),
            child: Align(
              alignment: Alignment.centerLeft,
              heightFactor: 1,
              child: linha,
            ),
          ),
      ],
    );
  }
}
