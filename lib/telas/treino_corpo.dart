import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:material_ui/material_ui.dart';

import '../dominio/repertorio.dart';
import '../dominio/treino.dart';
import '../l10n/app_localizations.dart';
import 'icone_do_treino.dart';
import 'motor_barra.dart';
import 'nome_da_abertura.dart';
import 'treino_ajuda.dart';
import 'treino_altura.dart';
import 'treino_controle.dart';
import 'treino_painel.dart';

/// O corpo do treino, de cima para baixo: progresso, nome da abertura,
/// tabuleiro, botões e painel. O tabuleiro tem dois tamanhos: com o motor
/// fechado e com ele aberto (E01b).
class CorpoDoTreino extends StatelessWidget {
  const CorpoDoTreino({
    super.key,
    required this.controle,
    required this.virado,
    required this.aoVirar,
  });

  final ControleDoTreino controle;
  final bool virado;
  final VoidCallback aoVirar;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controle.motor.noTabuleiro,
    builder: _corpo,
  );

  Widget _corpo(BuildContext context, Widget? _) {
    final motor = controle.motor;
    final comMotor = motor.noTabuleiro.value.mostra;
    final progresso = MediaQuery.textScalerOf(context).scale(20) + 14;
    final pretasEmbaixo =
        (controle.sessao.cor == CorDoRepertorio.pretas) != virado;
    final marca = controle.marca;
    return LayoutBuilder(
      builder: (context, limites) {
        final altura = limites.maxHeight;
        final painel =
            MediaQuery.paddingOf(context).bottom +
            (comMotor
                ? alturaDoPainelComMotor(context, motor.linhasEscolhidas)
                : alturaDoPainelSemMotor(context, limites.maxWidth));
        final livre = math.max(
          altura * 0.4,
          altura - progresso - 50 - _alturaDosBotoes - painel,
        );
        // Como no estudo; se faltar altura para o painel, menor. Com o motor,
        // o tabuleiro tem a altura do quadrado menos a barra.
        final lado = [
          limites.maxWidth,
          altura * 0.6,
          livre + (comMotor ? larguraDaBarraDoMotor : 0),
        ].reduce(math.min);
        return Column(
          children: [
            SizedBox(
              height: progresso,
              child: ProgressoDoTreino(sessao: controle.sessao),
            ),
            NomeDaAbertura(
              abertura: controle.abertura,
              posicaoInicial: controle.posicaoInicial,
            ),
            TabuleiroComMotor(
              motor: motor,
              lado: lado,
              pretasEmbaixo: pretasEmbaixo,
              // Sem a seta do motor: ela seria a resposta.
              tabuleiro: (lado, _) => Chessboard(
                key: const Key('treino-tabuleiro'),
                size: lado,
                controller: controle.tabuleiro,
                settings: ChessboardSettings(
                  animationDuration: controle.animacao,
                ),
                orientation: pretasEmbaixo ? Side.black : Side.white,
                shapes: controle.formas,
                annotations: {
                  if (marca != null)
                    marca.casa: marca.certo ? _acertou : _errou,
                },
                onMove: controle.aoMover,
              ),
            ),
            _Botoes(controle: controle, aoVirar: aoVirar),
            Expanded(child: PainelDoTreino(controle: controle)),
          ],
        );
      },
    );
  }
}

const _acertou = Annotation(symbol: '✓', color: Color(0xFF2E7D32));
const _errou = Annotation(symbol: '✗', color: Color(0xFFB3261E));

const _alturaDosBotoes = 44.0;

/// "Linha 3 de 9", ✓ e ✗, "faltam 27 lances" e a barra (T12).
class ProgressoDoTreino extends StatelessWidget {
  const ProgressoDoTreino({super.key, required this.sessao});

  final SessaoDeTreino sessao;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final cores = Theme.of(context).colorScheme;
    final feitos = sessao.total == 0
        ? 0.0
        : (sessao.total - sessao.faltam) / sessao.total;
    const cantos = BorderRadius.all(Radius.circular(2));
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 4),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                _lado(
                  Alignment.centerLeft,
                  Text(
                    textos.linhaNDeM(sessao.linhaAtual, sessao.totalDeLinhas),
                    key: const Key('treino-linha'),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: cores.onSurface,
                    ),
                  ),
                ),
                _contagem(
                  'treino-certos',
                  Icons.check,
                  sessao.certos,
                  corDeCertos(context),
                ),
                const SizedBox(width: 10),
                _contagem(
                  'treino-a-rever',
                  Icons.close,
                  sessao.aRever,
                  corDeErrados(context),
                ),
                _lado(
                  Alignment.centerRight,
                  Text(
                    textos.faltamLances(sessao.faltam),
                    key: const Key('treino-faltam'),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: cores.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: cantos,
            child: ColoredBox(
              color: cores.secondaryContainer,
              child: Align(
                alignment: Alignment.centerLeft,
                heightFactor: 1,
                child: FractionallySizedBox(
                  widthFactor: feitos,
                  child: SizedBox(
                    height: 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: cores.primary,
                        borderRadius: cantos,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Metade do que sobra do placar; com a fonte grande, diminui até caber.
  Widget _lado(Alignment alinhamento, Widget texto) => Expanded(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alinhamento,
      child: texto,
    ),
  );

  Widget _contagem(String chave, IconData icone, int n, Color cor) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icone, size: 14, color: cor),
      const SizedBox(width: 2),
      Text(
        n.toString(),
        key: Key(chave),
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: cor,
        ),
      ),
    ],
  );
}

/// Virar, "Dica" / "Ver resposta" e a velocidade.
class _Botoes extends StatelessWidget {
  const _Botoes({required this.controle, required this.aoVirar});

  final ControleDoTreino controle;
  final VoidCallback aoVirar;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final dica = controle.ajuda == AjudaDoTreino.nenhuma;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: Tooltip(
              message: textos.virarOTabuleiro,
              child: _Botao(
                key: const Key('treino-virar'),
                icone: Icons.swap_vert,
                aoTocar: aoVirar,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _Botao(
              key: const Key('treino-dica'),
              icone: dica ? Icons.lightbulb_outline : Icons.visibility_outlined,
              texto: dica ? textos.dica : textos.verResposta,
              aoTocar: controle.podePedirAjuda ? controle.pedirAjuda : null,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 74,
            child: Tooltip(
              message: textos.velocidadeDoTreino,
              child: _Botao(
                key: const Key('treino-velocidade'),
                icone: Icons.speed,
                texto: controle.velocidade.texto,
                aoTocar: controle.trocarVelocidade,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Botao extends StatelessWidget {
  const _Botao({
    super.key,
    required this.icone,
    required this.aoTocar,
    this.texto,
  });

  final IconData icone;
  final String? texto;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return TextButton(
      onPressed: aoTocar,
      style: TextButton.styleFrom(
        fixedSize: const Size.fromHeight(36),
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        backgroundColor: cores.surfaceContainer,
        foregroundColor: cores.onSurfaceVariant,
        disabledBackgroundColor: cores.surfaceContainer,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: texto == null ? 24 : 20),
            if (texto case final texto?) ...[
              const SizedBox(width: 6),
              Text(texto),
            ],
          ],
        ),
      ),
    );
  }
}
