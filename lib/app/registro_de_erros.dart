import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:path_provider/path_provider.dart';

import '../dados/mensagem_tecnica.dart';
import '../dominio/diagnostico.dart';

/// Arquivo do registro, na pasta de suporte do app (fora do banco; entra no
/// backup automático do Android, como o banco).
const nomeDoArquivoDoRegistro = 'diagnostico.json';

/// O último erro de cada área do Diagnóstico (TEC-03), gravado num JSON
/// pequeno. Falha ao ler ou gravar o arquivo nunca impede o app de abrir e
/// nunca vira outro registro (laço): vai ao log do sistema e o estado fica em
/// memória até fechar o app. Avisa as telas depois do quadro, nunca dentro
/// do tratador de erro.
class RegistroDeErros extends ChangeNotifier {
  RegistroDeErros._(this._arquivo, ErrosPorArea erros, this._agora)
    : _erros = {...erros};

  /// Sem arquivo (testes e cenários).
  RegistroDeErros.emMemoria({DateTime Function() agora = DateTime.now})
    : this._(null, {}, agora);

  /// Lê [arquivo] (ausente ou corrompido: sem erros) e grava nele daqui em
  /// diante.
  static Future<RegistroDeErros> abrir(
    File arquivo, {
    DateTime Function() agora = DateTime.now,
  }) async {
    var erros = <AreaDoDiagnostico, ErroRegistrado>{};
    try {
      if (arquivo.existsSync()) {
        erros = errosDoJson(await arquivo.readAsString());
      }
    } catch (erro) {
      _logar('ler', erro);
    }
    return RegistroDeErros._(arquivo, erros, agora);
  }

  final File? _arquivo;
  final ErrosPorArea _erros;
  final DateTime Function() _agora;

  /// Último erro de cada área; área ausente = sem erro.
  ErrosPorArea get erros => Map.unmodifiable(_erros);

  /// Áreas com erro (o subtítulo de Configurações).
  int get quantidade => _erros.length;

  /// Quando cada erro foi guardado, no último minuto.
  final Map<(AcaoDoApp, String), DateTime> _recentes = {};

  /// Quanto o mesmo erro espera para valer de novo (TEC-10).
  static const freio = Duration(minutes: 1);

  /// Guarda [erro] como o último da área de [acao], só com a mensagem
  /// técnica (mensagemTecnica): nunca a pilha nem dados da pessoa.
  ///
  /// O mesmo erro dentro do [freio] não faz nada: guardar pede um quadro e refaz
  /// Configurações, e um erro lançado nesse quadro viraria um laço, com uma
  /// gravação em disco por quadro.
  void registrar(AcaoDoApp acao, Object erro) {
    final quando = _agora();
    final mensagem = mensagemTecnica(erro);
    // O relógio do aparelho pode andar para trás.
    _recentes.removeWhere(
      (_, antes) => quando.difference(antes).abs() >= freio,
    );
    if (_recentes.containsKey((acao, mensagem))) return;
    _recentes[(acao, mensagem)] = quando;
    _erros[acao.area] = ErroRegistrado(
      quando: quando,
      acao: acao,
      mensagem: mensagem,
    );
    _mudou();
  }

  /// Apaga os registros (nunca os repertórios).
  void limpar() {
    if (_erros.isEmpty) return;
    _erros.clear();
    _recentes.clear();
    _mudou();
  }

  void _mudou() {
    unawaited(_gravar());
    _avisarDepoisDoQuadro();
  }

  Future<void>? _emCurso;
  bool _deNovo = false;

  /// Termina quando o arquivo tem o estado atual (testes).
  Future<void> get gravado async {
    for (var emCurso = _emCurso; emCurso != null; emCurso = _emCurso) {
      await emCurso;
    }
  }

  /// Uma gravação por vez: o que mudar durante uma gravação é gravado no fim
  /// dela, só o estado mais novo.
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
        final texto = jsonDosErros(_erros);
        try {
          final temporario = File('${arquivo.path}.tmp');
          await temporario.writeAsString(texto, flush: true);
          await temporario.rename(arquivo.path);
        } catch (erro) {
          _logar('gravar', erro);
        }
      } while (_deNovo);
    } finally {
      // No mesmo trecho síncrono do último `while`: nenhuma mudança fica
      // sem gravar entre os dois.
      _emCurso = null;
    }
  }

  bool _avisoMarcado = false;

  void _avisarDepoisDoQuadro() {
    if (_avisoMarcado) return;
    _avisoMarcado = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _avisoMarcado = false;
        notifyListeners();
      })
      ..scheduleFrame();
  }

  /// Só o log do sistema: um registro aqui giraria em laço.
  static void _logar(String acao, Object erro) {
    debugPrint('iCheckmate: não deu para $acao o registro de erros: $erro');
  }
}

/// O registro real, na pasta de suporte do app (main.dart). Sem a pasta, fica
/// em memória e o app abre assim mesmo.
Future<RegistroDeErros> abrirRegistroDoAparelho({
  Future<Directory> Function() pasta = getApplicationSupportDirectory,
}) async {
  try {
    final diretorio = await pasta();
    return await RegistroDeErros.abrir(
      File(
        '${diretorio.path}${Platform.pathSeparator}$nomeDoArquivoDoRegistro',
      ),
    );
  } catch (erro) {
    debugPrint('iCheckmate: registro de erros só em memória: $erro');
    return RegistroDeErros.emMemoria();
  }
}
