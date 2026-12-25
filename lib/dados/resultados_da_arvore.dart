/// O que o repositório da árvore devolve (saiu de repositorio_da_arvore.dart na
/// R08c).
library;

import '../dominio/arvore.dart';
import 'banco.dart';

/// Para o cartão de Meus treinos (R02b): o "N posições" e a capa.
class ResumoDaArvore {
  const ResumoDaArvore({
    required this.repertorioId,
    required this.totalDePosicoes,
    required this.chaveDaCapa,
    required this.ultimoLanceDaCapa,
  });

  final int repertorioId;
  final int totalDePosicoes;
  final String chaveDaCapa;

  /// Último lance do caminho mais curto até a capa; nulo na inicial.
  final LanceDaArvore? ultimoLanceDaCapa;
}

/// Resultado de [RepositorioDaArvore.gravarLance]. [lanceId] só quando
/// gravou ([TipoDeJogada.novo]).
class ResultadoDaGravacao {
  const ResultadoDaGravacao(this.jogada, this.lanceId);

  final Jogada jogada;
  final int? lanceId;

  TipoDeJogada get tipo => jogada.tipo;
}

/// Resultado de [RepositorioDaArvore.gravarPasso]: a espera e o lance, novos ou
/// já guardados; nulos se o passo não vale ([TipoDeJogada.repete] ou ilegal).
class ResultadoDoPasso {
  const ResultadoDoPasso(
    this.tipo, {
    this.esperaId,
    this.lanceId,
    this.criou = const [],
  });

  final TipoDeJogada tipo;
  final int? esperaId;
  final int? lanceId;

  /// O que este passo gravou, para o [RepositorioDaArvore.apagarPasso]: a
  /// espera, o lance ou os dois, nessa ordem; vazio se nada gravou.
  final List<int> criou;
}

/// O que [RepositorioDaArvore.apagarRamo] tirou, linha por linha, para
/// desfazer com [RepositorioDaArvore.restaurarRamo].
class RamoApagado {
  const RamoApagado({
    required this.repertorioId,
    required this.posicoes,
    required this.lances,
    required this.atualizadoEmAntes,
    required this.atualizadoEmDoApagar,
    required this.maiorLanceIdQueFicou,
    required this.quantidadeDePosicoes,
  });

  final int repertorioId;
  final List<LinhaDePosicao> posicoes;
  final List<LinhaDeLance> lances;

  /// atualizado_em do repertório antes de apagar: o desfazer o devolve.
  final DateTime atualizadoEmAntes;

  /// atualizado_em que o apagar gravou (como o banco o guarda, em segundos)
  /// e o maior id de lance do repertório que ficou (0 se nenhum): o desfazer
  /// só vale se os dois continuam iguais, isto é, se nada mudou depois
  /// (R02c). O id pega o lance gravado no mesmo segundo do apagar, porque o
  /// autoIncrement nunca reusa id.
  final DateTime atualizadoEmDoApagar;
  final int maiorLanceIdQueFicou;

  /// Posições que saíram, sem contar a inicial (PlanoDeApagar).
  final int quantidadeDePosicoes;
}
