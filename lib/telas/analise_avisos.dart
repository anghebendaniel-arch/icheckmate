// Os textos das notificações da análise completa (C02b3). As frases e o tempo
// são os da tela.
import '../app/servico_da_analise.dart';
import '../dominio/lances_a_conferir.dart' show minutosNaTela;
import '../dominio/leitura_da_analise.dart';
import '../l10n/app_localizations.dart';
import 'analise_textos.dart';

CanaisDaAnalise canaisDaAnalise(AppLocalizations textos) =>
    (andamento: textos.canalDoAndamento, pronta: textos.canalDaPronta);

AndamentoDaAnalise andamentoDaAnalise(
  AppLocalizations textos, {
  required int vistas,
  required int total,
  required Duration tempoQueResta,
  required bool pausada,
}) => (
  titulo: pausada ? textos.notificacaoPausada : textos.notificacaoAnalisando,
  texto: pausada
      ? textos.notificacaoPausadaTexto
      : switch (minutosNaTela(tempoQueResta)) {
          final minutos? => textos.notificacaoFaltamMinutos(
            vistas,
            total,
            minutos,
          ),
          null => textos.notificacaoFaltaPouco(vistas, total),
        },
  vistas: vistas,
  total: total,
  parar: textos.conferirParar,
  parou: avisoDeParou(textos, vistas: vistas, total: total),
);

/// As frases, uma por linha, sem o negrito.
AvisoDaAnalise avisoDePronta(
  AppLocalizations textos,
  LeituraDaAnalise? leitura,
) {
  final frases = leitura == null
      ? const <FraseDaAnalise>[]
      : frasesDaAnalise(textos, leitura);
  return (
    titulo: textos.notificacaoPronta,
    texto: frases.isEmpty
        ? textos.notificacaoProntaSemFrases
        : frases.map((f) => f.texto.replaceAll('**', '')).join('\n'),
  );
}

AvisoDaAnalise avisoDeParou(
  AppLocalizations textos, {
  required int vistas,
  required int total,
}) => (
  titulo: textos.notificacaoParou(vistas, total),
  texto: textos.notificacaoParouTexto,
);
