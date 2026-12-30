import 'package:material_ui/material_ui.dart';

import '../dominio/base_de_lances.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/rating_dos_adversarios.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'montagem_partes.dart';
import 'montagem_textos.dart';
import 'tabela_do_rating.dart';
import 'treino_fim.dart';

/// "Qual é o rating dos seus adversários?" (R09b): só na 1ª montagem.
class TelaDoRating extends StatefulWidget {
  const TelaDoRating({
    super.key,
    required this.comeco,
    required this.daPessoa,
    required this.aoComecar,
    this.paraAprender = false,
  });

  final ComecoDaMontagem comeco;

  /// A faixa dela nas partidas guardadas, que já vem marcada; nula sem partidas.
  final FaixaDeRating? daPessoa;
  final ValueChanged<FaixaDeRating> aoComecar;

  /// No caminho da aba Aprender (R14), o título é o dela.
  final bool paraAprender;

  @override
  State<TelaDoRating> createState() => _TelaDoRatingState();
}

class _TelaDoRatingState extends State<TelaDoRating> {
  late FaixaDeRating _faixa = widget.daPessoa ?? ratingDeFabrica;

  void _comecar() {
    if (ModalRoute.of(context)?.isCurrent ?? false) widget.aoComecar(_faixa);
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final comeco = widget.comeco;
    final pequeno = TextStyle(fontSize: 13.5, color: cores.onSurfaceVariant);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => fecharRota<void>(context)),
        titleSpacing: 0,
        title: Text(
          widget.paraAprender ? textos.aprender : textos.montarComAjuda,
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                children: [
                  CabecalhoDaMontagem(
                    comeco,
                    textos: [
                      ladoEPartida(
                        textos,
                        comeco,
                        brancas: textos.brancasComALinha,
                        pretas: textos.pretasComALinha,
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
                  TabelaDoRating(
                    marcada: _faixa,
                    daPessoa: widget.daPessoa,
                    aoEscolher: (faixa) => setState(() => _faixa = faixa),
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
