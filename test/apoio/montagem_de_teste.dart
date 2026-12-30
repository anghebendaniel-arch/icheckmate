// Uma montagem sem tela nem banco (R09b): guarda pela árvore em ensaio.
import 'package:icheckmate/dominio/aberturas_para_montar.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/comeco_da_montagem.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/dominio/sugestoes_da_montagem.dart';

import 'lances_de_teste.dart';

AberturaParaMontar aberturaDeNome(String nome) =>
    aberturasParaMontar.singleWhere((a) => a.nome == nome);

/// Um repertório de brancas em que, depois de 1. Nf3 e5 2. e4 Nf6, o 3. Ng1
/// volta a uma posição de onde ele já chega ao 2. e4: o círculo passa pela
/// pergunta, que ainda não está gravada.
const linhasDoCirculo = ['Nf3 e5 e4', 'Nc3 Nf6 e4 e5 Nb1 Ng8 Nf3'];

BaseDeLances baseDoCirculo() => baseDeLancesPequena(const {
  'Nf3 e5 e4': {'Nf6': 1000},
  'Nf3 e5 e4 Nf6': {'Ng1': 900, 'Nc3': 100},
});

/// Os lances de [sans] ("d4 Nf6"), da posição inicial.
List<LanceDaMontagem> linhaDaMontagem(String sans) {
  final linha = <LanceDaMontagem>[];
  for (final san in sans.split(' ').where((s) => s.isNotEmpty)) {
    final origem = linha.lastOrNull?.destino ?? chaveInicial;
    final posicao = posicaoDaChave(origem);
    linha.add(lanceDaMontagem(origem, posicao.parseSan(san)!, posicao)!);
  }
  return linha;
}

class MontagemDeTeste {
  MontagemDeTeste(
    BaseDeLances base,
    String nome, {
    FaixaDeRating faixa = FaixaDeRating.de1400a1599,
  }) : this.de(
         base,
         ComecoDaMontagem.daLista(aberturaDeNome(nome)),
         faixa: faixa,
       );

  /// De qualquer posição, também num repertório que já existe (R09c).
  MontagemDeTeste.de(
    BaseDeLances base,
    this.comeco, {
    FaixaDeRating faixa = FaixaDeRating.de1400a1599,
  }) : arvore = comeco.existente?.arvore ?? ArvoreDoRepertorio.vazia {
    montagem = MontagemDoRepertorio(
      consulta: ConsultaDaBase(base, faixa),
      linha: comeco.lances,
      cor: comeco.cor,
      antes: comeco.existente?.arvore,
    );
  }

  /// Uma posição, sem repertório; ou a [arvore] continuada dali.
  MontagemDeTeste.daLinha(
    BaseDeLances base,
    String sans,
    CorDoRepertorio cor, {
    ArvoreDoRepertorio? arvore,
  }) : this.de(
         base,
         ComecoDaMontagem(
           nome: 'Teste',
           cor: cor,
           lances: linhaDaMontagem(sans),
           existente: arvore == null ? null : (id: 1, arvore: arvore),
         ),
       );

  final ComecoDaMontagem comeco;
  late final MontagemDoRepertorio montagem;
  ArvoreDoRepertorio arvore;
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
      p.caminho.skip(comeco.lances.length).map((l) => l.san).join(' ');

  /// "uns N".
  int get uns =>
      montagem.guardados(arvore) +
      montagem.faltam(arvore, etapa, puladas: puladas);

  /// Como a tela: a árvore com o caminho da pergunta.
  SugestoesDaPosicao get sugestoes {
    final p = pergunta!;
    return sugestoesDaBase(montagem.consulta, p, arvore.comLances(p.caminho));
  }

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
    final plano = montagem.planejar(arvore, etapa.corte, p, lance);
    arvore = plano.depois;
    _ultimo = lance.destino;
    return [for (final l in plano.lances) l.san];
  }
}
