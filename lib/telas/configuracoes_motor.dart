import 'package:material_ui/material_ui.dart';

import '../app/preferencias.dart';
import '../dominio/escolhas_do_motor.dart';
import '../l10n/app_localizations.dart';

/// A seção "Stockfish" de Configurações (E05): o tempo de análise e as linhas,
/// guardados no aparelho. As telas leem as escolhas ao voltar.
class ConfiguracoesDoMotor extends StatefulWidget {
  const ConfiguracoesDoMotor({super.key, required this.preferencias});

  final Preferencias preferencias;

  @override
  State<ConfiguracoesDoMotor> createState() => _ConfiguracoesDoMotorState();
}

class _ConfiguracoesDoMotorState extends State<ConfiguracoesDoMotor> {
  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final preferencias = widget.preferencias;
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.timer_outlined),
          title: Text(textos.tempoDeAnalise),
          subtitle: Text(textos.tempoDeAnaliseSubtitulo),
        ),
        _Opcoes(
          key: const Key('motor-tempo'),
          opcoes: {
            for (final t in TempoDeAnalise.values)
              t: textos.segundosDeAnalise(t.segundos),
          },
          escolhida: preferencias.tempoDoMotor,
          aoEscolher: (t) => setState(() => preferencias.tempoDoMotor = t),
        ),
        ListTile(
          leading: const Icon(Icons.format_list_numbered),
          title: Text(textos.linhasDoMotor),
          subtitle: Text(textos.linhasDoMotorSubtitulo),
        ),
        _Opcoes(
          key: const Key('motor-linhas'),
          opcoes: {for (final n in linhasDoMotorPossiveis) n: '$n'},
          escolhida: preferencias.linhasDoMotor,
          aoEscolher: (n) => setState(() => preferencias.linhasDoMotor = n),
        ),
      ],
    );
  }
}

/// Botões ligados, na largura toda.
class _Opcoes<T extends Object> extends StatelessWidget {
  const _Opcoes({
    super.key,
    required this.opcoes,
    required this.escolhida,
    required this.aoEscolher,
  });

  final Map<T, String> opcoes;
  final T escolhida;
  final ValueChanged<T> aoEscolher;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: SegmentedButton<T>(
      expandedInsets: EdgeInsets.zero,
      segments: [
        for (final MapEntry(:key, :value) in opcoes.entries)
          ButtonSegment(value: key, label: Text(value, maxLines: 1)),
      ],
      selected: {escolhida},
      onSelectionChanged: (escolha) => aoEscolher(escolha.single),
    ),
  );
}
