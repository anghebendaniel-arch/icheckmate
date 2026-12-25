import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/curso_pronto.dart';
import '../l10n/app_localizations.dart';
import 'cartao_de_repertorio.dart';
import 'icone_do_treino.dart';

/// A capa do [curso], do lado da cor dele.
class CapaDoCurso extends StatelessWidget {
  const CapaDoCurso({super.key, required this.curso, required this.lado});

  final CursoPronto curso;
  final double lado;

  @override
  Widget build(BuildContext context) => MiniTabuleiro(
    lado: lado,
    cor: curso.cor,
    fen: curso.chaveDaCapa,
    ultimoLance: Move.parse(curso.ultimoLanceDaCapa),
  );
}

/// "Iniciante", "Intermediário" ou "Avançado".
class EtiquetaDoNivel extends StatelessWidget {
  const EtiquetaDoNivel(this.nivel, {super.key});

  final NivelDoCurso nivel;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: cores.secondaryContainer,
        borderRadius: const BorderRadius.all(Radius.circular(5)),
      ),
      child: Text(
        switch (nivel) {
          NivelDoCurso.iniciante => textos.nivelIniciante,
          NivelDoCurso.intermediario => textos.nivelIntermediario,
          NivelDoCurso.avancado => textos.nivelAvancado,
        },
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: cores.onSecondaryContainer,
        ),
      ),
    );
  }
}

/// Um curso na lista, como os cartões de Meus treinos, sem o "⋮". Para o leitor
/// de tela, um botão só.
class CartaoDoCurso extends StatelessWidget {
  const CartaoDoCurso({
    super.key,
    required this.curso,
    required this.jaTem,
    required this.aoTocar,
  });

  final CursoPronto curso;
  final bool jaTem;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final secundario = TextStyle(fontSize: 12.5, color: cores.onSurfaceVariant);
    final verde = corDeCertos(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: cores.surfaceContainerLow,
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          child: InkWell(
            key: Key('pronto-${curso.id}'),
            onTap: aoTocar,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CapaDoCurso(curso: curso, lado: 84),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          curso.nome,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: cores.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(curso.frase, style: secundario),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            EtiquetaDoNivel(curso.nivel),
                            Text(
                              textos.contagemDePosicoes(curso.posicoes),
                              style: secundario,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        _LinhaComIcone(
                          icone: Icons.flag_outlined,
                          lado: 15,
                          cor: cores.primary,
                          texto: Text(
                            textos.contagemDePlanos(curso.planos),
                            style: secundario,
                          ),
                        ),
                        if (jaTem) ...[
                          const SizedBox(height: 4),
                          _LinhaComIcone(
                            key: Key('pronto-tenho-${curso.id}'),
                            icone: Icons.check_circle_outline,
                            lado: 16,
                            cor: verde,
                            texto: Text(
                              textos.nosSeusTreinos,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: verde,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LinhaComIcone extends StatelessWidget {
  const _LinhaComIcone({
    super.key,
    required this.icone,
    required this.lado,
    required this.cor,
    required this.texto,
  });

  final IconData icone;
  final double lado;
  final Color cor;
  final Widget texto;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icone, size: lado, color: cor),
      const SizedBox(width: 5),
      Expanded(child: texto),
    ],
  );
}

/// [texto] com a 1ª vez de [destaque] em outro estilo.
class TextoComDestaque extends StatelessWidget {
  const TextoComDestaque(
    this.texto, {
    super.key,
    required this.destaque,
    required this.estilo,
    required this.estiloDoDestaque,
  });

  final String texto;
  final String destaque;
  final TextStyle estilo;
  final TextStyle estiloDoDestaque;

  @override
  Widget build(BuildContext context) {
    final i = texto.indexOf(destaque);
    if (i < 0) return Text(texto, style: estilo);
    return Text.rich(
      TextSpan(
        style: estilo,
        children: [
          TextSpan(text: texto.substring(0, i)),
          TextSpan(text: destaque, style: estiloDoDestaque),
          TextSpan(text: texto.substring(i + destaque.length)),
        ],
      ),
    );
  }
}

/// "COM AS BRANCAS", "O QUE TEM DENTRO".
class TituloDosProntos extends StatelessWidget {
  const TituloDosProntos(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      texto,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}
