import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../dados/repositorio_da_arvore.dart';
import '../dados/repositorio_de_treinos.dart';
import '../dominio/repertorio.dart';
import '../l10n/app_localizations.dart';
import 'cartao_treinos.dart';

/// Tabuleiro sem lances (esquema brown, peças cburnett, sem coordenadas,
/// cantos 4 dp), na posição [fen] (padrão: a inicial), com [ultimoLance]
/// marcado.
class MiniTabuleiro extends StatelessWidget {
  const MiniTabuleiro({
    super.key,
    required this.lado,
    required this.cor,
    this.fen = kInitialFEN,
    this.ultimoLance,
    this.formas = const {},
  });

  final double lado;

  /// Cor que fica embaixo.
  final CorDoRepertorio cor;

  /// A posição: FEN ou a chave da árvore (o leitor para no 1º espaço).
  final String fen;
  final Move? ultimoLance;

  /// As setas (T22).
  final Set<Shape> formas;

  @override
  Widget build(BuildContext context) {
    return StaticChessboard(
      size: lado,
      orientation: cor == CorDoRepertorio.brancas ? Side.white : Side.black,
      fen: fen,
      lastMove: ultimoLance,
      shapes: formas,
      settings: const StaticChessboardSettings(
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
    );
  }
}

/// Bolinha de 12 dp com a cor do repertório.
class BolinhaDaCor extends StatelessWidget {
  const BolinhaDaCor({super.key, required this.cor});

  final CorDoRepertorio cor;

  @override
  Widget build(BuildContext context) {
    final brancas = cor == CorDoRepertorio.brancas;
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: brancas ? const Color(0xFFFFFFFF) : const Color(0xFF1D1B20),
        border: Border.all(
          color: brancas
              ? const Color(0xFF79747E)
              : Theme.of(context).colorScheme.outline,
        ),
      ),
    );
  }
}

/// Cartão de Meus treinos: mini tabuleiro na capa, nome, descrição, linha da
/// cor com a contagem, os treinos (T13) e o menu "⋮". Sem [resumo] (carregando
/// ou com falha): posição inicial e só a cor. Sem [treinos] (carregando ou com
/// falha): sem as linhas do treino, e "Treinos anteriores" apagado. "Montar com
/// ajuda" (R09c) e "Conferir com o Stockfish" (E06), apagados sem posições ou
/// sem [resumo].
class CartaoDeRepertorio extends StatelessWidget {
  const CartaoDeRepertorio({
    super.key,
    required this.repertorio,
    required this.resumo,
    required this.treinos,
    required this.agora,
    required this.aoTocar,
    required this.aoVerTreinos,
    required this.aoMontar,
    required this.aoConferir,
    required this.aoEditar,
    required this.aoExportar,
    required this.aoMoverParaALixeira,
  });

  final Repertorio repertorio;
  final ResumoDaArvore? resumo;
  final ResumoDosTreinos? treinos;
  final DateTime agora;
  final VoidCallback aoTocar;
  final VoidCallback aoVerTreinos;
  final VoidCallback aoMontar;
  final VoidCallback aoConferir;
  final VoidCallback aoEditar;
  final VoidCallback aoExportar;
  final VoidCallback aoMoverParaALixeira;

  @override
  Widget build(BuildContext context) {
    final textos = AppLocalizations.of(context);
    final tema = Theme.of(context);
    final secundario = tema.textTheme.bodySmall?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    final r = repertorio;
    final nomeDaCor = r.cor == CorDoRepertorio.brancas
        ? textos.brancas
        : textos.pretas;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: tema.colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: InkWell(
        key: Key('cartao-${r.id}'),
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 0, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MiniTabuleiro(
                lado: 84,
                cor: r.cor,
                fen: resumo?.chaveDaCapa ?? kInitialFEN,
                ultimoLance: switch (resumo?.ultimoLanceDaCapa) {
                  final l? => Move.parse(l.uci),
                  null => null,
                },
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.nome,
                      style: tema.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (r.descricao.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        r.descricao,
                        style: secundario,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        BolinhaDaCor(cor: r.cor),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(switch (resumo) {
                            final resumo? => textos.linhaDaCor(
                              nomeDaCor,
                              textos.contagemDePosicoes(resumo.totalDePosicoes),
                            ),
                            null => nomeDaCor,
                          }, style: secundario),
                        ),
                      ],
                    ),
                    if (treinos case final treinos?
                        when (resumo?.totalDePosicoes ?? 0) > 0)
                      TreinosDoCartao(
                        repertorioId: r.id,
                        treinos: treinos,
                        agora: agora,
                      ),
                  ],
                ),
              ),
              PopupMenuButton<_Opcao>(
                key: Key('menu-${r.id}'),
                tooltip: textos.maisOpcoes,
                icon: const Icon(Icons.more_vert),
                onSelected: (opcao) => switch (opcao) {
                  _Opcao.treinos => aoVerTreinos(),
                  _Opcao.montar => aoMontar(),
                  _Opcao.conferir => aoConferir(),
                  _Opcao.editar => aoEditar(),
                  _Opcao.exportar => aoExportar(),
                  _Opcao.lixeira => aoMoverParaALixeira(),
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    key: Key('treinos-${r.id}'),
                    value: _Opcao.treinos,
                    enabled: (treinos?.treinos ?? 0) > 0,
                    child: Text(textos.treinosAnteriores),
                  ),
                  PopupMenuItem(
                    key: Key('montar-${r.id}'),
                    value: _Opcao.montar,
                    enabled: (resumo?.totalDePosicoes ?? 0) > 0,
                    child: Text(textos.montarComAjuda),
                  ),
                  PopupMenuItem(
                    key: Key('conferir-${r.id}'),
                    value: _Opcao.conferir,
                    enabled: (resumo?.totalDePosicoes ?? 0) > 0,
                    child: Text(textos.conferirComOStockfish),
                  ),
                  PopupMenuItem(
                    value: _Opcao.editar,
                    child: Text(textos.editarNomeEDescricao),
                  ),
                  PopupMenuItem(
                    key: Key('exportar-${r.id}'),
                    value: _Opcao.exportar,
                    child: Text(textos.exportarPgn),
                  ),
                  PopupMenuItem(
                    value: _Opcao.lixeira,
                    child: Text(textos.moverParaALixeira),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Opcao { treinos, montar, conferir, editar, exportar, lixeira }
