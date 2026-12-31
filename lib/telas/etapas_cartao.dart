import 'package:material_ui/material_ui.dart';

import '../dominio/etapas_da_sessao.dart';
import '../l10n/app_localizations.dart';
import 'etapas_pecas.dart';

/// "Agora, testar" (R14c): por cima do treino que vem da escolha dos lances, que
/// só começa no botão. Fora do cartão, um toque não faz nada.
class CartaoAgoraTestar extends StatelessWidget {
  const CartaoAgoraTestar({
    super.key,
    required this.guardados,
    required this.linhas,
    required this.lances,
    required this.aoComecar,
  });

  /// Quantos lances novos a pessoa acabou de guardar.
  final int guardados;

  /// O que o treino pede.
  final int linhas;
  final int lances;
  final VoidCallback aoComecar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final tema = Theme.of(context).colorScheme;
    final cores = coresDaEtapa(context, EtapaDaSessao.testar);
    const letra = TextStyle(fontSize: 14, height: 1.4);
    return BlockSemantics(
      child: ColoredBox(
        color: const Color.fromRGBO(0, 0, 0, 0.42),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
            child: Material(
              key: const Key('agora-testar'),
              color: tema.surfaceContainerHigh,
              borderRadius: const BorderRadius.all(Radius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 31,
                      backgroundColor: cores.fundo,
                      child: Icon(
                        iconeDaEtapa(EtapaDaSessao.testar),
                        size: 36,
                        color: cores.texto,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Semantics(
                      header: true,
                      child: Text(
                        textos.agoraTestar,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w500,
                          color: tema.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (guardados > 0)
                      Text(
                        textos.voceGuardou(guardados),
                        key: const Key('agora-guardados'),
                        textAlign: TextAlign.center,
                        style: letra,
                      ),
                    Text(
                      textos.jogueDeMemoria,
                      textAlign: TextAlign.center,
                      style: letra,
                    ),
                    Text(
                      textos.linhasELancesDoTeste(
                        textos.contagemDeLinhas(linhas),
                        textos.contagemDeLancesSeus(lances),
                      ),
                      key: const Key('agora-quantos'),
                      textAlign: TextAlign.center,
                      style: letra.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const Key('agora-comecar'),
                        onPressed: aoComecar,
                        child: Text(textos.comecarOTeste),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
