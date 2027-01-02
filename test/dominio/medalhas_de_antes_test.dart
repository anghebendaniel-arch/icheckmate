// As medalhas de todas as aberturas da lista, gravadas antes da R17: as variantes
// de cada nível, na ordem da tela, com quantos lances cada uma tem. O Livro divide
// com elas os nomes e o tronco, e não pode mudar nada aqui. A base de lances mudou
// (outro mês)? Rode com GRAVAR_MEDALHAS=1 e leia o diff.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:icheckmate/dominio/aberturas_para_montar.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/conta_dos_niveis.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';

import '../apoio/lances_de_teste.dart';

const _amostra = 'test/amostras/aprender/medalhas_de_antes.txt';

void main() {
  test('as medalhas de cada abertura da lista são as de antes da R17', () {
    final consulta = ConsultaDaBase(
      baseDeLancesDeVerdade(),
      FaixaDeRating.de1400a1599,
    );
    final aberturas = baseDeAberturasDeVerdade();
    final agora = StringBuffer();
    for (final a in aberturasParaMontar) {
      final mapa = ContaDosNiveis(
        MontagemDoRepertorio(consulta: consulta, linha: a.lances, cor: a.cor),
        ArvoreDoRepertorio.vazia,
        aberturas: aberturas,
      ).deUmaVez();
      agora.writeln(a.nome);
      for (final n in mapa.niveis) {
        final variantes = [
          for (final v in mapa.variantes[n]!)
            '${v.nome.familia}|${v.nome.curto}|${v.nomeNaTela}'
                '|${v.nomeDoApp?.tipo.name ?? ''}${v.nomeDoApp?.casa ?? ''}'
                '${v.noLivro ? '|livro' : ''} ${v.posicoes.length}'
                ' ${(v.chance * 1000).round()}',
        ];
        agora.writeln('  ${n.name}: ${variantes.join('; ')}');
      }
    }
    final arquivo = File(_amostra);
    if (Platform.environment['GRAVAR_MEDALHAS'] == '1') {
      arquivo.writeAsStringSync('$agora');
    }
    expect('$agora', arquivo.readAsStringSync());
  });
}
