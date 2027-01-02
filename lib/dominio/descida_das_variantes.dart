/// A profundidade das variantes de Aprender (R14b): em cada nível, cada variante
/// desce pela linha mais comum até o lance mínimo dele.
library;

import 'arvore.dart';
import 'arvore_em_ensaio.dart';
import 'consulta_da_base.dart';
import 'montagem_do_repertorio.dart';
import 'niveis_da_abertura.dart';
import 'nome_da_variante.dart';
import 'sugestoes_da_montagem.dart';

/// As respostas do adversário mais raras que isto, na posição delas, não servem
/// para descer.
const parteParaDescer = 0.1;

/// De cada nível, as posições de cada variante.
typedef PosicoesPorNivel =
    Map<NivelDaAbertura, Map<NomeDaVariante, List<PosicaoDaVariante>>>;

/// Uma variante de um nível depois da descida, com as posições da maior chance
/// para a menor. [comeco]: a mais provável dela no 1º nível em que ela aparece,
/// que dá a chance; [noLivro]: até ali, só teoria (R14e).
typedef VarianteDescida = ({
  NomeDaVariante nome,
  PosicaoDaMontagem comeco,
  bool noLivro,
  List<PosicaoDaVariante> posicoes,
});

/// Do Bronze ao Diamante. De cada nível saem as posições que já entraram num
/// anterior; depois, uma variante de cada vez, na ordem de [_naOrdem], desce de onde
/// parou no nível de antes ou, na 1ª vez, da mais provável dela. A posição a que
/// ela chega é dela, seja qual for o nome próprio ou a chance. Uma posição por
/// [passo].
class DescidaDasVariantes {
  DescidaDasVariantes(
    this.pelaChance, {
    required this.consulta,
    required this.arvore,
    required this.ate,
    required this.puladas,
  });

  /// O que entra em cada nível só pela chance.
  final PosicoesPorNivel pelaChance;
  final ConsultaDaBase consulta;
  final ArvoreDoRepertorio arvore;

  /// Os níveis depois dele não descem: o que há neles não muda os de antes.
  final NivelDaAbertura ate;

  /// Nelas a descida para.
  final Set<String> puladas;

  /// Na ordem em que desceram. Pronto quando o [passo] acaba.
  final Map<NivelDaAbertura, List<VarianteDescida>> variantes = {
    for (final n in NivelDaAbertura.values) n: const [],
  };

  /// As posições que já estão em alguma variante, deste nível ou de um anterior.
  final Set<String> _usadas = {};
  final Set<NomeDaVariante> _apareceram = {};
  final Map<NomeDaVariante, PosicaoDaMontagem> _comecos = {};
  final Map<NomeDaVariante, bool> _noLivro = {};
  final Map<NomeDaVariante, PosicaoDaVariante> _parou = {};

  late final Iterator<void> _passos = _descer().iterator;

  /// Falso: acabou.
  bool passo() => _passos.moveNext();

  Iterable<void> _descer() sync* {
    for (final nivel in NivelDaAbertura.values) {
      if (nivel.index > ate.index) return;
      final daChance = pelaChance[nivel]!;
      for (final MapEntry(key: nome, value: posicoes) in daChance.entries) {
        final comeco = VarianteDeAprender.maisProvavelDe(posicoes);
        _comecos.putIfAbsent(nome, () => comeco.posicao);
        _noLivro.putIfAbsent(nome, () => naTeoria(consulta, comeco.posicao));
        // Antes de tirar as que já entraram: ela pode ser uma delas.
        _parou.putIfAbsent(nome, () => comeco);
      }
      final doNivel = {
        for (final nome in daChance.keys.toList()..sort(_naOrdem))
          nome: [
            for (final p in daChance[nome]!)
              if (!_usadas.contains(p.posicao.chave)) p,
          ],
      };
      _usadas.addAll([
        for (final posicoes in doNivel.values)
          for (final p in posicoes) p.posicao.chave,
      ]);
      for (final MapEntry(key: nome, value: posicoes) in doNivel.entries) {
        var aqui = _parou[nome]!;
        while (aqui.numero < nivel.ateOLance) {
          final seguinte = _seguinte(aqui, posicoes);
          if (seguinte == null) break;
          _parou[nome] = aqui = seguinte;
          yield null;
        }
      }
      variantes[nivel] = [
        for (final MapEntry(key: nome, value: posicoes) in doNivel.entries)
          if (posicoes.isNotEmpty)
            (
              nome: nome,
              comeco: _comecos[nome]!,
              noLivro: _noLivro[nome]!,
              posicoes: _daMaiorChance(posicoes),
            ),
      ];
      _apareceram.addAll(variantes[nivel]!.map((v) => v.nome));
    }
  }

  /// Dois lances depois de [aqui]: uma posição que já está entre as [posicoes] da
  /// variante ou uma nova, que entra nelas. Nula: a descida para.
  PosicaoDaVariante? _seguinte(
    PosicaoDaVariante aqui,
    List<PosicaoDaVariante> posicoes,
  ) {
    final chave = aqui.posicao.chave;
    PosicaoDaVariante? daqui;
    for (final p in posicoes) {
      if (p.posicao.anterior?.anterior?.chave != chave) continue;
      if (daqui == null || p.posicao.chance > daqui.posicao.chance) daqui = p;
    }
    if (daqui != null) return daqui;
    final chegada = _depoisDaResposta(aqui);
    if (chegada == null) return null;
    final guardados = arvore.guardadosEm(chegada.chave);
    final nova = PosicaoDaVariante(
      chegada,
      guardados: guardados,
      sugerido: guardados.isNotEmpty || puladas.contains(chegada.chave)
          ? null
          : primeiraSugestao(consulta, chegada, arvore)?.lance,
    );
    posicoes.add(nova);
    _usadas.add(chegada.chave);
    return nova;
  }

  /// O lance da pessoa em [aqui] e a resposta mais jogada que serve.
  PosicaoDaMontagem? _depoisDaResposta(PosicaoDaVariante aqui) {
    final antes = aqui.posicao;
    if (puladas.contains(antes.chave)) return null;
    final meu = _meuLance(aqui);
    if (meu == null ||
        antes.passouPor(meu.destino) ||
        !consulta.segue(meu.destino)) {
      return null;
    }
    final jogada = PosicaoDaMontagem(meu.destino, antes.chance, antes, meu);
    final lugar = consulta.lugar(jogada.chave);
    for (final r in lugar.respostas) {
      if (r.parte < parteParaDescer) break;
      final lance = lugar.lance(r.uci);
      if (lance == null ||
          jogada.passouPor(lance.destino) ||
          _usadas.contains(lance.destino) ||
          // Guardada, ela fecharia um círculo na árvore.
          arvore.lanceGuardado(jogada.chave, lance.uci) == null &&
              arvore.levaAAlguma(lance.destino, jogada.chaves)) {
        continue;
      }
      // É a escolhida: se o jogo acaba ali, não tenta outra.
      return consulta.segue(lance.destino)
          ? PosicaoDaMontagem(
              lance.destino,
              jogada.chance * r.parte,
              jogada,
              lance,
            )
          : null;
    }
    return null;
  }

  LanceDaMontagem? _meuLance(PosicaoDaVariante aqui) {
    final guardado = aqui.guardados.firstOrNull;
    if (guardado == null) return aqui.sugerido;
    final lugar = consulta.lugar(aqui.posicao.chave);
    return lugar.respostas.any((r) => r.uci == guardado.uci)
        ? lugar.lance(guardado.uci)
        : null;
  }

  /// Primeiro as que já apareceram; em cada parte, da maior chance para a menor;
  /// no empate, pelo nome, o mesmo seja qual for o [ate].
  int _naOrdem(NomeDaVariante a, NomeDaVariante b) {
    final volta = _apareceram.contains(a);
    if (volta != _apareceram.contains(b)) return volta ? -1 : 1;
    final chance = _comecos[b]!.chance.compareTo(_comecos[a]!.chance);
    if (chance != 0) return chance;
    final curto = a.curto.compareTo(b.curto);
    return curto != 0 ? curto : a.familia.compareTo(b.familia);
  }

  /// O sort do Dart não mantém a ordem no empate.
  static List<PosicaoDaVariante> _daMaiorChance(
    List<PosicaoDaVariante> posicoes,
  ) {
    final emOrdem = posicoes.indexed.toList()
      ..sort((a, b) {
        final chance = b.$2.posicao.chance.compareTo(a.$2.posicao.chance);
        return chance != 0 ? chance : a.$1.compareTo(b.$1);
      });
    return [for (final (_, p) in emOrdem) p];
  }
}
