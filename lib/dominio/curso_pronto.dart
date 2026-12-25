/// Repertórios prontos (R05): o catálogo dos cursos que vêm dentro do app
/// (assets/repertorios/catalogo.json) e a regra do "já tenho". Os textos dos
/// cursos são dados, como a base de aberturas. Sem Flutter.
library;

import 'dart:convert';

import 'repertorio.dart';

/// Pelo nome no catálogo.
enum NivelDoCurso { iniciante, intermediario, avancado }

/// Quem escreveu as linhas e os textos do curso.
enum OrigemDoCurso {
  openRep('OpenRep'),
  iCheckmate('iCheckmate');

  const OrigemDoCurso(this.nome);

  /// Como está no catálogo.
  final String nome;
}

typedef CapituloDoCurso = ({String titulo, String texto});

/// Um curso do catálogo.
class CursoPronto {
  const CursoPronto({
    required this.id,
    required this.ordem,
    required this.arquivo,
    required this.nome,
    required this.cor,
    required this.nivel,
    required this.lances,
    required this.frase,
    required this.descricao,
    required this.chaveDaCapa,
    required this.ultimoLanceDaCapa,
    required this.capitulos,
    required this.origem,
    required this.jogos,
    required this.posicoes,
    required this.lancesDaPessoa,
    required this.explicacoes,
    required this.planos,
  });

  final String id;
  final int ordem;

  /// O nome do .pgn, na mesma pasta do catálogo.
  final String arquivo;
  final String nome;
  final CorDoRepertorio cor;
  final NivelDoCurso nivel;

  /// Onde o curso começa: "1. e4 e5".
  final String lances;
  final String frase;
  final String descricao;

  /// A posição da capa, como chave da árvore (4 campos do FEN).
  final String chaveDaCapa;
  final String ultimoLanceDaCapa;
  final List<CapituloDoCurso> capitulos;
  final OrigemDoCurso origem;

  /// Quantos jogos o arquivo tem. Os outros números valem depois da troca das
  /// idas e voltas do rei por planos.
  final int jogos;
  final int posicoes;
  final int lancesDaPessoa;
  final int explicacoes;
  final int planos;
}

/// Os cursos do [json], pela ordem deles. Campo que falta, de outro tipo ou com
/// valor desconhecido lança [FormatException].
List<CursoPronto> lerCatalogo(String json) {
  final dados = jsonDecode(json);
  if (dados is! List) throw const FormatException('catálogo: não é uma lista');
  return [for (final item in dados) _curso(_Campos(item, 'curso'))]
    ..sort((a, b) => a.ordem.compareTo(b.ordem));
}

CursoPronto _curso(_Campos c) {
  final capa = _Campos(c.ler<Object>('capa'), 'capa');
  final numeros = _Campos(c.ler<Object>('conferencia'), 'conferencia');
  return CursoPronto(
    id: c.ler('id'),
    ordem: c.ler('ordem'),
    arquivo: c.ler('arquivo'),
    nome: c.ler('nome'),
    cor: c.escolher('cor', CorDoRepertorio.values.asNameMap()),
    nivel: c.escolher('nivel', NivelDoCurso.values.asNameMap()),
    lances: c.ler('lances'),
    frase: c.ler('frase'),
    descricao: c.ler('descricao'),
    chaveDaCapa: capa.ler('chave'),
    ultimoLanceDaCapa: capa.ler('ultimo_lance'),
    capitulos: [
      for (final item in c.ler<List<Object?>>('capitulos'))
        _capitulo(_Campos(item, 'capítulo')),
    ],
    origem: c.escolher('origem', {
      for (final o in OrigemDoCurso.values) o.nome: o,
    }),
    jogos: numeros.ler('jogos'),
    posicoes: numeros.ler('posicoes'),
    lancesDaPessoa: numeros.ler('lances_da_pessoa'),
    explicacoes: numeros.ler('explicacoes'),
    planos: numeros.ler('planos'),
  );
}

CapituloDoCurso _capitulo(_Campos c) =>
    (titulo: c.ler('titulo'), texto: c.ler('texto'));

/// Um objeto do JSON, com os campos conferidos.
class _Campos {
  _Campos(Object? item, this._onde)
    : _item = item is Map<String, Object?>
          ? item
          : throw FormatException('catálogo: $_onde não é um objeto');

  final Map<String, Object?> _item;
  final String _onde;

  T ler<T extends Object>(String campo) {
    final valor = _item[campo];
    if (valor is T) return valor;
    throw FormatException('catálogo: $_onde sem o campo $campo');
  }

  T escolher<T>(String campo, Map<String, T> valores) =>
      valores[ler<String>(campo)] ??
      (throw FormatException('catálogo: valor desconhecido em $campo'));
}

/// O repertório que já é o [curso]: o mesmo nome, letra por letra, e a mesma
/// cor. Com mais de um, o mudado por último (empate: o maior id); nulo se a
/// pessoa não o tem. [ativos]: os repertórios fora da lixeira.
Repertorio? repertorioDoCurso(CursoPronto curso, Iterable<Repertorio> ativos) {
  Repertorio? achado;
  for (final r in ativos) {
    if (r.cor != curso.cor || r.nome != limparNome(curso.nome)) continue;
    if (achado == null || _maisRecente(r, achado)) achado = r;
  }
  return achado;
}

bool _maisRecente(Repertorio a, Repertorio b) {
  final porData = a.atualizadoEm.compareTo(b.atualizadoEm);
  return porData == 0 ? a.id > b.id : porData > 0;
}
