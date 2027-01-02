import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../app/relatar_erro.dart';
import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/diagnostico.dart';
import '../dominio/lente_do_livro.dart';
import '../dominio/livro_da_abertura.dart';
import '../dominio/montagem_do_repertorio.dart';
import '../dominio/niveis_da_abertura.dart';

/// Quanto uma conta de Aprender anda antes de deixar a tela desenhar um quadro.
const fatiaDaConta = Duration(milliseconds: 8);

/// A conta do Livro (R17), de uma abertura por vez: fica em memória até outra ser
/// pedida, e um lance novo só refaz o que ele mudou (a lente guarda o que leu da
/// base). Só anda com uma tela que a pediu à vista, em fatias; na volta, continua
/// de onde parou.
class ContasDoLivro extends ChangeNotifier {
  /// As aberturas em que a pessoa tocou em "Abrir mesmo assim", até fechar o app.
  final Set<int> _abertos = {};
  bool abertoMesmoAssim(int id) => _abertos.contains(id);
  void abrirMesmoAssim(int id) {
    if (_abertos.add(id)) notifyListeners();
  }

  int? _id;
  LenteDoLivro? _lente;
  LivroDaAbertura? _livro;

  /// A que falta acabar.
  ContaDoLivro? _conta;

  /// A base não abriu.
  bool get falhou => _falhou;
  bool _falhou = false;

  /// Com um lance novo, o de antes, até o de agora chegar.
  LivroDaAbertura? livro(int id) => id == _id ? _livro : null;

  final Set<Object> _telas = {};
  bool _andando = false;

  /// A [tela] está à vista e mostra o Livro da abertura [id], com a árvore e a
  /// posição de partida do [mapa].
  void pedir(
    Object tela,
    int id,
    MapaDosNiveis mapa,
    BaseDeAberturas aberturas,
  ) {
    _telas.add(tela);
    _preparar(id, mapa, aberturas);
    if (_conta != null && !_andando) unawaited(_andar());
  }

  void largar(Object tela) => _telas.remove(tela);

  /// O de agora, para abrir uma sessão ou o treino dela: sem esperar os quadros.
  LivroDaAbertura deAgora(
    int id,
    MapaDosNiveis mapa,
    BaseDeAberturas aberturas,
  ) {
    _preparar(id, mapa, aberturas);
    if (_conta case final conta?) {
      _livro = conta.deUmaVez();
      _conta = null;
    }
    return _livro!;
  }

  void _preparar(int id, MapaDosNiveis mapa, BaseDeAberturas aberturas) {
    final consulta = mapa.montagem.consulta;
    if (_id != id) {
      _id = id;
      _livro = null;
      _conta = null;
      _lente = null;
    }
    final lente = _lente ??= LenteDoLivro(consulta);
    // A faixa só muda a etiqueta "Mais jogado".
    lente.daEtiqueta = consulta;
    if (_livro case final livro?
        when _ehDe(mapa, livro.montagem, livro.arvore)) {
      _conta = null;
      return;
    }
    if (_conta case final conta?
        when _ehDe(mapa, conta.montagem, conta.arvore)) {
      return;
    }
    _falhou = false;
    _conta = ContaDoLivro(
      MontagemDoRepertorio(
        consulta: lente,
        linha: mapa.montagem.comeco.caminho,
        cor: mapa.montagem.cor,
        antes: mapa.arvore,
      ),
      mapa.arvore,
      aberturas: aberturas,
    );
  }

  static bool _ehDe(
    MapaDosNiveis mapa,
    MontagemDoRepertorio montagem,
    ArvoreDoRepertorio arvore,
  ) =>
      listEquals(montagem.comeco.caminho, mapa.montagem.comeco.caminho) &&
      arvore.igualA(mapa.arvore);

  Future<void> _andar() async {
    _andando = true;
    try {
      while (true) {
        // O fim do quadro pede um quadro: a conta anda também com a tela parada.
        await SchedulerBinding.instance.endOfFrame;
        // Outra pode ter entrado no lugar.
        final conta = _conta;
        if (conta == null || _telas.isEmpty) return;
        final relogio = Stopwatch()..start();
        var falta = true;
        while (relogio.elapsed < fatiaDaConta && (falta = conta.passo())) {}
        if (falta) continue;
        _livro = conta.livro;
        _conta = null;
        notifyListeners();
      }
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirBaseDeLances);
      _conta = null;
      _falhou = true;
      notifyListeners();
    } finally {
      _andando = false;
    }
  }
}
