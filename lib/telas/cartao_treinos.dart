import 'package:material_ui/material_ui.dart';

import '../dados/repositorio_de_treinos.dart';
import '../dominio/revisao_do_dia.dart';
import '../l10n/app_localizations.dart';
import 'icone_do_treino.dart';
import 'revisao_textos.dart';
import 'treino_datas.dart';

/// Os treinos no cartão do repertório (T13): "10 treinos · último hoje", a
/// barra, "53 certos · 11 a rever" e quantos estão na revisão do dia ou quando
/// os próximos voltam (T07). Sem nenhum treino, "Ainda não treinado";
/// sem nenhuma resposta que ainda esteja na árvore, só a 1ª linha.
class TreinosDoCartao extends StatelessWidget {
  const TreinosDoCartao({
    super.key,
    required this.repertorioId,
    required this.treinos,
    required this.agora,
  });

  final int repertorioId;
  final ResumoDosTreinos treinos;
  final DateTime agora;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final ResumoDosTreinos(:ultimoEm, :certos, :aRever) = treinos;
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ultimoEm == null
                ? textos.aindaNaoTreinado
                : textos.treinosEUltimo(
                    textos.contagemDeTreinos(treinos.treinos),
                    ultimoTreino(textos, ultimoEm, agora),
                  ),
            key: Key('cartao-treinos-$repertorioId'),
            style: TextStyle(fontSize: 12, color: cores.onSurface),
          ),
          if (ultimoEm != null && certos + aRever > 0) ...[
            const SizedBox(height: 4),
            _barra(context),
            const SizedBox(height: 3),
            Text(
              textos.certosEARever(
                textos.contagemDeCertos(certos),
                textos.contagemARever(aRever),
              ),
              key: Key('cartao-certos-$repertorioId'),
              style: TextStyle(fontSize: 11.5, color: cores.onSurfaceVariant),
            ),
            const SizedBox(height: 3),
            _revisao(textos, cores),
          ],
        ],
      ),
    );
  }

  Widget _revisao(AppLocalizations textos, ColorScheme cores) {
    final revisao = RevisaoDoDia.de([treinos.prazos], agora);
    final chave = Key('cartao-revisao-$repertorioId');
    if (revisao.semRespostas) return const SizedBox.shrink();
    if (revisao.lances == 0) {
      return Text(
        quantosVoltam(textos, revisao),
        key: chave,
        style: TextStyle(fontSize: 11.5, color: cores.onSurfaceVariant),
      );
    }
    return Row(
      children: [
        Icon(Icons.schedule, size: 13, color: cores.primary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            textos.naRevisaoDoDia(revisao.lances),
            key: chave,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: cores.primary,
            ),
          ),
        ),
      ],
    );
  }

  /// Cada parte é proporcional a todos os lances da cor do repertório: os
  /// ainda não treinados ficam no fundo.
  Widget _barra(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final ResumoDosTreinos(:seus, :certos, :aRever) = treinos;
    final partes = [
      (certos, cores.primary),
      (aRever, corDeARever(context)),
      (seus - certos - aRever, cores.outlineVariant),
    ];
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(2)),
      child: SizedBox(
        height: 4,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (quantos, cor) in partes)
              if (quantos > 0)
                Expanded(
                  flex: quantos,
                  child: ColoredBox(color: cor),
                ),
          ],
        ),
      ),
    );
  }
}
