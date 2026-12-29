/// Base de lances (R09a): a ferramenta. Cada etapa é um comando, porque as
/// partidas chegam pela entrada padrão e a memória volta entre uma e outra.
/// Quem chama tudo na ordem é o rodar.sh.
///
///     dart run ferramentas/base_de_lances/gerar.dart <comando> [opções]
///
/// - `conferir-listas --scid=ARQUIVO`: conta as posições das duas listas e
///   falha se não derem os números esperados.
/// - `mestres --saida=PASTA`: lê as transmissões da entrada padrão.
/// - `comuns --saida=PASTA --por-faixa=N [--minutos=N]`: lê as partidas comuns
///   da entrada padrão, por até 300 minutos sem --minutos.
/// - `montar --pasta=PASTA --scid=ARQUIVO --mes=AAAA-MM --por-faixa=N
///   --corte=N [--data=AAAAMMDD]`: escreve base_completa.bin,
///   base_de_lances.bin e relatorio.md.
/// - `cortar --de=ARQUIVO --para=ARQUIVO --corte=N`: outro corte a partir da
///   base completa, sem ler partida nenhuma.
library;

import 'dart:convert';
import 'dart:io';

import 'package:icheckmate/dominio/base_de_lances.dart';

import 'arvore_de_contagem.dart';
import 'contagem.dart';
import 'escritor_da_base.dart';
import 'listas.dart';
import 'montagem.dart';
import 'relatorio.dart';

void main(List<String> argumentos) {
  try {
    final opcoes = _Opcoes(argumentos.skip(1));
    switch (argumentos.firstOrNull) {
      case 'conferir-listas':
        _conferirListas(opcoes);
      case 'mestres':
        _ler('mestres', ContagemDosMestres(), opcoes);
      case 'comuns':
        _ler(
          'comuns',
          ContagemDasComuns(
            porFaixa: opcoes.numero('por-faixa'),
            limite: Duration(minutes: opcoes.numero('minutos', 300)),
          ),
          opcoes,
        );
      case 'montar':
        _montar(opcoes);
      case 'cortar':
        final completa = BaseDeLances.abrir(
          File(opcoes.texto('de')).readAsBytesSync(),
        );
        final menor = cortarBase(completa, opcoes.numero('corte'));
        File(opcoes.texto('para')).writeAsBytesSync(menor);
        stdout.writeln('${opcoes.texto('para')}: ${menor.length} bytes');
      case final outro:
        throw ErroDaBase('Comando desconhecido: $outro');
    }
  } on ErroDaBase catch (e) {
    _falhar(e.mensagem);
  } on FormatException catch (e) {
    _falhar('$e');
  }
}

void _falhar(String mensagem) {
  stderr.writeln('ERRO: $mensagem');
  exitCode = 1;
}

/// Opções no formato --nome=valor.
class _Opcoes {
  _Opcoes(Iterable<String> argumentos) {
    for (final a in argumentos) {
      final m = RegExp(r'^--([a-z-]+)=(.+)$').firstMatch(a);
      if (m == null) throw ErroDaBase('Opção que não entendi: $a');
      _valores[m[1]!] = m[2]!;
    }
  }

  final _valores = <String, String>{};

  String texto(String nome, [String? padrao]) =>
      _valores[nome] ?? padrao ?? (throw ErroDaBase('Falta a opção --$nome'));

  int numero(String nome, [int? padrao]) {
    final valor = texto(nome, padrao?.toString());
    return int.tryParse(valor) ??
        (throw ErroDaBase('--$nome não é um número: $valor'));
  }
}

({Set<String> scid, Set<String> lichess}) _lerListas(String arquivoDoScid) => (
  scid: chavesDasLinhas(
    linhasDoScid(latin1.decode(File(arquivoDoScid).readAsBytesSync())),
  ),
  lichess: chavesDasLinhas([
    for (final letra in ['a', 'b', 'c', 'd', 'e'])
      ...linhasDoLichess(
        File('assets/aberturas/$letra.tsv').readAsStringSync(),
      ),
  ]),
);

void _conferirListas(_Opcoes opcoes) {
  final (:scid, :lichess) = _lerListas(opcoes.texto('scid'));
  final achado = [scid.length, lichess.length, scid.union(lichess).length];
  const esperado = [posicoesDoScid, posicoesDoLichess, posicoesDasDuasListas];
  final texto =
      'Posições das listas (Scid, Lichess, juntas): ${achado.join(', ')}';
  stdout.writeln(texto);
  if (achado.join() != esperado.join()) {
    throw ErroDaBase('$texto; esperava ${esperado.join(', ')}');
  }
}

/// Lê a entrada padrão e deixa em --saida a árvore, os números e, em
/// `<nome>.parada` e `<nome>.tempo`, por que parou (cota, tempo ou fim) e quanto
/// leu, para o rodar.sh.
void _ler(String nome, Contagem contagem, _Opcoes opcoes) {
  final saida = opcoes.texto('saida');
  final entrada = File('/dev/stdin').openSync();
  final resultado = contagem.lerTudo(entrada);
  entrada.closeSync();
  contagem.arvore.gravar('$saida/$nome.arvore');
  File('$saida/$nome.json').writeAsStringSync(jsonEncode(resultado.paraJson()));
  File('$saida/$nome.parada').writeAsStringSync(resultado.parada.name);
  File('$saida/$nome.tempo')
      .writeAsStringSync(tempoPorExtenso(resultado.milissegundos ~/ 1000));
  final tempo = resultado.milissegundos + 1;
  final porSegundo = resultado.lidas * 1000 ~/ tempo;
  stdout.writeln(
    '$nome: ${milhar(resultado.lidas)} partidas lidas em '
    '${tempo / 1000} s (${milhar(porSegundo)} por segundo), '
    '${resultado.contadas.map(milhar).join(' / ')} contadas, '
    '${milhar(resultado.nos)} nós; parou por: ${resultado.parada.name}',
  );
}

ResultadoDaLeitura _resultado(String caminho) => ResultadoDaLeitura.deJson(
  jsonDecode(File(caminho).readAsStringSync()) as Map<String, Object?>,
);

void _montar(_Opcoes opcoes) {
  final cronometro = Stopwatch()..start();
  final pasta = opcoes.texto('pasta');
  final corte = opcoes.numero('corte');
  if (corte < 1 || corte > corteDaCompleta) {
    throw ErroDaBase('--corte vai de 1 a $corteDaCompleta: $corte');
  }
  final comuns = _resultado('$pasta/comuns.json');
  final mestres = _resultado('$pasta/mestres.json');
  final listas = _lerListas(opcoes.texto('scid'));
  final hoje = DateTime.now().toUtc();
  final totais = Totais(
    mes: opcoes.texto('mes'),
    data: opcoes.numero(
      'data',
      hoje.year * 10000 + hoje.month * 100 + hoje.day,
    ),
    partidas: comuns.contadas,
    mestres: mestres.contadas.single,
  );
  final montagem = Montagem(
    comuns: ArvoreDeContagem.ler('$pasta/comuns.arvore'),
    mestres: ArvoreDeContagem.ler('$pasta/mestres.arvore'),
    doScid: listas.scid,
    doLichess: listas.lichess,
  )..conferirRecusados();
  final completa = escreverBase(
    montagem.escolher(totais, corteDaCompleta),
    totais,
    corteDaCompleta,
  );
  final doApp = cortarBase(BaseDeLances.abrir(completa), corte);
  File('$pasta/base_completa.bin').writeAsBytesSync(completa);
  File('$pasta/base_de_lances.bin').writeAsBytesSync(doApp);
  File('$pasta/relatorio.md').writeAsStringSync(
    escreverRelatorio(
      completa: completa,
      doApp: doApp,
      dados: DadosDoRelatorio(
        comuns: comuns,
        mestres: mestres,
        porFaixa: opcoes.numero('por-faixa'),
        posicoesVistas: montagem.posicoes.quantas,
        recusadasNasComuns: montagem.recusadasNasComuns,
        recusadasNosMestres: montagem.recusadasNosMestres,
        exemplosRecusados: montagem.exemplosRecusados,
        segundosDaMontagem: cronometro.elapsed.inSeconds,
        picoDaMontagem: ProcessInfo.maxRss,
      ),
    ),
  );
  stdout.writeln(
    'Base completa: ${completa.length} bytes; base do app: '
    '${doApp.length} bytes; ${cronometro.elapsed.inSeconds} s',
  );
}
