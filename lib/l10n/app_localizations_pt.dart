// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get tituloDoApp => 'iCheckmate';

  @override
  String get posicaoInicial => 'Posição inicial';

  @override
  String get tabuleiroLivre => 'Tabuleiro livre';

  @override
  String get meusTreinos => 'Meus treinos';

  @override
  String get configuracoes => 'Configurações';

  @override
  String get criar => 'Criar';

  @override
  String get pesquisar => 'Pesquisar';

  @override
  String get filtroTodos => 'Todos';

  @override
  String get brancas => 'Brancas';

  @override
  String get pretas => 'Pretas';

  @override
  String get nenhumRepertorioAinda => 'Nenhum repertório ainda';

  @override
  String get toqueEmCriar =>
      'Toque em “Criar” para montar um repertório de brancas ou de pretas.';

  @override
  String get nenhumRepertorioEncontrado => 'Nenhum repertório encontrado.';

  @override
  String get novoRepertorio => 'Novo repertório';

  @override
  String get editarRepertorio => 'Editar repertório';

  @override
  String get nome => 'Nome';

  @override
  String get descricaoOpcional => 'Descrição (opcional)';

  @override
  String get ateDuzentosCaracteres => 'Até 200 caracteres';

  @override
  String get cancelar => 'Cancelar';

  @override
  String get salvar => 'Salvar';

  @override
  String get maisOpcoes => 'Mais opções';

  @override
  String get editarNomeEDescricao => 'Editar nome e descrição';

  @override
  String get moverParaALixeira => 'Mover para a lixeira';

  @override
  String get desfazer => 'DESFAZER';

  @override
  String get naoFoiPossivelAbrir => 'Não foi possível abrir os repertórios.';

  @override
  String get naoFoiPossivelSalvar => 'Não foi possível salvar. Tente de novo.';

  @override
  String get sobre => 'Sobre';

  @override
  String get licencas => 'Licenças';

  @override
  String get licencasSubtitulo =>
      'Código aberto (GPL-3) e licenças de terceiros';

  @override
  String get versao => 'Versão';

  @override
  String get textoDaGpl =>
      'Código aberto sob a licença GPL-3. Código-fonte: github.com/anghebendaniel-arch/icheckmate';

  @override
  String get baseDeAberturasNome =>
      'Base de aberturas do Lichess (lichess-org/chess-openings, commit 48a8c0e)';

  @override
  String get baseDeAberturasLicenca =>
      'CC0 1.0 Universal: dedicada ao domínio público. https://creativecommons.org/publicdomain/zero/1.0/';

  @override
  String get pecasDoIconeNome =>
      'Peças do ícone do app (conjunto cburnett, lichess-org/lila)';

  @override
  String get pecasDoIconeLicenca =>
      'Desenho de Colin M. L. Burnett, licença GPL versão 2 ou posterior. https://www.gnu.org/licenses/gpl-2.0.txt';

  @override
  String foiParaALixeira(String nome) {
    return '“$nome” foi para a lixeira';
  }

  @override
  String versaoEBuild(String versao, String build) {
    return '$versao (build $build)';
  }

  @override
  String linhaDaCor(String cor, String posicoes) {
    return '$cor · $posicoes';
  }

  @override
  String contagemDePosicoes(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade posições',
      one: '1 posição',
      zero: 'nenhum lance ainda',
    );
    return '$_temp0';
  }

  @override
  String get treinar => 'Treinar';

  @override
  String comentarLance(String lance) {
    return 'Comentar $lance';
  }

  @override
  String editarComentarioDoLance(String lance) {
    return 'Editar comentário de $lance';
  }

  @override
  String get comentarOLance => 'Comentar o lance';

  @override
  String comentarioDoLance(String lance) {
    return 'Comentário de $lance';
  }

  @override
  String get comentario => 'Comentário';

  @override
  String get usarEstaPosicaoComoCapa => 'Usar esta posição como capa';

  @override
  String get exportarPgn => 'Exportar PGN';

  @override
  String get posicaoVirouACapa => 'Esta posição virou a capa do cartão.';

  @override
  String tambemSeChegaAquiPor(String caminho) {
    return 'Também se chega aqui por $caminho';
  }

  @override
  String get lancesGuardados => 'LANCES GUARDADOS';

  @override
  String posicoesDepois(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade posições depois',
      one: '1 posição depois',
      zero: 'sem continuação',
    );
    return '$_temp0';
  }

  @override
  String get nenhumLanceGuardadoDaqui =>
      'Nenhum lance guardado daqui. Jogue no tabuleiro para gravar.';

  @override
  String entrouNoRepertorio(String lance) {
    return '$lance entrou no repertório';
  }

  @override
  String get lanceRepetePosicao =>
      'Esse lance repete uma posição anterior e não entra no repertório.';

  @override
  String apagarSoOLance(String lance) {
    return 'Apagar só o lance $lance? A posição continua por outro caminho.';
  }

  @override
  String apagarLanceEDepois(String lance, int depois) {
    String _temp0 = intl.Intl.pluralLogic(
      depois,
      locale: localeName,
      other: 'Apagar $lance e as $depois posições depois dele?',
      one: 'Apagar $lance e a posição depois dele?',
      zero: 'Apagar $lance?',
    );
    return '$_temp0';
  }

  @override
  String get apagar => 'Apagar';

  @override
  String saiuDoRepertorio(String lance) {
    return '$lance saiu do repertório';
  }

  @override
  String get naoDeuParaDesfazer =>
      'Não deu para desfazer: o repertório mudou depois.';

  @override
  String get naoFoiPossivelAbrirORepertorio =>
      'Não foi possível abrir o repertório.';

  @override
  String get virarOTabuleiro => 'Virar o tabuleiro';

  @override
  String get lanceAnterior => 'Lance anterior';

  @override
  String get proximoLance => 'Próximo lance';

  @override
  String get bifurcacaoAnterior => 'Bifurcação anterior';

  @override
  String get proximaBifurcacao => 'Próxima bifurcação';

  @override
  String get ateOFimDaLinha => 'Até o fim da linha';

  @override
  String get ajuda => 'Ajuda';

  @override
  String get diagnostico => 'Diagnóstico';

  @override
  String errosRegistrados(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade erros registrados',
      one: '1 erro registrado',
      zero: 'Nenhum erro registrado',
    );
    return '$_temp0';
  }

  @override
  String get nenhumErroRegistrado => 'Nenhum erro registrado';

  @override
  String get ultimoErroDeCadaArea => 'Último erro de cada área';

  @override
  String get areaRepertorios => 'Repertórios';

  @override
  String get areaCopia => 'Cópia antes de atualizar';

  @override
  String get areaAberturas => 'Aberturas';

  @override
  String get areaOutros => 'Outros';

  @override
  String dataEHora(String data, String hora) {
    return '$data às $hora';
  }

  @override
  String get acaoAbrirRepertorios => 'Ao abrir os repertórios';

  @override
  String get acaoAbrirResumos => 'Ao abrir os resumos das árvores';

  @override
  String get acaoGravarRepertorio => 'Ao gravar um repertório';

  @override
  String get acaoAbrirRepertorio => 'Ao abrir o repertório';

  @override
  String get acaoGravarLance => 'Ao gravar um lance';

  @override
  String get acaoDesfazerLance => 'Ao desfazer um lance';

  @override
  String get acaoApagarLance => 'Ao apagar um lance';

  @override
  String get acaoDesfazerApagar => 'Ao desfazer um apagar';

  @override
  String get acaoGravarComentario => 'Ao gravar um comentário';

  @override
  String get acaoEscolherCapa => 'Ao escolher a capa';

  @override
  String get acaoCopiarBanco => 'Ao copiar o banco antes de atualizar';

  @override
  String get acaoCarregarAberturas => 'Ao carregar a base de aberturas';

  @override
  String get acaoLerVersao => 'Ao ler a versão do app';

  @override
  String get acaoUsoDoApp => 'Durante o uso do app';

  @override
  String get esteApp => 'Este app';

  @override
  String get bancoDeDados => 'Banco de dados';

  @override
  String versaoDoBanco(int versao) {
    return 'Versão $versao';
  }

  @override
  String get copiarTudo => 'Copiar tudo';

  @override
  String get limpar => 'Limpar';

  @override
  String get copiado => 'Copiado.';

  @override
  String get textoCopiadoTitulo => 'iCheckmate · Diagnóstico';

  @override
  String textoCopiadoVersaoDoApp(String versao) {
    return 'Versão do app: $versao';
  }

  @override
  String get versaoNaoLida => 'não lida';

  @override
  String textoCopiadoVersaoDoBanco(int versao) {
    return 'Banco de dados: versão $versao';
  }

  @override
  String get atualizeOICheckmate => 'Atualize o iCheckmate';

  @override
  String get bancoMaisNovo =>
      'Seus repertórios foram salvos por uma versão mais nova do app. Eles continuam guardados: instale a versão mais nova para abrir.';
}
