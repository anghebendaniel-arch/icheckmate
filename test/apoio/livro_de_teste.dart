// O Livro de uma abertura (R17) sem tela nem banco.
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/lente_do_livro.dart';
import 'package:icheckmate/dominio/livro_da_abertura.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';
import 'package:icheckmate/dominio/repertorio.dart';

LenteDoLivro lenteDe(
  BaseDeLances base, [
  FaixaDeRating faixa = FaixaDeRating.de1400a1599,
]) => LenteDoLivro(ConsultaDaBase(base, faixa));

/// Sem [arvore], só a [linha] de partida guardada.
LivroDaAbertura livroDe(
  LenteDoLivro lente,
  BaseDeAberturas aberturas, {
  required List<LanceDaMontagem> linha,
  required CorDoRepertorio cor,
  ArvoreDoRepertorio? arvore,
  Set<String> puladas = const {},
}) {
  final guardada = arvore ?? ArvoreDoRepertorio.vazia.comLances(linha);
  return ContaDoLivro(
    MontagemDoRepertorio(consulta: lente, linha: linha, cor: cor),
    guardada,
    aberturas: aberturas,
    puladas: puladas,
  ).deUmaVez();
}

/// A árvore do [livro] com a 1ª sugestão guardada nas posições que [quais] escolhe,
/// com o caminho até elas.
ArvoreDoRepertorio aprendendo(
  LivroDaAbertura livro, {
  bool Function(VarianteDoLivro)? quais,
  int? quantos,
}) {
  final posicoes = [
    for (final v in livro.variantes)
      if (quais?.call(v) ?? true) ...v.posicoes,
  ]..sort((a, b) => a.indice.compareTo(b.indice));
  return posicoes
      .take(quantos ?? posicoes.length)
      .fold(
        livro.arvore,
        (arvore, p) => arvore.comLances([...p.posicao.caminho, ?p.sugerido]),
      );
}

/// Os ids dos lances da pessoa na [arvore].
Set<int> todosDe(ArvoreDoRepertorio arvore, CorDoRepertorio cor) => {
  for (final l in arvore.lances)
    if (arvore.ehDaCor(l, cor)) l.id,
};
