// Uma montagem sem tela nem banco (R09b): guarda pela árvore em ensaio.
import 'package:icheckmate/dominio/aberturas_para_montar.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';
import 'package:icheckmate/dominio/sugestoes_da_montagem.dart';

AberturaParaMontar aberturaDeNome(String nome) =>
    aberturasParaMontar.singleWhere((a) => a.nome == nome);

class MontagemDeTeste {
  MontagemDeTeste(
    BaseDeLances base,
    String nome, {
    FaixaDeRating faixa = FaixaDeRating.de1400a1699,
  }) : abertura = aberturaDeNome(nome) {
    montagem = MontagemDoRepertorio(
      consulta: ConsultaDaBase(base, faixa),
      linha: abertura.lances,
      cor: abertura.cor,
    );
  }

  final AberturaParaMontar abertura;
  late final MontagemDoRepertorio montagem;
  ArvoreDoRepertorio arvore = ArvoreDoRepertorio.vazia;
  EtapaDaMontagem etapa = EtapaDaMontagem.primeira;
  final puladas = <String>{};
  String? _ultimo;

  PercursoDaMontagem get percurso => montagem.percorrer(arvore, etapa);
  PosicaoDaMontagem? get pergunta =>
      percurso.proxima(depoisDe: _ultimo, puladas: puladas);

  /// Os lances depois da abertura até a pergunta: "d4 d5 e5".
  String? get ondeEsta => switch (pergunta) {
    null => null,
    final p => sansDe(p),
  };

  String sansDe(PosicaoDaMontagem p) =>
      p.caminho.skip(abertura.lances.length).map((l) => l.san).join(' ');

  /// "uns N".
  int get uns =>
      montagem.guardados(arvore) +
      montagem.faltam(arvore, etapa, puladas: puladas);

  SugestoesDaPosicao get sugestoes =>
      sugestoesDaBase(montagem.consulta, pergunta!, arvore);

  /// Guarda [san] na pergunta de agora; devolve o que foi gravado, em SAN.
  List<String> guardar(String san, [PosicaoDaMontagem? em]) {
    final p = em ?? pergunta!;
    final posicao = posicaoDaChave(p.chave);
    return _guardar(
      p,
      lanceDaMontagem(p.chave, posicao.parseSan(san)!, posicao)!,
    );
  }

  /// Aceita a 1ª sugestão; sem nenhuma, o 1º lance legal, como se fosse o do
  /// Stockfish.
  List<String> aceitar() {
    final p = pergunta!;
    return _guardar(
      p,
      primeiraSugestao(montagem.consulta, p, arvore)?.lance ??
          montagem.consulta.lugar(p.chave).legais.first,
    );
  }

  List<String> _guardar(PosicaoDaMontagem p, LanceDaMontagem lance) {
    final plano = montagem.planejar(arvore, etapa, p, lance);
    arvore = plano.depois;
    _ultimo = lance.destino;
    return [for (final l in plano.lances) l.san];
  }
}
