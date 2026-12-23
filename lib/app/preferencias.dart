import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../dominio/diagnostico.dart';
import '../dominio/velocidade_do_treino.dart';
import 'relatar_erro.dart';

/// Arquivo das preferências, na pasta de suporte do app (fora do banco; entra
/// no backup automático do Android, como o banco).
const nomeDoArquivoDasPreferencias = 'preferencias.json';

/// Nunca renomear: é a chave do JSON gravado.
const _chaveDaVelocidade = 'velocidade_do_treino';

/// O que a pessoa escolheu e o app guarda (T03: a velocidade do treino), num
/// JSON pequeno. Ausente, corrompido ou com valor desconhecido: o padrão.
/// Falha ao ler ou gravar vai ao Diagnóstico e nunca impede o app de abrir
/// nem o treino: a escolha vale até fechar o app.
class Preferencias {
  Preferencias._(this._arquivo, this._velocidade);

  /// Sem arquivo (testes e cenários).
  Preferencias.emMemoria() : this._(null, VelocidadeDoTreino.umaVez);

  /// Lê [arquivo] e grava nele daqui em diante.
  static Future<Preferencias> abrir(File arquivo) async {
    var velocidade = VelocidadeDoTreino.umaVez;
    try {
      if (arquivo.existsSync()) {
        velocidade = _velocidadeDoJson(await arquivo.readAsString());
      }
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.lerPreferencias);
    }
    return Preferencias._(arquivo, velocidade);
  }

  final File? _arquivo;

  VelocidadeDoTreino _velocidade;
  VelocidadeDoTreino get velocidade => _velocidade;
  set velocidade(VelocidadeDoTreino nova) {
    if (nova == _velocidade) return;
    _velocidade = nova;
    unawaited(_gravar());
  }

  static VelocidadeDoTreino _velocidadeDoJson(String texto) {
    final Object? dados;
    try {
      dados = jsonDecode(texto);
    } on FormatException {
      return VelocidadeDoTreino.umaVez; // corrompido: o padrão
    }
    return VelocidadeDoTreino.doTexto(
      dados is Map ? dados[_chaveDaVelocidade] : null,
    );
  }

  Future<void>? _emCurso;
  bool _deNovo = false;

  /// Termina quando o arquivo tem o estado atual (testes).
  Future<void> get gravado async {
    for (var emCurso = _emCurso; emCurso != null; emCurso = _emCurso) {
      await emCurso;
    }
  }

  /// Uma gravação por vez: o que mudar durante uma é gravado no fim dela, só
  /// o estado mais novo.
  Future<void> _gravar() {
    if (_arquivo == null) return Future.value();
    if (_emCurso case final emCurso?) {
      _deNovo = true;
      return emCurso;
    }
    return _emCurso = _gravarAteFicarEmDia(_arquivo);
  }

  Future<void> _gravarAteFicarEmDia(File arquivo) async {
    try {
      do {
        _deNovo = false;
        final texto = jsonEncode({_chaveDaVelocidade: _velocidade.texto});
        try {
          final temporario = File('${arquivo.path}.tmp');
          await temporario.writeAsString(texto, flush: true);
          await temporario.rename(arquivo.path);
        } catch (erro, pilha) {
          relatarErro(erro, pilha, AcaoDoApp.gravarPreferencias);
        }
      } while (_deNovo);
    } finally {
      // No mesmo trecho síncrono do último `while`, como no RegistroDeErros.
      _emCurso = null;
    }
  }
}

/// As preferências reais, na pasta de suporte do app (main.dart). Sem a
/// pasta, ficam em memória e o app abre assim mesmo.
Future<Preferencias> abrirPreferenciasDoAparelho({
  Future<Directory> Function() pasta = getApplicationSupportDirectory,
}) async {
  try {
    final diretorio = await pasta();
    return await Preferencias.abrir(
      File(
        '${diretorio.path}${Platform.pathSeparator}'
        '$nomeDoArquivoDasPreferencias',
      ),
    );
  } catch (erro, pilha) {
    relatarErro(erro, pilha, AcaoDoApp.lerPreferencias);
    return Preferencias.emMemoria();
  }
}
