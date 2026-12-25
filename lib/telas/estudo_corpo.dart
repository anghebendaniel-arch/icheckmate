import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/arvore.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/plano.dart';
import '../dominio/posicao_no_motor.dart';
import 'estudo_comentario.dart';
import 'estudo_navegacao.dart';
import 'estudo_painel.dart';
import 'estudo_vista.dart';
import 'motor_barra.dart';
import 'motor_bloco.dart';
import 'motor_controle.dart';
import 'motor_painel.dart';
import 'nome_da_abertura.dart';

/// O corpo do estudo, de cima para baixo: nome da abertura, tabuleiro, os 7
/// botões e o painel. Toda navegação vira uma linha nova em [aoIrPara];
/// com [ocupado], nenhum toque vale (um lance grava ou um apagar está em
/// curso). No modo plano ([faixa], R08a), só valem o tabuleiro, o ⇅ e a faixa.
class CorpoDoEstudo extends StatelessWidget {
  const CorpoDoEstudo({
    super.key,
    required this.arvore,
    required this.falhou,
    required this.linha,
    required this.vista,
    required this.semBase,
    required this.tabuleiro,
    required this.pretasEmbaixo,
    required this.mostrarSetas,
    required this.ocupado,
    required this.painelParado,
    required this.faixa,
    required this.motor,
    required this.aoTocarNoMotor,
    required this.aoMover,
    required this.aoVirar,
    required this.aoIrPara,
    required this.aoApagar,
    required this.aoComentar,
    required this.aoApagarPlano,
    required this.aoAnotarPlano,
  });

  /// Nula enquanto não chega (ou se não abriu: [falhou]).
  final ArvoreDoRepertorio? arvore;
  final bool falhou;
  final LinhaDoEstudo linha;
  final VistaDoEstudo vista;

  /// A base de aberturas ainda não carregou: "Posição inicial".
  final bool semBase;
  final ChessboardController tabuleiro;
  final bool pretasEmbaixo;
  final bool mostrarSetas;
  final bool ocupado;

  /// O painel acabou de mudar embaixo do dedo: não recebe toque.
  final bool painelParado;
  final Widget? faixa;
  final ControleDoMotor motor;

  /// O 1º lance de uma linha do motor.
  final ValueChanged<Move> aoTocarNoMotor;
  final void Function(Move, {bool? viaDragAndDrop}) aoMover;
  final VoidCallback aoVirar;
  final ValueChanged<LinhaDoEstudo> aoIrPara;
  final ValueChanged<ItemDoLance> aoApagar;
  final ValueChanged<LanceAComentar> aoComentar;
  final ValueChanged<LanceDaArvore> aoApagarPlano;
  final VoidCallback aoAnotarPlano;

  bool get _anotando => faixa != null;

  /// [acao] só vale sem nada em curso; nula ou no modo plano, botão apagado.
  VoidCallback? _seLivre(VoidCallback? acao) => acao == null || _anotando
      ? null
      : () {
          if (!ocupado) acao();
        };

  /// Ir para [destino]; nulo, botão apagado.
  VoidCallback? _ir(LinhaDoEstudo? destino) =>
      destino == null ? null : () => aoIrPara(destino);

  /// Repete uma posição: sem marca.
  static MarcaDoLance? _marcaDe(ArvoreDoRepertorio arvore, LanceDoMotor l) =>
      switch (arvore.oQueAconteceAoJogar(l.chave, l.lance).tipo) {
        TipoDeJogada.jaExiste => MarcaDoLance.guardado,
        TipoDeJogada.novo => MarcaDoLance.novo,
        TipoDeJogada.repete || TipoDeJogada.ilegal => null,
      };

  @override
  Widget build(BuildContext context) {
    final a = arvore;
    final semLances = a == null || linha.lancesDaPosicao(a).isEmpty;
    final caminho = vista.outroCaminho;
    final ultimo = vista.ultimoLance;
    final plano = vista.plano;
    final anterior = a == null ? null : linha.bifurcacaoAnterior(a);
    final proxima = a == null ? null : linha.proximaBifurcacao(a);
    return LayoutBuilder(
      builder: (context, limites) {
        // Quadrado na largura da tela; deitado, cabe na altura.
        final lado = math.min(limites.maxWidth, limites.maxHeight * 0.6);
        return Column(
          children: [
            NomeDaAbertura(
              abertura: vista.abertura,
              posicaoInicial: linha.naInicial || semBase,
            ),
            TabuleiroComMotor(
              motor: motor,
              lado: lado,
              pretasEmbaixo: pretasEmbaixo,
              tabuleiro: (lado, melhor) => Chessboard(
                key: const Key('estudo-tabuleiro'),
                size: lado,
                controller: tabuleiro,
                orientation: pretasEmbaixo ? Side.black : Side.white,
                shapes: mostrarSetas
                    ? comASetaDoMotor(
                        vista.setas,
                        melhor,
                        corDosGuardados: corDasSetas,
                      )
                    : const {},
                annotations: mostrarSetas ? vista.selos : const {},
                onMove: aoMover,
              ),
            ),
            NavegacaoDoEstudo(
              aoVirar: () {
                if (!ocupado) aoVirar();
              },
              aoIrAoInicio: _seLivre(
                linha.naInicial ? null : () => aoIrPara(LinhaDoEstudo.inicial),
              ),
              aoVoltar: _seLivre(
                linha.naInicial || a == null
                    ? null
                    : () => aoIrPara(linha.voltarSemParar(a)),
              ),
              aoAvancar: _seLivre(
                semLances ? null : () => aoIrPara(linha.avancarSemParar(a)),
              ),
              aoIrAoFim: _seLivre(
                semLances ? null : () => aoIrPara(linha.ateOFim(a)),
              ),
              comBifurcacoes: true,
              aoIrABifurcacaoAnterior: _seLivre(_ir(anterior)),
              aoIrAProximaBifurcacao: _seLivre(_ir(proxima)),
            ),
            Expanded(
              child: a == null && !falhou
                  ? const SizedBox.shrink()
                  : AbsorbPointer(
                      absorbing: painelParado,
                      child: PainelDoEstudo(
                        falhou: falhou,
                        fichas: vista.fichas,
                        esperas: vista.esperas,
                        ultimoLance: ultimo,
                        aoComentar: _seLivre(
                          ultimo == null ? null : () => aoComentar(ultimo),
                        ),
                        outroCaminho: vista.textoDoOutroCaminho,
                        plano: vista.plano,
                        itens: vista.itens,
                        faixa: faixa,
                        iconeDoMotor: IconeDoMotor(motor: motor),
                        blocoDoMotor: BlocoDoMotor(
                          motor: motor,
                          marcaDe: a == null ? null : (l) => _marcaDe(a, l),
                          aoTocar: (l) => aoTocarNoMotor(l.lance),
                        ),
                        aoTocarFicha: _anotando
                            ? null
                            : (i) {
                                if (!ocupado) aoIrPara(linha.ateAFicha(i));
                              },
                        aoTocarOutroCaminho: _seLivre(
                          caminho == null
                              ? null
                              : () => aoIrPara(LinhaDoEstudo(caminho)),
                        ),
                        aoTocarItem: (lance) {
                          if (!ocupado) aoIrPara(linha.com(lance));
                        },
                        aoApagar: (item) {
                          if (!ocupado) aoApagar(item);
                        },
                        aoTocarPlano: _seLivre(
                          plano == null || a == null
                              ? null
                              : () => aoIrPara(linha.entrando(plano.espera, a)),
                        ),
                        aoApagarPlano: _seLivre(
                          plano == null
                              ? null
                              : () => aoApagarPlano(plano.espera),
                        ),
                        aoAnotarPlano: _seLivre(
                          vista.podeAnotarPlano ? aoAnotarPlano : null,
                        ),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}
