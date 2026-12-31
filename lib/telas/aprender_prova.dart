import 'package:material_ui/material_ui.dart';

import '../dominio/andamento_da_abertura.dart';
import '../dominio/niveis_da_abertura.dart';
import '../dominio/prova.dart';
import '../l10n/app_localizations.dart';
import 'aprender_moldura.dart';
import 'medalha.dart';

/// O cartão de baixo com a prova de um nível escolhida (R12b).
class CartaoDaProva extends StatelessWidget {
  const CartaoDaProva(
    this.nivel, {
    super.key,
    required this.andamento,
    required this.aoFazer,
  });

  final NivelDaAbertura nivel;
  final AndamentoDaAbertura andamento;
  final VoidCallback aoFazer;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final nome = textos.nomeDoNivel(nivel.name);
    final ganha = andamento.temMedalha(nivel);
    final faltam =
        andamento.mapa.variantes[nivel]!.length - andamento.feitasEm(nivel);
    final total = quantasNaProva(andamento, nivel);
    final botao = ganha ? FilledButton.tonal : FilledButton.new;
    return MolduraDeBaixo(
      chave: (nivel, 'prova'),
      corpo: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Medalha(nivel, altura: 92, ganha: ganha),
          const SizedBox(width: 12),
          Expanded(
            child: DefaultTextStyle.merge(
              style: textoNoCartaoDeBaixo,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    textos.provaDoNivel(nome),
                    key: const Key('aprender-nome'),
                    style: nomeNoCartaoDeBaixo,
                  ),
                  const SizedBox(height: 4),
                  if (ganha) Text(textos.jaGanhouAMedalha),
                  if (faltam > 0)
                    Text(textos.faltamParaAProva(faltam))
                  else if (!ganha)
                    Text(textos.comoEAProva(total, minimoDaProva(total))),
                ],
              ),
            ),
          ),
        ],
      ),
      botao: botao(
        key: const Key('aprender-fazer-prova'),
        onPressed: faltam > 0 ? null : aoFazer,
        child: Text(ganha ? textos.fazerDeNovo : textos.fazerAProva(nome)),
      ),
    );
  }
}
