/// O que a montagem com ajuda pergunta, em que ordem e quanto falta (R09b).
/// Tudo sai da árvore gravada, da base, da faixa e da etapa: nada da montagem
/// é guardado.
library;

import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'consulta_da_base.dart';
import 'linha_do_estudo.dart' show lanceNumerado, textoDaFicha;
import 'percurso_da_montagem.dart';
import 'repertorio.dart';
import 'sugestoes_da_montagem.dart';

export 'percurso_da_montagem.dart';

/// Do mais comum ao mais raro: entram as respostas do adversário que aparecem
/// em 1 de cada [umaEmCada] partidas ou mais.
enum EtapaDaMontagem {
  primeira(20),
  segunda(50),
  terceira(100);

  const EtapaDaMontagem(this.umaEmCada);

  final int umaEmCada;
  double get corte => 1 / umaEmCada;

  /// 1, 2 ou 3, como a tela diz.
  int get numero => index + 1;
  EtapaDaMontagem? get proxima => values.elementAtOrNull(index + 1);
}

/// O que guardar um lance grava, na ordem, e a árvore de depois.
typedef PlanoDeGuardar = ({
  List<LanceDaMontagem> lances,
  ArvoreDoRepertorio depois,
});

/// O que falta responder num repertório (R09c). [perguntas]: as da [etapa], a
/// primeira que tem alguma, da maior chance para a menor, até [perguntasAVista].
/// [lances]: quantos a pessoa ainda guarda até o fim dela. Há [outras] na etapa
/// ou nas [seguintes], só as que trazem algo.
typedef OQueFalta = ({
  EtapaDaMontagem etapa,
  int lances,
  List<PosicaoDaMontagem> perguntas,
  bool outras,
  List<EtapaDaMontagem> seguintes,
});

const perguntasAVista = 5;

class MontagemDoRepertorio {
  MontagemDoRepertorio({
    required this.consulta,
    required Iterable<LanceDaMontagem> linha,
    required this.cor,
    ArvoreDoRepertorio? antes,
  }) : _antigos = {...?antes?.lances.map((l) => l.id)},
       comeco = linha.fold(
         PosicaoDaMontagem(chaveInicial, 1, null, null),
         (antes, l) => PosicaoDaMontagem(l.destino, 1, antes, l),
       );

  final ConsultaDaBase consulta;
  final CorDoRepertorio cor;

  /// Os lances que o repertório já tinha ao abrir (R09c): não são da montagem.
  final Set<int> _antigos;

  /// A posição de onde a montagem parte.
  final PosicaoDaMontagem comeco;

  /// A base não tem o que sugerir a partir daqui.
  bool get semPartidas => !consulta.segue(comeco.chave);

  /// A 1ª etapa com alguma pergunta; nula se nenhuma das três tem.
  EtapaDaMontagem? primeiraEtapa(ArvoreDoRepertorio arvore) => EtapaDaMontagem
      .values
      .where((e) => percorrer(arvore, e).perguntas.isNotEmpty)
      .firstOrNull;

  /// O lance que leva à pergunta: "2. Bf4" ou, depois de outro lance da pessoa,
  /// "2… g6 3. Nc3". Nulo na própria posição de partida.
  String? rotuloDa(PosicaoDaMontagem pergunta) {
    final caminho = pergunta.caminho;
    final partida = comeco.caminho.length;
    final fim = caminho.length - 1;
    if (fim < partida) return null;
    if (fim == partida) return lanceNumerado(fim, caminho[fim].san);
    return '${lanceNumerado(fim - 1, caminho[fim - 1].san)} '
        '${textoDaFicha(fim, caminho[fim].san)}';
  }

  /// Nulo se as três etapas estão completas.
  OQueFalta? oQueFalta(ArvoreDoRepertorio arvore) {
    final etapa = primeiraEtapa(arvore);
    if (etapa == null) return null;
    final perguntas = percorrer(arvore, etapa).perguntas;
    final lances = faltam(arvore, etapa);
    final seguintes = <EtapaDaMontagem>[];
    var antes = lances;
    for (var e = etapa.proxima; e != null; e = e.proxima) {
      final ate = faltam(arvore, e);
      if (ate > antes) seguintes.add(e);
      antes = ate;
    }
    return (
      etapa: etapa,
      lances: lances,
      perguntas: List.unmodifiable(perguntas.take(perguntasAVista)),
      outras: perguntas.length > perguntasAVista || seguintes.isNotEmpty,
      seguintes: List.unmodifiable(seguintes),
    );
  }

  PercursoDaMontagem percorrer(
    ArvoreDoRepertorio arvore,
    EtapaDaMontagem etapa,
  ) => percorrerAte(arvore, etapa.corte);

  /// O mesmo, até um [corte] qualquer (R14) e pelos lances de [tambem].
  PercursoDaMontagem percorrerAte(
    ArvoreDoRepertorio arvore,
    double corte, {
    Set<LanceDeOnde> tambem = const {},
  }) => andar(arvore, corte: corte, tambem: tambem).ateOFim();

  /// Quantos lances a pessoa ainda guarda até o fim da [etapa], se aceitar
  /// sempre a 1ª sugestão. As [puladas] não contam.
  int faltam(
    ArvoreDoRepertorio arvore,
    EtapaDaMontagem etapa, {
    Set<String> puladas = const {},
  }) {
    var quantas = 0;
    andar(
      arvore,
      corte: etapa.corte,
      responder: (pergunta) {
        if (puladas.contains(pergunta.chave)) return null;
        quantas++;
        return primeiraSugestao(consulta, pergunta, arvore)?.lance;
      },
    ).ateOFim();
    return quantas;
  }

  /// Quantos lances da pessoa a montagem guardou: sem os que o repertório já
  /// tinha nem os da linha de partida.
  int guardados(ArvoreDoRepertorio arvore) => arvore.lances
      .where(
        (l) =>
            !_antigos.contains(l.id) &&
            _daPessoa(arvore, l) &&
            !_daPartida(arvore, l),
      )
      .length;

  bool _daPessoa(ArvoreDoRepertorio arvore, LanceDaArvore l) =>
      arvore.ehDaCor(l, cor);

  bool _daPartida(ArvoreDoRepertorio arvore, LanceDaArvore l) {
    final origem = arvore.posicaoPorId(l.dePosicaoId)!.chave;
    return comeco.caminho.any((a) => a.origem == origem && a.uci == l.uci);
  }

  /// Guardar [novo] em [pergunta]: os lances que faltam no caminho, ele e as
  /// transposições que ele fecha, no percurso até o [corte] e por [tambem].
  PlanoDeGuardar planejar(
    ArvoreDoRepertorio arvore,
    double corte,
    PosicaoDaMontagem pergunta,
    LanceDaMontagem novo, {
    Set<LanceDeOnde> tambem = const {},
  }) {
    final lances = [
      for (final l in [...pergunta.caminho, novo])
        if (arvore.lanceGuardado(l.origem, l.uci) == null) l,
    ];
    var depois = arvore.comLances(lances);
    for (final l in percorrerAte(depois, corte, tambem: tambem).transposicoes) {
      // Uma transposição guardada pode fechar o círculo de outra.
      if (depois.fechaCirculo(l.origem, l.destino)) continue;
      depois = depois.comLances([l]);
      lances.add(l);
    }
    return (lances: List.unmodifiable(lances), depois: depois);
  }

  /// Quantos lances da pessoa saem junto com [antigo] numa troca, sem contar
  /// ele: [depois] já tem o lance novo, e o que serve aos dois fica.
  int seusDepoisDe(ArvoreDoRepertorio depois, LanceDaArvore antigo) => depois
      .planoDeApagar(antigo)
      .lanceIds
      .where(
        (id) => id != antigo.id && _daPessoa(depois, depois.lancePorId(id)!),
      )
      .length;

  /// Ver [AndarDaMontagem].
  AndarDaMontagem andar(
    ArvoreDoRepertorio arvore, {
    required double corte,
    ResponderPergunta? responder,
    Set<LanceDeOnde> tambem = const {},
  }) => AndarDaMontagem(
    consulta: consulta,
    cor: cor,
    comeco: comeco,
    arvore: arvore,
    corte: corte,
    responder: responder,
    tambem: tambem,
  );
}
