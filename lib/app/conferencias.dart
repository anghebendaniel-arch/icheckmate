import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../dominio/diagnostico.dart';
import '../dominio/lances_conferidos.dart';
import 'medidor.dart';
import 'relatar_erro.dart';
import 'tela_acesa.dart';

/// A pasta das conferências, na pasta de suporte do app (fora do banco; entra
/// no backup automático do Android, como ele): um arquivo por repertório,
/// `<id>.json`.
const nomeDaPastaDasConferencias = 'conferencias';

/// O que a conferência com o Stockfish (E06) usa do aparelho: os resultados
/// guardados de cada repertório e a tela acesa. No main.dart,
/// [Conferencias.doAparelho]; nos testes, [Conferencias.emMemoria].
class Conferencias {
  /// A pasta só é procurada na 1ª conferência aberta.
  Conferencias.doAparelho({
    this._pasta = getApplicationSupportDirectory,
    this.manterTelaAcesa = manterTelaAcesaNoAparelho,
    required this.calor,
  });

  /// Sem arquivo (testes e cenários).
  Conferencias.emMemoria({
    this.manterTelaAcesa = _semTela,
    this.calor = semCalor,
  }) : _pasta = null;

  static Future<void> _semTela({required bool acesa}) async {}

  final Future<Directory> Function()? _pasta;
  final ManterTelaAcesa manterTelaAcesa;

  /// O do celular: quente, a conferência espera (TEC-10).
  final ValueListenable<CalorDoCelular> calor;

  final Map<int, Future<ConferenciaGuardada>> _abertas = {};

  /// A do repertório de [id]: uma só até o app fechar, lida uma vez. Quem sai da
  /// tela e volta na hora encontra a mesma, também com o arquivo ainda
  /// gravando.
  Future<ConferenciaGuardada> abrir(int id) => _abertas[id] ??= _ler(id);

  /// Termina quando nenhuma tem uma gravação em curso.
  Future<void> get gravado async {
    for (final aberta in [..._abertas.values]) {
      await (await aberta).gravado;
    }
  }

  /// Falha ao ler vai ao Diagnóstico, e a conferência começa do zero.
  Future<ConferenciaGuardada> _ler(int id) async {
    if (_pasta == null) return ConferenciaGuardada._(null, LancesConferidos());
    File? arquivo;
    try {
      final suporte = await _pasta();
      final barra = Platform.pathSeparator;
      arquivo = File(
        '${suporte.path}$barra$nomeDaPastaDasConferencias$barra$id.json',
      );
      if (arquivo.existsSync()) {
        return ConferenciaGuardada._(
          arquivo,
          LancesConferidos.doJson(await arquivo.readAsString()),
        );
      }
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.lerConferencia);
    }
    return ConferenciaGuardada._(arquivo, LancesConferidos());
  }
}

/// A conferência de um repertório: os [lances] na memória e o arquivo deles.
class ConferenciaGuardada {
  ConferenciaGuardada._(this._arquivo, this.lances);

  /// Nulo sem a pasta: vale até fechar o app.
  final File? _arquivo;
  final LancesConferidos lances;

  Future<void>? _emCurso;
  bool _deNovo = false;

  /// Termina quando o arquivo tem o estado atual (testes).
  Future<void> get gravado async {
    for (var emCurso = _emCurso; emCurso != null; emCurso = _emCurso) {
      await emCurso;
    }
  }

  /// Uma gravação por vez, como nas Preferencias: o que mudar durante uma é
  /// gravado no fim dela. Não depende da tela, que pode já ter fechado. Falha
  /// vai ao Diagnóstico.
  void gravar() {
    final arquivo = _arquivo;
    if (arquivo == null) return;
    if (_emCurso != null) {
      _deNovo = true;
      return;
    }
    _emCurso = _gravarAteFicarEmDia(arquivo);
  }

  Future<void> _gravarAteFicarEmDia(File arquivo) async {
    try {
      do {
        _deNovo = false;
        final texto = lances.paraJson();
        try {
          await arquivo.parent.create(recursive: true);
          final temporario = File('${arquivo.path}.tmp');
          await temporario.writeAsString(texto, flush: true);
          await temporario.rename(arquivo.path);
        } catch (erro, pilha) {
          relatarErro(erro, pilha, AcaoDoApp.gravarConferencia);
        }
      } while (_deNovo);
    } finally {
      // No mesmo trecho síncrono do último `while`, como no RegistroDeErros.
      _emCurso = null;
    }
  }
}
