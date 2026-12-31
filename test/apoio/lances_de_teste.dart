// Bases de lances pequenas, feitas em memória pela própria ferramenta (R09b), e
// a de verdade, lida do disco.
import 'dart:io';
import 'dart:typed_data';

import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';

import '../../ferramentas/base_de_lances/escritor_da_base.dart';
import 'arvore_de_teste.dart';

/// A do app.
BaseDeLances baseDeLancesDeVerdade() => BaseDeLances.abrir(
  File('assets/lances/base_de_lances.bin').readAsBytesSync(),
);

/// A base de nomes do app.
BaseDeAberturas baseDeAberturasDeVerdade() => BaseDeAberturas.deTsv([
  for (final letra in ['a', 'b', 'c', 'd', 'e'])
    File('assets/aberturas/$letra.tsv').readAsStringSync(),
]);

/// [respostas]: da posição (em SAN; '' é a inicial) para as partidas de cada
/// lance, iguais nas sete faixas. A posição a que um lance leva entra com as
/// partidas dele. Todas as posições das linhas de [teoria] são teoria.
BaseDeLances baseDeLancesPequena(
  Map<String, Map<String, int>> respostas, {
  List<String> teoria = const [],
  Map<String, int> mestres = const {},
}) {
  String chaveDe(String sans) =>
      sans.isEmpty ? chaveInicial : chaveDepoisDe(sans);
  final partidas = <String, int>{};
  final lances = <String, Map<int, List<int>>>{};
  for (final MapEntry(key: sans, value: jogados) in respostas.entries) {
    final chave = chaveDe(sans);
    final posicao = posicaoDaChave(chave);
    partidas[chave] = jogados.values.fold(0, (a, b) => a + b);
    lances[chave] = {
      for (final MapEntry(key: san, value: n) in jogados.entries)
        FormatoDaBase.codigoDoLance(
          normalizarLance(posicao, posicao.parseSan(san)!)!.uci,
        ): List.filled(
          FaixaDeRating.values.length,
          n,
        ),
    };
  }
  for (final MapEntry(key: sans, value: jogados) in respostas.entries) {
    for (final MapEntry(key: san, value: n) in jogados.entries) {
      partidas.putIfAbsent(chaveDe('$sans $san'.trim()), () => n);
    }
  }
  final deTeoria = <String>{chaveInicial};
  for (final linha in teoria) {
    final sans = linha.split(' ');
    for (var i = 1; i <= sans.length; i++) {
      deTeoria.add(chaveDe(sans.take(i).join(' ')));
    }
  }
  final deMestres = {
    for (final MapEntry(key: sans, value: n) in mestres.entries)
      chaveDe(sans): n,
  };
  final Uint8List bytes = escreverBase(
    [
      for (final chave in {...partidas.keys, ...deTeoria})
        PosicaoParaGravar(
          resumo64: resumoDaChave(chave),
          partidas: List.filled(
            FaixaDeRating.values.length,
            partidas[chave] ?? 0,
          ),
          mestres: deMestres[chave] ?? 0,
          marcas: deTeoria.contains(chave) ? FormatoDaBase.marcaDoScid : 0,
          lances: lances[chave],
        ),
    ],
    const Totais(
      mes: '2026-11',
      data: 20261227,
      partidas: [100000, 100000, 100000, 100000, 100000, 100000, 100000],
      mestres: 1000,
    ),
    50000,
  );
  return BaseDeLances.abrir(bytes);
}

/// Caro-Kann, com 1.000 partidas. Etapa 1: 2. d4 (50%), 2. Nf3 (30%) e
/// 2. Nc3 (15%); depois de 2. d4 d5: 3. e5 (18%), 3. exd5 e 3. Nc3 (9%) e
/// 3. Nd2 (5,4%). Etapa 2: 2. d3 e 2. a4 também. Teoria: 2… d5, 3… Bf5 e 3… c5.
BaseDeLances baseDaCaroKann() => baseDeLancesPequena(
  const {
    'e4 c6': {'d4': 500, 'Nf3': 300, 'Nc3': 150, 'd3': 30, 'a4': 20},
    'e4 c6 d4': {'d5': 450, 'g6': 50},
    'e4 c6 d4 d5': {'e5': 180, 'exd5': 90, 'Nc3': 90, 'Nd2': 54, 'f3': 36},
    'e4 c6 d4 d5 e5': {'Bf5': 100, 'c5': 60, 'e6': 20},
    'e4 c6 d4 d5 exd5': {'cxd5': 90},
    'e4 c6 Nf3': {'d5': 290, 'd6': 10},
    'e4 c6 Nf3 d5': {'exd5': 145, 'e5': 145},
    'e4 c6 Nc3': {'d5': 150},
    'e4 c6 Nc3 d5': {'d4': 90, 'Nf3': 60},
  },
  teoria: const ['e4 c6 d4 d5 e5 Bf5', 'e4 c6 d4 d5 e5 c5'],
);
