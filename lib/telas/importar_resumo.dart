import 'package:material_ui/material_ui.dart';

import '../dominio/leitor_de_pgn.dart';
import '../l10n/app_localizations.dart';

/// O cartão da tela de importar (P01b): posições, comentários, transposições
/// e, se houver, os avisos, fechados até um toque.
class ResumoDoArquivo extends StatefulWidget {
  const ResumoDoArquivo({super.key, required this.lido});

  final PgnLido lido;

  @override
  State<ResumoDoArquivo> createState() => _EstadoDoResumo();
}

class _EstadoDoResumo extends State<ResumoDoArquivo> {
  bool _aberto = false;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final lido = widget.lido;
    final comentarios = lido.lances.where((l) => l.comentario != null).length;
    final transposicoes = lido.posicoesComMaisDeUmCaminho;
    return Material(
      color: cores.surfaceContainerLow,
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              textos.contagemDePosicoes(lido.totalDePosicoes),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: cores.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            _LinhaComIcone(
              Icons.comment_outlined,
              textos.contagemDeComentarios(comentarios),
              tamanho: 14,
            ),
            if (transposicoes > 0) ...[
              const SizedBox(height: 6),
              _LinhaComIcone(
                Icons.swap_horiz,
                textos.transposicoesJuntadas(transposicoes),
                tamanho: 14,
              ),
            ],
            if (lido.avisos.isNotEmpty) ..._avisos(context, textos),
          ],
        ),
      ),
    );
  }

  List<Widget> _avisos(BuildContext context, AppLocalizations textos) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;
    final corDoAviso = tema.brightness == Brightness.dark
        ? const Color(0xFFFFB95C)
        : const Color(0xFF8C5000);
    return [
      const SizedBox(height: 10),
      Divider(height: 1, thickness: 1, color: cores.outlineVariant),
      InkWell(
        key: const Key('avisos'),
        onTap: () => setState(() => _aberto = !_aberto),
        child: Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 4),
          child: Row(
            children: [
              Icon(Icons.warning_amber, size: 20, color: corDoAviso),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  textos.contagemDeAvisos(widget.lido.avisos.length),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: cores.onSurface,
                  ),
                ),
              ),
              Icon(
                _aberto ? Icons.expand_less : Icons.expand_more,
                color: cores.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
      if (_aberto)
        for (final aviso in widget.lido.avisos)
          Padding(
            padding: const EdgeInsets.only(left: 28, top: 4),
            child: Text(
              textoDoAviso(textos, aviso),
              style: TextStyle(fontSize: 13, color: cores.onSurfaceVariant),
            ),
          ),
    ];
  }
}

/// Um aviso do leitor em texto de tela.
String textoDoAviso(AppLocalizations textos, AvisoDoPgn aviso) {
  final AvisoDoPgn(:tipo, :jogo, :lance) = aviso;
  return switch (tipo) {
    TipoDeAviso.posicaoInicialDiferente => textos.avisoPosicaoInicial(jogo),
    TipoDeAviso.repete => textos.avisoRepete(jogo, lance ?? ''),
    TipoDeAviso.comentarioDiferente => textos.avisoComentarioDiferente(
      jogo,
      lance ?? '',
    ),
    TipoDeAviso.comentarioIgnorado =>
      lance == null
          ? textos.avisoComentarioIgnoradoNoJogo(jogo)
          : textos.avisoComentarioIgnorado(jogo, lance),
  };
}

/// Por que aquela cor veio marcada, ou por que nenhuma (P02). É do arquivo:
/// não muda quando a pessoa troca a cor.
class LinhaDaSugestao extends StatelessWidget {
  const LinhaDaSugestao({super.key, required this.lido});

  final PgnLido lido;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return _LinhaComIcone(Icons.info_outline, switch (lido.corSugerida) {
      final cor? => textos.sugestaoDeCor(
        cor.name,
        lido.bifurcacoesDasBrancas,
        lido.bifurcacoesDasPretas,
      ),
      null => textos.semSugestaoDeCor(lido.bifurcacoesDasBrancas),
    }, tamanho: 13);
  }
}

class _LinhaComIcone extends StatelessWidget {
  const _LinhaComIcone(this.icone, this.texto, {required this.tamanho});

  final IconData icone;
  final String texto;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icone, size: 18, color: cor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texto,
            style: TextStyle(fontSize: tamanho, color: cor),
          ),
        ),
      ],
    );
  }
}
