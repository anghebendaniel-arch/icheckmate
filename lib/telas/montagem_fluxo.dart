// O caminho de "Montar com ajuda" (R09b, R09c, C02a). Repertório novo: a lista de
// aberturas ou outra posição, o rating na 1ª vez, a montagem no lugar delas e o
// estudo no lugar da montagem. Um que já existe: o rating na 1ª vez, o que falta
// no lugar dele e a montagem no lugar do que falta.
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/minhas_partidas.dart';
import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../dados/gravacao_da_montagem.dart';
import '../dominio/aberturas.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/leitura_da_analise.dart' show faixaDaPessoa;
import '../dominio/rating_dos_adversarios.dart';
import '../dominio/repertorio.dart';
import 'montagem_escolher.dart';
import 'montagem_o_que_falta.dart';
import 'montagem_outra_posicao.dart';
import 'montagem_rating.dart';
import 'montagem_tela.dart';
import 'montagem_tipos.dart';

/// Continua um repertório que já existe por cima da tela do contexto: o estudo
/// dele ou, com outra [OrigemDaMontagem], a posição de onde se montou. Termina
/// quando a pessoa está de volta a ela; `true`: para abrir a folha "Treinar",
/// que só existe no estudo.
typedef MontarDaqui = Future<bool> Function(
  BuildContext,
  ComecoDaMontagem, {
  OrigemDaMontagem origem,
});

class FluxoDaMontagem {
  FluxoDaMontagem({
    required this.carregarBaseDeLances,
    required this.carregarAberturas,
    required this.gravacao,
    required this.motor,
    required this.preferencias,
    required this.partidas,
    required this.rotaDoEstudo,
  });

  final Future<BaseDeLances> Function() carregarBaseDeLances;
  final Future<BaseDeAberturas> Function() carregarAberturas;
  final GravacaoDaMontagem gravacao;
  final MotorDeAnalise motor;
  final Preferencias preferencias;

  /// Para a faixa de rating da pessoa (R12).
  final MinhasPartidas partidas;
  final Route<void> Function(int id, {required bool treinar}) rotaDoEstudo;

  /// O lado da última vez, até o app fechar.
  CorDoRepertorio _lado = CorDoRepertorio.brancas;

  FaixaDeRating get _faixa =>
      preferencias.ratingDosAdversarios ?? ratingDeFabrica;

  /// Um repertório novo, a partir de Meus treinos.
  Future<void> abrir(BuildContext context) {
    final caminho = _Caminho(context);
    void comecar(ComecoDaMontagem comeco, BaseDeLances base) =>
        _comRating(caminho, comeco, () => _montar(caminho, comeco, base));
    caminho.noLugar(
      TelaDeEscolherAbertura(
        carregarBase: carregarBaseDeLances,
        faixa: _faixa,
        lado: _lado,
        aoMudarDeLado: (lado) => _lado = lado,
        aoEscolher: (abertura, base) =>
            comecar(ComecoDaMontagem.daLista(abertura), base),
        aoComecarDeOutra: (lado, base) => caminho.porCima(
          TelaDeOutraPosicao(
            base: base,
            faixa: preferencias.ratingDosAdversarios,
            lado: lado,
            carregarAberturas: carregarAberturas,
            aoComecar: (comeco) => comecar(comeco, base),
          ),
        ),
      ),
    );
    return caminho.fim;
  }

  /// Um repertório novo a partir de [comeco], uma abertura das partidas online
  /// (C02a): sem lista nem tela antes. Termina de volta à tela do contexto.
  Future<void> daPosicao(
    BuildContext context,
    ComecoDaMontagem comeco,
    BaseDeLances base,
  ) {
    final caminho = _Caminho(context);
    _comRating(caminho, comeco, () => _montar(caminho, comeco, base));
    return caminho.fim;
  }

  /// Um que já existe, a partir do cartão: o estudo entra no lugar da montagem.
  Future<void> continuar(BuildContext context, ComecoDaMontagem comeco) {
    final caminho = _Caminho(context);
    _oQueFalta(caminho, comeco);
    return caminho.fim;
  }

  /// Ver [MontarDaqui].
  Future<bool> daqui(
    BuildContext context,
    ComecoDaMontagem comeco, {
    OrigemDaMontagem origem = OrigemDaMontagem.estudo,
  }) async {
    final caminho = _Caminho(context);
    var comTreino = false;
    _oQueFalta(
      caminho,
      comeco,
      aoAbrirEstudo: (_, {required treinar}) {
        comTreino = treinar;
        caminho.voltar();
      },
      origem: origem,
    );
    await caminho.fim;
    return comTreino;
  }

  void _oQueFalta(
    _Caminho caminho,
    ComecoDaMontagem comeco, {
    AbrirEstudo? aoAbrirEstudo,
    OrigemDaMontagem origem = OrigemDaMontagem.estudo,
  }) => _comRating(
    caminho,
    comeco,
    () => caminho.noLugar(
      TelaDoQueFalta(
        comeco: comeco,
        faixa: _faixa,
        carregarBase: carregarBaseDeLances,
        aoComecar: (base) => _montar(
          caminho,
          comeco,
          base,
          aoAbrirEstudo: aoAbrirEstudo,
          origem: origem,
        ),
      ),
    ),
  );

  /// Pergunta o rating, na 1ª vez, e segue.
  void _comRating(
    _Caminho caminho,
    ComecoDaMontagem comeco,
    VoidCallback seguir,
  ) {
    if (preferencias.ratingDosAdversarios != null) return seguir();
    caminho.porCima(
      TelaDoRating(
        comeco: comeco,
        daPessoa: faixaDaPessoa(partidas.partidas),
        aoComecar: (faixa) {
          preferencias.ratingDosAdversarios = faixa;
          seguir();
        },
      ),
    );
  }

  void _montar(
    _Caminho caminho,
    ComecoDaMontagem comeco,
    BaseDeLances base, {
    AbrirEstudo? aoAbrirEstudo,
    OrigemDaMontagem origem = OrigemDaMontagem.estudo,
  }) => caminho.noLugar(
    TelaDaMontagem(
      comeco: comeco,
      base: base,
      faixa: _faixa,
      gravacao: gravacao,
      motor: motor,
      preferencias: preferencias,
      carregarAberturas: carregarAberturas,
      origem: origem,
      aoAbrirEstudo:
          aoAbrirEstudo ??
          (id, {required treinar}) =>
              caminho.rotaNoLugar(rotaDoEstudo(id, treinar: treinar)),
    ),
  );
}

/// As rotas por cima da tela que abriu "Montar com ajuda" (Meus treinos ou um
/// estudo), que nunca sai. Como em prontos_fluxo.dart, a tela nova entra por
/// cima, e as de baixo só saem depois de cobertas.
class _Caminho {
  _Caminho(BuildContext context)
    : _navegador = Navigator.of(context),
      _base = ModalRoute.of(context);

  final NavigatorState _navegador;
  final Route<Object?>? _base;
  final Completer<void> _fim = Completer<void>();

  /// A rota mais de baixo do caminho: quando ela sai, ele termina. As trocadas
  /// saem sem um pop.
  Route<void>? _primeira;

  /// Uma vez só, quando a pessoa está de volta à tela que abriu.
  Future<void> get fim => _fim.future;

  void noLugar(Widget tela) =>
      rotaNoLugar(MaterialPageRoute<void>(builder: (_) => tela));

  void rotaNoLugar(Route<void> rota) {
    _primeira = rota;
    _vigiar(
      rota,
      _navegador.pushAndRemoveUntil(
        rota,
        (r) => _base == null ? r.isFirst : identical(r, _base),
      ),
    );
  }

  void porCima(Widget tela) {
    final rota = MaterialPageRoute<void>(builder: (_) => tela);
    _primeira ??= rota;
    _vigiar(rota, _navegador.push(rota));
  }

  void _vigiar(Route<void> rota, Future<void> saida) => unawaited(
    saida.then((_) {
      if (identical(rota, _primeira)) _fim.complete();
    }),
  );

  void voltar() => _navegador.pop();
}
