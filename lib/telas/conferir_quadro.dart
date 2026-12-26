import 'package:material_ui/material_ui.dart';

import '../dominio/datas_do_treino.dart';
import '../dominio/lances_a_conferir.dart';
import '../dominio/lances_conferidos.dart';
import '../l10n/app_localizations.dart';
import 'conferir_controle.dart';
import 'icone_do_treino.dart';

/// "hoje, 11:52", "ontem, 21:10" ou "em 21/12".
String dataDaConferencia(
  AppLocalizations textos,
  DateTime quando,
  DateTime agora,
) {
  final (:dia, :data, :hora) = diaDoTreino(quando, agora);
  return switch (dia) {
    DiaDoTreino.hoje => textos.hojeAsNoMeio(hora),
    DiaDoTreino.ontem => textos.ontemAsNoMeio(hora),
    DiaDoTreino.data => textos.noDia(data),
  };
}

/// O fundo dos dois quadros do alto.
class _Fundo extends StatelessWidget {
  const _Fundo({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.fromLTRB(14, 4, 14, 8),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: const BorderRadius.all(Radius.circular(14)),
    ),
    child: child,
  );
}

/// O quadro de antes da 1ª conferência: quantos lances e quanto demora.
class QuadroDeComecar extends StatelessWidget {
  const QuadroDeComecar({super.key, required this.controle});

  final ControleDaConferencia controle;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final comum = TextStyle(
      fontSize: 13.5,
      height: 1.35,
      color: cores.onSurfaceVariant,
    );
    Widget linha(IconData icone, String texto, {Key? chave}) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 20, color: cores.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(texto, key: chave, style: comum),
          ),
        ],
      ),
    );
    return _Fundo(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            textos.lancesSeus(controle.retrato!.total),
            key: const Key('conferir-titulo'),
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w500,
              color: cores.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(textos.conferirResumo, style: comum),
          const SizedBox(height: 4),
          linha(Icons.schedule, switch (minutosNaTela(controle.tempoQueResta)) {
            final minutos? => textos.conferirCercaDe(minutos),
            null => textos.conferirMenosDeUmMinuto,
          }, chave: const Key('conferir-tempo')),
          linha(Icons.pause, textos.conferirComATelaAberta),
          linha(Icons.save, textos.conferirDaParaParar),
        ],
      ),
    );
  }
}

/// O quadro do alto depois da 1ª vez: o andamento, o que falta ou o resultado,
/// com o botão à direita.
class QuadroDaConferencia extends StatelessWidget {
  const QuadroDaConferencia({
    super.key,
    required this.controle,
    required this.agora,
  });

  final ControleDaConferencia controle;
  final DateTime agora;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final retrato = controle.retrato!;
    final RetratoDaConferencia(:total, :conferidos, :faltam) = retrato;
    final terminouEm = controle.terminouEm;
    final tempo = switch (minutosNaTela(controle.tempoQueResta)) {
      final minutos? => textos.faltamUnsMinutos(minutos),
      null => textos.faltaMenosDeUmMinuto,
    };
    final ({String titulo, String? embaixo, Widget? botao, bool barra}) quadro;
    if (controle.falhou) {
      quadro = (
        titulo: textos.motorNaoRespondeu,
        embaixo: null,
        botao: _cheio('conferir-tentar', textos.tentarDeNovoOMotor),
        barra: false,
      );
    } else if (controle.ligada) {
      quadro = (
        titulo: textos.conferidosDeTotal(conferidos, total),
        embaixo: tempo,
        botao: OutlinedButton(
          key: const Key('conferir-parar'),
          onPressed: controle.parar,
          child: Text(textos.conferirParar),
        ),
        barra: true,
      );
    } else if (terminouEm == null) {
      quadro = (
        titulo: textos.paradoEm(conferidos, total),
        embaixo: tempo,
        botao: _cheio('conferir-continuar', textos.conferirContinuar),
        barra: true,
      );
    } else if (faltam.isNotEmpty) {
      quadro = (
        titulo: textos.conferirLancesNovos(faltam.length),
        embaixo: tempo,
        botao: _cheio('conferir-novos', textos.conferirOsNovos),
        barra: false,
      );
    } else {
      quadro = (
        titulo: textos.lancesPerdemVantagem(retrato.perdem.length),
        embaixo: textos.conferidosEm(
          conferidos,
          dataDaConferencia(textos, terminouEm, agora),
        ),
        botao: null,
        barra: false,
      );
    }
    return _Fundo(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quadro.titulo,
                      key: const Key('conferir-titulo'),
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                        color: controle.falhou ? cores.error : cores.onSurface,
                      ),
                    ),
                    if (quadro.embaixo case final embaixo?)
                      Text(
                        embaixo,
                        key: const Key('conferir-tempo'),
                        style: TextStyle(
                          fontSize: 12.5,
                          color: cores.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (quadro.botao case final botao?) ...[
                const SizedBox(width: 12),
                botao,
              ],
            ],
          ),
          if (quadro.barra)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: LinearProgressIndicator(
                key: const Key('conferir-barra'),
                value: conferidos / total,
                minHeight: 6,
                color: cores.primary,
                backgroundColor: cores.secondaryContainer,
                borderRadius: const BorderRadius.all(Radius.circular(3)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _cheio(String chave, String texto) => FilledButton(
    key: Key(chave),
    onPressed: controle.comecar,
    child: Text(texto),
  );
}

/// Tudo conferido, e nada a mostrar.
class NenhumLancePerde extends StatelessWidget {
  const NenhumLancePerde({
    super.key,
    required this.conferidos,
    required this.terminouEm,
    required this.agora,
  });

  final int conferidos;
  final DateTime terminouEm;
  final DateTime agora;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final escuro = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: escuro
                    ? const Color(0xFF1E3A20)
                    : const Color(0xFFD7EFD8),
              ),
              child: Icon(Icons.check, size: 36, color: corDeCertos(context)),
            ),
            const SizedBox(height: 14),
            Text(
              textos.lancesPerdemVantagem(0),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: cores.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              textos.lancesConferidosEm(
                conferidos,
                dataDaConferencia(textos, terminouEm, agora),
              ),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: cores.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
