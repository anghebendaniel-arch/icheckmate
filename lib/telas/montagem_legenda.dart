import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dominio/saida_do_motor.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'montagem_etiquetas.dart';
import 'motor_barra.dart' show corDaSetaDoMotor;

/// Os exemplos da explicação.
const _avaliacao = Avaliacao.centipeoes(30);
const _emCem = 53;

/// O "?" da montagem (R09c): abre a explicação das etiquetas. A conferência
/// segue por baixo.
class BotaoDaLegenda extends StatelessWidget {
  const BotaoDaLegenda({super.key, required this.deMestres});

  /// No Livro (R17).
  final bool deMestres;

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('montagem-ajuda'),
    tooltip: AppLocalizations.of(context).oQueCadaCoisaQuerDizer,
    color: Theme.of(context).colorScheme.primary,
    iconSize: 22,
    onPressed: () {
      if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
      unawaited(_mostrar(context, deMestres: deMestres));
    },
    icon: const Icon(Icons.help_outline),
  );
}

/// Com o desenho da explicação de "Conferir lances".
Future<void> _mostrar(BuildContext context, {required bool deMestres}) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _OQueQuerDizer(deMestres: deMestres),
    );

class _OQueQuerDizer extends StatelessWidget {
  const _OQueQuerDizer({required this.deMestres});

  final bool deMestres;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        key: const Key('montagem-legenda'),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              textos.oQueCadaCoisaQuerDizer,
              style: TextStyle(fontSize: 18.5, color: cores.onSurface),
            ),
            const SizedBox(height: 8),
            for (final (tipo, texto) in [
              (IconeDaSugestao.teoria, textos.teoriaTexto),
              (
                IconeDaSugestao.maisJogado,
                deMestres
                    ? textos.maisJogadoTextoNoLivro
                    : textos.maisJogadoTexto,
              ),
              (IconeDaSugestao.maquina, textos.maquinaTexto),
            ])
              // A etiqueta já diz o nome.
              _Item(desenho: EtiquetaDaSugestao(tipo), texto: texto),
            _Item(
              desenho: const ExcludeSemantics(
                child: CaixaDaAvaliacao(_avaliacao),
              ),
              nome: textos.avaliacaoNome,
              texto: textos.avaliacaoTexto,
            ),
            _Item(
              desenho: ExcludeSemantics(
                child: Text(
                  textos.porCento(_emCem),
                  style: TextStyle(
                    fontSize: 13,
                    color: deMestres
                        ? corDeTeoria(context)
                        : cores.onSurfaceVariant,
                  ),
                ),
              ),
              nome: textos.quantoEJogado,
              texto: deMestres
                  ? textos.quantoEJogadoTextoNoLivro(_emCem)
                  : textos.quantoEJogadoTexto(_emCem),
            ),
            _Item(
              desenho: const Icon(
                Icons.arrow_upward,
                size: 20,
                color: corDaSetaDoMotor,
              ),
              nome: textos.setaForte,
              texto: textos.setaForteTexto,
            ),
            const SizedBox(height: 14),
            FilledButton(
              key: const Key('montagem-entendi'),
              onPressed: () => fecharRota<void>(context),
              child: Text(textos.entendi),
            ),
          ],
        ),
      ),
    );
  }
}

/// O [desenho] e, embaixo dele, o que ele quer dizer.
class _Item extends StatelessWidget {
  const _Item({required this.desenho, required this.texto, this.nome});

  final Widget desenho;
  final String? nome;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                desenho,
                if (nome case final nome?)
                  Text(
                    nome,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: cores.onSurface,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              texto,
              style: TextStyle(fontSize: 13.5, color: cores.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
