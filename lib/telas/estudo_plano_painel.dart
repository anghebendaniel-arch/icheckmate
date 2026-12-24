import 'package:material_ui/material_ui.dart';

import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'estudo_vista.dart';

/// "Anotar plano", a última linha de "LANCES GUARDADOS" (R08a).
class AnotarPlano extends StatelessWidget {
  const AnotarPlano({super.key, required this.aoTocar});

  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return InkWell(
      key: const Key('anotar-plano'),
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(
          children: [
            Icon(Icons.flag_outlined, size: 20, color: cor),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppLocalizations.of(context).anotarPlano,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: cor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// O plano que sai da posição, o 1º item de "LANCES GUARDADOS".
class ItemDoPlano extends StatelessWidget {
  const ItemDoPlano({
    super.key,
    required this.plano,
    required this.secundario,
    required this.aoTocar,
    required this.aoApagar,
  });

  final PlanoNaLista plano;
  final TextStyle secundario;
  final VoidCallback? aoTocar;
  final VoidCallback? aoApagar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    return InkWell(
      key: const Key('plano'),
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.only(left: 14),
        child: Row(
          children: [
            Icon(Icons.flag_outlined, size: 16, color: cores.primary),
            const SizedBox(width: 4),
            Text(
              textos.plano,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plano.passos,
                    key: const Key('plano-passos'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: cores.onSurface,
                    ),
                  ),
                  Text(
                    textos.contagemDePassos(plano.quantos),
                    style: secundario.copyWith(fontSize: 11.5),
                  ),
                ],
              ),
            ),
            IconButton(
              key: const Key('apagar-plano'),
              tooltip: textos.apagar,
              icon: Icon(Icons.delete_outline, color: cores.onSurfaceVariant),
              onPressed: aoApagar,
            ),
          ],
        ),
      ),
    );
  }
}

/// A faixa do modo plano, no lugar da lista, com "Desfazer" e "Concluir".
class FaixaDoPlano extends StatelessWidget {
  const FaixaDoPlano({
    super.key,
    required this.quemEspera,
    required this.plano,
    required this.aoDesfazer,
    required this.aoConcluir,
  });

  final CorDoRepertorio quemEspera;
  final PlanoAnotado plano;

  /// Nula: nenhum passo para tirar.
  final VoidCallback? aoDesfazer;
  final VoidCallback aoConcluir;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const Key('plano-faixa'),
          margin: const EdgeInsets.fromLTRB(10, 6, 10, 0),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: cores.secondaryContainer,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
          ),
          child: Row(
            children: [
              Icon(Icons.flag_outlined, size: 20, color: cores.primary),
              const SizedBox(width: 10),
              Expanded(
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: cores.onSecondaryContainer),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        textos.planoJogueSoOsSeus,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        plano.termina
                            ? textos.planoTerminaAqui(quemEspera.name)
                            : textos.esperamEPassos(
                                quemEspera.name,
                                plano.passos,
                              ),
                        key: const Key('plano-contagem'),
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            children: [
              TextButton(
                key: const Key('plano-desfazer'),
                onPressed: aoDesfazer,
                child: Text(textos.desfazerPasso),
              ),
              FilledButton(
                key: const Key('plano-concluir'),
                onPressed: aoConcluir,
                child: Text(textos.concluirPlano),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
