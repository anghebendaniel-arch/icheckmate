import 'package:material_ui/material_ui.dart';

import '../dominio/lances_a_conferir.dart';
import '../dominio/lances_para_rever.dart';
import '../dominio/regua_da_perda.dart';
import '../l10n/app_localizations.dart';
import 'avaliar_lance.dart';
import 'conferir_lance.dart' show corDaSetaDoQuePerde;
import 'conferir_selos.dart';
import 'estudo_vista.dart' show corDasSetas;
import 'motor_barra.dart' show corDaSetaDoMotor;

/// Não perde vantagem: a pessoa pode marcar e guardar o lance (T22).
bool ehBom(ChaveDoLance lance, LanceAvaliado? r) =>
    r?.avaliacao != null && gravidadeDe(lance, r!) == null;

/// A seta do lance da pessoa: verde se já está no repertório, vermelha se perde
/// vantagem; senão, também antes de a avaliação chegar, azul.
Color corDoLanceDaPessoa(LanceParaRever item, LanceAvaliado? r) {
  if (item.guardado != null) return corDasSetas;
  final lance = item.paraAvaliar;
  return lance == null || r == null || gravidadeDe(lance, r) == null
      ? corDaSetaDoMotor
      : corDaSetaDoQuePerde;
}

/// "Também é bom" e "✓ Guardado": iguais nos dois temas.
class SeloVerde extends StatelessWidget {
  const SeloVerde(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => SeloDeTexto(
    texto,
    cores: const (texto: Color(0xFF1B5E20), fundo: Color(0xFFD7EFD8)),
  );
}

/// "Também é bom" ou quanto [lance] perde. [r] tem avaliação.
class SeloDoLance extends StatelessWidget {
  const SeloDoLance(this.lance, this.r, {super.key});

  final ChaveDoLance lance;
  final LanceAvaliado r;

  @override
  Widget build(BuildContext context) => switch (gravidadeDe(lance, r)) {
    null => SeloVerde(AppLocalizations.of(context).tambemEBom),
    final gravidade => SeloDaPerda(
      gravidade,
      perdaNaTela(r.perda!.antes, r.perda!.depois, lado: ladoDoLance(lance)),
    ),
  };
}
