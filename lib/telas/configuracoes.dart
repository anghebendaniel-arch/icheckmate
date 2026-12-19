import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../app/versao.dart';
import '../l10n/app_localizations.dart';

/// Configurações (POL-01): seção "Sobre" com Licenças e Versão.
class TelaConfiguracoes extends StatefulWidget {
  const TelaConfiguracoes({super.key, required this.lerVersao});

  final LeitorDeVersao lerVersao;

  @override
  State<TelaConfiguracoes> createState() => _TelaConfiguracoesState();
}

class _TelaConfiguracoesState extends State<TelaConfiguracoes> {
  /// `null` enquanto lê ou se a leitura falhou.
  VersaoDoApp? _versao;

  @override
  void initState() {
    super.initState();
    widget.lerVersao().then(
      (versao) {
        if (mounted) setState(() => _versao = versao);
      },
      onError: (Object erro, StackTrace pilha) {
        // Sem a versão, o item "Versão" fica sem subtítulo.
        relatarErro(erro, pilha, 'ao ler a versão do app');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final tema = Theme.of(context);
    final versao = _versao;
    final textoDaVersao = versao == null
        ? null
        : textos.versaoEBuild(versao.versao, versao.build);
    return Scaffold(
      appBar: AppBar(title: Text(textos.configuracoes)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              textos.sobre,
              style: tema.textTheme.titleSmall?.copyWith(
                color: tema.colorScheme.primary,
              ),
            ),
          ),
          ListTile(
            key: const Key('licencas'),
            leading: const Icon(Icons.copyright),
            title: Text(textos.licencas),
            subtitle: Text(textos.licencasSubtitulo),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: textos.tituloDoApp,
              applicationVersion: textoDaVersao,
              applicationLegalese: textos.textoDaGpl,
            ),
          ),
          ListTile(
            key: const Key('versao'),
            leading: const Icon(Icons.info_outline),
            title: Text(textos.versao),
            subtitle: textoDaVersao == null ? null : Text(textoDaVersao),
          ),
        ],
      ),
    );
  }
}
