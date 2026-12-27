import 'package:material_ui/material_ui.dart';

import '../dominio/regua_da_perda.dart';
import '../dominio/lances_a_conferir.dart';
import '../dominio/sugestoes_da_montagem.dart';
import '../l10n/app_localizations.dart';
import 'conferir_lance.dart' show corDaSetaDoQuePerde;
import 'conferir_selos.dart';
import 'montagem_controle.dart';
import 'montagem_sugestoes.dart';
import 'montagem_textos.dart';
import 'motor_barra.dart' show corDaSetaDoMotor;
import 'treino_fim.dart';

/// No lugar das sugestões: o lance da pessoa, que perde vantagem, e a 1ª
/// sugestão (R09b).
class AvisoDoLanceRuim extends StatelessWidget {
  const AvisoDoLanceRuim({
    super.key,
    required this.controle,
    required this.ruim,
  });

  final ControleDaMontagem controle;
  final LanceRuim ruim;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final primeira = controle.sugestoes.aVista.firstOrNull;
    final (:jogado, :perda, :gravidade) = ruim;
    final lado = ladoDoLance((
      origem: jogado.lance.origem,
      uci: jogado.lance.uci,
    ));
    return ListView(
      key: const Key('montagem-lance-ruim'),
      children: [
        const SizedBox(height: 4),
        LinhaComTraco(
          caixa: CaixaDaAvaliacao(perda.depois),
          cor: corDaSetaDoQuePerde,
          // Com a fonte grande, a etiqueta da perda desce.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              _Lance(
                controle.numerado(jogado.lance),
                textos.oSeuLanceEAParte(textoDaParte(textos, jogado.parte)),
              ),
              SeloDaPerda(
                gravidade,
                perdaNaTela(perda.antes, perda.depois, lado: lado),
              ),
            ],
          ),
        ),
        if (primeira != null) ...[
          Divider(
            height: 1,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          LinhaComTraco(
            caixa: CaixaDaAvaliacao(controle.avaliacaoDe(primeira.lance)),
            cor: corDaSetaDoMotor,
            child: _Lance(
              controle.numerado(primeira.lance),
              _oQueEla(textos, primeira),
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: Text(textos.nadaFoiGravado, style: letraPequena(context)),
        ),
      ],
    );
  }

  String _oQueEla(AppLocalizations textos, Sugestao s) {
    final parte = textoDaParte(textos, s.parte);
    if (s.ehTeoria && s.ehMaisJogado) return textos.teoriaEOMaisJogado(parte);
    if (s.ehTeoria) return textos.teoriaEAParte(parte);
    if (s.ehMaisJogado) return textos.oMaisJogadoEAParte(parte);
    if (s.ehDaMaquina) return textos.oMelhorDoStockfishEAParte(parte);
    return parte;
  }
}

class _Lance extends StatelessWidget {
  const _Lance(this.numerado, this.embaixo);

  final String numerado;
  final String embaixo;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(numerado, style: letraDoLance(context)),
      Text(embaixo, style: letraPequena(context)),
    ],
  );
}

/// Os botões dele, no lugar do rodapé.
class BotoesDoLanceRuim extends StatelessWidget {
  const BotoesDoLanceRuim(this.controle, {super.key});

  final ControleDaMontagem controle;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return BotoesDeBaixo(
      children: [
        OutlinedButton(
          key: const Key('guardar-mesmo-assim'),
          onPressed: controle.ocupado ? null : controle.guardarMesmoAssim,
          child: Text(textos.guardarMesmoAssim),
        ),
        FilledButton(
          key: const Key('escolher-outro'),
          onPressed: controle.ocupado ? null : controle.escolherOutro,
          child: Text(textos.escolherOutro),
        ),
      ],
    );
  }
}
