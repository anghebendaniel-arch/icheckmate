// "Montar com ajuda" sem tela (R09b): para os testes do controle.
import 'package:dartchess/dartchess.dart' show Move;
import 'package:drift/native.dart';
import 'package:icheckmate/app/preferencias.dart';
import 'package:icheckmate/dados/banco.dart';
import 'package:icheckmate/dados/gravacao_da_montagem.dart';
import 'package:icheckmate/dados/repositorio_da_arvore.dart';
import 'package:icheckmate/dados/repositorio_de_repertorios.dart';
import 'package:icheckmate/dominio/arvore.dart';
import 'package:icheckmate/dominio/arvore_em_ensaio.dart';
import 'package:icheckmate/dominio/base_de_lances.dart';
import 'package:icheckmate/dominio/comeco_da_montagem.dart';
import 'package:icheckmate/dominio/consulta_da_base.dart';
import 'package:icheckmate/dominio/repertorio.dart';
import 'package:icheckmate/telas/montagem_controle.dart';

import 'arvore_com_planos.dart';
import 'arvore_de_teste.dart';
import 'lances_de_teste.dart';
import 'montagem_de_teste.dart';
import 'motor_falso.dart';

/// A posição depois de 1. e4 c6 e [sans].
String c6(String sans) => chaveDepoisDe('e4 c6 $sans');

/// O controle da montagem com um motor falso, o banco em memória e uma base de
/// lances pequena; sem [comeco], da Caro-Kann.
class BancadaDaMontagem {
  BancadaDaMontagem({
    MotorFalso? motor,
    BaseDeLances? base,
    ComecoDaMontagem? comeco,
    BancoDoApp? banco,
  }) : motor =
           motor ??
           MotorFalso(
             responderTudo: true,
             respostas: {
               c6('d4'): [(0, 'd7d5 e4e5')],
               // 2… a6 perde 1.0; 2… h5, muito mais.
               c6('d4 a6'): [(100, 'd1d3')],
               c6('d4 h5'): [(400, 'd1d3')],
               c6('d4 d5 e5'): [(20, 'c6c5')],
               c6('d4 d5 e5 Bf5'): [(20, 'd1d3')],
             },
           ),
       base = base ?? baseDaCaroKann(),
       banco = banco ?? BancoDoApp(NativeDatabase.memory()),
       comeco =
           comeco ??
           ComecoDaMontagem.daLista(aberturaDeNome('Caro-Kann Defense'));

  final MotorFalso motor;
  final BaseDeLances base;
  final BancoDoApp banco;
  final ComecoDaMontagem comeco;
  final preferencias = Preferencias.emMemoria();
  final avisos = <AvisoDaMontagem>[];
  final decisoes = <DecisaoDeTroca>[];
  EscolhaDaTroca? resposta;

  /// Com a janela "Você já guardou" aberta.
  Future<void> Function()? aoDecidir;

  late final controle = ControleDaMontagem(
    comeco: comeco,
    base: base,
    faixa: FaixaDeRating.de1400a1599,
    gravacao: GravacaoDaMontagem(banco),
    motor: motor,
    preferencias: preferencias,
    decidirTroca: (decisao) async {
      decisoes.add(decisao);
      await aoDecidir?.call();
      return resposta;
    },
    aoAvisar: avisos.add,
  );

  /// "uns N": os guardados mais os que faltam.
  int get uns => controle.guardados + controle.faltam!;

  /// Os lances depois da posição de partida até a tela.
  String get onde => controle.aqui.caminho
      .skip(comeco.lances.length)
      .map((l) => l.san)
      .join(' ');

  List<String> get linhas => [
    for (final s in controle.sugestoes.aVista)
      '${s.lance.san}${s.ehDaMaquina ? ' M' : ''}',
  ];

  LanceDaMontagem lance(String san) {
    final chave = controle.aqui.chave;
    final posicao = posicaoDaChave(chave);
    return lanceDaMontagem(chave, posicao.parseSan(san)!, posicao)!;
  }

  void jogar(String san) => controle.jogar(Move.parse(lance(san).uci)!);

  Future<void> guardar(String san) async {
    controle.escolher(lance(san));
    await andar();
  }

  Future<int> repertorios() async =>
      (await RepositorioDeRepertorios(banco).observarAtivos().first).length;

  Future<ArvoreDoRepertorio> gravada() =>
      RepositorioDaArvore(banco).lerArvore(controle.repertorioId!);

  /// Os guardados na posição, no banco.
  Future<List<String>> em(String sans) async => [
    for (final l in (await gravada()).guardadosEm(c6(sans))) l.san,
  ];
}

/// Um repertório com as [linhas] num banco novo, continuado de [de].
Future<BancadaDaMontagem> continuarEm(
  List<String> linhas, {
  String de = 'e4 c6',
  CorDoRepertorio cor = CorDoRepertorio.pretas,
  BaseDeLances? base,
  MotorFalso? motor,
  bool comComentarios = false,
}) async {
  final banco = BancoDoApp(NativeDatabase.memory());
  final arvores = RepositorioDaArvore(banco);
  final id = await RepositorioDeRepertorios(banco)
      .criar(nome: 'Meu', descricao: 'antigo', cor: cor);
  for (final linha in linhas) {
    await gravarLinhaComPlano(arvores, id, linha);
  }
  if (comComentarios) {
    for (final l in (await arvores.lerArvore(id)).lances) {
      if (!l.ehEspera) await arvores.gravarComentario(l.id, 'sobre ${l.san}');
    }
  }
  return BancadaDaMontagem(
    banco: banco,
    base: base,
    motor: motor,
    comeco: ComecoDaMontagem(
      nome: 'Meu',
      cor: cor,
      lances: linhaDaMontagem(de),
      existente: (id: id, arvore: await arvores.lerArvore(id)),
    ),
  );
}

/// Deixa andar o motor falso e as gravações.
Future<void> andar() async {
  for (var i = 0; i < 12; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }
}
