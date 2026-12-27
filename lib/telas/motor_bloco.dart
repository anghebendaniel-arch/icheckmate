import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../dominio/posicao_no_motor.dart';
import '../dominio/saida_do_motor.dart';
import '../l10n/app_localizations.dart';
import 'icone_do_treino.dart';
import 'motor_barra.dart';
import 'motor_controle.dart';

/// No estudo, o que o 1º lance de uma linha é para o repertório.
enum MarcaDoLance { guardado, novo }

/// O bloco "STOCKFISH" do painel: os melhores lances, com a continuação de
/// cada um. Desligado, nada. O espaço das linhas fica reservado enquanto
/// calcula, e também numa falha: o que vem embaixo não pula.
class BlocoDoMotor extends StatelessWidget {
  const BlocoDoMotor({
    super.key,
    required this.motor,
    required this.aoTocar,
    this.marcaDe,
  });

  final ControleDoMotor motor;

  /// Joga o 1º lance da linha; só recebe lance da posição na tela. Nula, a
  /// linha não aceita toque (treino).
  final ValueChanged<LanceDoMotor>? aoTocar;

  /// Só no estudo; nula para o lance que repete uma posição.
  final MarcaDoLance? Function(LanceDoMotor)? marcaDe;

  /// A tela pode ainda não ter trocado a linha quando chega o 2º toque.
  void _tocar(LanceDoMotor lance) {
    if (motor.mostra && lance.chave == motor.posicao?.chave) aoTocar!(lance);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: motor,
    builder: (context, _) {
      if (!motor.mostra) return const SizedBox.shrink();
      final textos = AppLocalizations.of(context);
      final altura = _alturaDaLinha(context);
      final semCalculo = textoSemCalculo(textos, motor.situacao);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cabecalho(context, textos, semCalculo: semCalculo != null),
          if (semCalculo != null)
            _Aviso(texto: semCalculo)
          else
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: altura * motor.linhasReservadas,
              ),
              child: motor.falhou
                  ? _Falha(aoTentar: motor.tentarDeNovo)
                  : Column(
                      children: [
                        for (final (i, lance) in motor.lances.indexed)
                          _Linha(
                            key: Key('motor-linha-$i'),
                            lance: lance,
                            altura: altura,
                            primeira: i == 0,
                            comMarca: marcaDe != null,
                            marca: marcaDe?.call(lance),
                            aoTocar: aoTocar == null
                                ? null
                                : () => _tocar(lance),
                          ),
                      ],
                    ),
            ),
        ],
      );
    },
  );

  Widget _cabecalho(
    BuildContext context,
    AppLocalizations textos, {
    required bool semCalculo,
  }) {
    final cores = Theme.of(context).colorScheme;
    final andamento = semCalculo || motor.falhou
        ? null
        : switch (motor.profundidade) {
            null => textos.motorCalculando,
            final p when motor.terminou => textos.motorProfundidade(p),
            final p => textos.motorCalculandoNaProfundidade(p),
          };
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      child: Row(
        children: [
          Text(
            textos.tituloDoMotor,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
              color: cores.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              andamento ?? '',
              key: const Key('motor-andamento'),
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, color: cores.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Quanto [tamanho] cresce com a fonte do sistema, pelo texto da etiqueta.
double comAFonte(BuildContext context, double tamanho) =>
    tamanho * MediaQuery.textScalerOf(context).scale(12.5) / 12.5;

/// 30 dp; com a fonte grande, a etiqueta e 4 dp.
double _alturaDaLinha(BuildContext context) =>
    math.max(30, comAFonte(context, 20) + 4);

/// O alto do bloco com o cabeçalho e [linhas] linhas.
double alturaDoBlocoDoMotor(BuildContext context, int linhas) =>
    8 +
    MediaQuery.textScalerOf(context).scale(12) *
        (DefaultTextStyle.of(context).style.height ?? 1.43) +
    4 +
    linhas * _alturaDaLinha(context);

class _Aviso extends StatelessWidget {
  const _Aviso({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: Text(
        texto,
        style: tema.textTheme.bodyMedium?.copyWith(
          color: tema.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _Falha extends StatelessWidget {
  const _Falha({required this.aoTentar});

  final VoidCallback aoTentar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final tema = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: Padding(
        padding: const EdgeInsets.only(left: 14, right: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                textos.motorNaoRespondeu,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: tema.colorScheme.error,
                ),
              ),
            ),
            TextButton(
              key: const Key('motor-tentar'),
              onPressed: aoTentar,
              child: Text(textos.tentarDeNovoOMotor),
            ),
          ],
        ),
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({
    super.key,
    required this.lance,
    required this.altura,
    required this.primeira,
    required this.comMarca,
    required this.marca,
    required this.aoTocar,
  });

  final LanceDoMotor lance;
  final double altura;
  final bool primeira;
  final bool comMarca;
  final MarcaDoLance? marca;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    return InkWell(
      onTap: aoTocar,
      child: SizedBox(
        height: altura,
        child: Row(
          children: [
            const SizedBox(width: 14),
            EtiquetaDaAvaliacao(lance.avaliacao),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                height: altura,
                decoration: primeira
                    ? null
                    : BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            width: 0.5,
                            color: cores.outlineVariant,
                          ),
                        ),
                      ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: lance.numerado,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: cores.onSurface,
                          ),
                          children: [
                            if (lance.continuacao.isNotEmpty)
                              TextSpan(
                                text: '  ${lance.continuacao}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                  color: cores.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (comMarca)
                      SizedBox(
                        width: 40,
                        child: switch (marca) {
                          null => null,
                          MarcaDoLance.guardado => Icon(
                            Icons.check,
                            size: 18,
                            color: corDeCertos(context),
                            semanticLabel: textos.motorLanceGuardado,
                          ),
                          MarcaDoLance.novo => Icon(
                            Icons.add_circle_outline,
                            size: 22,
                            color: cores.primary,
                            semanticLabel: textos.motorLanceNovo,
                          ),
                        },
                      ),
                    SizedBox(width: comMarca ? 4 : 14),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "+0.2" em fundo branco ou "−0.1" em fundo escuro, nos dois temas.
class EtiquetaDaAvaliacao extends StatelessWidget {
  const EtiquetaDaAvaliacao(this.avaliacao, {super.key});

  final Avaliacao avaliacao;

  @override
  Widget build(BuildContext context) {
    final pretas = avaliacao.dasPretas;
    return Container(
      constraints: BoxConstraints(minWidth: comAFonte(context, 42)),
      height: comAFonte(context, 20),
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: pretas ? escuroDoMotor : brancoDoMotor,
        border: pretas ? null : Border.all(color: contornoDoMotor),
        borderRadius: const BorderRadius.all(Radius.circular(5)),
      ),
      // Com `alignment` no Container, a caixa ocuparia a largura toda de um
      // Wrap (T22).
      child: Center(
        widthFactor: 1,
        child: Text(
          avaliacao.texto,
          maxLines: 1,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: pretas ? brancoDoMotor : const Color(0xFF1D1B20),
          ),
        ),
      ),
    );
  }
}
