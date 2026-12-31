// Mensagem técnica do Diagnóstico (TEC-03): o texto do erro sem dados da
// pessoa. O toString() do SqliteException traz o comando SQL e os
// parâmetros (o nome e a descrição do repertório); o do ArgumentError.value,
// o valor recusado; o StateError do gravarLance, a posição. Por isso cada
// tipo conhecido só passa campos que não carregam esses dados. Sem Flutter.
import 'dart:io' show FileSystemException;

import 'package:drift/drift.dart';
import 'package:sqlite3/common.dart';

import '../dominio/erro_da_rede.dart';
import '../dominio/erro_da_tela_acesa.dart';
import '../dominio/erro_de_arquivo.dart';
import '../dominio/erro_de_pagina.dart';
import '../dominio/erro_do_medidor.dart';
import '../dominio/erro_do_motor.dart';
import '../dominio/erro_do_segundo_plano.dart';
import 'erros_do_banco.dart';

/// Tamanho máximo da mensagem gravada.
const limiteDaMensagemTecnica = 300;

/// Posição de xadrez no texto (FEN completo ou só os 4 primeiros campos, a
/// chave do repertório).
final _posicao = RegExp(
  r'[pnbrqkPNBRQK1-8]+(?:/[pnbrqkPNBRQK1-8]+){7}'
  r'(?:\s+[wb](?:\s+(?:[KQkq]+|-))?(?:\s+(?:[a-h][1-8]|-))?'
  r'(?:\s+\d+\s+\d+)?)?',
);

/// Endereço de um arquivo escolhido no seletor do Android: traz o nome dele.
final _enderecoDeArquivo = RegExp(r'content://\S+');

/// O texto que o Diagnóstico grava para [erro], já sem os embrulhos do
/// drift (erroOriginal). A pilha nunca entra.
String mensagemTecnica(Object erro) {
  final original = erroOriginal(erro);
  final texto = switch (original) {
    // Só o código e a message: sem explanation, causingStatement nem
    // parametersToStatement.
    SqliteException() =>
      'SqliteException(${original.extendedResultCode}): ${original.message}',
    // Nome do campo e motivo, sem o valor recusado (RangeError também).
    ArgumentError(:final name, :final message) => [
      '${original.runtimeType}',
      if (name != null) '($name)',
      if (message != null) ': $message',
    ].join(),
    FormatException() => 'FormatException: ${original.message}',
    // Sem o path: o nome do arquivo importado é da pessoa (P01b).
    FileSystemException(:final message, :final osError) => [
      '${original.runtimeType}: $message',
      if (osError != null) ' (${osError.message}, ${osError.errorCode})',
    ].join(),
    StateError() => 'StateError: ${_primeiraLinha(original.message)}',
    // Sem cause (senão erroOriginal já teria desembrulhado): a explicação
    // do drift, que não traz dados.
    DriftWrappedException() => 'DriftWrappedException: ${original.message}',
    // Do próprio app: só os números das versões.
    BancoDeVersaoMaior() => '$original',
    // Falha do canal de arquivos (P01c): só o código curto.
    ErroDeArquivo(:final codigo) => codigo,
    // Falha ao abrir o navegador (POL-04): só o código curto.
    ErroDePagina(:final codigo) => codigo,
    // Falha ao manter a tela acesa (E06): só o código curto.
    ErroDaTelaAcesa(:final codigo) => codigo,
    // Falha ao medir o processador ou ler o calor (TEC-10): só o código curto.
    ErroDoMedidor(:final codigo) => codigo,
    // Falha do serviço da análise no Android (C02b3): só o código curto.
    ErroDoSegundoPlano(:final codigo) => codigo,
    // Falha ao buscar partidas (C02a): só o código curto.
    ErroDaRede(:final codigo) => codigo,
    // Falha do Stockfish (E01): o código curto e o tipo do erro de origem.
    ErroDoMotor() => '$original',
    // Tipo desconhecido: a mensagem pode trazer dados da pessoa.
    _ => '${original.runtimeType}',
  };
  final semPosicao = texto
      .replaceAll(_enderecoDeArquivo, '<endereço>')
      .replaceAll(_posicao, '<posição>');
  return semPosicao.length <= limiteDaMensagemTecnica
      ? semPosicao
      : semPosicao.substring(0, limiteDaMensagemTecnica);
}

String _primeiraLinha(String texto) => texto.split('\n').first.trim();
