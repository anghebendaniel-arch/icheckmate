import 'package:material_ui/material_ui.dart';

import '../app/preferencias.dart';
import '../dominio/tema_do_app.dart';
import '../l10n/app_localizations.dart';
import 'configuracoes_opcoes.dart';

/// A seção "Aparência" de Configurações (TEC-07): o tema, que vale na hora no
/// app inteiro.
class ConfiguracoesDaAparencia extends StatelessWidget {
  const ConfiguracoesDaAparencia({super.key, required this.preferencias});

  final Preferencias preferencias;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.contrast),
          title: Text(textos.tema),
          subtitle: Text(textos.temaSubtitulo),
        ),
        ValueListenableBuilder(
          valueListenable: preferencias.aoMudarOTema,
          builder: (context, tema, _) => OpcoesDeConfiguracao(
            key: const Key('tema'),
            opcoes: {
              TemaDoApp.claro: textos.temaClaro,
              TemaDoApp.escuro: textos.temaEscuro,
              TemaDoApp.sistema: textos.temaDoCelular,
            },
            escolhida: tema,
            aoEscolher: (novo) => preferencias.tema = novo,
          ),
        ),
      ],
    );
  }
}
