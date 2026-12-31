import 'dart:math' as math;

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart' show Move, NormalMove, Side;
import 'package:material_ui/material_ui.dart';

import '../dominio/aberturas.dart';
import '../dominio/arvore.dart' show chaveInicial;
import '../dominio/etapas_da_sessao.dart';
import '../dominio/nome_da_variante.dart' show nomeNaListaDeAberturas;
import '../dominio/repertorio.dart';
import 'conferir_lance.dart' show corDaSetaDoQuePerde;
import 'estudo_vista.dart';
import 'etapas_trilho.dart';
import 'montagem_a_decidir.dart';
import 'montagem_controle.dart';
import 'montagem_lance_novo.dart';
import 'montagem_moldura.dart';
import 'montagem_sugestoes.dart';
import 'motor_barra.dart' show corDaSetaDoMotor;
import 'nome_da_abertura.dart';
import 'relembrar_controle.dart';

/// As setas das sugestões que não são a 1ª (#1565C0, 47%).
const _corDasOutras = Color(0x781565C0);

/// O tabuleiro diminui até aqui para as 4 sugestões caberem inteiras.
const _menorTabuleiro = 160.0;

/// Os dados do tabuleiro: a posição do relembrar, o passo da espera, o lance que
/// espera o Stockfish ou a gravação, que já aparece jogado, ou a pergunta.
GameData dadosDaMontagem(
  ControleDaMontagem controle,
  ControleDoRelembrar? relembrar,
) {
  final lado = controle.comeco.cor == CorDoRepertorio.brancas
      ? PlayerSide.white
      : PlayerSide.black;
  if (relembrar != null || controle.presa != null && controle.calculando) {
    final ultimo = relembrar?.passagem.ultimo;
    return dadosDoTabuleiro(
      ultimo?.destino ?? chaveInicial,
      ultimo == null ? null : Move.parse(ultimo.uci),
      aceita: relembrar?.suaVez ?? false,
      lado: lado,
    );
  }
  final aqui = controle.aqui;
  // No fim de uma presa, o tabuleiro fica como o último lance o deixou.
  final jogado =
      controle.jogado ?? (controle.fim == null ? null : controle.ultimo);
  final (chave, ultimo) = switch (controle.espera) {
    MomentoDaEspera(:final chave, :final lance) => (chave, lance),
    null => (jogado?.destino ?? aqui.chave, jogado ?? aqui.lance),
  };
  return dadosDoTabuleiro(
    chave,
    ultimo == null ? null : Move.parse(ultimo.uci),
    aceita: controle.perguntando && jogado == null && controle.aDecidir == null,
    lado: lado,
  );
}

/// As setas das sugestões, com a da 1ª mais forte depois que a ordem sai; ou, com um lance a decidir, a dele e as melhores.
Set<Shape> _setasDasSugestoes(ControleDaMontagem controle) {
  if (controle.calculando ||
      controle.jogado != null ||
      controle.fim != null ||
      controle.espera != null) {
    return const {};
  }
  Arrow seta(String uci, Color cor) {
    final lance = NormalMove.fromUci(uci);
    return Arrow(color: cor, orig: lance.from, dest: lance.to);
  }

  final aDecidir = controle.aDecidir;
  final aVista = switch (aDecidir) {
    null => controle.sugestoes.aVista,
    (:final jogado, gravidade: null, avaliacao: _, perda: _) =>
      controle.melhoresAlemDe(jogado.lance).take(1).toList(),
    (:final jogado, gravidade: _, avaliacao: _, perda: _) =>
      controle.melhoresAlemDe(jogado.lance),
  };
  return {
    // A 1ª por último, por cima das outras.
    for (final (i, s) in aVista.indexed.toList().reversed)
      seta(
        s.lance.uci,
        controle.estaGuardado(s.lance)
            ? corDasSetas
            : i == 0 && controle.ordemDecidida
            ? corDaSetaDoMotor
            : _corDasOutras,
      ),
    if (aDecidir != null)
      seta(
        aDecidir.jogado.lance.uci,
        aDecidir.gravidade == null ? corDasSetas : corDaSetaDoQuePerde,
      ),
  };
}

/// De cima para baixo: o andamento ou, em Aprender, o trilho das etapas (R14c), o nome da abertura, o tabuleiro e o painel. O
/// tabuleiro tem o mesmo tamanho no [relembrar] e nas perguntas.
class CorpoDaMontagem extends StatelessWidget {
  const CorpoDaMontagem({
    super.key,
    required this.controle,
    required this.relembrar,
    required this.etapas,
    required this.tabuleiro,
    required this.aberturas,
  });

  final ControleDaMontagem controle;

  /// Não nulo: a passagem até a primeira pergunta (R14b).
  final ControleDoRelembrar? relembrar;

  /// As da sessão de uma variante, vazias enquanto não se sabe (R14c).
  final List<EtapaDaSessao> etapas;
  final ChessboardController tabuleiro;
  final BaseDeAberturas? aberturas;

  Set<Shape> get _setas {
    final relembrar = this.relembrar;
    if (relembrar == null) return _setasDasSugestoes(controle);
    final lance = setaDoRelembrar(relembrar);
    if (lance == null) return const {};
    final NormalMove(:from, :to) = NormalMove.fromUci(lance.uci);
    return {Arrow(color: corDasSetas, orig: from, dest: to)};
  }

  void _aoMover(Move lance, {bool? viaDragAndDrop}) {
    final relembrar = this.relembrar;
    relembrar != null
        ? relembrar.jogar(lance)
        : controle.jogar(lance, arrastado: viaDragAndDrop ?? false);
  }

  /// No lugar do trilho antes de ele sair, e com ele: o tabuleiro não muda de
  /// tamanho nem de lugar (R14c).
  Widget _trilho(BuildContext context, BoxConstraints tela) {
    final justo =
        tela.maxHeight - alturaDoTrilho(context) - 50 <
        tela.maxWidth +
            alturaDasSugestoes(context, controle, largura: tela.maxWidth);
    final atual = relembrar?.passagem.ensinando ?? true
        ? EtapaDaSessao.aprender
        : EtapaDaSessao.relembrar;
    return etapas.contains(atual)
        ? TrilhoDasEtapas(etapas, atual: atual, justo: justo)
        : SizedBox(height: alturaDoTrilho(context, justo: justo));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, tela) => _colunas(
      context,
      controle.presa == null
          ? AndamentoDaMontagem(controle)
          : _trilho(context, tela),
    ),
  );

  Widget _colunas(BuildContext context, Widget andamento) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      andamento,
      NomeDaAbertura(
        abertura: aberturas?.daLinhaDeChaves(
          relembrar?.passagem.chaves ??
              controle.espera?.chaves ??
              controle.aqui.chaves,
        ),
        posicaoInicial: false,
      ),
      Expanded(
        child: LayoutBuilder(
          builder: (context, espaco) {
            // Deitado: o tabuleiro de um lado, as sugestões do outro.
            final deitado = espaco.maxWidth > espaco.maxHeight + 240;
            final lado = deitado
                ? espaco.maxHeight
                : [
                    espaco.maxWidth,
                    espaco.maxHeight,
                    math.max(
                      _menorTabuleiro,
                      espaco.maxHeight -
                          alturaDasSugestoes(
                            context,
                            controle,
                            largura: espaco.maxWidth,
                          ),
                    ),
                  ].reduce(math.min);
            return Flex(
              direction: deitado ? Axis.horizontal : Axis.vertical,
              children: [
                Stack(
                  children: [
                    Chessboard(
                      key: const Key('montagem-tabuleiro'),
                      size: lado,
                      controller: tabuleiro,
                      settings: ChessboardSettings(
                        animationDuration: controle.animacao,
                      ),
                      orientation:
                          controle.comeco.cor == CorDoRepertorio.brancas
                          ? Side.white
                          : Side.black,
                      shapes: _setas,
                      onMove: _aoMover,
                    ),
                    // Sem aceitar lances, o tabuleiro não avisa do toque.
                    if (controle.espera != null)
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: controle.pularEspera,
                        ),
                      ),
                  ],
                ),
                Expanded(child: _painel()),
              ],
            );
          },
        ),
      ),
    ],
  );

  Widget _painel() {
    if (relembrar case final relembrar?) {
      return PainelDoRelembrar(
        relembrar,
        novo: controle.aqui.caminho.length ~/ 2 + 1,
        abertura: nomeNaListaDeAberturas(
          controle.comeco.lances,
          controle.comeco.cor,
        ),
      );
    }
    if (controle.calculando || controle.fim != null) {
      return const SizedBox.shrink();
    }
    final aDecidir = controle.aDecidir;
    return aDecidir == null
        ? SugestoesDaMontagem(controle: controle, base: aberturas)
        : AvisoDoLance(controle: controle, aDecidir: aDecidir, base: aberturas);
  }
}
