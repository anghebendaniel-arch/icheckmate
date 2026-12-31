import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../dominio/base_de_lances.dart' show FaixaDeRating;
import '../dominio/diagnostico.dart';
import '../dominio/escolhas_do_motor.dart';
import '../dominio/partida_online.dart' show SiteDePartidas, contaValida;
import '../dominio/proxima_linha.dart';
import '../dominio/rating_dos_adversarios.dart';
import '../dominio/tamanho_do_treino.dart';
import '../dominio/tema_do_app.dart';
import '../dominio/velocidade_do_treino.dart';
import 'relatar_erro.dart';

/// Arquivo das preferências, na pasta de suporte do app (fora do banco; entra
/// no backup automático do Android, como o banco).
const nomeDoArquivoDasPreferencias = 'preferencias.json';

/// Nunca renomear: são as chaves do JSON gravado.
const _chaveDaVelocidade = 'velocidade_do_treino';
const _chaveDaVelocidadeDeAprender = 'velocidade_de_aprender';
const _chaveDoTamanho = 'tamanho_do_treino';
const _chaveDaProxima = 'proxima_linha_do_treino';
const _chaveDoMotorLigado = 'motor_ligado';
const _chaveDoTempoDoMotor = 'motor_tempo';
const _chaveDasLinhasDoMotor = 'motor_linhas';
const _chaveDoRating = 'rating_dos_adversarios';
const _chaveDosComecos = 'comecos_da_montagem';
const _chaveDeAprender = 'aprendendo';
const _chaveDoTema = 'tema';
const _chavesDasContas = {
  SiteDePartidas.chessCom: 'conta_do_chess_com',
  SiteDePartidas.lichess: 'conta_do_lichess',
};

/// O que a pessoa escolheu e o app guarda (T03: a velocidade do treino; T16: o
/// tamanho dele; T20: de onde sai a próxima linha; E01 e E05: o Stockfish ligado,
/// o tempo e as linhas dele; R09b: o rating dos adversários; R09c: de onde cada
/// montagem partiu; C02a: os nomes de usuário; TEC-07: o tema; R14 e
/// R14c: o que está em Aprender e a velocidade de lá), num JSON pequeno.
/// Ausente, corrompido ou com valor desconhecido: o padrão. Falha ao ler ou
/// gravar vai ao Diagnóstico e nunca impede o app de abrir nem o treino: a
/// escolha vale até fechar o app.
class Preferencias {
  Preferencias._(this._arquivo, Map<Object?, Object?> dados)
    : _velocidade = VelocidadeDoTreino.doTexto(dados[_chaveDaVelocidade]),
      _velocidadeDeAprender = VelocidadeDoTreino.doTexto(
        dados[_chaveDaVelocidadeDeAprender],
      ),
      _tamanho = TamanhoDoTreino.doTexto(dados[_chaveDoTamanho]),
      _proximaLinha = ProximaLinha.doTexto(dados[_chaveDaProxima]),
      _motorLigado = dados[_chaveDoMotorLigado] == true,
      _tempoDoMotor = TempoDeAnalise.doValor(dados[_chaveDoTempoDoMotor]),
      _linhasDoMotor = linhasDoMotorDoValor(dados[_chaveDasLinhasDoMotor]),
      _rating = ValueNotifier(faixaDoTexto(dados[_chaveDoRating])),
      _comecos = _comecosDoValor(dados[_chaveDosComecos]),
      _aprendendo = ValueNotifier(
        Map.unmodifiable(
          _comecosDoValor(dados[_chaveDeAprender], vaziaVale: true),
        ),
      ),
      _tema = ValueNotifier(TemaDoApp.doTexto(dados[_chaveDoTema])),
      _contas = {
        for (final MapEntry(key: site, value: chave)
            in _chavesDasContas.entries)
          if (dados[chave] case final String nome when contaValida(nome))
            site: nome,
      };

  /// Sem arquivo (testes e cenários).
  Preferencias.emMemoria() : this._(null, const {});

  /// Lê [arquivo] e grava nele daqui em diante.
  static Future<Preferencias> abrir(File arquivo) async {
    var dados = const <Object?, Object?>{};
    try {
      if (arquivo.existsSync()) dados = _doJson(await arquivo.readAsString());
    } catch (erro, pilha) {
      relatarErro(erro, pilha, AcaoDoApp.lerPreferencias);
    }
    return Preferencias._(arquivo, dados);
  }

  final File? _arquivo;

  VelocidadeDoTreino _velocidade;
  VelocidadeDoTreino get velocidade => _velocidade;
  set velocidade(VelocidadeDoTreino nova) {
    if (nova == _velocidade) return;
    _velocidade = nova;
    unawaited(_gravar());
  }

  VelocidadeDoTreino _velocidadeDeAprender;

  /// A dos treinos e da prova de Aprender (R14c), à parte da de Treinar.
  VelocidadeDoTreino get velocidadeDeAprender => _velocidadeDeAprender;
  set velocidadeDeAprender(VelocidadeDoTreino nova) {
    if (nova == _velocidadeDeAprender) return;
    _velocidadeDeAprender = nova;
    unawaited(_gravar());
  }

  TamanhoDoTreino _tamanho;
  TamanhoDoTreino get tamanho => _tamanho;
  set tamanho(TamanhoDoTreino novo) {
    if (novo == _tamanho) return;
    _tamanho = novo;
    unawaited(_gravar());
  }

  ProximaLinha _proximaLinha;
  ProximaLinha get proximaLinha => _proximaLinha;
  set proximaLinha(ProximaLinha nova) {
    if (nova == _proximaLinha) return;
    _proximaLinha = nova;
    unawaited(_gravar());
  }

  bool _motorLigado;
  bool get motorLigado => _motorLigado;
  set motorLigado(bool ligado) {
    if (ligado == _motorLigado) return;
    _motorLigado = ligado;
    unawaited(_gravar());
  }

  TempoDeAnalise _tempoDoMotor;
  TempoDeAnalise get tempoDoMotor => _tempoDoMotor;
  set tempoDoMotor(TempoDeAnalise novo) {
    if (novo == _tempoDoMotor) return;
    _tempoDoMotor = novo;
    unawaited(_gravar());
  }

  int _linhasDoMotor;
  int get linhasDoMotor => _linhasDoMotor;
  set linhasDoMotor(int novas) {
    if (novas == _linhasDoMotor) return;
    _linhasDoMotor = novas;
    unawaited(_gravar());
  }

  final ValueNotifier<FaixaDeRating?> _rating;

  /// Avisa Configurações, que continua montada por baixo da montagem.
  ValueListenable<FaixaDeRating?> get aoMudarORating => _rating;

  /// Nulo enquanto a pessoa não escolheu, em "Montar com ajuda" (R09b).
  FaixaDeRating? get ratingDosAdversarios => _rating.value;
  set ratingDosAdversarios(FaixaDeRating? novo) {
    if (novo == _rating.value) return;
    _rating.value = novo;
    unawaited(_gravar());
  }

  final ValueNotifier<TemaDoApp> _tema;

  /// Avisa o app inteiro (TEC-07).
  ValueListenable<TemaDoApp> get aoMudarOTema => _tema;
  TemaDoApp get tema => _tema.value;
  set tema(TemaDoApp novo) {
    if (novo == _tema.value) return;
    _tema.value = novo;
    unawaited(_gravar());
  }

  final Map<int, List<String>> _comecos;

  /// Os lances, em UCI, de onde partiu a montagem em que o repertório nasceu
  /// (R09c); nulo se ele não nasceu numa.
  List<String>? comecoDaMontagem(int repertorioId) => _comecos[repertorioId];
  void guardarComecoDaMontagem(int repertorioId, List<String> ucis) {
    if (ucis.isEmpty) return;
    _comecos[repertorioId] = List.unmodifiable(ucis);
    unawaited(_gravar());
  }

  final ValueNotifier<Map<int, List<String>>> _aprendendo;

  /// Os repertórios da aba Aprender (R14), pelo id: a linha de partida de cada
  /// um, em UCI, vazia na posição inicial. Estar aqui é estar em Aprender; os
  /// outros estão em Treinar. Avisa quando muda: as duas abas ficam montadas.
  ValueListenable<Map<int, List<String>>> get aprendendo => _aprendendo;
  void aprender(int repertorioId, List<String> partida) => _mudarAprendendo({
    ..._aprendendo.value,
    repertorioId: List.unmodifiable(partida),
  });
  void deixarDeAprender(int repertorioId) =>
      _mudarAprendendo({..._aprendendo.value}..remove(repertorioId));
  void _mudarAprendendo(Map<int, List<String>> novo) {
    _aprendendo.value = Map.unmodifiable(novo);
    unawaited(_gravar());
  }

  final Map<SiteDePartidas, String> _contas;

  /// Os nomes de usuário das partidas online (C02a), só os que já deram certo
  /// numa busca.
  Map<SiteDePartidas, String> get contas => Map.unmodifiable(_contas);
  void guardarContas(Map<SiteDePartidas, String> novas) {
    if (mapEquals(novas, _contas)) return;
    _contas
      ..clear()
      ..addAll(novas);
    unawaited(_gravar());
  }

  static final _uci = RegExp(r'^[a-h][1-8][a-h][1-8][qrbn]?$');

  /// Sem o que estiver estragado. Uma linha vazia só entra com [vaziaVale].
  static Map<int, List<String>> _comecosDoValor(
    Object? valor, {
    bool vaziaVale = false,
  }) {
    final comecos = <int, List<String>>{};
    if (valor is! Map) return comecos;
    for (final MapEntry(key: id, value: linha) in valor.entries) {
      final numero = int.tryParse('$id');
      if (numero == null || linha is! String) continue;
      if (linha.isEmpty && !vaziaVale) continue;
      final ucis = linha.isEmpty ? const <String>[] : linha.split(' ');
      if (ucis.every(_uci.hasMatch)) comecos[numero] = List.unmodifiable(ucis);
    }
    return comecos;
  }

  /// Vazio se o texto está corrompido: cada escolha fica com o padrão dela.
  static Map<Object?, Object?> _doJson(String texto) {
    try {
      final dados = jsonDecode(texto);
      return dados is Map ? dados : const {};
    } on FormatException {
      return const {};
    }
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
        final texto = jsonEncode({
          _chaveDaVelocidade: _velocidade.texto,
          _chaveDaVelocidadeDeAprender: _velocidadeDeAprender.texto,
          _chaveDoTamanho: _tamanho.texto,
          _chaveDaProxima: _proximaLinha.texto,
          _chaveDoMotorLigado: _motorLigado,
          _chaveDoTempoDoMotor: _tempoDoMotor.segundos,
          _chaveDasLinhasDoMotor: _linhasDoMotor,
          _chaveDoRating: ?_rating.value?.texto,
          _chaveDoTema: _tema.value.texto,
          if (_comecos.isNotEmpty)
            _chaveDosComecos: {
              for (final MapEntry(key: id, value: ucis) in _comecos.entries)
                '$id': ucis.join(' '),
            },
          if (_aprendendo.value.isNotEmpty)
            _chaveDeAprender: {
              for (final MapEntry(key: id, value: ucis)
                  in _aprendendo.value.entries)
                '$id': ucis.join(' '),
            },
          for (final MapEntry(key: site, value: nome) in _contas.entries)
            _chavesDasContas[site]!: nome,
        });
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
