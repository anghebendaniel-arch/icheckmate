import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/arvore.dart';
import '../dominio/linha_do_estudo.dart';
import 'estudo_comentario.dart';
import 'estudo_navegacao.dart';
import 'estudo_painel.dart';
import 'estudo_vista.dart';
import 'nome_da_abertura.dart';

/// O corpo do estudo, de cima para baixo: nome da abertura, tabuleiro, os 7
/// botões e o painel. Toda navegação vira uma linha nova em [aoIrPara];
/// com [ocupado], nenhum toque vale (um lance grava ou um apagar está em
/// curso).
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
    required this.aoMover,
    required this.aoVirar,
    required this.aoIrPara,
    required this.aoApagar,
    required this.aoComentar,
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
  final void Function(Move, {bool? viaDragAndDrop}) aoMover;
  final VoidCallback aoVirar;
  final ValueChanged<LinhaDoEstudo> aoIrPara;
  final ValueChanged<ItemDoLance> aoApagar;
  final ValueChanged<LanceAComentar> aoComentar;

  /// [acao] só vale sem nada em curso; nula, botão apagado.
  VoidCallback? _seLivre(VoidCallback? acao) => acao == null
      ? null
      : () {
          if (!ocupado) acao();
        };

  /// Ir para [destino]; nulo, botão apagado.
  VoidCallback? _ir(LinhaDoEstudo? destino) =>
      destino == null ? null : () => aoIrPara(destino);

  @override
  Widget build(BuildContext context) {
    final a = arvore;
    final semLances = vista.itens.isEmpty || a == null;
    final caminho = vista.outroCaminho;
    final ultimo = vista.ultimoLance;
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
            Chessboard(
              key: const Key('estudo-tabuleiro'),
              size: lado,
              controller: tabuleiro,
              orientation: pretasEmbaixo ? Side.black : Side.white,
              shapes: mostrarSetas ? vista.setas : const {},
              onMove: aoMover,
            ),
            NavegacaoDoEstudo(
              aoVirar: _seLivre(aoVirar),
              aoIrAoInicio: _seLivre(
                linha.naInicial ? null : () => aoIrPara(LinhaDoEstudo.inicial),
              ),
              aoVoltar: _seLivre(
                linha.naInicial ? null : () => aoIrPara(linha.voltar()),
              ),
              aoAvancar: _seLivre(
                semLances ? null : () => aoIrPara(linha.avancar(a)),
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
                  : PainelDoEstudo(
                      falhou: falhou,
                      fichas: vista.fichas,
                      ultimoLance: ultimo,
                      aoComentar: _seLivre(
                        ultimo == null ? null : () => aoComentar(ultimo),
                      ),
                      outroCaminho: vista.textoDoOutroCaminho,
                      itens: vista.itens,
                      aoTocarFicha: (i) {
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
                    ),
            ),
          ],
        );
      },
    );
  }
}
