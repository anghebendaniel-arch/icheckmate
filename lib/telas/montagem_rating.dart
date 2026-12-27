import 'package:dartchess/dartchess.dart' show Move;
import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas_para_montar.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/rating_dos_adversarios.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'cartao_de_repertorio.dart';
import 'montagem_textos.dart';
import 'treino_fim.dart';

/// "Qual é o rating dos seus adversários?" (R09b): só na 1ª montagem.
class TelaDoRating extends StatefulWidget {
  const TelaDoRating({
    super.key,
    required this.abertura,
    required this.aoComecar,
  });

  final AberturaParaMontar abertura;
  final ValueChanged<FaixaDeRating> aoComecar;

  @override
  State<TelaDoRating> createState() => _TelaDoRatingState();
}

class _TelaDoRatingState extends State<TelaDoRating> {
  FaixaDeRating _faixa = ratingDeFabrica;

  void _comecar() {
    if (ModalRoute.of(context)?.isCurrent ?? false) widget.aoComecar(_faixa);
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final abertura = widget.abertura;
    final pequeno = TextStyle(fontSize: 13.5, color: cores.onSurfaceVariant);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => fecharRota<void>(context)),
        titleSpacing: 0,
        title: Text(textos.montarComAjuda),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                children: [
                  Row(
                    children: [
                      MiniTabuleiro(
                        lado: 84,
                        cor: abertura.cor,
                        fen: abertura.chave,
                        ultimoLance: Move.parse(abertura.lances.last.uci),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              abertura.nome,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: cores.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              abertura.cor == CorDoRepertorio.brancas
                                  ? textos.brancasComALinha(abertura.numerada)
                                  : textos.pretasComALinha(abertura.numerada),
                              style: pequeno,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    textos.qualORating,
                    style: TextStyle(fontSize: 18, color: cores.onSurface),
                  ),
                  const SizedBox(height: 6),
                  Text(textos.ratingExplicacao, style: pequeno),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final faixa in FaixaDeRating.values)
                        ChoiceChip(
                          key: Key('rating-${faixa.texto}'),
                          label: Text(nomeDaFaixa(textos, faixa)),
                          selected: faixa == _faixa,
                          onSelected: (_) => setState(() => _faixa = faixa),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(textos.ratingFicaGuardado, style: pequeno),
                ],
              ),
            ),
            BotoesDeBaixo(
              children: [
                FilledButton(
                  key: const Key('rating-comecar'),
                  onPressed: _comecar,
                  child: Text(textos.conferirComecar),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
