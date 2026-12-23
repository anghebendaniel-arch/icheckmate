import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dominio/diagnostico.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';

/// Um lance do estudo com o que é preciso para comentá-lo (P03), fixado
/// quando a tela o monta: a janela aberta por ele não relê a linha atual.
/// `numerado`: "3… Bc5".
typedef LanceAComentar = ({int id, String numerado, String? comentario});

/// O ícone no fim da linha de lances, para comentar o último: 40 × 40 dp, a
/// 4 dp da borda (na coluna das 🗑), na altura da 1ª linha de fichas.
class IconeDeComentar extends StatelessWidget {
  const IconeDeComentar({
    super.key,
    required this.numerado,
    required this.respiro,
    required this.aoTocar,
  });

  final String numerado;

  /// O espaço acima da 1ª linha de fichas.
  final double respiro;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    // A altura de uma ficha (fichas_da_linha.dart): texto de 13,5 sp e 1 dp
    // acima e abaixo; cresce com a fonte do sistema. O centro fica 1,75 dp
    // acima do centro dela, para o ícone não passar do fim do bloco e empurrar
    // o que vem embaixo.
    final ficha =
        MediaQuery.textScalerOf(context).scale(13.5) *
            (DefaultTextStyle.of(context).style.height ?? 1.43) +
        2;
    final topo = math.max(0.0, respiro + ficha / 2 - 1.75 - 20);
    return Padding(
      padding: EdgeInsets.only(top: topo, right: 4),
      child: IconButton(
        key: const Key('comentar'),
        tooltip: AppLocalizations.of(context).comentarLance(numerado),
        onPressed: aoTocar,
        icon: const Icon(Icons.comment_outlined),
        style: IconButton.styleFrom(
          fixedSize: const Size.square(40),
          minimumSize: const Size.square(40),
          iconSize: 20,
          padding: EdgeInsets.zero,
          foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}

/// O comentário do último lance, inteiro; tocar abre a janela para editar.
class QuadroDoComentario extends StatelessWidget {
  const QuadroDoComentario({
    super.key,
    required this.texto,
    required this.aoTocar,
  });

  final String texto;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    const cantos = BorderRadius.all(Radius.circular(10));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Material(
        color: cores.surfaceContainerHigh,
        borderRadius: cantos,
        child: InkWell(
          key: const Key('comentario'),
          onTap: aoTocar,
          borderRadius: cantos,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  // Na altura da 1ª linha do texto.
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.comment_outlined,
                    size: 16,
                    color: cores.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    texto,
                    style: TextStyle(fontSize: 14, color: cores.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// O começo do comentário de um lance guardado: [texto] já numa linha só.
class ComentarioNaLista extends StatelessWidget {
  const ComentarioNaLista({super.key, required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(Icons.comment_outlined, size: 12, color: cores.onSurfaceVariant),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            texto,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: cores.onSurface),
          ),
        ),
      ],
    );
  }
}

/// Abre a janela "Comentário de 3… Bc5". Só fecha por Cancelar, pelo voltar
/// do Android (os dois sem gravar) ou depois de gravar: tocar fora não fecha,
/// para não perder o texto, e o voltar pergunta antes se o texto mudou
/// (P03c). Se [gravar] falhar, o erro vai ao Diagnóstico e a janela fica
/// aberta, com o texto e o aviso no campo.
Future<void> mostrarJanelaDoComentario(
  BuildContext context, {
  required LanceAComentar lance,
  required Future<void> Function(String texto) gravar,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (context) => _JanelaDoComentario(lance: lance, gravar: gravar),
);

class _JanelaDoComentario extends StatefulWidget {
  const _JanelaDoComentario({required this.lance, required this.gravar});

  final LanceAComentar lance;
  final Future<void> Function(String texto) gravar;

  @override
  State<_JanelaDoComentario> createState() => _EstadoDaJanela();
}

class _EstadoDaJanela extends State<_JanelaDoComentario> {
  late final TextEditingController _texto = TextEditingController(
    text: widget.lance.comentario,
  );
  bool _gravando = false;
  bool _falhou = false;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  bool get _mudou => _texto.text != (widget.lance.comentario ?? '');

  void _cancelar() {
    if (!_gravando) fecharRota<void>(context);
  }

  /// O voltar do Android com o texto mudado.
  Future<void> _perguntar() async {
    final descartar = await showDialog<bool>(
      context: context,
      builder: (_) => const _PerguntaDeDescartar(),
    );
    if (descartar == true && mounted) fecharRota<void>(context);
  }

  Future<void> _salvar() async {
    // Dois toques antes do próximo quadro: o botão ainda parece ligado.
    if (_gravando) return;
    setState(() {
      _gravando = true;
      _falhou = false;
    });
    try {
      await widget.gravar(_texto.text);
      // A janela não fecha durante a gravação (PopScope): ainda está aberta.
      if (mounted) fecharRota<void>(context);
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.gravarComentario);
      if (!mounted) return;
      setState(() {
        _gravando = false;
        _falhou = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return PopScope(
      canPop: !_gravando && !_mudou,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu && !_gravando) unawaited(_perguntar());
      },
      child: AlertDialog(
        title: Text(textos.comentarioDoLance(widget.lance.numerado)),
        content: SingleChildScrollView(
          // O rótulo sobe 5 dp acima do campo; sem o espaço, a rolagem o corta
          // quando o teclado aperta a janela.
          padding: const EdgeInsets.only(top: 6),
          child: TextField(
            key: const Key('campo-comentario'),
            controller: _texto,
            autofocus: true,
            readOnly: _gravando,
            minLines: 4,
            maxLines: 8,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: textos.comentario,
              alignLabelWithHint: true,
              border: const OutlineInputBorder(),
              errorText: _falhou ? textos.naoFoiPossivelSalvar : null,
              errorMaxLines: 2,
            ),
            // Também refaz o canPop.
            onChanged: (_) => setState(() => _falhou = false),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _gravando ? null : _cancelar,
            child: Text(textos.cancelar),
          ),
          FilledButton(
            key: const Key('salvar-comentario'),
            onPressed: _gravando ? null : _salvar,
            child: Text(textos.salvar),
          ),
        ],
      ),
    );
  }
}

/// "Descartar o comentário?" (P03c): verdadeiro só em "Descartar".
class _PerguntaDeDescartar extends StatelessWidget {
  const _PerguntaDeDescartar();

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(textos.descartarOComentario),
      content: Text(textos.naoSeraSalvo),
      actions: [
        TextButton(
          onPressed: () => fecharRota(context, false),
          child: Text(textos.continuarEditando),
        ),
        TextButton(
          key: const Key('descartar-comentario'),
          onPressed: () => fecharRota(context, true),
          child: Text(textos.descartar),
        ),
      ],
    );
  }
}
