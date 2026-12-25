import 'package:material_ui/material_ui.dart';

import '../app/arquivos_do_aparelho.dart';
import '../app/motor_de_analise.dart';
import '../app/preferencias.dart';
import '../dados/repositorio_da_arvore.dart';
import '../dados/repositorio_de_repertorios.dart';
import '../dados/repositorio_de_treinos.dart';
import '../dominio/aberturas.dart';
import '../dominio/arvore.dart';
import '../dominio/linha_do_estudo.dart';
import '../dominio/repertorio.dart';
import '../dominio/rodada_do_treino.dart';
import '../dominio/treino_antigo.dart';
import 'estudo.dart';
import 'treino.dart';
import 'treino_antigo.dart';
import 'treino_guardar.dart';
import 'treinos_anteriores.dart';

/// Abre as telas de treino de um [repertorio] e as liga ao banco (T06, T18):
/// serve ao estudo e ao "⋮" do cartão. Cada uma vai por cima da que estiver
/// na tela, e o Future termina na volta dela.
class FluxoDosTreinos {
  FluxoDosTreinos(
    BuildContext context, {
    required this.repertorio,
    required this.repertorios,
    required this.arvores,
    required this.treinos,
    required this.salvarArquivo,
    required this.preferencias,
    required this.motor,
    required this.carregarAberturas,
  }) : _navegador = Navigator.of(context);

  final NavigatorState _navegador;
  final Repertorio repertorio;
  final RepositorioDeRepertorios repertorios;
  final RepositorioDaArvore arvores;
  final RepositorioDeTreinos treinos;
  final SalvarArquivo salvarArquivo;
  final Preferencias preferencias;
  final MotorDeAnalise motor;
  final Future<BaseDeAberturas> Function() carregarAberturas;

  Future<void> _abrir(Widget tela) =>
      _navegador.push(MaterialPageRoute<void>(builder: (_) => tela));

  Future<ArvoreDoRepertorio> _lerArvore() =>
      arvores.observarArvore(repertorio.id).first;

  Future<void> abrirTreino(RodadaDoTreino rodada) => _abrir(
    TelaDoTreino(
      repertorio: repertorio,
      rodada: rodada,
      treinos: TreinosDaTela(
        agora: treinos.agora,
        comecar: (rodada) => treinos.comecar(
          repertorio.id,
          tipo: rodada.tipo,
          comeco: rodada.comeco,
          rotulo: rodada.rotulo,
        ),
        lerHistorico: () => treinos.lerHistorico(repertorio.id),
        abrirAntigo: abrirAntigo,
      ),
      preferencias: preferencias,
      motor: motor,
      carregarAberturas: carregarAberturas,
      lerArvore: _lerArvore,
      abrirEstudo: _abrirEstudo,
    ),
  );

  Future<void> abrirAnteriores() => _abrir(
    TelaDeTreinosAnteriores(
      repertorio: repertorio,
      agora: treinos.agora,
      ler: () => treinos.lerTreinos(repertorio.id),
      abrir: abrirAntigo,
    ),
  );

  Future<void> abrirAntigo(TreinoGuardado treino) => _abrir(
    TelaDoTreinoAntigo(
      repertorio: repertorio,
      treino: treino,
      agora: treinos.agora,
      lerRespostas: () => treinos.lerRespostas(treino.id),
      lerArvore: _lerArvore,
      carregarAberturas: carregarAberturas,
      abrirEstudo: _abrirEstudo,
      preferencias: preferencias,
      treinar: abrirTreino,
    ),
  );

  /// O estudo na posição de [linha], sem "Treinar" nem "Treinos anteriores".
  Future<void> _abrirEstudo(LinhaDoEstudo linha) => _abrir(
    TelaDoEstudo(
      repertorioId: repertorio.id,
      repertorios: repertorios,
      arvores: arvores,
      treinos: treinos,
      salvarArquivo: salvarArquivo,
      preferencias: preferencias,
      motor: motor,
      carregarAberturas: carregarAberturas,
      linhaInicial: linha,
    ),
  );
}
