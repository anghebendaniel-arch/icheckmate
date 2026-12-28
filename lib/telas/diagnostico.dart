import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/registro_de_erros.dart';
import '../app/versao.dart';
import '../dados/banco.dart';
import '../dominio/diagnostico.dart';
import '../l10n/app_localizations.dart';
import 'configuracoes.dart';
import 'diagnostico_textos.dart';

/// Diagnóstico (TEC-03): o último erro de cada área, a versão do app e a do
/// banco, "Copiar tudo" e "Limpar". Atualiza-se sozinha quando chega erro.
class TelaDiagnostico extends StatelessWidget {
  const TelaDiagnostico({
    super.key,
    required this.registro,
    required this.versao,
  });

  final RegistroDeErros registro;

  /// `null` se a leitura falhou (ou ainda não terminou): "Versão" sem
  /// subtítulo e "não lida" no texto copiado.
  final VersaoDoApp? versao;

  Future<void> _copiar(BuildContext context) async {
    final textos = AppLocalizations.of(context);
    final mensageiro = ScaffoldMessenger.of(context);
    await Clipboard.setData(
      ClipboardData(
        text: textoDoDiagnostico(
          textos,
          versao: versao,
          versaoDoBanco: BancoDoApp.versaoDoEsquema,
          erros: registro.erros,
        ),
      ),
    );
    mensageiro
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(textos.copiado)));
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final tema = Theme.of(context);
    final versao = this.versao;
    return Scaffold(
      appBar: AppBar(title: Text(textos.diagnostico)),
      body: ListenableBuilder(
        listenable: registro,
        builder: (context, _) {
          final erros = registro.erros;
          return ListView(
            // Acima da barra do sistema (Android 15 ou mais novo).
            padding: EdgeInsets.only(
              bottom: 24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              TituloDaSecao(textos.ultimoErroDeCadaArea),
              for (final area in AreaDoDiagnostico.values)
                if (erros[area] case final erro?)
                  _CartaoDeErro(area: area, erro: erro)
                else
                  ListTile(
                    key: Key('area-${area.name}'),
                    leading: Icon(
                      Icons.check_circle_outline,
                      color: tema.colorScheme.primary,
                    ),
                    title: Text(nomeDaArea(textos, area)),
                    subtitle: Text(textos.nenhumErroRegistrado),
                  ),
              TituloDaSecao(textos.esteApp),
              ListTile(
                key: const Key('diagnostico-versao'),
                leading: const Icon(Icons.info_outline),
                title: Text(textos.versao),
                subtitle: versao == null
                    ? null
                    : Text(textos.versaoEBuild(versao.versao, versao.build)),
              ),
              ListTile(
                leading: const Icon(Icons.storage),
                title: Text(textos.bancoDeDados),
                subtitle: Text(
                  textos.versaoDoBanco(BancoDoApp.versaoDoEsquema),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('copiar-tudo'),
                      onPressed: () => unawaited(_copiar(context)),
                      icon: const Icon(Icons.content_copy),
                      label: Text(textos.copiarTudo),
                    ),
                    OutlinedButton.icon(
                      key: const Key('limpar-diagnostico'),
                      onPressed: erros.isEmpty ? null : registro.limpar,
                      icon: const Icon(Icons.delete_outline),
                      label: Text(textos.limpar),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Área com erro: cartão errorContainer com a data, a ação e a mensagem
/// técnica inteira (quebra linha, nunca é cortada).
class _CartaoDeErro extends StatelessWidget {
  const _CartaoDeErro({required this.area, required this.erro});

  final AreaDoDiagnostico area;
  final ErroRegistrado erro;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    TextStyle estilo(double tamanho) =>
        TextStyle(fontSize: tamanho, color: cores.onErrorContainer);
    return Container(
      key: Key('area-${area.name}'),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cores.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error, color: cores.onErrorContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nomeDaArea(textos, area), style: estilo(16)),
                    Text(quandoDoErro(textos, erro.quando), style: estilo(14)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(nomeDaAcao(textos, erro.acao), style: estilo(14)),
          const SizedBox(height: 4),
          Text(erro.mensagem, style: estilo(13)),
        ],
      ),
    );
  }
}
