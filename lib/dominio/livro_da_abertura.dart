/// O Livro de uma abertura em Aprender (R17): a teoria inteira a partir da posição
/// de partida, com todas as respostas de livro do adversário, por variante. Tudo
/// sai da árvore gravada, da base e da posição de partida: nada disso é guardado, e
/// a faixa de rating não muda nada.
library;

import 'dart:math' show max;

import 'aberturas.dart';
import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'consulta_da_base.dart';
import 'duracao_da_teoria.dart';
import 'lente_do_livro.dart';
import 'linha_do_estudo.dart' show lanceNumerado;
import 'montagem_do_repertorio.dart';
import 'niveis_da_abertura.dart';
import 'nome_da_variante.dart';
import 'nomes_das_variantes.dart';
import 'plano.dart' show vezDaCor;
import 'sugestoes_da_montagem.dart';

/// Uma variante do Livro: uma linha da lista. A chance é a parte das partidas de
/// mestres.
class VarianteDoLivro extends VarianteDeAprender {
  VarianteDoLivro({
    required super.cor,
    required super.nome,
    required super.nomeNaTela,
    required super.nomeDoApp,
    required super.posicoes,
    required super.chance,
  });

  int treinadas(Set<int> treinados) =>
      posicoes.where((p) => p.treinada(treinados)).length;

  /// Quantos lances faltam aprender ou treinar.
  int faltam(Set<int> treinados) => posicoes.length - treinadas(treinados);
}

class LivroDaAbertura {
  LivroDaAbertura._(
    this.montagem,
    this.arvore,
    this.variantes,
    this.saem,
    this.comTudo,
  );

  /// Com a [LenteDoLivro] como consulta.
  final MontagemDoRepertorio montagem;
  final ArvoreDoRepertorio arvore;

  /// Da mais comum entre mestres à mais rara.
  final List<VarianteDoLivro> variantes;

  /// Os lances guardados que saem da teoria onde a pessoa não tem outro, numerados,
  /// do mais comum ao mais raro: o Livro não segue por eles.
  final List<String> saem;

  /// Quantos lances a pessoa joga sem sair do livro, com ele inteiro aprendido.
  final double comTudo;

  /// Quantos lances ele tem; 0: a teoria não passa da posição de partida.
  late final int total = variantes.fold(0, (n, v) => n + v.posicoes.length);

  int treinadas(Set<int> treinados) =>
      variantes.fold(0, (n, v) => n + v.treinadas(treinados));

  /// Arredondada para baixo.
  int porCento(Set<int> treinados) =>
      total == 0 ? 0 : treinadas(treinados) * 100 ~/ total;

  int completas(Set<int> treinados) =>
      variantes.where((v) => v.feita(treinados)).length;

  VarianteDoLivro? variante(NomeDaVariante nome) =>
      variantes.where((v) => v.nome == nome).firstOrNull;

  /// Sem nenhum toque, a escolhida: a primeira por completar ou, sem nenhuma, a
  /// primeira.
  VarianteDoLivro? aVez(Set<int> treinados) =>
      variantes.where((v) => !v.feita(treinados)).firstOrNull ??
      variantes.firstOrNull;

  /// De que variante é cada posição.
  late final Map<String, NomeDaVariante> donas = {
    for (final v in variantes)
      for (final p in v.posicoes) p.posicao.chave: v.nome,
  };

  /// Quantos lances a pessoa joga sem sair do livro só com os [treinados]: para no
  /// primeiro que não é.
  double deAgora(Set<int> treinados) {
    var daPartida = 0;
    for (final l in montagem.comeco.caminho) {
      if (!vezDaCor(l.origem, montagem.cor)) continue;
      final guardado = arvore.lanceGuardado(l.origem, l.uci);
      if (guardado == null || !treinados.contains(guardado.id)) {
        return daPartida.toDouble();
      }
      daPartida++;
    }
    return daPartida +
        DuracaoDaTeoria(
              montagem.consulta,
              meus: (chave) => [
                for (final l in _deTeoria(montagem, arvore, chave))
                  if (treinados.contains(l.guardado.id)) l.lance.destino,
              ],
            )
            .conta(
              montagem.comeco.chave,
              daPessoa: vezDaCor(montagem.comeco.chave, montagem.cor),
            )
            .deUmaVez();
  }
}

/// Os lances guardados da pessoa em [chave] que são de teoria.
List<({LanceDaArvore guardado, LanceDaMontagem lance})> _deTeoria(
  MontagemDoRepertorio montagem,
  ArvoreDoRepertorio arvore,
  String chave,
) => [
  for (final l in arvore.guardadosEm(chave))
    if (montagem.consulta.lugar(chave).lance(l.uci) case final lance?
        when montagem.consulta.andaPor(lance))
      (guardado: l, lance: lance),
];

/// A conta do Livro, uma posição por [passo]: a tela para no meio dela para não
/// travar. Onde a pessoa não tem lance, segue pela teoria que dura mais. Nas
/// [puladas], a conta não segue.
class ContaDoLivro {
  ContaDoLivro(
    this.montagem,
    this.arvore, {
    required this.aberturas,
    this.puladas = const {},
  }) : assert(montagem.consulta is LenteDoLivro);

  final MontagemDoRepertorio montagem;
  final ArvoreDoRepertorio arvore;
  final BaseDeAberturas aberturas;
  final Set<String> puladas;

  final Map<String, LanceDaMontagem> _sugeridos = {};

  /// Todo lance de teoria delas repete uma posição.
  final Set<String> _soRepetem = {};

  ConsultaDaBase get _lente => montagem.consulta;

  /// Nulo: a linha de partida sai da teoria.
  late final AndarDaMontagem? _andar = !naTeoria(_lente, montagem.comeco)
      ? null
      : montagem.andar(
          arvore,
          corte: 0,
          responder: (pergunta) {
            if (puladas.contains(pergunta.chave)) return null;
            final lance = sugestoesDaBase(
              _lente,
              pergunta,
              arvore,
              duracao: _lente.duracao.doLance,
              comEtiqueta: false,
            ).aVista.firstOrNull?.lance;
            if (lance == null) {
              _soRepetem.add(pergunta.chave);
            } else {
              _sugeridos[pergunta.chave] = lance;
            }
            return lance;
          },
        );

  late final ContaDaDuracao _comTudo = DuracaoDaTeoria(
    _lente,
    meus: (chave) =>
        arvore.guardadosEm(chave).isEmpty && !_soRepetem.contains(chave)
        ? null
        : [for (final l in _deTeoria(montagem, arvore, chave)) l.lance.destino],
  ).conta(montagem.comeco.chave, daPessoa: _daPessoa(montagem.comeco.chave));

  /// Quanto a teoria dura depois de uma pergunta, antes de chegar a ela: a escolha
  /// do lance faria essa conta de uma vez, e a 1ª pergunta tem o livro inteiro
  /// pela frente (segundos, numa abertura grande).
  ContaDaDuracao? _antes;
  final Set<String> _duracaoPronta = {};

  bool _daPessoa(String chave) => vezDaCor(chave, montagem.cor);

  /// Falso: acabou, e o [livro] está pronto.
  bool passo() {
    final andar = _andar;
    if (andar == null) return false;
    if (_antes case final antes?) {
      if (!antes.passo()) _antes = null;
      return true;
    }
    if (andar.perguntaSeguinte case final pergunta?
        when _duracaoPronta.add(pergunta.chave)) {
      _antes = _lente.duracao.conta(pergunta.chave, daPessoa: true);
      return true;
    }
    return andar.passo() || _comTudo.passo();
  }

  LivroDaAbertura deUmaVez() {
    while (passo()) {}
    return livro;
  }

  late final LivroDaAbertura livro = _montar();

  LivroDaAbertura _montar() {
    final minhas = <PosicaoDaMontagem>[];
    final saem = <String>[];
    for (final p in _andar?.percurso.posicoes ?? const <PosicaoDaMontagem>[]) {
      if (!_daPessoa(p.chave) ||
          !_lente.segue(p.chave) ||
          _soRepetem.contains(p.chave)) {
        continue;
      }
      final guardados = arvore.guardadosEm(p.chave);
      if (guardados.isNotEmpty &&
          _deTeoria(montagem, arvore, p.chave).isEmpty) {
        saem.addAll(
          guardados.map((l) => lanceNumerado(p.caminho.length, l.san)),
        );
      } else {
        minhas.add(p);
      }
    }
    final daPartida = montagem.comeco.caminho
        .where((l) => _daPessoa(l.origem))
        .length;
    return LivroDaAbertura._(
      montagem,
      arvore,
      List.unmodifiable(_variantes(minhas)),
      List.unmodifiable(saem),
      minhas.isEmpty ? 0 : daPartida + _comTudo.deUmaVez(),
    );
  }

  List<VarianteDoLivro> _variantes(List<PosicaoDaMontagem> minhas) {
    final donas = donasDasPosicoes(minhas, montagem, aberturas);
    final porNome = <NomeDaVariante, List<PosicaoDaVariante>>{};
    for (final p in minhas) {
      final (:nome, :doTronco) = donas[p.chave]!;
      (porNome[nome] ??= []).add(
        PosicaoDaVariante(
          p,
          guardados: [
            for (final l in _deTeoria(montagem, arvore, p.chave)) l.guardado,
          ],
          sugerido: _sugeridos[p.chave],
          doTronco: doTronco,
        ),
      );
    }
    final comecos = {
      for (final MapEntry(key: nome, value: posicoes) in porNome.entries)
        nome: VarianteDeAprender.maisProvavelDe(posicoes).posicao,
    };
    final nomes = NomesNaTela(
      porNome.keys,
      comecos: comecos,
      montagem: montagem,
    );
    return [
      for (final MapEntry(key: nome, value: posicoes) in porNome.entries)
        VarianteDoLivro(
          cor: montagem.cor,
          nome: nome,
          nomeNaTela: nomes.de(nome),
          nomeDoApp: nomes.doApp[nome],
          posicoes: List.unmodifiable(posicoes),
          chance: comecos[nome]!.chance,
        ),
    ]..sort((a, b) {
      final chance = b.chance.compareTo(a.chance);
      if (chance != 0) return chance;
      final curto = a.nome.curto.compareTo(b.nome.curto);
      return curto != 0 ? curto : a.nome.familia.compareTo(b.nome.familia);
    });
  }
}

/// A teoria passa da posição de partida da [montagem], que tem a [LenteDoLivro]:
/// sem fazer a conta, para o resultado da prova saber se há Livro (R17).
bool temLivro(MontagemDoRepertorio montagem) {
  final MontagemDoRepertorio(:consulta, :comeco, :cor) = montagem;
  if (!naTeoria(consulta, comeco)) return false;
  return vezDaCor(comeco.chave, cor)
      ? consulta.segue(comeco.chave)
      : consulta
            .lugar(comeco.chave)
            .respostas
            .any(
              (r) => consulta.segue(
                consulta.lugar(comeco.chave).lance(r.uci)!.destino,
              ),
            );
}

/// "uns N": nunca 0 quando há algum.
int unsLances(double lances) => lances == 0 ? 0 : max(1, lances.round());
