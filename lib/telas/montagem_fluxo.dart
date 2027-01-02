// O caminho de "Montar com ajuda" (R09b, R09c, C02a). Repertório novo: a lista de
// aberturas ou outra posição, o rating na 1ª vez, a montagem no lugar delas e o
// estudo no lugar da montagem. Um que já existe: o rating na 1ª vez, o que falta
// no lugar dele e a montagem no lugar do que falta.
import 'package:material_ui/material_ui.dart';

import '../app/minhas_partidas.dart';
import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../dados/gravacao_da_montagem.dart';
import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/comeco_da_montagem.dart';
import '../dominio/consulta_da_base.dart';
import '../dominio/etapas_da_sessao.dart';
import '../dominio/leitura_da_analise.dart' show faixaDaPessoa;
import '../dominio/rating_dos_adversarios.dart';
import '../dominio/repertorio.dart';
import '../dominio/sessao_da_variante.dart';
import 'caminho_de_telas.dart';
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
    final caminho = CaminhoDeTelas(context);
    escolher(
      caminho,
      (comeco, base) =>
          comRating(caminho, comeco, () => _montar(caminho, comeco, base)),
    );
    return caminho.fim;
  }

  /// A lista de aberturas e, por cima dela, outra posição.
  void escolher(
    CaminhoDeTelas caminho,
    void Function(ComecoDaMontagem, BaseDeLances) comecar, {
    bool paraAprender = false,
  }) {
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
            paraAprender: paraAprender,
            aoComecar: (comeco) => comecar(comeco, base),
          ),
        ),
      ),
    );
  }

  /// Um repertório novo a partir de [comeco], uma abertura das partidas online
  /// (C02a): sem lista nem tela antes. Termina de volta à tela do contexto.
  Future<void> daPosicao(
    BuildContext context,
    ComecoDaMontagem comeco,
    BaseDeLances base,
  ) {
    final caminho = CaminhoDeTelas(context);
    comRating(caminho, comeco, () => _montar(caminho, comeco, base));
    return caminho.fim;
  }

  /// Um que já existe, a partir do cartão: o estudo entra no lugar da montagem.
  Future<void> continuar(BuildContext context, ComecoDaMontagem comeco) {
    final caminho = CaminhoDeTelas(context);
    _oQueFalta(caminho, comeco);
    return caminho.fim;
  }

  /// Ver [MontarDaqui].
  Future<bool> daqui(
    BuildContext context,
    ComecoDaMontagem comeco, {
    OrigemDaMontagem origem = OrigemDaMontagem.estudo,
  }) async {
    final caminho = CaminhoDeTelas(context);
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

  /// Só as perguntas de uma variante de Aprender (R14), por cima da tela dela:
  /// sem a do que falta nem a de "Etapa pronta". Respondida a última, [treinar]
  /// recebe a árvore e põe o treino no lugar da montagem; nulo: não há lance a
  /// treinar, e a montagem só sai. Termina na volta à tela da variante, também
  /// depois do treino.
  Future<void> daVariante(
    BuildContext context,
    ComecoDaMontagem comeco,
    SessaoDeAprender presa, {
    required BaseDeLances base,
    required ConsultaDaBase consulta,
    required Future<void>? Function(ArvoreDoRepertorio, List<EtapaDaSessao>)
    treinar,
  }) async {
    final navegador = Navigator.of(context);
    Future<void>? treino;
    await navegador.push(
      MaterialPageRoute<void>(
        builder: (_) => TelaDaMontagem(
          comeco: comeco,
          base: base,
          faixa: consulta.daEtiqueta.faixa,
          consulta: consulta,
          gravacao: gravacao,
          motor: motor,
          preferencias: preferencias,
          carregarAberturas: carregarAberturas,
          presa: presa,
          aoAbrirEstudo: (_, {required treinar}) => navegador.pop(),
          aoAcabar: (arvore, etapas) {
            treino = treinar(arvore, etapas);
            if (treino == null) navegador.pop();
          },
        ),
      ),
    );
    await treino;
  }

  void _oQueFalta(
    CaminhoDeTelas caminho,
    ComecoDaMontagem comeco, {
    AbrirEstudo? aoAbrirEstudo,
    OrigemDaMontagem origem = OrigemDaMontagem.estudo,
  }) => comRating(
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

  /// Pergunta o rating, na 1ª vez, e segue. [paraAprender]: no caminho da aba
  /// Aprender (R14).
  void comRating(
    CaminhoDeTelas caminho,
    ComecoDaMontagem comeco,
    VoidCallback seguir, {
    bool paraAprender = false,
  }) {
    if (preferencias.ratingDosAdversarios != null) return seguir();
    caminho.porCima(
      TelaDoRating(
        comeco: comeco,
        paraAprender: paraAprender,
        daPessoa: faixaDaPessoa(partidas.partidas),
        aoComecar: (faixa) {
          preferencias.ratingDosAdversarios = faixa;
          seguir();
        },
      ),
    );
  }

  void _montar(
    CaminhoDeTelas caminho,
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
