// O caminho de "Montar com ajuda" (R09b): a lista de aberturas, o rating na 1ª
// vez, a montagem no lugar das duas e o estudo no lugar da montagem.
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../dados/gravacao_da_montagem.dart';
import '../dominio/aberturas.dart';
import '../dominio/aberturas_para_montar.dart';
import '../dominio/base_de_lances.dart';
import '../dominio/rating_dos_adversarios.dart';
import '../dominio/repertorio.dart';
import 'montagem_escolher.dart';
import 'montagem_rating.dart';
import 'montagem_tela.dart';

class FluxoDaMontagem {
  FluxoDaMontagem({
    required this.carregarBaseDeLances,
    required this.carregarAberturas,
    required this.gravacao,
    required this.motor,
    required this.preferencias,
    required this.rotaDoEstudo,
  });

  final Future<BaseDeLances> Function() carregarBaseDeLances;
  final Future<BaseDeAberturas> Function() carregarAberturas;
  final GravacaoDaMontagem gravacao;
  final MotorDeAnalise motor;
  final Preferencias preferencias;
  final Route<void> Function(int id, {required bool treinar}) rotaDoEstudo;

  /// O lado da última vez, até o app fechar.
  CorDoRepertorio _lado = CorDoRepertorio.brancas;

  /// Abre a lista por cima de Meus treinos, que é a 1ª rota. Termina uma vez só,
  /// quando a pessoa está de volta a ela. Como em prontos_fluxo.dart, a tela
  /// nova entra por cima, e as de baixo só saem depois de cobertas.
  Future<void> abrir(BuildContext context) {
    final navegador = Navigator.of(context);
    final fim = Completer<void>();

    /// A rota que, ao sair, termina o caminho: as trocadas saem sem um pop.
    late Route<void> ultima;
    void aoSair(Route<void> rota) {
      if (identical(rota, ultima)) fim.complete();
    }

    void noLugar(Route<void> rota) {
      ultima = rota;
      unawaited(
        navegador
            .pushAndRemoveUntil(rota, (r) => r.isFirst)
            .then((_) => aoSair(rota)),
      );
    }

    void montar(AberturaParaMontar abertura, BaseDeLances base) => noLugar(
      MaterialPageRoute<void>(
        builder: (_) => TelaDaMontagem(
          abertura: abertura,
          base: base,
          faixa: preferencias.ratingDosAdversarios ?? ratingDeFabrica,
          gravacao: gravacao,
          motor: motor,
          preferencias: preferencias,
          carregarAberturas: carregarAberturas,
          aoAbrirEstudo: (id, {required treinar}) =>
              noLugar(rotaDoEstudo(id, treinar: treinar)),
        ),
      ),
    );

    void escolher(AberturaParaMontar abertura, BaseDeLances base) {
      if (preferencias.ratingDosAdversarios != null) {
        return montar(abertura, base);
      }
      unawaited(
        navegador.push(
          MaterialPageRoute<void>(
            builder: (_) => TelaDoRating(
              abertura: abertura,
              aoComecar: (faixa) {
                preferencias.ratingDosAdversarios = faixa;
                montar(abertura, base);
              },
            ),
          ),
        ),
      );
    }

    final lista = MaterialPageRoute<void>(
      builder: (_) => TelaDeEscolherAbertura(
        carregarBase: carregarBaseDeLances,
        faixa: preferencias.ratingDosAdversarios ?? ratingDeFabrica,
        lado: _lado,
        aoMudarDeLado: (lado) => _lado = lado,
        aoEscolher: escolher,
      ),
    );
    ultima = lista;
    unawaited(navegador.push(lista).then((_) => aoSair(lista)));
    return fim.future;
  }
}
