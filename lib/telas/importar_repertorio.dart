import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dados/importacao_de_repertorio.dart';
import '../dominio/diagnostico.dart';
import '../dominio/esperas_do_rei.dart';
import '../dominio/leitor_de_pgn.dart';
import '../dominio/nome_da_importacao.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'importar_planos.dart';
import 'importar_resumo.dart';
import 'tela_bloqueada.dart';

/// "Importar repertório" (P01b, P02), em tela cheia: o resumo do arquivo já
/// lido, os planos a trocar (R08b), o nome, a descrição e a cor, com a sugerida
/// marcada. Nada é gravado antes do "Importar", que fecha a tela com o id do
/// repertório novo.
class TelaDeImportar extends StatefulWidget {
  const TelaDeImportar({
    super.key,
    required this.nomeDoArquivo,
    required this.lido,
    required this.comPlanos,
    required this.importacao,
  });

  final String nomeDoArquivo;
  final PgnLido lido;

  /// Para cada cor em que há idas e voltas do rei a trocar, o arquivo com os
  /// planos no lugar delas (R08b).
  final Map<CorDoRepertorio, PgnComPlanos> comPlanos;
  final ImportacaoDeRepertorio importacao;

  @override
  State<TelaDeImportar> createState() => _EstadoDaImportacao();
}

class _EstadoDaImportacao extends State<TelaDeImportar> {
  late final TextEditingController _nome = TextEditingController(
    text: nomeInicialDaImportacao(
      evento: widget.lido.nome,
      nomeDoArquivo: widget.nomeDoArquivo,
    ),
  );
  final TextEditingController _descricao = TextEditingController();
  late CorDoRepertorio? _cor = widget.lido.corSugerida;

  /// A chave do cartão dos planos; vale enquanto a tela está aberta.
  bool _trocarPlanos = true;
  bool _gravando = false;
  bool _falhou = false;

  @override
  void dispose() {
    _nome.dispose();
    _descricao.dispose();
    super.dispose();
  }

  Future<void> _importar(CorDoRepertorio cor) async {
    // Dois toques antes do próximo quadro: o botão ainda parece ligado.
    if (_gravando) return;
    setState(() {
      _gravando = true;
      _falhou = false;
    });
    try {
      final id = await semSerCoberta(
        () => widget.importacao.importar(
          (_trocarPlanos ? widget.comPlanos[cor]?.lido : null) ?? widget.lido,
          nome: _nome.text,
          descricao: _descricao.text,
          cor: cor,
        ),
      );
      if (mounted) fecharRota<int>(context, id);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.importarRepertorio);
      if (!mounted) return;
      setState(() {
        _gravando = false;
        _falhou = true;
      });
    }
  }

  void _cancelar() {
    if (!_gravando) fecharRota<int>(context);
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return PopScope(
      canPop: !_gravando,
      child: Scaffold(
        appBar: AppBar(
          leading: const BackButton(),
          title: Text(textos.importarRepertorio),
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _conteudo(context, textos),
                ),
              ),
              _rodape(textos),
            ],
          ),
        ),
      ),
    );
  }

  Widget _conteudo(BuildContext context, AppLocalizations textos) {
    final cores = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              Icons.description_outlined,
              size: 20,
              color: cores.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.nomeDoArquivo,
                key: const Key('nome-do-arquivo'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, color: cores.onSurfaceVariant),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ResumoDoArquivo(lido: widget.lido),
        const SizedBox(height: 16),
        if (_cor case final cor?)
          if (widget.comPlanos[cor] case final planos?) ...[
            CartaoDosPlanos(
              planos: planos,
              cor: cor,
              ligado: _trocarPlanos,
              aoMudar: _gravando
                  ? null
                  : (ligado) => setState(() => _trocarPlanos = ligado),
            ),
            const SizedBox(height: 16),
          ],
        CamposDoRepertorio(
          nome: _nome,
          descricao: _descricao,
          somenteLeitura: _gravando,
          espaco: 16,
          aoMudar: () => setState(() {}),
        ),
        const SizedBox(height: 16),
        Text(
          textos.corDoRepertorio,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: cores.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        EscolhaDeCor(
          cor: _cor,
          aoEscolher: _gravando ? null : (cor) => setState(() => _cor = cor),
        ),
        const SizedBox(height: 8),
        LinhaDaSugestao(lido: widget.lido),
      ],
    );
  }

  /// "Cancelar" e "Importar", que não rolam, e o erro acima deles.
  Widget _rodape(AppLocalizations textos) {
    final cor = _cor;
    final pode =
        !_gravando &&
        cor != null &&
        nomeValido(_nome.text) &&
        descricaoValida(_descricao.text);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_falhou) ...[
            const LinhaDeErroAoSalvar(),
            const SizedBox(height: 8),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _gravando ? null : _cancelar,
                child: Text(textos.cancelar),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                key: const Key('importar'),
                onPressed: pode ? () => _importar(cor) : null,
                icon: _gravando
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
                label: Text(_gravando ? textos.importando : textos.importar),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
