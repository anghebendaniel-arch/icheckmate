// O nome que o app dá à variante sem nome próprio (R14e): a lista escrita à mão,
// a descrição do lance e as repetidas. Também com a base do app.
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas_para_montar.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/dominio/nome_da_variante.dart';
import 'package:icheckmate/dominio/nome_dado_pelo_app.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/montagem_textos.dart';

import '../apoio/lances_de_teste.dart';
import '../apoio/niveis_de_teste.dart';

void main() {
  final textos = lookupAppLocalizations(const Locale('pt'));

  test('uma descrição de cada tipo', () {
    for (final (linha, esperado) in [
      ('e4 c6 Bc4 d5 exd5 cxd5 Bb5+', 'Xeque em b5'),
      // Captura com xeque: o xeque vem antes.
      ('e4 e5 Nf3 d6 Bc4 h6 Bxf7+', 'Xeque em f7'),
      ('e4 e5 Nf3 Nc6 Bc4 Bc5 O-O', 'Roque'),
      ('d4 d5 Nc3 Nc6 Bf4 Bf5 Qd2 Qd7 O-O-O', 'Roque grande'),
      ('d4 c5 dxc5', 'Captura em c5'),
      // A tomada de passagem.
      ('e4 a6 e5 d5 exd6', 'Captura em d6'),
      ('e4 c6 d4 d5 e5', 'Avanço em e5'),
      // Das pretas, a 5ª fileira ainda não passou do meio.
      ('d4 Nf6 c4 b5', 'Peão em b5'),
      ('d4 e5 c4 e4', 'Avanço em e4'),
      ('e4 c6 Nc3', 'Cavalo em c3'),
      ('d4 d5 Bf4', 'Bispo em f4'),
      ('a4 a5 Ra3', 'Torre em a3'),
      ('e4 e5 Qh5', 'Dama em h5'),
      ('e4 e5 Ke2', 'Rei em e2'),
      ('e4 c6 d3', 'Peão em d3'),
      ('e4 c6 d4', 'Peão em d4'),
    ]) {
      final nome = descricaoDoLance(linhaDe(linha).last);
      final texto = textos.nomeDadoPeloApp(nome.tipo.name, nome.casa);
      expect(texto, esperado, reason: linha);
    }
  });

  test('os textos da lista, e só eles sem a casa', () {
    expect(
      {
        for (final MapEntry(key: linha, value: tipo) in nomesEscritos.entries)
          linha: textos.nomeDadoPeloApp(tipo.name, ''),
      },
      {
        'e4 Nf6 e5': 'Linha principal',
        'e4 e6 d4': 'Linha principal',
        'd4 Nf6 c4 g6 Nc3': 'Linha principal',
        'd4 d5 Bf4 Nf6': 'Linha principal',
        'e4 g6 d4': 'Linha principal',
        'e4 d6 d4': 'Linha principal',
        'e4 e5 Nf3 Nc6 d4 exd4': 'Linha principal',
        'd4 d5 Bf4 Nc6': 'Estilo Chigorin',
        'd4 d5 Bf4 Bf5': 'Simétrica',
        'd4 d5 Bf4 c6': 'Estilo Eslava',
        'c4 b6': 'English Defense',
        'd4 d5 c4 e6 g3': 'Estilo Catalã',
        'd4 d5 c4 c6 g3': 'Estilo Catalã',
        'd4 f5 Bf4': 'Estilo London',
        'd4 Nf6 c4 g6 Bf4': 'Estilo London',
        'd4 d5 e3': 'Estilo Colle',
      },
    );
    for (final tipo in TipoDoNome.values) {
      expect(tipo.daLista, nomesEscritos.containsValue(tipo), reason: '$tipo');
    }
  });

  test('a linha inteira decide: outra ordem ou outra partida, a descrição', () {
    NomeDadoPeloApp? nome(String linha, int daPartida, CorDoRepertorio cor) =>
        nomeDadoPeloApp(linhaDe(linha), daPartida, cor);
    const brancas = CorDoRepertorio.brancas;
    expect(
      nome('d4 d5 Bf4 Nf6 e3 e6', 3, brancas)!.tipo,
      TipoDoNome.linhaPrincipal,
    );
    // A mesma posição, por 1… Nf6 e 2… d5.
    expect(nome('d4 Nf6 Bf4 d5', 3, brancas), (
      tipo: TipoDoNome.peao,
      casa: 'd5',
      lance: null,
    ));
    // Da posição inicial, quem dá o nome é o 1… d5.
    expect(nome('d4 d5 Bf4 Nf6', 0, brancas)!.casa, 'd5');
    expect(nome('d4 d5 Bf4', 3, brancas), isNull);
  });

  test('duas com o mesmo nome levam o lance; quem está sozinha, não', () {
    const partida = 'd4 Nf6 Nf3 d5 e3 e6 Bd3 Be7 O-O O-O';
    final caminhos = {
      for (final san in ['Nbd2', 'Nfd2', 'b3'])
        (familia: '', curto: san): linhaDe('$partida $san'),
    };
    final nomes = nomesDadosPeloApp(caminhos, 10, CorDoRepertorio.pretas);
    expect(
      {
        for (final MapEntry(key: nome, value: n) in nomes.entries)
          nome.curto: (textos.nomeDadoPeloApp(n.tipo.name, n.casa), n.lance),
      },
      {
        'Nbd2': ('Cavalo em d2', 'Nbd2'),
        'Nfd2': ('Cavalo em d2', 'Nfd2'),
        'b3': ('Peão em b3', null),
      },
    );
    expect(textos.nomeComOLance('Cavalo em d2', 'Nbd2'), 'Cavalo em d2 (Nbd2)');
  });

  test(
    'na base do app: toda linha da lista dá nome a uma variante sem nome '
    'próprio, e nenhuma bolinha fica só com o lance ou com o nome de outra',
    () {
      final aberturas = baseDeAberturasDeVerdade();
      final base = baseDeLancesDeVerdade();
      final usadas = <String>{};
      for (final faixa in FaixaDeRating.values) {
        final consulta = ConsultaDaBase(base, faixa);
        for (final a in aberturasParaMontar) {
          final m = mapaDe(
            base,
            aberturas,
            partida: a.linha,
            cor: a.cor,
            consulta: consulta,
          );
          final nomes = <String, NomeDaVariante>{};
          for (final v in m.todas) {
            expect(
              v.nomeDoApp == null,
              v.nome.familia.isNotEmpty || v.nome == primeiroLance,
            );
            final nome = nomeDaVariante(textos, v);
            expect(nome, isNot(matches(RegExp(r'^\d'))), reason: a.nome);
            expect(
              nomes.putIfAbsent(nome, () => v.nome),
              v.nome,
              reason: '${a.nome}: $nome',
            );
            if (v.nomeDoApp?.tipo.daLista ?? false) {
              final caminho = v.maisProvavel.posicao.caminho;
              final i = lanceDoNome(caminho, a.lances.length, a.cor)!;
              usadas.add(caminho.take(i + 1).map((l) => l.san).join(' '));
            }
          }
        }
      }
      expect(usadas, nomesEscritos.keys.toSet());

      // Na Francesa, 2. d4 tem nome próprio, e ele fica.
      final francesa = mapaDe(
        base,
        aberturas,
        partida: 'e4 e6',
        consulta: ConsultaDaBase(base, FaixaDeRating.de1400a1599),
      );
      expect(
        nomeDaVariante(
          textos,
          francesa.variantes[NivelDaAbertura.bronze]!.first,
        ),
        'Normal Variation',
      );
    },
  );
}
