part of 'analise_completa.dart';

/// O que a [AnaliseCompleta] faz para abrir e para passar às partidas de agora.
extension _AbrirAAnalise on AnaliseCompleta {
  Future<void> _ler() async {
    final edicao = _edicao;
    final guardada = await arquivo.ler();
    if (!identical(edicao, _edicao)) return;
    _vistas.addAll(guardada.vistas);
    _terminouEm ??= guardada.terminouEm;
  }

  /// Se não abriu, a próxima vez que a tela abre tenta de novo.
  Future<void> _abrirTabela() async {
    try {
      _tabela = await carregarTabela();
      _semTabela = false;
    } catch (erro, pilha) {
      _abrindoTabela = null;
      _semTabela = true;
      relatarErro(erro, pilha, AcaoDoApp.abrirTabelaDeNiveis);
    }
    _leitura = null;
  }

  /// Passa a usar as partidas de agora. As já vistas que ainda não têm medidas
  /// são contadas fora da tela.
  Future<void> _alinhar() => _alinhando ??= () async {
    // O resto só depois de [_alinhando] guardar este Future.
    await null;
    try {
      while (!_carregada || !identical(partidas.partidas, _lista)) {
        final lista = partidas.partidas;
        final semMedidas = [
          for (final p in lista)
            if (_vistas.containsKey(p.endereco) &&
                !_medidas.containsKey(p.endereco))
              p,
        ];
        if (semMedidas.isNotEmpty) {
          final contadas = await _medir((
            partidas: semMedidas,
            vistas: {
              for (final p in semMedidas) p.endereco: _vistas[p.endereco]!,
            },
          ));
          for (final PartidaOnline(:endereco) in semMedidas) {
            // Apagada no meio, ou refeita se o texto não serve.
            if (!_vistas.containsKey(endereco)) continue;
            if (contadas[endereco] case final medidas?) {
              _medidas[endereco] = medidas;
            } else {
              _vistas.remove(endereco);
            }
          }
          if (!identical(lista, partidas.partidas)) continue;
        }
        _assumir(lista);
      }
    } finally {
      _alinhando = null;
    }
  }();

  Future<Map<String, ContagemDasMedidas>> _medir(
    ({List<PartidaOnline> partidas, Map<String, TextoDaVista> vistas}) pedido,
  ) async {
    try {
      return await partidas.foraDaTela(medirVistas, pedido);
    } catch (erro, pilha) {
      // Nada do que já foi visto se perde por falta de um isolate.
      relatarErro(erro, pilha, AcaoDoApp.lerAnalise);
      return medirVistas(pedido);
    }
  }

  void _assumir(List<PartidaOnline> lista) {
    _lista = lista;
    _rating = ratingDaPessoa(lista);
    _soma = SomaDaAnalise();
    _quantasVistas = 0;
    for (final partida in lista) {
      if (_medidas[partida.endereco] case final medidas?) {
        _contar(partida, medidas);
      }
    }
    _carregada = true;
    if (_ligada && total < minimoParaAnalisar) {
      _pararDeRodar();
    } else if (_emVista case (:final partida, :final pedido)
        when !lista.any((p) => p.endereco == partida.endereco)) {
      pedido.cancelar();
    }
    // As que faltavam saíram das 300.
    if (!_ligada && vistas > 0 && faltam == 0 && _terminouEm == null) {
      _terminouEm = partidas.agora();
      _porGravar = true;
      _gravar();
    }
    _mudou();
  }

  void _contar(PartidaOnline partida, ContagemDasMedidas medidas) {
    _quantasVistas++;
    if (_vistas[partida.endereco] != deFora) _soma.somar(partida, medidas);
  }
}
