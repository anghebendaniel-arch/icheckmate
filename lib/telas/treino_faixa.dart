import 'package:material_ui/material_ui.dart';

import '../dominio/etapas_da_sessao.dart';
import '../l10n/app_localizations.dart';
import 'etapas_pecas.dart';
import 'treino_controle.dart';
import 'treino_mensagem.dart';

const _chave = Key('treino-mensagem');

/// A mensagem do treino de uma variante na faixa da etapa dele (R14c): a
/// pergunta e, na repetição, o app indo até ela. Nula nas outras mensagens e
/// fora de Aprender.
FaixaDaEtapa? faixaDoTreino(
  AppLocalizations textos,
  ControleDoTreino controle,
) {
  final etapa = controle.etapa;
  if (etapa == null) return null;
  final corrige = etapa == EtapaDaSessao.corrigir;
  return switch (controle.mensagem) {
    Pergunta(:final anterior, :final quemJogou) => FaixaDaEtapa(
      etapa,
      comeco: corrige ? textos.paraCorrigir : textos.deMemoria,
      resto: [
        if (anterior != null) textos.jogaramOLance(quemJogou.name, anterior),
        corrige ? textos.tenteDeNovo : textos.qualEOSeuLance,
      ],
      chaveDoTexto: _chave,
    ),
    IndoAteAPergunta() when corrige => FaixaDaEtapa(
      etapa,
      comeco: textos.indoAteOLance,
      resto: [textos.toqueParaPular],
      chaveDoTexto: _chave,
    ),
    _ => null,
  };
}
