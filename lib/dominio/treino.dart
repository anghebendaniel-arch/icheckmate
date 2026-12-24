/// O treino do repertório (T01a; tela na T01b): o app joga o adversário, a
/// pessoa joga os lances guardados da cor do repertório, cada um pedido uma
/// vez só, e cada linha nova sai da posição mais funda da anterior de onde
/// ainda falta algum.
library;

import 'dart:math';

import 'package:dartchess/dartchess.dart';

import 'arvore.dart';
import 'linha_do_estudo.dart';
import 'pendentes_do_treino.dart';
import 'plano.dart';
import 'repertorio.dart';

/// Como a pessoa respondeu um lance: vale o 1º acontecimento da pergunta.
///
/// Vai para o banco pelo nome (T06): valor novo só no fim, e nunca renomear.
enum ResultadoDoLance {
  /// De primeira, sem ajuda.
  certo,

  /// Jogou fora do repertório antes de pedir ajuda.
  errado,

  /// Pediu a dica antes de errar.
  comDica,

  /// Viu a resposta sem ter errado antes, com ou sem dica.
  resposta,
}

/// Uma pergunta respondida.
class LanceTreinado {
  const LanceTreinado({
    required this.lance,
    required this.indice,
    required this.resultado,
    this.jogadoNoLugar,
  });

  final LanceDaArvore lance;

  /// O índice do meio-lance na linha (para o `lanceNumerado`).
  final int indice;

  final ResultadoDoLance resultado;

  /// O SAN do 1º lance fora do repertório jogado nesta pergunta, seja qual
  /// for o [resultado]; nulo se não houve.
  final String? jogadoNoLugar;

  @override
  String toString() =>
      'LanceTreinado(${lanceNumerado(indice, lance.san)}, ${resultado.name})';
}

/// De quem é a vez na sessão.
sealed class VezDoTreino {
  const VezDoTreino();
}

/// O app joga [lance]: um do adversário ou, com alvos parciais, um da pessoa
/// que não é pedido.
class VezDoApp extends VezDoTreino {
  const VezDoApp(this.lance);

  final LanceDaArvore lance;
}

/// A pessoa joga.
class SuaVez extends VezDoTreino {
  const SuaVez();
}

/// A linha acabou e ainda falta lance.
class FimDaLinha extends VezDoTreino {
  const FimDaLinha(this.comecoDaProxima);

  /// Quantos meios-lances a próxima linha já tem ao começar (0 = posição
  /// inicial).
  final int comecoDaProxima;
}

/// Não falta mais nenhum lance ou, no fim de uma linha, a sessão chegou ao
/// tamanho dela.
class FimDoTreino extends VezDoTreino {
  const FimDoTreino();
}

/// O que aconteceu com o lance jogado em [SessaoDeTreino.responder].
sealed class RetornoDaResposta {
  const RetornoDaResposta();
}

/// Era um pendente: a linha andou e a pergunta entrou nas respostas.
class LanceRespondido extends RetornoDaResposta {
  const LanceRespondido(this.resposta);

  final LanceTreinado resposta;
}

/// Está guardado na posição, mas não falta (já respondido ou fora dos
/// alvos). Não conta e a pergunta continua.
class JaTreinado extends RetornoDaResposta {
  const JaTreinado(this.lance);

  final LanceDaArvore lance;
}

/// Lance legal que não está guardado na posição. A pergunta continua.
class ForaDoRepertorio extends RetornoDaResposta {
  const ForaDoRepertorio(this.san);

  final String san;
}

/// Lance ilegal, ou promoção sem a peça. Nada muda.
class LanceIlegal extends RetornoDaResposta {
  const LanceIlegal();
}

/// Uma sessão de treino, do começo ao fim. Mutável; a árvore não muda durante
/// o treino (na pausa, quem segue é a sessão de [SessaoDeTreino.seguindoEm]). Chamada fora da vez lança [StateError].
class SessaoDeTreino {
  /// [comeco]: de onde a sessão parte (cortado se saiu da árvore); os lances
  /// até ele fazem parte da linha e não são pedidos. [alvos]: ids dos lances
  /// a pedir (nulo = todos os da cor que se alcançam do começo; os outros
  /// ids são ignorados). [tamanho]: quantos lances pedir (T16); a sessão acaba
  /// no fim da linha em que chega a ele, e o que falta fica em [paraDepois]
  /// (nulo = tudo). [sorteio]: embaralha uma vez os lances do adversário; sem
  /// ele, vale a ordem de gravação.
  SessaoDeTreino(
    this.arvore,
    this.cor, {
    LinhaDoEstudo comeco = LinhaDoEstudo.inicial,
    Set<int>? alvos,
    this.tamanho,
    Random? sorteio,
  }) : assert(tamanho == null || tamanho > 0),
       _linha = comeco.cortada(arvore) {
    _tamanhoDoComeco = _linha.lances.length;
    final posicao = _linha.posicaoAtual(arvore);
    if (posicao == null) return;
    final pendentes = PendentesDoTreino(
      arvore,
      cor,
      posicao,
      alvos: alvos,
      sorteio: sorteio,
    );
    if (pendentes.quantos == 0) return;
    _pendentes = pendentes;
    _trilha.add(posicao.id);
    _linhaAtual = 1;
    _contar();
  }

  /// A [antes] sem os lances que ela não pede mais (ver [seguindoEm]).
  SessaoDeTreino._seguindo(
    SessaoDeTreino antes,
    this.arvore, {
    required LinhaDoEstudo linha,
    required int tamanhoDoComeco,
    required PendentesDoTreino pendentes,
  }) : cor = antes.cor,
       tamanho = antes.tamanho,
       _linha = linha,
       _pendentes = pendentes {
    _tamanhoDoComeco = tamanhoDoComeco;
    _respostas.addAll(antes._respostas);
    _certos = antes._certos;
    _linhaAtual = antes._linhaAtual;
    _respondeuNaLinha = antes._respondeuNaLinha;
    _trilha.add(linha.ateAFicha(tamanhoDoComeco - 1).posicaoAtual(arvore)!.id);
    for (final l in linha.lances.skip(tamanhoDoComeco)) {
      _voltou = pendentes.volta(l);
      if (!_voltou) _trilha.add(l.paraPosicaoId);
    }
  }

  /// A [antes] num repertório que ficou sem lances: só as respostas.
  SessaoDeTreino._semNada(SessaoDeTreino antes, this.arvore)
    : cor = antes.cor,
      tamanho = antes.tamanho,
      _linha = LinhaDoEstudo.inicial {
    _tamanhoDoComeco = 0;
    _respostas.addAll(antes._respostas);
    _certos = antes._certos;
    _linhaAtual = antes._linhaAtual - (antes._respondeuNaLinha ? 0 : 1);
    _total = _respostas.length;
    _totalDeLinhas = _linhaAtual;
  }

  final ArvoreDoRepertorio arvore;
  final CorDoRepertorio cor;
  final int? tamanho;

  /// Nulo quando a sessão nasce sem nada a pedir.
  PendentesDoTreino? _pendentes;

  LinhaDoEstudo _linha;
  late final int _tamanhoDoComeco;

  /// As posições da linha, do começo da sessão em diante, sem a repetida por
  /// um lance que volta.
  final _trilha = <int>[];

  /// A linha acabou num lance que volta. Só vale para lance jogado: o último
  /// do começo da sessão também pode ser um desses.
  var _voltou = false;

  /// Alguma resposta foi dada na linha atual.
  var _respondeuNaLinha = false;

  var _total = 0;
  var _linhaAtual = 0;
  var _totalDeLinhas = 0;
  var _certos = 0;
  final _respostas = <LanceTreinado>[];

  /// A pergunta aberta: o resultado, se já está decidido, e o 1º erro.
  ResultadoDoLance? _resultado;
  String? _jogadoNoLugar;

  /// Os lances da posição inicial até a posição mostrada.
  LinhaDoEstudo get linha => _linha;

  /// A linha N de M. O M muda quando a pessoa escolhe, numa bifurcação dela,
  /// um lance que não é o 1º que falta. Os dois são 0 sem nada a pedir.
  int get linhaAtual => _linhaAtual;
  int get totalDeLinhas => _totalDeLinhas;

  /// Quantos lances esta sessão pede, do começo ao fim, e quantos deles ainda
  /// não foram respondidos. Com [tamanho], o total muda como o M.
  int get total => _total;
  int get faltam => _total - _respostas.length;

  /// Todos os que faltam a partir do começo, também os que esta sessão não vai
  /// pedir.
  int get pendentes => _pendentes?.quantos ?? 0;

  /// No fim, os ids dos lances que o [tamanho] deixou para outro treino.
  Set<int> get paraDepois =>
      vez is FimDoTreino ? _pendentes?.ids ?? const {} : const {};

  int get certos => _certos;

  /// As respostas que não são `certo`, mais a pergunta aberta quando já tem
  /// erro ou ajuda.
  int get aRever => _respostas.length - _certos + (_resultado == null ? 0 : 1);

  /// As perguntas respondidas, na ordem.
  List<LanceTreinado> get respostas => List.unmodifiable(_respostas);

  /// Quantas saídas de cada posição ainda levam a um pendente (para os
  /// testes: tudo 0 no fim do treino sem tamanho).
  Map<int, int> get saidasAbertas => _pendentes?.saidasAbertas ?? const {};

  /// O passo do plano que a pergunta aberta pede (R08a), contado para trás na
  /// linha, e quantos passos o plano tem, com os que ainda vêm depois dele pelo
  /// 1º lance guardado. Nulo se a pergunta não vem depois de uma espera.
  ({int passo, int de})? get passoDoPlano {
    if (!_linha.naEspera || vez is! SuaVez) return null;
    final passo = _linha.passosAteAqui.length + 1;
    final depois = arvore.posicaoPorId(_esperado().paraPosicaoId)!;
    return (passo: passo, de: passo + arvore.passosDepois(depois).length);
  }

  VezDoTreino get vez {
    final pendentes = _pendentes;
    if (pendentes == null || pendentes.quantos == 0) return const FimDoTreino();
    if (_voltou || !pendentes.abertaEm(_trilha.last)) {
      if (tamanho case final n? when _respostas.length >= n) {
        return const FimDoTreino();
      }
      return FimDaLinha(
        _tamanhoDoComeco + _trilha.lastIndexWhere(pendentes.abertaEm),
      );
    }
    if (pendentes.primeiroEm(_trilha.last) != null) return const SuaVez();
    return VezDoApp(pendentes.passagemEm(_trilha.last)!);
  }

  /// Joga o lance do app e o devolve.
  LanceDaArvore jogarDoApp() {
    final vez = this.vez;
    if (vez is! VezDoApp) throw StateError('não é a vez do app: $vez');
    _andar(vez.lance);
    return vez.lance;
  }

  /// A pessoa jogou [lance]. O roque vale com o rei na casa final ou na
  /// torre; a promoção precisa da peça.
  RetornoDaResposta responder(Move lance) {
    final esperado = _esperado();
    final jogada = arvore.oQueAconteceAoJogar(_linha.chaveAtual(arvore), lance);
    switch (jogada.tipo) {
      case TipoDeJogada.ilegal:
        return const LanceIlegal();
      case TipoDeJogada.novo || TipoDeJogada.repete:
        _resultado ??= ResultadoDoLance.errado;
        _jogadoNoLugar ??= jogada.san;
        return ForaDoRepertorio(jogada.san!);
      case TipoDeJogada.jaExiste:
        final guardado = jogada.lanceExistente!;
        if (!_pendentes!.contem(guardado)) return JaTreinado(guardado);
        return LanceRespondido(_registrar(guardado, esperado));
    }
  }

  /// Pede a dica: devolve o 1º pendente da posição, na ordem de gravação.
  LanceDaArvore dica() {
    final esperado = _esperado();
    _resultado ??= ResultadoDoLance.comDica;
    return esperado;
  }

  /// Vê a resposta: devolve o mesmo lance da [dica].
  LanceDaArvore verResposta() {
    final esperado = _esperado();
    if (_jogadoNoLugar == null) _resultado = ResultadoDoLance.resposta;
    return esperado;
  }

  /// Começa a próxima linha, na posição que o [FimDaLinha] diz.
  void proximaLinha() {
    final vez = this.vez;
    if (vez is! FimDaLinha) throw StateError('a linha não acabou: $vez');
    _linha = _linha.ateAFicha(vez.comecoDaProxima - 1);
    _trilha.length = vez.comecoDaProxima - _tamanhoDoComeco + 1;
    _voltou = false;
    _respondeuNaLinha = false;
    _linhaAtual++;
  }

  /// O mesmo treino em pausa, na árvore [nova] (T16b): mesmo começo, respostas,
  /// tamanho e linha, pedindo dos que faltavam só os que ainda se alcançam e
  /// não estão em [semOs]. A pergunta aberta continua, com o erro ou a ajuda que
  /// já tinha, se a posição e algum pendente dela ainda existem; senão, o treino
  /// já está na próxima linha. Se nada mudou, devolve esta mesma sessão. A ordem
  /// do adversário só muda, com o [sorteio], se a árvore mudou.
  SessaoDeTreino seguindoEm(
    ArvoreDoRepertorio nova, {
    Set<int> semOs = const {},
    Random? sorteio,
  }) {
    final antes = _pendentes;
    if (antes == null) return this;
    if (arvore.igualA(nova)) {
      if (!antes.ids.any(semOs.contains)) return this;
      final resto = antes.sem(semOs);
      return SessaoDeTreino._seguindo(
        this,
        arvore,
        linha: _linha,
        tamanhoDoComeco: _tamanhoDoComeco,
        pendentes: resto,
      ).._retomar(this, linhaInteira: true);
    }

    final perguntava = vez is SuaVez;
    var linha = _linha.cortada(nova);
    var inteira = linha.lances.length == _linha.lances.length;
    if (!inteira && perguntava) {
      // A posição da pergunta pode ter ficado, por outro caminho.
      final posicao = nova.posicaoPorId(_trilha.last);
      final caminho = posicao == null ? null : nova.caminhoMaisCurto(posicao);
      if (caminho != null) {
        linha = LinhaDoEstudo(caminho);
        inteira = true;
      }
    }
    final faltavam = {
      for (final id in antes.ids)
        if (!semOs.contains(id))
          if (nova.lancePorId(id) case final lance?)
            if (nova.posicaoPorId(lance.dePosicaoId) case final de?)
              if (nova.alcanca(de)) id,
    };
    final comeco = _linha.ateAFicha(_tamanhoDoComeco - 1).cortada(nova).lances;
    final naLinha =
        comeco.length <= linha.lances.length &&
        comeco.indexed.every((c) => linha.lances[c.$1].id == c.$2.id);
    // Do mesmo começo; se dali não se alcançam todos, da posição inicial.
    for (final tamanhoDoComeco in {if (naLinha) comeco.length, 0}) {
      final posicao = linha.ateAFicha(tamanhoDoComeco - 1).posicaoAtual(nova);
      if (posicao == null) break;
      final pendentes = PendentesDoTreino(
        nova,
        cor,
        posicao,
        alvos: faltavam,
        sorteio: sorteio,
      );
      if (pendentes.quantos < faltavam.length && tamanhoDoComeco > 0) continue;
      return SessaoDeTreino._seguindo(
        this,
        nova,
        linha: linha,
        tamanhoDoComeco: tamanhoDoComeco,
        pendentes: pendentes,
      ).._retomar(this, linhaInteira: inteira);
    }
    // O repertório ficou sem lances.
    return SessaoDeTreino._semNada(this, nova);
  }

  /// Decide onde o treino volta depois de [seguindoEm]. O erro e a ajuda são da
  /// pergunta: sem ela, não passam para a seguinte.
  void _retomar(SessaoDeTreino antes, {required bool linhaInteira}) {
    final vezDeAntes = antes.vez;
    if (vezDeAntes is SuaVez && linhaInteira && vez is SuaVez) {
      _resultado = antes._resultado;
      _jogadoNoLugar = antes._jogadoNoLugar;
    } else if (!linhaInteira || vezDeAntes is! FimDaLinha) {
      final linhaAtual = _linhaAtual + (_respondeuNaLinha ? 1 : 0);
      final acabou = vez is FimDaLinha;
      if (acabou) proximaLinha();
      if (acabou || (!linhaInteira && vez is! FimDoTreino)) {
        _linhaAtual = linhaAtual;
        _respondeuNaLinha = false;
      }
    }
    // A linha começou e não sobrou nenhum lance nela nem depois.
    if (vez is FimDoTreino && !_respondeuNaLinha) _linhaAtual--;
    _contar();
  }

  LanceDaArvore _esperado() {
    final vez = this.vez;
    if (vez is! SuaVez) throw StateError('não é a vez da pessoa: $vez');
    return _pendentes!.primeiroEm(_trilha.last)!;
  }

  LanceTreinado _registrar(LanceDaArvore lance, LanceDaArvore esperado) {
    final resposta = LanceTreinado(
      lance: lance,
      indice: _linha.lances.length,
      resultado: _resultado ?? ResultadoDoLance.certo,
      jogadoNoLugar: _jogadoNoLugar,
    );
    _respostas.add(resposta);
    _respondeuNaLinha = true;
    if (resposta.resultado == ResultadoDoLance.certo) _certos++;
    _resultado = null;
    _jogadoNoLugar = null;
    _pendentes!.responder(lance);
    _andar(lance);
    // A conta já supõe o 1º pendente: só outra escolha a muda.
    if (lance.id != esperado.id) _contar();
    return resposta;
  }

  void _andar(LanceDaArvore lance) {
    _linha = _linha.com(lance);
    if (_pendentes!.volta(lance)) {
      _voltou = true;
    } else {
      _trilha.add(lance.paraPosicaoId);
    }
  }

  void _contar() {
    final respondidos = _respostas.length;
    final (:linhas, :lances) = _pendentes!.oQueAindaSeJoga(
      _trilha,
      acabou: _voltou,
      limite: switch (tamanho) {
        final n? => n - respondidos,
        null => null,
      },
    );
    _totalDeLinhas = _linhaAtual + linhas;
    _total = respondidos + lances;
  }
}
