import '../dominio/arvore.dart';
import '../dominio/arvore_em_ensaio.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/montagem_do_repertorio.dart';
import '../dominio/sessao_da_variante.dart';
import 'montagem_tipos.dart';

/// Onde a montagem está (saiu do ControleDaMontagem na R14): a etapa ou, em
/// Aprender, a variante a que ela está [presa]; o que falta e o caminho de volta.
class ContaDaMontagem {
  ContaDaMontagem(this.montagem, {this.presa});

  final MontagemDoRepertorio montagem;

  /// Nula em "Montar com ajuda".
  final SessaoDeAprender? presa;

  EtapaDaMontagem etapa = EtapaDaMontagem.primeira;
  late PercursoDaMontagem _percurso;

  double get corte => presa?.corte ?? etapa.corte;
  Set<LanceDeOnde> get _tambem => presa?.lances ?? const {};

  /// Os lances da pessoa guardados nesta montagem; presa, as perguntas desta
  /// sessão já respondidas ou puladas.
  int guardados = 0;

  /// Quantos faltam na etapa ou na sessão; nulo até a 1ª conta.
  int? faltam;

  final Set<String> puladas = {};

  /// As posições das perguntas desta sessão, na ordem em que foram respondidas
  /// ou puladas; a última pode ser a que espera resposta.
  final List<String> caminho = [];

  /// Começa na 1ª etapa que tem alguma pergunta.
  void comecar(ArvoreDoRepertorio arvore) {
    if (presa == null) etapa = montagem.primeiraEtapa(arvore) ?? etapa;
    refazer(arvore);
  }

  /// [respondida]: a posição que acabou de ganhar um lance.
  void refazer(ArvoreDoRepertorio arvore, {String? respondida}) {
    final presa = this.presa;
    // Antes do percurso, que segue os lances dela (R14b).
    presa?.refazer(montagem, arvore, puladas);
    _percurso = montagem.percorrerAte(arvore, corte, tambem: _tambem);
    if (respondida != null) _arrumarOCaminho(arvore, respondida);
    if (presa == null) {
      guardados = montagem.guardados(arvore);
      faltam = montagem.faltam(arvore, etapa, puladas: puladas);
      return;
    }
    guardados = caminho
        .where((c) => puladas.contains(c) || arvore.guardadosEm(c).isNotEmpty)
        .length;
    // O que a conta com as sugestões acha pode não ser alcançado pela montagem.
    faltam = proxima() == null ? 0 : presa.faltam(guardados);
  }

  /// Nula no fim da etapa ou da sessão. [depoisDe]: o destino do último lance
  /// guardado.
  PosicaoDaMontagem? proxima({String? depoisDe}) {
    final presa = this.presa;
    if (presa != null && presa.faltam(guardados) == 0) return null;
    return _percurso.proxima(
      depoisDe: depoisDe,
      puladas: puladas,
      so: presa?.aPerguntar(guardados),
    );
  }

  /// O que guardar [novo] em [pergunta] grava, no mesmo percurso daqui.
  PlanoDeGuardar planejar(
    ArvoreDoRepertorio arvore,
    PosicaoDaMontagem pergunta,
    LanceDaMontagem novo,
  ) => montagem.planejar(arvore, corte, pergunta, novo, tambem: _tambem);

  PosicaoDaMontagem posicao(String chave) => _percurso.posicao(chave)!;

  FimDaEtapa fim(ArvoreDoRepertorio arvore) {
    final depois = presa == null ? etapa.proxima : null;
    return (
      guardados: guardados,
      pulados: puladas.where((c) => _percurso.posicao(c) != null).length,
      acrescenta: depois == null
          ? 0
          : montagem.faltam(arvore, depois, puladas: puladas),
    );
  }

  /// A respondida agora fica por último. Saem a que esperava resposta, que volta
  /// pela fila, e as que já não estão no repertório.
  void _arrumarOCaminho(ArvoreDoRepertorio arvore, String respondida) {
    caminho
      ..removeWhere(
        (c) =>
            c == respondida ||
            _percurso.posicao(c) == null ||
            arvore.guardadosEm(c).isEmpty && !puladas.contains(c),
      )
      ..add(respondida);
  }
}
