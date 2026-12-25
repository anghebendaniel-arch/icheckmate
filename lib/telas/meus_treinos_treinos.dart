import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/relatar_erro.dart';
import '../dados/repositorio_de_treinos.dart';
import '../dominio/diagnostico.dart';
import '../dominio/repertorio.dart';
import 'meus_treinos.dart';
import 'treinos_fluxo.dart';

/// Os treinos nos cartões (T13) e o que abre por cima deles.
mixin TreinosDosCartoes on State<TelaMeusTreinos> {
  /// Os treinos de cada repertório, lidos uma vez depois da 1ª lista e na
  /// volta do estudo e de "Treinos anteriores": um Stream remontaria todas as
  /// árvores a cada resposta. Nulo até chegar, ou se a leitura falhou.
  Map<int, ResumoDosTreinos>? treinosDosCartoes;
  bool _chegouALista = false;

  /// Só a última leitura pedida vale.
  int _leituraDosTreinos = 0;

  /// Na volta ao app em outro dia, o "último hoje" vira "ontem" (T06b): basta
  /// redesenhar, o banco não mudou.
  late final AppLifecycleListener _volta;

  @override
  void initState() {
    super.initState();
    _volta = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _volta.dispose();
    super.dispose();
  }

  /// Espera a 1ª lista: se o banco não abre, o erro que vale é o dela.
  void aoChegarLista() {
    if (_chegouALista) return;
    _chegouALista = true;
    unawaited(_lerTreinos());
  }

  Future<void> _lerTreinos() async {
    final esta = ++_leituraDosTreinos;
    Map<int, ResumoDosTreinos>? treinos;
    try {
      treinos = await widget.treinos.lerResumos();
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.abrirTreinos);
    }
    if (!mounted || esta != _leituraDosTreinos) return;
    setState(() => treinosDosCartoes = treinos);
  }

  /// Uma tela aberta por vez (dois toques rápidos no cartão abrem uma só).
  bool _telaAberta = false;

  /// Abre o estudo ou "Treinos anteriores": sai o DESFAZER da lixeira, que
  /// valeria por cima, e na volta os treinos são relidos.
  Future<void> abrirPorCima(Future<void> Function() abrir) async {
    if (_telaAberta) return;
    _telaAberta = true;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    try {
      await abrir();
    } finally {
      _telaAberta = false;
    }
    if (mounted) await _lerTreinos();
  }

  Future<void> verTreinos(Repertorio r) => abrirPorCima(
    FluxoDosTreinos(
      context,
      repertorio: r,
      repertorios: widget.repertorios,
      arvores: widget.arvores,
      treinos: widget.treinos,
      salvarArquivo: widget.salvarArquivo,
      preferencias: widget.preferencias,
      motor: widget.motor,
      carregarAberturas: widget.carregarAberturas,
    ).abrirAnteriores,
  );
}
