// Repertórios já em Aprender (R14), com lances guardados e treinados sem toques:
// para os cenários do emulador e para os testes.
import 'dart:math' show min;
import 'dart:ui' show Locale;

import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/gravacao_da_montagem.dart';
import 'package:icheckmate/dados/repositorio_de_treinos.dart';
import 'package:icheckmate/dominio/aberturas.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/conta_dos_niveis.dart';
import 'package:icheckmate/dominio/lente_do_livro.dart';
import 'package:icheckmate/dominio/linha_do_estudo.dart';
import 'package:icheckmate/dominio/livro_da_abertura.dart';
import 'package:icheckmate/dominio/montagem_do_repertorio.dart';
import 'package:icheckmate/dominio/niveis_da_abertura.dart';
import 'package:icheckmate/dominio/prova.dart';
import 'package:icheckmate/dominio/tipo_de_treino.dart';
import 'package:icheckmate/dominio/treino.dart';
import 'package:icheckmate/l10n/app_localizations.dart';
import 'package:icheckmate/telas/montagem_textos.dart';

import 'montagem_de_teste.dart';

/// A abertura [nome] da lista em Aprender, com as primeiras variantes [feitas]:
/// guarda a 1ª sugestão em cada posição delas e a responde certo num treino.
/// [provas]: os níveis com a prova passada, 10 de 12 (R12b). [doLivro]: as posições
/// do Livro (R17), já com o que as [feitas] ensinaram, a aprender também. Devolve o
/// id.
Future<int> prepararEmAprender(
  BancoDoApp banco,
  Preferencias preferencias,
  String nome, {
  required BaseDeLances base,
  required BaseDeAberturas aberturas,
  required int Function(MapaDosNiveis) feitas,
  Set<NivelDaAbertura> provas = const {},
  Iterable<PosicaoDaVariante> Function(LivroDaAbertura)? doLivro,
  FaixaDeRating faixa = FaixaDeRating.de1400a1599,
}) async {
  final abertura = aberturaDeNome(nome);
  final gravacao = GravacaoDaMontagem(banco);
  var guardado = await gravacao.comecar(
    nome: nome,
    cor: abertura.cor,
    lances: abertura.lances,
  );
  final id = guardado.id;
  preferencias
    ..ratingDosAdversarios = faixa
    ..aprender(id, [for (final l in abertura.lances) l.uci]);
  MapaDosNiveis mapaDe(ArvoreDoRepertorio arvore) => ContaDosNiveis(
    MontagemDoRepertorio(
      consulta: ConsultaDaBase(base, faixa),
      linha: abertura.lances,
      cor: abertura.cor,
      antes: arvore,
    ),
    arvore,
    aberturas: aberturas,
  ).deUmaVez();

  final mapa = mapaDe(guardado.arvore);
  final escolhidas = mapa.todas.take(feitas(mapa)).toList();
  for (final v in escolhidas) {
    for (final p in v.posicoes) {
      guardado = await gravacao.guardar(id, [
        ...p.posicao.caminho,
        ?p.sugerido,
      ]);
    }
  }
  if (doLivro != null) {
    final livro = ContaDoLivro(
      MontagemDoRepertorio(
        consulta: LenteDoLivro(ConsultaDaBase(base, faixa)),
        linha: abertura.lances,
        cor: abertura.cor,
      ),
      guardado.arvore,
      aberturas: aberturas,
    ).deUmaVez();
    for (final p in doLivro(livro).where((p) => p.semLance)) {
      guardado = await gravacao.guardar(id, [
        ...p.posicao.caminho,
        ?p.sugerido,
      ]);
    }
  }
  if (escolhidas.isEmpty && doLivro == null) return id;
  final arvore = guardado.arvore;
  final meus = [
    for (final l in arvore.lances)
      if (arvore.ehDaCor(l, abertura.cor)) l,
  ];
  final treinos = RepositorioDeTreinos(banco);
  final gravador = treinos.comecar(
    id,
    tipo: TipoDeTreino.variante,
    comeco: LinhaDoEstudo.inicial,
    rotulo: nomeDaVariante(
      lookupAppLocalizations(const Locale('pt')),
      escolhidas.lastOrNull ?? mapa.todas.first,
    ),
  );
  for (final l in meus) {
    await gravador.responder(
      LanceTreinado(lance: l, indice: 0, resultado: ResultadoDoLance.certo),
      pedidos: meus.length,
      linhas: escolhidas.length,
    );
  }
  for (final nivel in provas) {
    final prova = treinos.comecar(
      id,
      tipo: TipoDeTreino.prova,
      comeco: LinhaDoEstudo.inicial,
      rotulo: nivel.chaveGravada,
    );
    // Uma abertura pequena tem menos lances que perguntas: acerta todos.
    final pedidos = min(perguntasDaProva, meus.length);
    for (final (i, l) in meus.take(pedidos).indexed) {
      await prova.responder(
        LanceTreinado(
          lance: l,
          indice: 0,
          resultado: i < 10 ? ResultadoDoLance.certo : ResultadoDoLance.errado,
        ),
        pedidos: pedidos,
        linhas: pedidos,
      );
    }
  }
  return id;
}

/// Quantas variantes o Bronze tem.
int asDoBronze(MapaDosNiveis mapa) =>
    mapa.variantes[NivelDaAbertura.bronze]!.length;

/// Quantas variantes há até o [nivel], com ele.
int Function(MapaDosNiveis) ateONivel(NivelDaAbertura nivel) =>
    (mapa) => mapa.todas.where((v) => v.nivel.index <= nivel.index).length;
