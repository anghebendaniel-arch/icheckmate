import 'package:material_ui/material_ui.dart';

import '../dominio/curso_pronto.dart';
import '../l10n/app_localizations.dart';
import 'campos_do_repertorio.dart';
import 'icone_do_treino.dart';

/// Em que ponto a pessoa está com o curso. Só no [livre] os botões valem.
enum UsoDoCurso {
  livre,

  /// Lendo e gravando: nem o voltar vale.
  adicionando,

  /// O estudo está entrando na tela.
  abrindo,
}

/// O rodapé da tela do curso, que não rola: o erro, o "já tenho", os botões e o
/// crédito dos textos.
class RodapeDoCurso extends StatelessWidget {
  const RodapeDoCurso({
    super.key,
    required this.origem,
    required this.jaTem,
    required this.uso,
    required this.falhou,
    required this.aoAdicionar,
    required this.aoAbrir,
  });

  final OrigemDoCurso origem;
  final bool jaTem;
  final UsoDoCurso uso;
  final bool falhou;
  final VoidCallback aoAdicionar;
  final VoidCallback aoAbrir;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final adicionando = uso == UsoDoCurso.adicionando;
    final cheio = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(44),
    );
    const andamento = SizedBox.square(
      dimension: 18,
      child: CircularProgressIndicator(strokeWidth: 2),
    );
    final verde = corDeCertos(context);
    final credito = TextStyle(fontSize: 12, color: cores.onSurfaceVariant);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: cores.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (falhou) ...[
              const LinhaDeErroAoSalvar(),
              const SizedBox(height: 8),
            ],
            if (jaTem) ...[
              Row(
                key: const Key('pronto-ja-tenho'),
                children: [
                  Icon(Icons.check_circle_outline, size: 18, color: verde),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      textos.voceJaTem,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: verde,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              FilledButton(
                key: const Key('pronto-abrir'),
                style: cheio,
                onPressed: adicionando ? null : aoAbrir,
                child: Text(textos.abrirOQueJaTenho),
              ),
              TextButton.icon(
                key: const Key('pronto-adicionar'),
                onPressed: adicionando ? null : aoAdicionar,
                icon: adicionando ? andamento : null,
                label: Text(
                  adicionando ? textos.adicionando : textos.adicionarOutraCopia,
                ),
              ),
            ] else
              FilledButton.icon(
                key: const Key('pronto-adicionar'),
                style: cheio,
                onPressed: adicionando ? null : aoAdicionar,
                icon: adicionando
                    ? andamento
                    : const Icon(Icons.library_add_outlined),
                label: Text(
                  adicionando
                      ? textos.adicionando
                      : textos.adicionarAosMeusTreinos,
                ),
              ),
            const SizedBox(height: 4),
            Text(
              switch (origem) {
                OrigemDoCurso.openRep => textos.cursoDoOpenRep,
                OrigemDoCurso.iCheckmate => textos.cursoDoICheckmate,
              },
              style: credito,
              textAlign: TextAlign.center,
            ),
            Text(
              textos.licencaDosTextos,
              style: credito,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
