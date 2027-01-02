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
  String get meusTreinos => 'Treinar';

  @override
  String get configuracoes => 'Ajustar';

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
      'Comece por um repertório pronto, com planos e explicações, ou toque em “Criar” para montar o seu ou importar um arquivo PGN.';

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
  String get politicaDePrivacidade => 'Política de privacidade';

  @override
  String get politicaSubtitulo => 'O que fica no aparelho e o que sai dele';

  @override
  String get naoFoiPossivelAbrirAPagina => 'Não foi possível abrir a página.';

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
  String get iconeDaNotificacaoNome =>
      'Ícone das notificações (insights, Material Icons, do Google)';

  @override
  String get iconeDaNotificacaoLicenca =>
      'Licença Apache, versão 2.0. https://www.apache.org/licenses/LICENSE-2.0';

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
  String get anotarPlano => 'Anotar plano';

  @override
  String get plano => 'Plano';

  @override
  String contagemDePassos(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade passos',
      one: '1 passo',
      zero: 'nenhum passo',
    );
    return '$_temp0';
  }

  @override
  String esperam(String cor) {
    String _temp0 = intl.Intl.selectLogic(cor, {
      'brancas': 'brancas',
      'other': 'pretas',
    });
    return 'As $_temp0 esperam';
  }

  @override
  String get planoJogueSoOsSeus => 'Plano: jogue só os seus lances';

  @override
  String esperamEPassos(String cor, int quantidade) {
    String _temp0 = intl.Intl.selectLogic(cor, {
      'brancas': 'brancas',
      'other': 'pretas',
    });
    String _temp1 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade passos.',
      one: '1 passo.',
      zero: 'Nenhum passo ainda.',
    );
    return 'As $_temp0 esperam. $_temp1';
  }

  @override
  String planoTerminaAqui(String cor) {
    String _temp0 = intl.Intl.selectLogic(cor, {
      'brancas': 'brancas',
      'other': 'pretas',
    });
    return 'O plano termina aqui: as $_temp0 não podem esperar.';
  }

  @override
  String get desfazerPasso => 'Desfazer';

  @override
  String get concluirPlano => 'Concluir';

  @override
  String get apagarOPlano => 'Apagar este plano e tudo o que vem depois dele?';

  @override
  String get planoSaiuDoRepertorio => 'O plano saiu do repertório';

  @override
  String planoPasso(int passo, int total) {
    return 'Plano, passo $passo de $total.';
  }

  @override
  String esperamNoTreino(String cor) {
    String _temp0 = intl.Intl.selectLogic(cor, {
      'brancas': 'brancas',
      'other': 'pretas',
    });
    return 'As $_temp0 esperam.';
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
  String get acaoAbrirPolitica => 'Ao abrir a política de privacidade';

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

  @override
  String get menuImportarPgn => 'Importar arquivo PGN';

  @override
  String get menuImportarPgnAjuda => 'Do Chess Prep ou de outro app';

  @override
  String get importarRepertorio => 'Importar repertório';

  @override
  String get importar => 'Importar';

  @override
  String get importando => 'Importando…';

  @override
  String get lendoOArquivo => 'Lendo o arquivo…';

  @override
  String get corDoRepertorio => 'Cor do repertório';

  @override
  String get trocarEsperasPorPlanos => 'Trocar esperas por planos';

  @override
  String idasEVoltasViramPlanos(int lances, String cor, int planos) {
    String _temp0 = intl.Intl.selectLogic(cor, {
      'brancas': 'branco',
      'other': 'preto',
    });
    String _temp1 = intl.Intl.pluralLogic(
      planos,
      locale: localeName,
      other: '$planos planos',
      one: '1 plano',
    );
    return '$lances idas e voltas do rei $_temp0 viram $_temp1.';
  }

  @override
  String contagemDeComentarios(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade comentários',
      one: '1 comentário',
      zero: 'Nenhum comentário',
    );
    return '$_temp0';
  }

  @override
  String transposicoesJuntadas(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade transposições juntadas',
      one: '1 transposição juntada',
    );
    return '$_temp0';
  }

  @override
  String contagemDeAvisos(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade avisos',
      one: '1 aviso',
    );
    return '$_temp0';
  }

  @override
  String avisoPosicaoInicial(int jogo) {
    return 'Jogo $jogo: começa em outra posição e ficou de fora.';
  }

  @override
  String avisoRepete(int jogo, String lance) {
    return 'Jogo $jogo, $lance: voltaria a uma posição anterior e não entrou.';
  }

  @override
  String avisoComentarioDiferente(int jogo, String lance) {
    return 'Jogo $jogo, $lance: o mesmo lance tem outro comentário; ficou o 1º.';
  }

  @override
  String avisoComentarioIgnorado(int jogo, String lance) {
    return 'Jogo $jogo, $lance: comentário fora de um lance; ficou de fora.';
  }

  @override
  String avisoComentarioIgnoradoNoJogo(int jogo) {
    return 'Jogo $jogo: comentário fora de um lance; ficou de fora.';
  }

  @override
  String sugestaoDeCor(String cor, int dasBrancas, int dasPretas) {
    String _temp0 = intl.Intl.selectLogic(cor, {
      'brancas': 'brancas',
      'other': 'pretas',
    });
    String _temp1 = intl.Intl.pluralLogic(
      dasBrancas,
      locale: localeName,
      other: '$dasBrancas posições',
      one: '1 posição',
      zero: '0 posições',
    );
    return 'Sugestão: $_temp0. No arquivo, as brancas têm mais de um lance em $_temp1, e as pretas em $dasPretas. O lado do repertório costuma ramificar menos.';
  }

  @override
  String semSugestaoDeCor(int quantidade) {
    return 'Escolha a cor: no arquivo, brancas e pretas têm mais de um lance no mesmo número de posições ($quantidade).';
  }

  @override
  String get naoFoiPossivelImportar => 'Não foi possível importar';

  @override
  String get nadaFoiImportado => 'Nada foi importado.';

  @override
  String get ok => 'OK';

  @override
  String erroLanceIlegal(int jogo, String lance) {
    return 'Jogo $jogo, lance $lance: lance ilegal ou que não se entende.';
  }

  @override
  String get erroSemLances =>
      'O arquivo não tem nenhum lance que comece na posição inicial.';

  @override
  String get erroArquivoGrande =>
      'O arquivo passa de 2 MB. O iCheckmate importa repertórios, não bases de partidas.';

  @override
  String get erroMuitosLances =>
      'O arquivo passa de 10.000 lances. O iCheckmate importa repertórios, não bases de partidas.';

  @override
  String get erroAoAbrirArquivo => 'Não foi possível abrir o arquivo.';

  @override
  String get descartarOComentario => 'Descartar o comentário?';

  @override
  String get naoSeraSalvo => 'O que você escreveu não será salvo.';

  @override
  String get continuarEditando => 'Continuar editando';

  @override
  String get descartar => 'Descartar';

  @override
  String get acaoAbrirArquivo => 'Abrir arquivo';

  @override
  String get acaoImportarRepertorio => 'Importar repertório';

  @override
  String explicacaoDoExportar(String nome, String posicoes) {
    return '$nome · $posicoes. O arquivo sai no formato do Chess Prep, que outros apps de xadrez também leem.';
  }

  @override
  String get incluirComentarios => 'Incluir comentários';

  @override
  String get exportar => 'Exportar';

  @override
  String get pgnSalvo => 'PGN salvo.';

  @override
  String pgnSalvoSemPlanos(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'PGN salvo. $quantidade planos ficaram de fora.',
      one: 'PGN salvo. 1 plano ficou de fora.',
      zero: 'PGN salvo.',
    );
    return '$_temp0';
  }

  @override
  String get naoFoiPossivelExportar =>
      'Não foi possível exportar. Tente de novo.';

  @override
  String get repertorioSemLances => 'Este repertório ainda não tem lances.';

  @override
  String get acaoExportarPgn => 'Exportar PGN';

  @override
  String get colar => 'Colar';

  @override
  String get colarFenOuPgn => 'Colar FEN ou PGN';

  @override
  String get colarExplicacao =>
      'Abre a posição ou a linha no Tabuleiro livre. Nada é gravado.';

  @override
  String get veioDaAreaDeTransferencia => 'Veio da área de transferência';

  @override
  String get textoCopiadoGrandeDemais =>
      'O texto copiado é grande demais. Use “Importar arquivo PGN” em Treinar.';

  @override
  String get abrir => 'Abrir';

  @override
  String colarLanceIlegal(String lance) {
    return 'Lance $lance: lance ilegal ou que não se entende.';
  }

  @override
  String get colarFenInvalido => 'FEN inválido: confira as peças e quem joga.';

  @override
  String get colarNaoEntendido => 'Não deu para ler. Cole um FEN ou um PGN.';

  @override
  String get linhaSemVariantes => 'Linha aberta. As variantes ficaram de fora.';

  @override
  String get linhaSoOPrimeiroJogo => 'Linha aberta. Só o 1º jogo entrou.';

  @override
  String get posicaoColada => 'Posição colada';

  @override
  String get acaoLerAreaDeTransferencia => 'Ao ler a área de transferência';

  @override
  String get repertorioInteiro => 'Repertório inteiro';

  @override
  String get daquiParaAFrente => 'Daqui para a frente';

  @override
  String contagemDeLinhas(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade linhas',
      one: '1 linha',
      zero: '$quantidade linhas',
    );
    return '$_temp0';
  }

  @override
  String contagemDeLances(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade lances',
      one: '1 lance',
      zero: '$quantidade lances',
    );
    return '$_temp0';
  }

  @override
  String contagemDeLancesSeus(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade lances seus',
      one: '1 lance seu',
      zero: '$quantidade lances seus',
    );
    return '$_temp0';
  }

  @override
  String linhasELances(String linhas, String lances) {
    return '$linhas · $lances';
  }

  @override
  String deOnde(String lance, String resto) {
    return 'De $lance · $resto';
  }

  @override
  String get andeAteUmaPosicao =>
      'Ande até uma posição no estudo para treinar a partir dela.';

  @override
  String get nenhumLanceSeuParaTreinar => 'Nenhum lance seu para treinar.';

  @override
  String get treinarARever => 'A rever';

  @override
  String get treinarNovos => 'Novos';

  @override
  String lancesAindaNaoTreinados(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade lances que você ainda não treinou',
      one: '1 lance que você ainda não treinou',
      zero: '$quantidade lances que você ainda não treinou',
    );
    return '$_temp0';
  }

  @override
  String get voceJaTreinouTodos => 'Você já treinou todos os seus lances.';

  @override
  String get tamanhoDoTreino => 'Tamanho';

  @override
  String get tamanhoTudo => 'Tudo';

  @override
  String get deOndeSaiAProxima => 'Próxima linha';

  @override
  String get daBifurcacao => 'Da bifurcação';

  @override
  String get doComeco => 'Do começo';

  @override
  String get fecharOTreino => 'Sair do treino';

  @override
  String get reverALinha => 'Rever a linha';

  @override
  String linhaNDeM(int atual, int total) {
    return 'Linha $atual de $total';
  }

  @override
  String faltamLances(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'faltam $quantidade lances',
      one: 'falta 1 lance',
      zero: 'faltam 0 lances',
    );
    return '$_temp0';
  }

  @override
  String faltamLancesParaContinuar(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'Faltam $quantidade lances',
      one: 'Falta 1 lance',
      zero: 'Faltam 0 lances',
    );
    return '$_temp0';
  }

  @override
  String faltamLancesDoRepertorio(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'Faltam $quantidade lances do repertório',
      one: 'Falta 1 lance do repertório',
      zero: 'Faltam 0 lances do repertório',
    );
    return '$_temp0';
  }

  @override
  String get treinarORamoMaisFraco => 'Treinar o ramo mais fraco';

  @override
  String ramoParaRever(String ramo, int quantidade) {
    return '$ramo · $quantidade para rever';
  }

  @override
  String ramoDoTreino(String ramo) {
    return 'Ramo: $ramo';
  }

  @override
  String get dica => 'Dica';

  @override
  String get verResposta => 'Ver resposta';

  @override
  String get velocidadeDoTreino => 'Velocidade';

  @override
  String jogaramOLance(String cor, String lance) {
    String _temp0 = intl.Intl.selectLogic(cor, {
      'brancas': 'brancas',
      'other': 'pretas',
    });
    return 'As $_temp0 jogaram $lance.';
  }

  @override
  String get qualEOSeuLance => 'Qual é o seu lance?';

  @override
  String naoEstaNesteRepertorio(String lance) {
    return '$lance não está neste repertório.';
  }

  @override
  String get tenteDeNovo => 'Tente de novo.';

  @override
  String tambemEstaNoRepertorio(String lance) {
    return '$lance também está no repertório. Agora jogue o outro lance.';
  }

  @override
  String get dicaRotulo => 'Dica:';

  @override
  String get dicaTexto => 'mexa a peça marcada.';

  @override
  String get comOMotorAberto => 'Com o motor aberto,';

  @override
  String get contaComoComDica => 'este lance conta como “com dica”.';

  @override
  String get respostaRotulo => 'Resposta:';

  @override
  String respostaTexto(String lance) {
    return '$lance. Jogue esse lance.';
  }

  @override
  String get linhaCompleta => 'Linha completa.';

  @override
  String aProximaSaiDe(String lance) {
    return 'A próxima sai de $lance.';
  }

  @override
  String get aProximaSaiDaInicial => 'A próxima sai da posição inicial.';

  @override
  String get aProximaSaiDoComeco => 'A próxima sai do começo.';

  @override
  String get mudarParaOComeco => 'Mudar para o começo';

  @override
  String get mudarParaABifurcacao => 'Mudar para a bifurcação';

  @override
  String repetindoAte(String lance) {
    return 'Repetindo até $lance.';
  }

  @override
  String get seguir => 'Seguir';

  @override
  String get proximaLinha => 'Próxima linha';

  @override
  String get fimPerfeito => 'Perfeito!';

  @override
  String get fimMuitoBom => 'Muito bom!';

  @override
  String get fimBomTreino => 'Bom treino!';

  @override
  String get fimContinueTreinando => 'Continue treinando';

  @override
  String get fimEmPausa => 'Treino em pausa';

  @override
  String porcentagem(int valor) {
    return '$valor%';
  }

  @override
  String parouEm(int respondidos, int total) {
    return 'Parou em $respondidos de $total lances seus';
  }

  @override
  String legendaCertos(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'certos',
      one: 'certo',
      zero: 'certos',
    );
    return '$_temp0';
  }

  @override
  String legendaErrados(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'errados',
      one: 'errado',
      zero: 'errados',
    );
    return '$_temp0';
  }

  @override
  String get comDica => 'com dica';

  @override
  String get viuAResposta => 'viu a resposta';

  @override
  String get legendaViuAResposta => 'viu a\nresposta';

  @override
  String get continuar => 'Continuar';

  @override
  String verLancesParaRever(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'Ver os $quantidade lances para rever',
      one: 'Ver o lance para rever',
      zero: 'Ver os $quantidade lances para rever',
    );
    return '$_temp0';
  }

  @override
  String get umToqueAbreAPosicao => 'Um toque abre a posição';

  @override
  String marcadosPorVoce(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade marcados por você',
      one: '$quantidade marcado por você',
      zero: '$quantidade marcados por você',
    );
    return '$_temp0';
  }

  @override
  String get tambemEBom => 'Também é bom';

  @override
  String get reverNoFim => 'Rever no fim';

  @override
  String get marcado => 'Marcado';

  @override
  String tituloDosMarcados(int quantidade) {
    return 'MARCADOS POR VOCÊ ($quantidade)';
  }

  @override
  String tituloDosOutros(int quantidade) {
    return 'OUTROS ($quantidade)';
  }

  @override
  String get oDoSeuRepertorio => 'o do seu repertório';

  @override
  String get oQueVoceJogou => 'o que você jogou';

  @override
  String get agoraTambemNoSeuRepertorio => 'agora também no seu repertório';

  @override
  String get jaGuardado => '✓ Guardado';

  @override
  String guardarTambem(String lance) {
    return 'Guardar $lance também';
  }

  @override
  String lanceFoiGuardado(String lance) {
    return '$lance guardado.';
  }

  @override
  String get voltarAoTreino => 'Voltar ao treino';

  @override
  String get concluir => 'Concluir';

  @override
  String repetirOsLances(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'Repetir os $quantidade',
      one: 'Repetir o lance',
      zero: 'Repetir os $quantidade',
    );
    return '$_temp0';
  }

  @override
  String get lancesParaRever => 'Lances para rever';

  @override
  String voceJogou(String lance) {
    return 'você jogou $lance';
  }

  @override
  String get acaoLerPreferencias => 'Ao ler as preferências';

  @override
  String get acaoGravarPreferencias => 'Ao guardar uma preferência';

  @override
  String get treinosAnteriores => 'Treinos anteriores';

  @override
  String contagemDeTreinos(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade treinos',
      one: '1 treino',
      zero: '$quantidade treinos',
    );
    return '$_temp0';
  }

  @override
  String treinosEUltimo(String treinos, String ultimo) {
    return '$treinos · $ultimo';
  }

  @override
  String get ultimoHoje => 'último hoje';

  @override
  String get ultimoOntem => 'último ontem';

  @override
  String ultimoEm(String data) {
    return 'último em $data';
  }

  @override
  String get aindaNaoTreinado => 'Ainda não treinado';

  @override
  String contagemDeCertos(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade certos',
      one: '1 certo',
      zero: '$quantidade certos',
    );
    return '$_temp0';
  }

  @override
  String contagemARever(int quantidade) {
    return '$quantidade a rever';
  }

  @override
  String certosEARever(String certos, String aRever) {
    return '$certos · $aRever';
  }

  @override
  String nomeETreinos(String treinos) {
    return ' · $treinos';
  }

  @override
  String nomeEData(String data) {
    return ' · $data';
  }

  @override
  String hojeAs(String hora) {
    return 'Hoje, $hora';
  }

  @override
  String ontemAs(String hora) {
    return 'Ontem, $hora';
  }

  @override
  String dataAs(String data, String hora) {
    return '$data, $hora';
  }

  @override
  String hojeAsNoMeio(String hora) {
    return 'hoje, $hora';
  }

  @override
  String ontemAsNoMeio(String hora) {
    return 'ontem, $hora';
  }

  @override
  String desdeOLance(String lance) {
    return 'Desde $lance';
  }

  @override
  String get treinoInterrompido => 'Treino interrompido';

  @override
  String contagemDeDiasSeguidos(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade dias seguidos',
      one: '1 dia seguido',
    );
    return '$_temp0';
  }

  @override
  String get ultimosTreinos => 'ÚLTIMOS TREINOS';

  @override
  String get legendaDosCertos => 'certos';

  @override
  String get legendaARever => 'a rever';

  @override
  String colunaDoGrafico(int numero, String certos, String aRever) {
    return 'Treino $numero: $certos, $aRever';
  }

  @override
  String get naoFoiPossivelGuardarOTreino =>
      'Não foi possível guardar este treino.';

  @override
  String get naoFoiPossivelAbrirOsTreinos =>
      'Não foi possível abrir os treinos.';

  @override
  String get acaoGravarTreino => 'Ao gravar um treino';

  @override
  String get acaoAbrirTreinos => 'Ao abrir os treinos';

  @override
  String get stockfish => 'Stockfish';

  @override
  String get acaoAnalisarPosicao => 'Ao analisar uma posição';

  @override
  String get ligarOStockfish => 'Ligar o Stockfish';

  @override
  String get desligarOStockfish => 'Desligar o Stockfish';

  @override
  String get tituloDoMotor => 'STOCKFISH';

  @override
  String get motorCalculando => 'calculando…';

  @override
  String motorCalculandoNaProfundidade(int profundidade) {
    return 'calculando · profundidade $profundidade';
  }

  @override
  String motorProfundidade(int profundidade) {
    return 'profundidade $profundidade';
  }

  @override
  String get motorNaoRespondeu => 'O Stockfish não respondeu.';

  @override
  String get tentarDeNovoOMotor => 'Tentar de novo';

  @override
  String get motorXequeMate => 'Xeque-mate. Não há o que calcular.';

  @override
  String get motorEmpate => 'Empate. Não há o que calcular.';

  @override
  String get motorPosicaoRecusada => 'O Stockfish não analisa esta posição.';

  @override
  String motorAvaliacao(String avaliacao) {
    return 'Avaliação do Stockfish: $avaliacao';
  }

  @override
  String get motorLanceGuardado => 'guardado';

  @override
  String get motorLanceNovo => 'novo';

  @override
  String get tempoDeAnalise => 'Tempo de análise';

  @override
  String get tempoDeAnaliseSubtitulo =>
      'Por posição. Mais tempo dá um resultado mais confiável e gasta mais bateria.';

  @override
  String segundosDeAnalise(int segundos) {
    return '$segundos s';
  }

  @override
  String get linhasDoMotor => 'Linhas';

  @override
  String get linhasDoMotorSubtitulo =>
      'Quantos lances o motor mostra. No treino, até 3.';

  @override
  String get posicaoMontada => 'Posição montada';

  @override
  String get montarPosicao => 'Montar posição';

  @override
  String get abrirPosicao => 'Abrir';

  @override
  String get quemJoga => 'Quem joga';

  @override
  String get roque => 'Roque';

  @override
  String get roqueCurto => 'O-O';

  @override
  String get roqueLongo => 'O-O-O';

  @override
  String get roquesDasBrancas => 'brancas';

  @override
  String get roquesDasPretas => 'pretas';

  @override
  String nomeDoRoque(String lado, String cor) {
    String _temp0 = intl.Intl.selectLogic(lado, {
      'curto': 'Roque curto',
      'other': 'Roque longo',
    });
    String _temp1 = intl.Intl.selectLogic(cor, {
      'white': 'das brancas',
      'other': 'das pretas',
    });
    return '$_temp0 $_temp1';
  }

  @override
  String nomeDaPeca(String peca, String cor) {
    String _temp0 = intl.Intl.selectLogic(cor, {
      'white': 'Rei branco',
      'other': 'Rei preto',
    });
    String _temp1 = intl.Intl.selectLogic(cor, {
      'white': 'Dama branca',
      'other': 'Dama preta',
    });
    String _temp2 = intl.Intl.selectLogic(cor, {
      'white': 'Torre branca',
      'other': 'Torre preta',
    });
    String _temp3 = intl.Intl.selectLogic(cor, {
      'white': 'Bispo branco',
      'other': 'Bispo preto',
    });
    String _temp4 = intl.Intl.selectLogic(cor, {
      'white': 'Cavalo branco',
      'other': 'Cavalo preto',
    });
    String _temp5 = intl.Intl.selectLogic(cor, {
      'white': 'Peão branco',
      'other': 'Peão preto',
    });
    String _temp6 = intl.Intl.selectLogic(peca, {
      'king': '$_temp0',
      'queen': '$_temp1',
      'rook': '$_temp2',
      'bishop': '$_temp3',
      'knight': '$_temp4',
      'other': '$_temp5',
    });
    return '$_temp6';
  }

  @override
  String get moverPecas => 'Mover peças';

  @override
  String get tirarPecas => 'Tirar peças';

  @override
  String get virar => 'Virar';

  @override
  String get ajudaDeMontar =>
      'Toque numa peça e nas casas, ou arraste com a mão. Nada é gravado.';

  @override
  String get faltaOReiDasBrancas => 'Falta o rei das brancas.';

  @override
  String get faltaOReiDasPretas => 'Falta o rei das pretas.';

  @override
  String get faltamOsDoisReis => 'Faltam os dois reis.';

  @override
  String get reisLadoALado => 'Os reis não podem ficar lado a lado.';

  @override
  String get peaoNaPonta => 'Peão não pode ficar na 1ª nem na 8ª fileira.';

  @override
  String get brancasEmXeque =>
      'As brancas estão em xeque, mas quem joga são as pretas.';

  @override
  String get pretasEmXeque =>
      'As pretas estão em xeque, mas quem joga são as brancas.';

  @override
  String get xequeImpossivel => 'Este xeque não acontece numa partida.';

  @override
  String get descartarAPosicao => 'Descartar a posição?';

  @override
  String get oQueMontouNaoSeraGuardado =>
      'O que você montou não será guardado.';

  @override
  String get verRepertoriosProntos => 'Ver repertórios prontos';

  @override
  String get repertoriosProntos => 'Repertórios prontos';

  @override
  String get menuProntosAjuda => '10 aberturas, com planos';

  @override
  String apresentacaoDosProntos(String planos) {
    return 'Lances explicados e $planos passo a passo, para saber o que fazer depois da abertura. O curso vira um repertório seu.';
  }

  @override
  String get planosEmDestaque => 'planos';

  @override
  String get comAsBrancas => 'COM AS BRANCAS';

  @override
  String get comAsPretas => 'COM AS PRETAS';

  @override
  String get nivelIniciante => 'Iniciante';

  @override
  String get nivelIntermediario => 'Intermediário';

  @override
  String get nivelAvancado => 'Avançado';

  @override
  String contagemDePlanos(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade planos',
      one: '1 plano',
      zero: 'nenhum plano',
    );
    return '$_temp0';
  }

  @override
  String contagemDeExplicacoes(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade explicações',
      one: '1 explicação',
      zero: 'nenhuma explicação',
    );
    return '$_temp0';
  }

  @override
  String get nosSeusTreinos => 'Nos seus treinos';

  @override
  String get creditoDosProntos =>
      'Oito cursos vêm do OpenRep, de mje07, traduzidos e adaptados. Os planos, a Najdorf e a French são do iCheckmate. Textos: CC BY-SA 4.0.';

  @override
  String brancasCom(String lances) {
    return 'Brancas, com $lances';
  }

  @override
  String pretasContra(String lances) {
    return 'Pretas, contra $lances';
  }

  @override
  String get oQueTemDentro => 'O QUE TEM DENTRO';

  @override
  String get adicionarAosMeusTreinos => 'Adicionar aos meus treinos';

  @override
  String get adicionando => 'Adicionando…';

  @override
  String get voceJaTem => 'Você já tem este repertório.';

  @override
  String get abrirOQueJaTenho => 'Abrir o que já tenho';

  @override
  String get adicionarOutraCopia => 'Adicionar outra cópia';

  @override
  String get cursoDoOpenRep =>
      'Curso do OpenRep, de mje07, traduzido e adaptado.';

  @override
  String get cursoDoICheckmate => 'Curso do iCheckmate.';

  @override
  String get licencaDosTextos => 'Textos: CC BY-SA 4.0';

  @override
  String get descricaoDoOpenRep => 'Do OpenRep (CC BY-SA 4.0), traduzido.';

  @override
  String get descricaoDoICheckmate => 'Do iCheckmate (CC BY-SA 4.0).';

  @override
  String get erroAoAbrirProntos =>
      'Não foi possível abrir os repertórios prontos.';

  @override
  String get acaoAbrirProntos => 'Ao abrir os repertórios prontos';

  @override
  String get acaoAdicionarPronto => 'Ao adicionar um repertório pronto';

  @override
  String get prontosNome => 'Repertórios prontos (OpenRep, commit 10aa162)';

  @override
  String get prontosLicenca =>
      'Oito cursos vêm do OpenRep, de mje07: github.com/mje07/openrep\n\nLicença: Creative Commons Atribuição-CompartilhaIgual 4.0 Internacional (CC BY-SA 4.0). https://creativecommons.org/licenses/by-sa/4.0/\n\nO que mudou: textos traduzidos para o português do Brasil, com ajustes; planos acrescentados; linhas juntadas num repertório só; sem setas, testes e vídeos.\n\nA tradução, os planos e os cursos French Defense e Sicilian Najdorf, do iCheckmate, têm a mesma licença.\n\nO OpenRep não participa do iCheckmate nem o recomenda.';

  @override
  String get revisaoDoDia => 'Revisão do dia';

  @override
  String get revisaoEmDia => 'Revisão em dia';

  @override
  String contagemDeRepertorios(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade repertórios',
      one: '1 repertório',
      zero: '$quantidade repertórios',
    );
    return '$_temp0';
  }

  @override
  String lancesEmRepertorios(String lances, String repertorios) {
    return '$lances em $repertorios';
  }

  @override
  String lancesVoltamAmanha(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade lances voltam amanhã',
      one: '1 lance volta amanhã',
      zero: '$quantidade lances voltam amanhã',
    );
    return '$_temp0';
  }

  @override
  String lancesVoltamEmDias(int quantidade, int dias) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade lances voltam em $dias dias',
      one: '1 lance volta em $dias dias',
      zero: '$quantidade lances voltam em $dias dias',
    );
    return '$_temp0';
  }

  @override
  String voltamAmanha(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade voltam amanhã',
      one: '1 volta amanhã',
      zero: '$quantidade voltam amanhã',
    );
    return '$_temp0';
  }

  @override
  String voltamEmDias(int quantidade, int dias) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade voltam em $dias dias',
      one: '1 volta em $dias dias',
      zero: '$quantidade voltam em $dias dias',
    );
    return '$_temp0';
  }

  @override
  String naRevisaoDoDia(int quantidade) {
    return '$quantidade na revisão do dia';
  }

  @override
  String lancesComErroOuAjuda(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade lances com erro ou ajuda',
      one: '1 lance com erro ou ajuda',
      zero: '$quantidade lances com erro ou ajuda',
    );
    return '$_temp0';
  }

  @override
  String lancesParaNaoEsquecer(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade lances para não esquecer',
      one: '1 lance para não esquecer',
      zero: '$quantidade lances para não esquecer',
    );
    return '$_temp0';
  }

  @override
  String lancesDosDoisGrupos(String lances, int comErro, int outros) {
    return '$lances: $comErro com erro ou ajuda e $outros para não esquecer';
  }

  @override
  String nadaParaRevisarHoje(String voltam) {
    return 'Nada para revisar hoje. $voltam.';
  }

  @override
  String get treineParaARevisaoComecar =>
      'Treine uma vez para a revisão começar.';

  @override
  String get quandoEstesLancesVoltam => 'Quando estes lances voltam';

  @override
  String get voltaHoje => 'hoje';

  @override
  String get voltaAmanha => 'amanhã';

  @override
  String voltaEmDias(int dias) {
    return 'em $dias dias';
  }

  @override
  String voltaEmDiasOuMais(int dias) {
    return 'em $dias dias ou mais';
  }

  @override
  String colunaDaVolta(String lances, String quando) {
    return '$lances: $quando';
  }

  @override
  String proximoRepertorio(String nome) {
    return 'Próximo: $nome';
  }

  @override
  String maisLancesNaRevisao(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'Mais $quantidade lances na revisão do dia',
      one: 'Mais 1 lance na revisão do dia',
      zero: 'Mais $quantidade lances na revisão do dia',
    );
    return '$_temp0';
  }

  @override
  String get comoFuncionaARevisao => 'Como funciona a Revisão do dia';

  @override
  String get comoFuncionaResumo =>
      'Em vez de repetir tudo de uma vez, você revê cada lance em dias espaçados. Quanto mais você acerta, mais ele demora a voltar.';

  @override
  String get diasAteOLanceVoltar => 'dias até o lance voltar, a cada acerto';

  @override
  String get revisaoAcertou => 'Acertou';

  @override
  String get revisaoAcertouTexto =>
      'O lance sobe um degrau e volta mais tarde.';

  @override
  String get revisaoErrou => 'Errou ou pediu ajuda';

  @override
  String get revisaoErrouTexto =>
      'Fica na revisão até você acertar e volta ao 1º degrau.';

  @override
  String get revisaoLancesNovos => 'Lances novos';

  @override
  String get revisaoLancesNovosTexto =>
      'Entram na revisão depois do primeiro treino.';

  @override
  String get oQueDizACiencia => 'O que diz a ciência';

  @override
  String get oQueDizACienciaTexto =>
      'O método se chama repetição espaçada. Centenas de experimentos mostram que espalhar o estudo em vários dias ajuda a lembrar por mais tempo. Os intervalos acima são uma escolha do app.';

  @override
  String get fontesDaCiencia =>
      'Fontes: Cepeda e outros, 2006; Dunlosky e outros, 2013.';

  @override
  String get entendi => 'Entendi';

  @override
  String get conferirComOStockfish => 'Conferir com o Stockfish';

  @override
  String get conferirLances => 'Conferir lances';

  @override
  String lancesSeus(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade lances seus',
      one: '1 lance seu',
    );
    return '$_temp0';
  }

  @override
  String get conferirResumo =>
      'O Stockfish compara cada um com o melhor lance da posição e lista os que perdem vantagem.';

  @override
  String conferirCercaDe(int minutos) {
    return 'Cerca de $minutos minutos';
  }

  @override
  String get conferirMenosDeUmMinuto => 'Menos de 1 minuto';

  @override
  String get conferirComATelaAberta =>
      'Funciona com esta tela aberta. A tela não apaga durante a conferência.';

  @override
  String get conferirDaParaParar =>
      'Dá para parar e continuar depois, de onde parou.';

  @override
  String get conferirOQueNaoEntra =>
      'Lances do adversário e passos de planos não entram.';

  @override
  String get conferirComecar => 'Começar';

  @override
  String get nenhumLanceSeuParaConferir => 'Nenhum lance seu para conferir.';

  @override
  String conferidosDeTotal(int conferidos, int total) {
    return '$conferidos de $total lances';
  }

  @override
  String faltamUnsMinutos(int minutos) {
    return 'Faltam uns $minutos minutos';
  }

  @override
  String get faltaMenosDeUmMinuto => 'Falta menos de 1 minuto';

  @override
  String get conferirParar => 'Parar';

  @override
  String get conferirContinuar => 'Continuar';

  @override
  String paradoEm(int conferidos, int total) {
    return 'Parado em $conferidos de $total';
  }

  @override
  String conferirLancesNovos(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade lances novos',
      one: '1 lance novo',
    );
    return '$_temp0';
  }

  @override
  String get conferirOsNovos => 'Conferir';

  @override
  String lancesPerdemVantagem(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade lances perdem vantagem',
      one: '1 lance perde vantagem',
      zero: 'Nenhum lance perde vantagem',
    );
    return '$_temp0';
  }

  @override
  String conferidosEm(int quantidade, String quando) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade conferidos',
      one: '1 conferido',
    );
    return '$_temp0 $quando';
  }

  @override
  String lancesConferidosEm(int quantidade, String quando) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade lances conferidos',
      one: '1 lance conferido',
    );
    return '$_temp0 $quando';
  }

  @override
  String noDia(String data) {
    return 'em $data';
  }

  @override
  String errosGraves(int quantidade) {
    return 'ERROS GRAVES ($quantidade)';
  }

  @override
  String erros(int quantidade) {
    return 'ERROS ($quantidade)';
  }

  @override
  String imprecisoes(int quantidade) {
    return 'IMPRECISÕES ($quantidade)';
  }

  @override
  String mantidosPorVoce(int quantidade) {
    return 'MANTIDOS POR VOCÊ ($quantidade)';
  }

  @override
  String get seloDoErroGrave => '??';

  @override
  String get seloDoErro => '?';

  @override
  String get seloDaImprecisao => '?!';

  @override
  String get erroGrave => 'Erro grave';

  @override
  String get erroDoLance => 'Erro';

  @override
  String get imprecisao => 'Imprecisão';

  @override
  String get levaMate => 'leva mate';

  @override
  String get perdeOMate => 'perde o mate';

  @override
  String perdaEMelhor(String perda, String melhor) {
    return '$perda · melhor: $melhor';
  }

  @override
  String gravidadeEPerda(String gravidade, String perda) {
    return '$gravidade · $perda';
  }

  @override
  String posicaoNaLista(int posicao, int total) {
    return '$posicao de $total';
  }

  @override
  String get lanceAnteriorDaLista => 'Lance anterior';

  @override
  String get proximoLanceDaLista => 'Próximo lance';

  @override
  String get oSeuLance => 'o seu lance';

  @override
  String get oMelhorDoStockfish => 'o melhor do Stockfish';

  @override
  String get comoTrocarOLance =>
      'No estudo, o + guarda o lance do Stockfish e a lixeira apaga o seu. “Manter” tira este lance da lista.';

  @override
  String get manterOLance => 'Manter';

  @override
  String get desfazerOManter => 'Desfazer';

  @override
  String get abrirNoEstudo => 'Abrir no estudo';

  @override
  String get comoFuncionaAConferencia => 'Como funciona a conferência';

  @override
  String get comoFuncionaAConferenciaTexto =>
      'O Stockfish avalia a posição antes do seu lance e depois dele. “+0.3 → +2.5” quer dizer que a vantagem das brancas passou de 0.3 para 2.5 peões. Com o sinal de menos, a vantagem é das pretas.';

  @override
  String get imprecisaoTexto =>
      'Perto de meio peão numa posição igual. Algumas são teoria conhecida: vale olhar, não precisa trocar.';

  @override
  String get erroTexto => 'Perto de um peão numa posição igual.';

  @override
  String get erroGraveTexto => 'Perto de um peão e meio ou mais.';

  @override
  String get conferenciaComVantagem =>
      'Com muita vantagem, a mesma perda pesa menos, porque muda pouco o resultado da partida. É a mesma régua da análise do Lichess.';

  @override
  String get conferenciaNumGambito =>
      'Num gambito, o Stockfish pode não gostar de um lance que você joga de propósito. Use “Manter”.';

  @override
  String get acaoLerConferencia => 'Ao ler a conferência do repertório';

  @override
  String get acaoMedirProcessador => 'Ao medir o uso do processador';

  @override
  String get acaoGravarConferencia => 'Ao gravar a conferência do repertório';

  @override
  String get acaoManterTelaAcesa => 'Ao manter a tela acesa';

  @override
  String get montarComAjuda => 'Montar com ajuda';

  @override
  String get menuMontarAjuda => 'O app sugere os lances';

  @override
  String get escolhaAAbertura => 'Escolha a abertura';

  @override
  String get jogoDeBrancas => 'Jogo de brancas';

  @override
  String get jogoDePretas => 'Jogo de pretas';

  @override
  String get buscarAbertura => 'Nome da abertura';

  @override
  String get nenhumaAberturaComEsseNome => 'Nenhuma abertura com esse nome.';

  @override
  String get naoFoiPossivelAbrirABaseDeLances =>
      'Não foi possível abrir a base de lances.';

  @override
  String get maisJogadasComE4 => 'MAIS JOGADAS COM 1. e4';

  @override
  String get maisJogadasComD4 => 'MAIS JOGADAS COM 1. d4';

  @override
  String get outrasAberturas => 'OUTRAS';

  @override
  String get maisJogadasContraE4 => 'MAIS JOGADAS CONTRA 1. e4';

  @override
  String get maisJogadasContraD4 => 'MAIS JOGADAS CONTRA 1. d4';

  @override
  String get estiloSolida => 'Sólida';

  @override
  String get estiloEquilibrada => 'Equilibrada';

  @override
  String get estiloAgressiva => 'Agressiva';

  @override
  String lancesEParte(String lances, String parte) {
    return '$lances · $parte';
  }

  @override
  String porCento(int quanto) {
    return '$quanto%';
  }

  @override
  String get menosDeUmPorCento => '<1%';

  @override
  String brancasComALinha(String lances) {
    return 'Brancas, com $lances';
  }

  @override
  String pretasComALinha(String lances) {
    return 'Pretas, com $lances';
  }

  @override
  String get qualORating => 'Qual é o rating dos seus adversários?';

  @override
  String get ratingExplicacao =>
      'Veja na coluna do site em que você joga. É ele que decide quais respostas do adversário aparecem.';

  @override
  String get ratingFicaGuardado =>
      'A conta entre os dois sites é aproximada. Fica guardado; para mudar depois, vá em Ajustar.';

  @override
  String get aSuaFaixa => 'a sua';

  @override
  String faixaNoSite(String faixa, String site) {
    return '$faixa no $site';
  }

  @override
  String ratingAte(int rating) {
    return 'até $rating';
  }

  @override
  String ratingEntre(int de, int ate) {
    return '$de–$ate';
  }

  @override
  String ratingOuMais(int rating) {
    return '$rating+';
  }

  @override
  String get ratingDosAdversarios => 'Rating dos adversários';

  @override
  String get aindaNaoEscolhido => 'Ainda não escolhido';

  @override
  String get sairDaMontagem => 'Sair da montagem';

  @override
  String lancesSeusGuardados(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade lances seus guardados',
      one: '1 lance seu guardado',
      zero: 'Nenhum lance guardado',
    );
    return '$_temp0';
  }

  @override
  String asBrancasJogaram(String lance, String parte) {
    return 'As brancas jogaram $lance ($parte). Sua vez.';
  }

  @override
  String asPretasJogaram(String lance, String parte) {
    return 'As pretas jogaram $lance ($parte). Sua vez.';
  }

  @override
  String get semOStockfishAgora =>
      'Sem o Stockfish agora: as sugestões não foram conferidas.';

  @override
  String get avaliacaoPendente => '…';

  @override
  String get aindaConferindo => 'Ainda conferindo';

  @override
  String guardarOLance(String lance) {
    return 'Guardar $lance';
  }

  @override
  String lanceJaGuardado(String lance) {
    return '$lance já está guardado. Toque para seguir.';
  }

  @override
  String get legendaTeoria => 'Teoria';

  @override
  String get legendaMaisJogado => 'Mais jogado';

  @override
  String get legendaMaquina => 'Máquina';

  @override
  String maisSugestoes(int quantas) {
    return 'Mais $quantas';
  }

  @override
  String get voltarAPergunta => 'Voltar';

  @override
  String get pularEste => 'Pular este';

  @override
  String get pararAqui => 'Parar aqui';

  @override
  String oSeuLanceEAParte(String parte) {
    return 'o seu lance · $parte';
  }

  @override
  String teoriaEOMaisJogado(String parte) {
    return 'teoria e o mais jogado · $parte';
  }

  @override
  String teoriaEAParte(String parte) {
    return 'teoria · $parte';
  }

  @override
  String oMaisJogadoEAParte(String parte) {
    return 'o mais jogado · $parte';
  }

  @override
  String oMelhorDoStockfishEAParte(String parte) {
    return 'o melhor do Stockfish · $parte';
  }

  @override
  String get nadaFoiGravado => 'Nada foi gravado.';

  @override
  String get guardarMesmoAssim => 'Guardar mesmo assim';

  @override
  String get escolherOutro => 'Escolher outro';

  @override
  String voceJaGuardou(String lance) {
    return 'Você já guardou $lance';
  }

  @override
  String querGuardarTambem(String lance) {
    return 'Quer guardar $lance também ou trocar?';
  }

  @override
  String trocarApaga(int quantidade, String lance) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other:
          'Trocar apaga $lance e os $quantidade lances seus que vêm depois dele.',
      one: 'Trocar apaga $lance e o lance seu que vem depois dele.',
      zero: 'Trocar apaga $lance.',
    );
    return '$_temp0';
  }

  @override
  String get guardarOsDois => 'Guardar os dois';

  @override
  String trocarPor(String lance) {
    return 'Trocar por $lance';
  }

  @override
  String etapaPronta(int etapa) {
    return 'Etapa $etapa pronta';
  }

  @override
  String oQueAEtapaCobre(int quantas, String faixa) {
    return 'Você já tem resposta para o que aparece em 1 de cada $quantas partidas ou mais, entre adversários $faixa no Lichess.';
  }

  @override
  String adversariosEntre(int de, int ate) {
    return 'de $de a $ate';
  }

  @override
  String adversariosOuMais(int rating) {
    return 'de $rating ou mais';
  }

  @override
  String pulados(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade pulados',
      one: '1 pulado',
      zero: '$quantidade pulados',
    );
    return '$_temp0';
  }

  @override
  String get treinarAgora => 'Treinar agora';

  @override
  String continuarNaEtapa(int quantidade, int etapa) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'Continuar: etapa $etapa, uns $quantidade lances',
      one: 'Continuar: etapa $etapa, 1 lance',
      zero: 'Continuar: etapa $etapa',
    );
    return '$_temp0';
  }

  @override
  String get verNoEstudo => 'Ver no estudo';

  @override
  String get acaoAbrirBaseDeLances => 'Ao abrir a base de lances';

  @override
  String get baseDeLancesNome => 'Base de lances';

  @override
  String get baseDeLancesLicenca =>
      'Partidas do Lichess, de database.lichess.org: domínio público (CC0 1.0). Delas saem a base de lances e a tabela por rating da análise completa.\n\nTransmissões de torneios do Lichess, de database.lichess.org: Creative Commons Atribuição-CompartilhaIgual 4.0 Internacional (CC BY-SA 4.0). https://creativecommons.org/licenses/by-sa/4.0/\n\nLista de aberturas do Scid (scid.eco): GPL, sem número de versão. Copyright (C) 1999-2003 Shane Hudson.\n\nO que mudou: as partidas foram contadas, e a base guarda só as posições, os lances e quantas vezes eles aparecem. A tabela por rating guarda só as contas de uma amostra delas, avaliada com o Stockfish.\n\nO Lichess e o Scid não participam do iCheckmate nem o recomendam.';

  @override
  String asBrancasJogaramSo(String lance) {
    return 'As brancas jogaram $lance. Sua vez.';
  }

  @override
  String asPretasJogaramSo(String lance) {
    return 'As pretas jogaram $lance. Sua vez.';
  }

  @override
  String get suaVezSo => 'Sua vez.';

  @override
  String etapaEFaltam(int quantos, int etapa) {
    String _temp0 = intl.Intl.pluralLogic(
      quantos,
      locale: localeName,
      other: 'Montagem · etapa $etapa · faltam uns $quantos',
      one: 'Montagem · etapa $etapa · falta 1',
      zero: 'Montagem · etapa $etapa',
    );
    return '$_temp0';
  }

  @override
  String get comecarDeOutraPosicao => 'Começar de outra posição';

  @override
  String get nomeDoRepertorio => 'Nome do repertório';

  @override
  String get jogueAteOndeComecar => 'Jogue os lances até onde quer começar.';

  @override
  String get poucasPartidasVolte =>
      'Poucas partidas daqui na sua faixa. Volte um lance.';

  @override
  String partidasDaPosicao(
    String quantidade,
    String escala,
    String onde,
    int etapa,
    int lances,
  ) {
    String _temp0 = intl.Intl.selectLogic(escala, {
      'milhao': 'de partidas',
      'other': 'partidas',
    });
    String _temp1 = intl.Intl.pluralLogic(
      lances,
      locale: localeName,
      other: 'uns $lances lances',
      one: '1 lance',
    );
    return '$quantidade $_temp0 $onde · etapa $etapa, $_temp1';
  }

  @override
  String get naSuaFaixa => 'na sua faixa';

  @override
  String naFaixaDe(String faixa) {
    return 'na faixa $faixa do Lichess';
  }

  @override
  String quantosMil(String quantos) {
    return '$quantos mil';
  }

  @override
  String quantosMilhao(String quantos) {
    return '$quantos milhão';
  }

  @override
  String quantosMilhoes(String quantos) {
    return '$quantos milhões';
  }

  @override
  String get montarDaquiComAjuda => 'Montar daqui com ajuda';

  @override
  String brancasAPartirDe(String lances) {
    return 'Brancas, a partir de $lances';
  }

  @override
  String pretasAPartirDe(String lances) {
    return 'Pretas, a partir de $lances';
  }

  @override
  String get brancasDaPosicaoInicial => 'Brancas, da posição inicial';

  @override
  String get pretasDaPosicaoInicial => 'Pretas, da posição inicial';

  @override
  String get faltaRespostaSua => 'Falta resposta sua para';

  @override
  String entreAdversariosNoLichess(String faixa) {
    return 'Entre adversários $faixa no Lichess.';
  }

  @override
  String get estaPosicao => 'Esta posição';

  @override
  String tantasEmCem(int quantas) {
    return '$quantas em 100';
  }

  @override
  String get outrasMenosComuns => 'E outras, menos comuns.';

  @override
  String outrasNaEtapa(int etapa) {
    return 'E outras, menos comuns, na etapa $etapa.';
  }

  @override
  String outrasNasEtapas(int uma, int outra) {
    return 'E outras, menos comuns, nas etapas $uma e $outra.';
  }

  @override
  String get oQueGuardouNaoMuda =>
      'O que você já guardou não muda. O app só acrescenta lances.';

  @override
  String comecarNaEtapa(int quantidade, int etapa) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'Começar: etapa $etapa, uns $quantidade lances',
      one: 'Começar: etapa $etapa, 1 lance',
    );
    return '$_temp0';
  }

  @override
  String nadaFaltaAqui(int quantas, String faixa) {
    return 'Nada falta aqui: você já tem resposta para o que aparece em 1 de cada $quantas partidas ou mais, entre adversários $faixa no Lichess.';
  }

  @override
  String get poucasPartidasDaqui =>
      'Poucas partidas daqui na sua faixa: o app não tem o que sugerir.';

  @override
  String lancesNovos(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade lances novos',
      one: '1 lance novo',
      zero: '$quantidade lances novos',
    );
    return '$_temp0';
  }

  @override
  String get oQueCadaCoisaQuerDizer => 'O que cada coisa quer dizer';

  @override
  String get teoriaTexto =>
      'Está nas listas de aberturas ou é repetido por mestres.';

  @override
  String get maisJogadoTexto =>
      'O lance mais comum aqui, na sua faixa de rating.';

  @override
  String get maquinaTexto => 'O melhor lance do Stockfish.';

  @override
  String get avaliacaoNome => 'Avaliação';

  @override
  String get avaliacaoTexto =>
      'Em peões. + é bom para as brancas; −, para as pretas.';

  @override
  String get quantoEJogado => 'Quanto é jogado';

  @override
  String quantoEJogadoTexto(int quantas) {
    return 'De cada 100 partidas nesta posição, $quantas seguiram por aqui.';
  }

  @override
  String get minhasPartidas => 'Minhas partidas';

  @override
  String get analise => 'Analisar';

  @override
  String contagemDePartidas(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade partidas',
      one: '1 partida',
      zero: '$quantidade partidas',
    );
    return '$_temp0';
  }

  @override
  String get chessCom => 'Chess.com';

  @override
  String get lichess => 'Lichess';

  @override
  String get contasTexto =>
      'Ponha o seu nome de usuário. O app vê as suas aberturas, até onde vai a teoria e onde você sai do repertório.';

  @override
  String get opcional => 'Opcional';

  @override
  String get contasQuais =>
      'As últimas 300 partidas valendo rating: blitz, rápidas e clássicas.';

  @override
  String get contasPrivacidade =>
      'O app envia só o nome de usuário e baixa partidas que já são públicas. Elas ficam no seu aparelho, sem o nome dos adversários.';

  @override
  String get contasSemLigacao =>
      'O iCheckmate não é ligado ao Chess.com nem ao Lichess.';

  @override
  String get buscarPartidas => 'Buscar partidas';

  @override
  String get contaInvalida => 'Use só letras, números, _ e -.';

  @override
  String contaNaoExiste(String site) {
    return 'Não existe esse nome no $site.';
  }

  @override
  String buscandoNo(String site) {
    return 'Buscando no $site';
  }

  @override
  String tantasDe(String quantas, int limite) {
    return '$quantas de $limite partidas';
  }

  @override
  String juntos(String um, String outro) {
    return '$um · $outro';
  }

  @override
  String mesPorExtenso(String mes) {
    String _temp0 = intl.Intl.selectLogic(mes, {
      'm1': 'Janeiro',
      'm2': 'Fevereiro',
      'm3': 'Março',
      'm4': 'Abril',
      'm5': 'Maio',
      'm6': 'Junho',
      'm7': 'Julho',
      'm8': 'Agosto',
      'm9': 'Setembro',
      'm10': 'Outubro',
      'm11': 'Novembro',
      'other': 'Dezembro',
    });
    return '$_temp0';
  }

  @override
  String mesCurto(String mes) {
    String _temp0 = intl.Intl.selectLogic(mes, {
      'm1': 'jan',
      'm2': 'fev',
      'm3': 'mar',
      'm4': 'abr',
      'm5': 'mai',
      'm6': 'jun',
      'm7': 'jul',
      'm8': 'ago',
      'm9': 'set',
      'm10': 'out',
      'm11': 'nov',
      'other': 'dez',
    });
    return '$_temp0';
  }

  @override
  String get atualizarPartidas => 'Atualizar as partidas';

  @override
  String get suasContas => 'Suas contas';

  @override
  String suasPartidasMaisRecentes(int quantidade) {
    return 'Suas $quantidade partidas mais recentes';
  }

  @override
  String suasPartidas(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'Suas $quantidade partidas',
      one: 'Sua única partida',
    );
    return '$_temp0';
  }

  @override
  String tantasDoSite(int quantidade, String site) {
    return '$quantidade do $site';
  }

  @override
  String todasDoSite(String site) {
    return 'Todas do $site';
  }

  @override
  String periodoDasPartidas(String de, String ate) {
    return '$de a $ate';
  }

  @override
  String get preparandoOResumo => 'Preparando o resumo…';

  @override
  String get partidasResultado => 'RESULTADO';

  @override
  String get dosPontos => 'dos pontos';

  @override
  String quantoDosPontos(String quanto) {
    return '$quanto dos pontos';
  }

  @override
  String contagemDeVitorias(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade vitórias',
      one: '1 vitória',
      zero: '$quantidade vitórias',
    );
    return '$_temp0';
  }

  @override
  String contagemDeEmpates(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade empates',
      one: '1 empate',
      zero: '$quantidade empates',
    );
    return '$_temp0';
  }

  @override
  String contagemDeDerrotas(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade derrotas',
      one: '1 derrota',
      zero: '$quantidade derrotas',
    );
    return '$_temp0';
  }

  @override
  String get semPontos => '–';

  @override
  String get suasAberturasTitulo => 'SUAS ABERTURAS';

  @override
  String get suasAberturas => 'Suas aberturas';

  @override
  String get verTodas => 'Ver todas';

  @override
  String get poucasPartidas => 'poucas partidas';

  @override
  String get naMedia => 'na média';

  @override
  String get acimaDaMedia => 'acima da média';

  @override
  String get abaixoDaMedia => 'abaixo da média';

  @override
  String get naSuaMedia => 'na sua média';

  @override
  String get acimaDaSuaMedia => 'acima da sua média';

  @override
  String get abaixoDaSuaMedia => 'abaixo da sua média';

  @override
  String naSuaMediaDe(String cor, String media) {
    String _temp0 = intl.Intl.selectLogic(cor, {
      'brancas': 'brancas',
      'other': 'pretas',
    });
    return 'na sua média de $_temp0 ($media)';
  }

  @override
  String acimaDaSuaMediaDe(String cor, String media) {
    String _temp0 = intl.Intl.selectLogic(cor, {
      'brancas': 'brancas',
      'other': 'pretas',
    });
    return 'acima da sua média de $_temp0 ($media)';
  }

  @override
  String abaixoDaSuaMediaDe(String cor, String media) {
    String _temp0 = intl.Intl.selectLogic(cor, {
      'brancas': 'brancas',
      'other': 'pretas',
    });
    return 'abaixo da sua média de $_temp0 ($media)';
  }

  @override
  String get partidasRelogio => 'RELÓGIO';

  @override
  String umaEmCadaNoTempo(int quantas) {
    return '1 em cada $quantas derrotas suas foi no tempo';
  }

  @override
  String derrotasNoTempo(int noTempo, int derrotas) {
    String _temp0 = intl.Intl.pluralLogic(
      noTempo,
      locale: localeName,
      other: '$noTempo das suas $derrotas derrotas foram no tempo',
      one: '1 das suas $derrotas derrotas foi no tempo',
    );
    return '$_temp0';
  }

  @override
  String get unicaDerrotaNoTempo => 'Sua única derrota foi no tempo';

  @override
  String get nenhumaDerrotaNoTempo => 'Nenhuma derrota sua foi no tempo';

  @override
  String get relogioVoce => 'você';

  @override
  String get relogioEles => 'eles';

  @override
  String get noTempoEmCada100 => 'Derrotas no tempo, em cada 100 derrotas';

  @override
  String get tempoPorLance => 'Tempo por lance';

  @override
  String get tempoNosPrimeiros => 'Tempo por lance, nos 10 primeiros';

  @override
  String tempoEmSegundos(String segundos) {
    return '$segundos s';
  }

  @override
  String get comoVocePerdeu => 'COMO VOCÊ PERDEU';

  @override
  String get fimDesistiu => 'Desistiu';

  @override
  String get fimMate => 'Xeque-mate';

  @override
  String get fimNoTempo => 'No tempo';

  @override
  String get fimSaiu => 'Saiu da partida';

  @override
  String get fimOutro => 'Outro motivo';

  @override
  String suaMediaDe(String cor, String media, String partidas) {
    String _temp0 = intl.Intl.selectLogic(cor, {
      'brancas': 'brancas',
      'other': 'pretas',
    });
    return 'Sua média de $_temp0: $media dos pontos, em $partidas';
  }

  @override
  String contraQuem(String partidas, String rating) {
    return '$partidas · contra $rating, em média';
  }

  @override
  String contraAdversarios(String rating) {
    return 'contra adversários de $rating, em média';
  }

  @override
  String contraNosDois(String noChessCom, String noLichess) {
    return 'contra $noChessCom no Chess.com e $noLichess no Lichess, em média';
  }

  @override
  String maisEmOutrasAberturas(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'E mais $quantidade partidas em outras aberturas.',
      one: 'E mais 1 partida em outras aberturas.',
      zero: 'E mais $quantidade partidas em outras aberturas.',
    );
    return '$_temp0';
  }

  @override
  String get semAberturaPropria => 'Ainda não há abertura com 3 partidas.';

  @override
  String get partidasTeoria => 'TEORIA';

  @override
  String get lancesDeTeoria => 'lances de teoria por partida, em média';

  @override
  String quemSaiPrimeiro(String suas, int dele) {
    return 'Quem sai da teoria primeiro: você em $suas, o adversário em $dele.';
  }

  @override
  String get partidasVariantes => 'VARIANTES';

  @override
  String maisEmOutrasVariantes(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'E mais $quantidade partidas em outras variantes.',
      one: 'E mais 1 partida em outras variantes.',
      zero: 'E mais $quantidade partidas em outras variantes.',
    );
    return '$_temp0';
  }

  @override
  String get avisoSemInternet => 'Sem internet';

  @override
  String avisoFicamAsBaixadas(String data) {
    return 'Ficam as partidas já baixadas, até $data. Tente de novo mais tarde.';
  }

  @override
  String get avisoConfiraAConexao => 'Confira a conexão e tente de novo.';

  @override
  String get avisoEsperar => 'O site pediu para esperar';

  @override
  String get avisoEsperarTexto => 'Tente de novo em alguns minutos.';

  @override
  String get avisoNenhumaNova => 'Nenhuma partida nova';

  @override
  String get avisoNenhumaNovaTexto =>
      'O Chess.com pode levar até 12 horas para mostrar as últimas.';

  @override
  String get avisoNenhumaServe => 'Nenhuma partida para avaliar';

  @override
  String get avisoNenhumaServeTexto =>
      'Contam as que valem rating: blitz, rápidas e clássicas.';

  @override
  String get avisoFalhou => 'Não foi possível buscar agora';

  @override
  String get avisoFalhouTexto => 'Tente de novo mais tarde.';

  @override
  String noSite(String site, String texto) {
    return '$site: $texto';
  }

  @override
  String get nenhumaConta => 'Nenhuma conta';

  @override
  String get apagarContas => 'Apagar contas e partidas';

  @override
  String partidasNoAparelho(String partidas) {
    return '$partidas neste aparelho';
  }

  @override
  String get nenhumaPartidaNoAparelho => 'Nenhuma partida neste aparelho';

  @override
  String get apagarContasPergunta => 'Apagar contas e partidas?';

  @override
  String get apagarContasTexto =>
      'Os nomes, as partidas e a análise delas saem deste aparelho. Suas contas nos sites não mudam.';

  @override
  String partidasProntas(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade partidas prontas. Veja em Analisar.',
      one: '1 partida pronta. Veja em Analisar.',
      zero: '$quantidade partidas prontas. Veja em Analisar.',
    );
    return '$_temp0';
  }

  @override
  String get nenhumaPartidaNova => 'Nenhuma partida nova.';

  @override
  String get areaPartidas => 'Partidas';

  @override
  String get acaoBuscarPartidas => 'Ao buscar as partidas';

  @override
  String get acaoLerPartidas => 'Ao ler as partidas guardadas';

  @override
  String get acaoGravarPartidas => 'Ao guardar as partidas';

  @override
  String get acaoApagarPartidas => 'Ao apagar as contas e as partidas';

  @override
  String get repertorioNasPartidas => 'SEU REPERTÓRIO NAS PARTIDAS';

  @override
  String get comparandoComOsRepertorios =>
      'Comparando com os seus repertórios…';

  @override
  String partidasPassaram(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other:
          '$quantidade partidas passaram por um repertório seu. Quem saiu dele primeiro:',
      one: '1 partida passou por um repertório seu. Quem saiu dele primeiro:',
    );
    return '$_temp0';
  }

  @override
  String get saiuVoce => 'você';

  @override
  String get saiuAdversario => 'o adversário, sem resposta sua guardada';

  @override
  String get saiuNinguem => 'ninguém: a linha acabou';

  @override
  String get verAsPosicoes => 'Ver as posições';

  @override
  String get acertouMasDemorou => 'Você acertou, mas demorou';

  @override
  String emPosicoesDoRepertorio(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'em $quantidade posições do repertório',
      one: 'em 1 posição do repertório',
    );
    return '$_temp0';
  }

  @override
  String get nenhumaPassou =>
      'Nenhuma partida passou por um repertório seu. Monte um a partir das aberturas que você mais joga.';

  @override
  String get verAsAberturas => 'Ver as aberturas';

  @override
  String get foraDoRepertorio => 'Fora do repertório';

  @override
  String foraDoRepertorioTantas(int quantidade) {
    return 'Fora do repertório ($quantidade)';
  }

  @override
  String voceSaiuTantas(int quantidade) {
    return 'Você saiu ($quantidade)';
  }

  @override
  String adversarioSaiuTantas(int quantidade) {
    return 'O adversário saiu ($quantidade)';
  }

  @override
  String soAsPartidasDe(String abertura) {
    return 'Só as partidas de $abertura';
  }

  @override
  String mostrarAsDeUmaSo(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'Mostrar as $quantidade de uma partida só',
      one: 'Mostrar a de uma partida só',
    );
    return '$_temp0';
  }

  @override
  String get voceNaoSaiu => 'Você não saiu do repertório em nenhuma partida.';

  @override
  String get nenhumAdversarioSaiu =>
      'Nenhum adversário saiu dos seus repertórios.';

  @override
  String umOuOutro(String um, String outro) {
    return '$um ou $outro';
  }

  @override
  String umEOutros(String um) {
    return '$um e outros';
  }

  @override
  String partidasEAUltima(int quantidade, String data) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade partidas · última $data',
      one: '1 partida · $data',
    );
    return '$_temp0';
  }

  @override
  String verAsPartidas(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'Ver as $quantidade partidas',
      one: 'Ver a partida',
    );
    return '$_temp0';
  }

  @override
  String quandoFoiAUltima(int quantidade, String data) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'a última em $data',
      one: 'em $data',
    );
    return '$_temp0';
  }

  @override
  String get treinarDaqui => 'Treinar daqui';

  @override
  String ladoJogouSemResposta(String lado, String lance) {
    String _temp0 = intl.Intl.selectLogic(lado, {
      'brancas': 'As brancas',
      'other': 'As pretas',
    });
    return '$_temp0 jogaram $lance, e o seu repertório não tem resposta.';
  }

  @override
  String ladoJogou(String lado, String lance) {
    String _temp0 = intl.Intl.selectLogic(lado, {
      'brancas': 'As brancas',
      'other': 'As pretas',
    });
    return '$_temp0 jogaram $lance.';
  }

  @override
  String voceJogouEOutros(String lance) {
    return 'você jogou $lance e outros';
  }

  @override
  String lanceEmTantas(String lance, int quantidade) {
    return '$lance em $quantidade';
  }

  @override
  String voceJogouOsDois(String um, String outro) {
    return 'você jogou $um e $outro';
  }

  @override
  String voceJogouEOutrosEm(String um, String outro, int quantidade) {
    return 'você jogou $um, $outro e outros em $quantidade';
  }

  @override
  String voceJogouEORepertorioTem(String jogado, String guardado) {
    return 'Você jogou $jogado, e o repertório tem $guardado.';
  }

  @override
  String voceJogouOLance(String lance) {
    return 'Você jogou $lance.';
  }

  @override
  String diaEHora(String dia, String hora) {
    return '$dia, $hora';
  }

  @override
  String ritmoETempo(String ritmo, String tempo) {
    String _temp0 = intl.Intl.selectLogic(ritmo, {
      'blitz': 'Blitz',
      'rapida': 'Rápida',
      'other': 'Clássica',
    });
    return '$_temp0 $tempo';
  }

  @override
  String tempoEmMinutos(int minutos) {
    return '$minutos min';
  }

  @override
  String tempoComAcrescimo(String inicial, int acrescimo) {
    return '$inicial+$acrescimo';
  }

  @override
  String acabouComo(String fim) {
    String _temp0 = intl.Intl.selectLogic(fim, {
      'desistencia': 'desistência',
      'mate': 'xeque-mate',
      'tempo': 'no tempo',
      'saiu': 'abandono',
      'empate': 'empate',
      'other': 'outro motivo',
    });
    return '$_temp0';
  }

  @override
  String contraORating(int rating) {
    return 'contra $rating';
  }

  @override
  String letraDoResultado(String resultado) {
    String _temp0 = intl.Intl.selectLogic(resultado, {
      'vitoria': 'V',
      'empate': 'E',
      'other': 'D',
    });
    return '$_temp0';
  }

  @override
  String nomeDoResultado(String resultado) {
    String _temp0 = intl.Intl.selectLogic(resultado, {
      'vitoria': 'Vitória',
      'empate': 'Empate',
      'other': 'Derrota',
    });
    return '$_temp0';
  }

  @override
  String get ondeVoceDemorou => 'Onde você demorou';

  @override
  String tantosSegundos(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidade s',
      zero: 'menos de 1 s',
    );
    return '$_temp0';
  }

  @override
  String demorouMaisQueONormal(String tempo) {
    return 'Você jogou o lance do repertório, mas pensou mais que o triplo do seu normal, que é de $tempo por lance.';
  }

  @override
  String get demorouMaisQueONormalDoRitmo =>
      'Você jogou o lance do repertório, mas pensou mais que o triplo do seu normal para o ritmo da partida.';

  @override
  String tempoEmGeral(String tempo) {
    return '$tempo, em geral';
  }

  @override
  String oSeuNormalE(String tempo) {
    return 'o seu normal no repertório é $tempo';
  }

  @override
  String get doRepertorioEVoceJogou => 'o do seu repertório, e você jogou';

  @override
  String pensouTanto(String tempo) {
    return 'pensou $tempo';
  }

  @override
  String get voltarAsPartidas => 'Voltar às partidas';

  @override
  String get acaoCompararComRepertorio =>
      'Ao comparar as partidas com os repertórios';

  @override
  String get acaoAbrirPartida => 'Ao abrir uma partida no site';

  @override
  String antesEDepois(String antes, String depois) {
    return '$antes → $depois';
  }

  @override
  String avaliacaoDoLance(String perda) {
    return 'Avaliação: $perda';
  }

  @override
  String get avisoLevaMate => 'Leva mate';

  @override
  String get avisoPerdeOMate => 'Perde o mate';

  @override
  String naoERecomendado(String lance) {
    return '$lance não é recomendado.';
  }

  @override
  String get nadaFoiGravadoMelhores => 'Nada foi gravado. Melhores aqui:';

  @override
  String get naoEstavaAVista => 'Este lance não estava à vista nas sugestões.';

  @override
  String get esteLanceNaoFoiConferido =>
      'Sem o Stockfish agora: este lance não foi conferido.';

  @override
  String get querGuardarNoRepertorio => 'Quer guardar no repertório?';

  @override
  String get outraLinha => 'outra linha';

  @override
  String get agoraOutraLinha => 'Agora, outra linha.';

  @override
  String get maisAdianteNestaLinha => 'Mais adiante, nesta linha.';

  @override
  String get asBrancasJogam => 'As brancas jogam…';

  @override
  String get asPretasJogam => 'As pretas jogam…';

  @override
  String treinoETipo(String tipo) {
    return 'Treino · $tipo';
  }

  @override
  String get repeticao => 'Repetição';

  @override
  String get aparencia => 'Aparência';

  @override
  String get tema => 'Tema';

  @override
  String get temaSubtitulo => 'De fábrica, claro.';

  @override
  String get temaClaro => 'Claro';

  @override
  String get temaEscuro => 'Escuro';

  @override
  String get temaDoCelular => 'Igual ao celular';

  @override
  String get acaoLerAnalise => 'Ao ler a análise das partidas';

  @override
  String get acaoGravarAnalise => 'Ao guardar a análise das partidas';

  @override
  String get acaoApagarAnalise => 'Ao apagar a análise das partidas';

  @override
  String get acaoAbrirTabelaDeNiveis => 'Ao abrir a tabela por rating';

  @override
  String get analiseCompleta => 'Análise completa';

  @override
  String get analiseCompletaTitulo => 'ANÁLISE COMPLETA';

  @override
  String get analiseDoPerfil => 'Avaliação detalhada do seu perfil';

  @override
  String get analiseEmProfundidade => 'Análise em profundidade com o Stockfish';

  @override
  String analisandoPartidas(int vistas, int total) {
    return 'Analisando: $vistas de $total partidas';
  }

  @override
  String analiseParadaEm(int vistas, int total) {
    return 'Parado em $vistas de $total partidas';
  }

  @override
  String partidasVistas(int vistas, int total) {
    return '$vistas de $total partidas';
  }

  @override
  String get analiseResumo =>
      'O Stockfish olha cada lance, seu e do adversário, e mostra em que parte do jogo você está melhor ou pior que gente do seu rating.';

  @override
  String analiseCercaDe(int minutos) {
    return 'Cerca de $minutos minutos.';
  }

  @override
  String get analiseMenosDeUmMinuto => 'Menos de 1 minuto.';

  @override
  String get analisePodeSair =>
      'Pode sair do app. A análise continua em segundo plano, até com a tela apagada.';

  @override
  String get analiseAvisaNoFim =>
      'O celular avisa quando terminar. Enquanto isso, uma notificação mostra o andamento.';

  @override
  String get analiseDaParaParar =>
      'Dá para parar e continuar depois. Fechar o app na lista de recentes também para a análise; nada se perde.';

  @override
  String get analiseDasMaisNovas =>
      'Começa pelas partidas mais novas, e o seu nível aparece no caminho.';

  @override
  String get analiseNoAparelho => 'Fica tudo no aparelho, sem internet.';

  @override
  String faltaEPodeSair(String falta) {
    return '$falta. Pode sair do app.';
  }

  @override
  String get notificacaoAnalisando => 'Analisando as suas partidas';

  @override
  String notificacaoFaltamMinutos(int vistas, int total, int minutos) {
    return '$vistas de $total · faltam uns $minutos minutos';
  }

  @override
  String notificacaoFaltaPouco(int vistas, int total) {
    return '$vistas de $total · falta menos de 1 minuto';
  }

  @override
  String get notificacaoPronta => 'Análise pronta';

  @override
  String get notificacaoProntaSemFrases =>
      'Abra o app para ver os seus números.';

  @override
  String notificacaoParou(int vistas, int total) {
    return 'A análise parou em $vistas de $total';
  }

  @override
  String get notificacaoParouTexto =>
      'Nada se perdeu. Abra o app para continuar.';

  @override
  String get canalDoAndamento => 'Andamento da análise';

  @override
  String get canalDaPronta => 'Análise pronta';

  @override
  String get acaoAnalisarEmSegundoPlano => 'Ao analisar em segundo plano';

  @override
  String get analisarNovas => 'Analisar';

  @override
  String partidasNovasPorVer(int quantidade) {
    final intl.NumberFormat quantidadeNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String quantidadeString = quantidadeNumberFormat.format(quantidade);

    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidadeString partidas novas',
      one: '1 partida nova',
    );
    return '$_temp0';
  }

  @override
  String unsMinutos(int minutos) {
    return 'Uns $minutos minutos';
  }

  @override
  String soTantasPartidas(int quantidade) {
    final intl.NumberFormat quantidadeNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String quantidadeString = quantidadeNumberFormat.format(quantidade);

    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'Só $quantidadeString partidas',
      one: 'Só 1 partida',
      zero: 'Nenhuma partida',
    );
    return '$_temp0';
  }

  @override
  String analiseComecaCom(int minimo) {
    return 'A análise começa com $minimo. Jogue mais e toque em atualizar, em Analisar.';
  }

  @override
  String get semComparacaoPorRating =>
      'Não foi possível abrir a comparação por rating.';

  @override
  String get semComparacaoPorRatingTexto =>
      'Os seus números continuam aqui, sem a comparação.';

  @override
  String analisadas(String periodo, String quando) {
    return '$periodo · analisadas $quando';
  }

  @override
  String faixaDeRatings(int de, int ate) {
    return '$de a $ate';
  }

  @override
  String faixaOuMenos(int ate) {
    return '$ate ou menos';
  }

  @override
  String faixaOuMais(int de) {
    return '$de ou mais';
  }

  @override
  String fraseDaAbertura(String faixa) {
    return 'Você joga a abertura como **alguém de $faixa**.';
  }

  @override
  String fraseDaAberturaSemNivel(String como) {
    return 'A sua abertura está **$como**.';
  }

  @override
  String fraseDosErrosGraves(String faixa) {
    return 'Você comete erros graves como **alguém de $faixa**.';
  }

  @override
  String fraseDosErrosGravesSemNivel(String como) {
    return 'Em erros graves, você está **$como**.';
  }

  @override
  String fraseDoMeioJogo(String como) {
    return 'O seu meio-jogo está **$como**.';
  }

  @override
  String fraseDePunir(String como) {
    return 'Você pune os erros do adversário **$como**.';
  }

  @override
  String fraseDoFinal(String como) {
    return 'O seu final está **$como**.';
  }

  @override
  String fraseDeConverter(String como) {
    return 'Você converte vantagem **$como**.';
  }

  @override
  String fraseDeSalvar(String como) {
    return 'Você salva posições perdidas **$como**.';
  }

  @override
  String fraseDoRelogio(String como) {
    return 'O relógio está **$como**.';
  }

  @override
  String get fraseNoNivel =>
      'Você joga **no nível do seu rating** em todas as partes.';

  @override
  String get frasePoucas => 'Ainda são poucas partidas para comparar.';

  @override
  String get melhorQueONormal => 'melhor que o normal';

  @override
  String get noNormal => 'no normal';

  @override
  String get piorQueONormal => 'pior que o normal';

  @override
  String get etiquetaMelhor => 'Melhor que o normal';

  @override
  String get etiquetaNormal => 'No normal';

  @override
  String get etiquetaPior => 'Pior que o normal';

  @override
  String get voceESeuRatingTitulo => 'VOCÊ E GENTE DO SEU RATING';

  @override
  String get seusNumerosTitulo => 'SEUS NÚMEROS';

  @override
  String comparadoCom(int rating) {
    return 'Comparado com quem tem $rating no Lichess, o seu rating.';
  }

  @override
  String comparadoComEstimado(int rating) {
    return 'Comparado com quem tem $rating no Lichess, o seu rating estimado.';
  }

  @override
  String get legendaPior => 'pior';

  @override
  String get legendaNormal => 'normal';

  @override
  String get legendaMelhor => 'melhor';

  @override
  String get fasesDoJogo => 'Fases do jogo';

  @override
  String get momentosQueDecidem => 'Momentos que decidem';

  @override
  String nivelDe(String faixa) {
    return 'Nível de $faixa';
  }

  @override
  String get margemNaRegua =>
      'Na régua, a parte cinza é a margem: dentro dela, a diferença pode ser sorte.';

  @override
  String get medidaAbertura => 'Abertura';

  @override
  String get medidaErrosGraves => 'Erros graves';

  @override
  String get medidaMeioJogo => 'Meio-jogo';

  @override
  String get medidaFinal => 'Final';

  @override
  String get medidaPunir => 'Punir erros';

  @override
  String get medidaConverter => 'Converter vantagem';

  @override
  String get medidaSalvar => 'Salvar posição perdida';

  @override
  String get medidaRelogio => 'Relógio';

  @override
  String get unidadeErros => 'erros em 100 lances';

  @override
  String get unidadeErrosGraves => 'erros graves em 100 lances';

  @override
  String get unidadePunir => 'de 100 erros punidos';

  @override
  String get unidadeConverter => 'de 100 partidas vencidas';

  @override
  String get unidadeSalvar => 'de 100 partidas salvas';

  @override
  String get unidadeRelogio => 'de 100 com pouco tempo';

  @override
  String get unidadeCurtaDosErrosGraves => 'em 100 lances';

  @override
  String get unidadeCurtaDe100 => 'de 100';

  @override
  String numeroEUnidade(String numero, String unidade) {
    return '$numero $unidade';
  }

  @override
  String jogandoComo(String faixa) {
    return 'Você está jogando como alguém de $faixa no Lichess.';
  }

  @override
  String normalDaAbertura(String numero) {
    return 'Gente do seu rating comete $numero erros em 100 lances.';
  }

  @override
  String get aberturaComoEles => 'Você está jogando a abertura como eles.';

  @override
  String normalDosErrosGraves(String numero) {
    return 'Gente do seu rating comete $numero erros graves em 100 lances.';
  }

  @override
  String get errosGravesComoEles => 'Você está como eles.';

  @override
  String contaDoMeioJogo(int x, int n) {
    final intl.NumberFormat xNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xString = xNumberFormat.format(x);
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Você errou $xString dos $nString lances de meio-jogo.';
  }

  @override
  String contaDoFinal(int x, int n) {
    final intl.NumberFormat xNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xString = xNumberFormat.format(x);
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Você errou $xString dos $nString lances de final.';
  }

  @override
  String contaDePunir(int x, int n) {
    final intl.NumberFormat xNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xString = xNumberFormat.format(x);
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Você aproveitou $xString dos $nString erros graves do adversário.';
  }

  @override
  String contaDeConverter(int x, int n) {
    final intl.NumberFormat xNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xString = xNumberFormat.format(x);
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Você venceu $xString das $nString partidas em que teve uma peça a mais.';
  }

  @override
  String contaDeSalvar(int x, int n) {
    final intl.NumberFormat xNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xString = xNumberFormat.format(x);
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Você venceu ou empatou $xString das $nString partidas em que teve uma peça a menos.';
  }

  @override
  String contaDoRelogio(int x, int n) {
    final intl.NumberFormat xNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xString = xNumberFormat.format(x);
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Você jogou $xString dos $nString lances com pouco tempo.';
  }

  @override
  String normalDeErrar(String numero) {
    return 'Gente do seu rating erra $numero de cada 100.';
  }

  @override
  String normalDePunir(String numero) {
    return 'Gente do seu rating aproveita $numero de cada 100.';
  }

  @override
  String normalDeConverter(String numero) {
    return 'Gente do seu rating vence $numero de cada 100.';
  }

  @override
  String normalDeSalvar(String numero) {
    return 'Gente do seu rating salva $numero de cada 100.';
  }

  @override
  String normalDoRelogio(String numero) {
    return 'Gente do seu rating joga $numero de cada 100.';
  }

  @override
  String duasFrases(String uma, String outra) {
    return '$uma $outra';
  }

  @override
  String get errosPorRating => 'ERROS EM 100 LANCES, POR RATING';

  @override
  String get errosGravesPorRating => 'ERROS GRAVES EM 100 LANCES, POR RATING';

  @override
  String get ratingEmBlitzERapidas => 'Rating no Lichess, em blitz e rápidas.';

  @override
  String get em100Lances => 'ERROS EM 100 LANCES';

  @override
  String get em100Punidos => 'ERROS PUNIDOS EM 100';

  @override
  String get em100ComVantagem => 'EM 100 PARTIDAS COM VANTAGEM';

  @override
  String get em100Perdidas => 'EM 100 PARTIDAS PERDIDAS';

  @override
  String get em100ComPoucoTempo => 'LANCES COM POUCO TEMPO, EM 100';

  @override
  String get voceNaBarra => 'você';

  @override
  String get genteDoSeuRating => 'gente do seu rating';

  @override
  String margemDeLances(int n, String margem) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Com $nString lances, a margem é de $margem.';
  }

  @override
  String margemDePartidas(int n, String margem) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Com $nString partidas, a margem é de $margem.';
  }

  @override
  String margemDeErrosGraves(int n, String margem) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return 'Com $nString erros graves, a margem é de $margem.';
  }

  @override
  String diferencaPodeSerSorte(String diferenca) {
    return 'A diferença de $diferenca pode ser sorte.';
  }

  @override
  String diferencaMenorQue(String quanto) {
    return 'A diferença é menor que $quanto e pode ser sorte.';
  }

  @override
  String diferencaMaior(String diferenca) {
    return 'A diferença de $diferenca é maior que ela.';
  }

  @override
  String get diferencaPoucoMaior => 'A diferença é um pouco maior que ela.';

  @override
  String get oQueConta => 'O QUE CONTA';

  @override
  String lancesContados(int quantidade) {
    final intl.NumberFormat quantidadeNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String quantidadeString = quantidadeNumberFormat.format(quantidade);

    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidadeString lances',
      one: '1 lance',
    );
    return '$_temp0';
  }

  @override
  String vezesContadas(int quantidade) {
    final intl.NumberFormat quantidadeNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String quantidadeString = quantidadeNumberFormat.format(quantidade);

    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: '$quantidadeString vezes',
      one: '1 vez',
    );
    return '$_temp0';
  }

  @override
  String get oQueEErro =>
      'Erro é o lance que tira 10 pontos ou mais da sua chance de ganhar.';

  @override
  String contaNaAbertura(String lances) {
    return 'Os seus 10 primeiros lances de cada partida: $lances.';
  }

  @override
  String contaNoMeioJogo(String lances) {
    return 'Do 11º lance até sobrarem 6 peças, sem contar peões e reis: $lances.';
  }

  @override
  String contaNoFinal(String lances) {
    return 'Com 6 peças ou menos, sem contar peões e reis: $lances.';
  }

  @override
  String contaNosErrosGraves(int lances) {
    final intl.NumberFormat lancesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String lancesString = lancesNumberFormat.format(lances);

    return 'Todos os seus lances: $lancesString. Erro grave é o que tira 15 pontos ou mais da sua chance de ganhar.';
  }

  @override
  String contaEmPunir(String vezes) {
    return 'O seu lance logo depois de um erro grave do adversário: $vezes. Punir é perder menos de 5 pontos nele.';
  }

  @override
  String get contaEmConverter =>
      'As partidas em que, em algum momento, a sua vantagem chegou ao valor de uma peça (+3.0), e quantas delas você venceu.';

  @override
  String get contaEmSalvar =>
      'As partidas em que, em algum momento, a vantagem do adversário chegou ao valor de uma peça (−3.0), e quantas delas você venceu ou empatou.';

  @override
  String get contaNoRelogio =>
      'Do 2º lance em diante, os que você jogou com menos de 10% do tempo inicial. Só partidas com relógio.';

  @override
  String get comoFuncionaAAnalise => 'Como funciona a análise';

  @override
  String get comoFuncionaAAnaliseTexto =>
      'O mesmo Stockfish viu partidas do Lichess de gente de cada rating. O app põe os seus números ao lado dos delas.';

  @override
  String get ajudaDaRegua => 'A régua';

  @override
  String get ajudaDaReguaTexto =>
      'Direita é melhor, esquerda é pior. A parte cinza é a margem: dentro dela, você está no normal do seu rating. Com mais partidas, a margem diminui.';

  @override
  String get ajudaDoNivel => 'Nível';

  @override
  String get ajudaDoNivelTexto =>
      'Só em abertura e erros graves: o rating de quem erra tanto quanto você.';

  @override
  String get ajudaDasPartes => 'Abertura, meio-jogo e final';

  @override
  String get ajudaDasPartesTexto =>
      'Erros nos seus 10 primeiros lances; depois deles; e com 6 peças ou menos, sem contar peões e reis.';

  @override
  String get ajudaDosErrosGraves => 'Erros graves e punir erros';

  @override
  String get ajudaDosErrosGravesTexto =>
      'Erro grave tira 15 pontos ou mais da chance de ganhar. Punir é o seu lance seguinte aproveitar o do adversário.';

  @override
  String get ajudaDeConverter => 'Converter e salvar';

  @override
  String get ajudaDeConverterTexto =>
      'Das partidas em que você teve o valor de uma peça a mais (+3.0), quantas venceu. Das em que teve a menos (−3.0), quantas venceu ou empatou.';

  @override
  String get ajudaDoRelogioTexto =>
      'Lances que você jogou com menos de 10% do tempo inicial.';

  @override
  String get ajudaDaEscala =>
      'As suas partidas são as dos dois sites. A escala é a do Lichess, porque só ele publica as partidas de todos os ratings. Só com conta do Chess.com, o app estima o seu rating no Lichess.';

  @override
  String linhaLida(String nome, String numero, String como) {
    return '$nome, $numero, $como';
  }

  @override
  String linhaLidaSemComo(String nome, String numero) {
    return '$nome, $numero';
  }

  @override
  String comoComNivel(String como, String faixa) {
    return '$como, nível de $faixa';
  }

  @override
  String get tabuleiro => 'Tabuleiro';

  @override
  String get aprender => 'Aprender';

  @override
  String get novaAbertura => 'Abertura';

  @override
  String get aprenderDeBrancas => 'Aberturas de brancas';

  @override
  String get aprenderDePretas => 'Defesas de pretas';

  @override
  String get oQueVoceQuerAprender => 'O que você quer aprender?';

  @override
  String get escolhaEAprenda =>
      'Escolha uma abertura e aprenda uma variante por vez, da mais comum para a mais rara.';

  @override
  String variantesFeitas(int feitas, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$feitas de $total variantes',
      one: '$feitas de 1 variante',
    );
    return '$_temp0';
  }

  @override
  String get porComecar => 'Por começar';

  @override
  String get contandoVariantes => '…';

  @override
  String get passarParaAprender => 'Passar para Aprender';

  @override
  String get passarParaTreinar => 'Passar para Treinar';

  @override
  String get agoraEmAprender => 'Agora está em Aprender.';

  @override
  String get agoraEmTreinar => 'Agora está em Treinar.';

  @override
  String varianteDoTreino(String nome) {
    return 'Variante: $nome';
  }

  @override
  String get primeiroLance => 'Primeiro lance';

  @override
  String nomeDoNivel(String nivel) {
    String _temp0 = intl.Intl.selectLogic(nivel, {
      'bronze': 'Bronze',
      'prata': 'Prata',
      'ouro': 'Ouro',
      'platina': 'Platina',
      'other': 'Diamante',
    });
    return '$_temp0';
  }

  @override
  String nivelAteOLance(String nivel, int lance) {
    return '$nivel · até o lance $lance';
  }

  @override
  String get legendaDaChance =>
      'em quantas partidas desta abertura ela aparece';

  @override
  String get legendaDaVolta =>
      'variante que você já sabe, agora com mais lances';

  @override
  String noLance(int numero) {
    return 'lance $numero';
  }

  @override
  String nosLances(int de, int ate) {
    return 'lances $de–$ate';
  }

  @override
  String nosLancesPorExtenso(int de, int ate) {
    return 'lances $de a $ate';
  }

  @override
  String varianteFalada(
    String nome,
    String parte,
    String lances,
    String estado,
    String noLivro,
  ) {
    String _temp0 = intl.Intl.selectLogic(estado, {
      'feita': 'feita',
      'volta': 'já sabe, agora com mais lances',
      'other': 'por fazer',
    });
    String _temp1 = intl.Intl.selectLogic(noLivro, {
      'true': ', está no livro',
      'other': '',
    });
    return '$nome, $parte, $lances, $_temp0$_temp1';
  }

  @override
  String get apareceEmTodas => 'Aparece em todas as partidas desta abertura.';

  @override
  String apareceEmCadaCem(int quantas) {
    return 'Aparece em $quantas de cada 100 partidas desta abertura.';
  }

  @override
  String apareceEmUmaDeCada(int quantas) {
    return 'Aparece em 1 de cada $quantas partidas desta abertura.';
  }

  @override
  String profundidadeDaVariante(int quantos, int lance) {
    return 'Profundidade $quantos: vai até o lance $lance.';
  }

  @override
  String jaSabeAteOLance(int lance) {
    return 'Você já sabe até o lance $lance.';
  }

  @override
  String agoraVaiAteO(int lance) {
    return 'Agora vai até o $lance.';
  }

  @override
  String agoraMaisRespostas(int quantas) {
    String _temp0 = intl.Intl.pluralLogic(
      quantas,
      locale: localeName,
      other: 'Agora, mais $quantas respostas.',
      one: 'Agora, mais 1 resposta.',
    );
    return '$_temp0';
  }

  @override
  String get comecaDoLanceUm =>
      'Começa do lance 1, de memória, e segue com os novos.';

  @override
  String faltamEAgora(int faltam, int agora) {
    return 'Faltam $faltam lances. Agora, $agora.';
  }

  @override
  String get jaTreinouAVariante => 'Você já treinou esta variante.';

  @override
  String get treinarDeNovo => 'Treinar de novo';

  @override
  String varianteEFaltam(int quantos, String nome) {
    String _temp0 = intl.Intl.pluralLogic(
      quantos,
      locale: localeName,
      other: '$nome · faltam uns $quantos',
      one: '$nome · falta 1',
      zero: '$nome',
    );
    return '$_temp0';
  }

  @override
  String partidasNaFaixa(String quantidade, String escala, String onde) {
    String _temp0 = intl.Intl.selectLogic(escala, {
      'milhao': 'de partidas',
      'other': 'partidas',
    });
    return '$quantidade $_temp0 $onde';
  }

  @override
  String get poucasPartidasParaAprender =>
      'Poucas partidas desta posição na sua faixa. Escolha outra faixa em Ajustar ou treine pelo estudo.';

  @override
  String relembrando(String nome) {
    return '$nome · relembrando';
  }

  @override
  String get mostrarOLance => 'Mostrar o lance';

  @override
  String nestaLinhaJogue(String lance) {
    return 'Nesta linha, jogue $lance.';
  }

  @override
  String get tambemNoSeuRepertorio => 'Também está no seu repertório.';

  @override
  String get lanceNovo => 'Lance novo.';

  @override
  String jogaramComParte(String cor, String lance, String parte) {
    String _temp0 = intl.Intl.selectLogic(cor, {
      'brancas': 'brancas',
      'other': 'pretas',
    });
    return 'As $_temp0 jogaram $lance ($parte).';
  }

  @override
  String get escolhaOSeu => 'Escolha o seu.';

  @override
  String get varianteCompleta => 'Variante completa';

  @override
  String get revisaoCompleta => 'Revisão completa';

  @override
  String get treinoCompleto => 'Treino completo';

  @override
  String apareceAoGanhar(String nivel) {
    return 'Aparece quando você ganhar a medalha de $nivel';
  }

  @override
  String provaDoNivel(String nivel) {
    return 'Prova da medalha de $nivel';
  }

  @override
  String get provaCurta => 'Prova';

  @override
  String get provaFeita => 'Prova feita';

  @override
  String get faltaAProva => 'Falta a prova';

  @override
  String get nivelConquistado => 'Conquistado';

  @override
  String medalhaDoNivel(String nivel, String ganha) {
    String _temp0 = intl.Intl.selectLogic(ganha, {
      'sim': 'ganha',
      'other': 'por ganhar',
    });
    return 'Medalha de $nivel, $_temp0';
  }

  @override
  String comoEAProva(int total, int minimo) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total posições misturadas, sem dica. Passa com $minimo.',
      one: '1 posição, sem dica. Passa com $minimo.',
    );
    return '$_temp0';
  }

  @override
  String faltamParaAProva(int quantas) {
    String _temp0 = intl.Intl.pluralLogic(
      quantas,
      locale: localeName,
      other: 'Faltam $quantas variantes para a prova.',
      one: 'Falta 1 variante para a prova.',
    );
    return '$_temp0';
  }

  @override
  String get jaGanhouAMedalha => 'Você já ganhou esta medalha.';

  @override
  String fazerAProva(String nivel) {
    return 'Fazer a prova da medalha de $nivel';
  }

  @override
  String get fazerDeNovo => 'Fazer de novo';

  @override
  String get medalhasNome =>
      'Peças das medalhas (jogo cburnett, de Colin M. L. Burnett)';

  @override
  String get medalhasLicenca =>
      'As medalhas foram desenhadas para o iCheckmate. As peças nelas são as do jogo cburnett, de Colin M. L. Burnett, com a licença GPL, versão 2 ou posterior (entre outras). https://www.gnu.org/licenses/gpl-3.0.html';

  @override
  String perguntaNDeM(int n, int total) {
    return '$n de $total';
  }

  @override
  String certasNaProva(int quantas) {
    String _temp0 = intl.Intl.pluralLogic(
      quantas,
      locale: localeName,
      other: '$quantas certas',
      one: '1 certa',
      zero: '$quantas certas',
    );
    return '$_temp0';
  }

  @override
  String perguntaFalada(int n, int total, String certas) {
    return 'Pergunta $n de $total, $certas';
  }

  @override
  String get valeOPrimeiroLance => 'Vale o primeiro lance que você fizer.';

  @override
  String get naoSei => 'Não sei';

  @override
  String eraOLance(String lance) {
    return 'Era $lance.';
  }

  @override
  String get provaCompleta => 'Prova completa';

  @override
  String get fecharAProva => 'Fechar a prova';

  @override
  String get sairDaProva => 'Sair da prova?';

  @override
  String get sairDaProvaTexto =>
      'Ela recomeça do zero. O que você já respondeu vale na Revisão do dia.';

  @override
  String get continuarAProva => 'Continuar a prova';

  @override
  String get sair => 'Sair';

  @override
  String notaNaProva(int certas, int total, String nome) {
    return '$certas de $total na prova · $nome';
  }

  @override
  String proximaMedalha(String nivel) {
    return 'Próxima: medalha de $nivel';
  }

  @override
  String legendaVariantes(int quantas) {
    String _temp0 = intl.Intl.pluralLogic(
      quantas,
      locale: localeName,
      other: 'variantes',
      one: 'variante',
    );
    return '$_temp0';
  }

  @override
  String legendaLancesNovos(int quantos) {
    String _temp0 = intl.Intl.pluralLogic(
      quantos,
      locale: localeName,
      other: 'lances novos',
      one: 'lance novo',
      zero: 'lances novos',
    );
    return '$_temp0';
  }

  @override
  String lanceDeNumero(int numero) {
    return 'lance $numero';
  }

  @override
  String get ateOndeVai => 'até onde vai';

  @override
  String comecarONivel(String nivel) {
    return 'Começar o nível $nivel';
  }

  @override
  String passaCom(int minimo) {
    return 'Passa com $minimo. Os lances errados voltam na Revisão do dia.';
  }

  @override
  String get medalhaContinuaSua =>
      'A medalha continua sua. Os lances errados voltam na Revisão do dia.';

  @override
  String repetirOsNLances(int quantos) {
    String _temp0 = intl.Intl.pluralLogic(
      quantos,
      locale: localeName,
      other: 'Repetir os $quantos lances',
      one: 'Repetir o lance',
    );
    return '$_temp0';
  }

  @override
  String get fazerAProvaDeNovo => 'Fazer a prova de novo';

  @override
  String get parabens => 'Parabéns!';

  @override
  String conquistouAMedalha(String nivel) {
    return 'Você conquistou a medalha de $nivel';
  }

  @override
  String get comoFuncionamAsMedalhas => 'Como funcionam as medalhas';

  @override
  String medalhasTexto(int perguntas, int porCento) {
    return 'Treine as variantes do nível e faça a prova: até $perguntas posições, sem dica. Passa com $porCento% de acerto.';
  }

  @override
  String medalhaPrimeira(int partidas, int lance) {
    return 'variantes de 1 em $partidas partidas, até o lance $lance ou mais';
  }

  @override
  String medalhaSeguinte(int partidas, int lance) {
    return '1 em $partidas, até o lance $lance ou mais';
  }

  @override
  String get medalhaParaSempre => 'A medalha é sua para sempre.';

  @override
  String get medalhaRevisao =>
      'Para não esquecer os lances, faça a Revisão do dia.';

  @override
  String get setaForte => 'Seta forte';

  @override
  String get setaForteTexto =>
      'A 1ª da lista: a teoria que dura mais; depois, a maior vantagem.';

  @override
  String get lancesMaisComuns => 'Lances mais comuns:';

  @override
  String get tituloDeAprender => 'Aprenda aberturas';

  @override
  String get tituloDeTreinar => 'Treine seus repertórios';

  @override
  String get tituloDeAnalisar => 'Analise suas partidas';

  @override
  String nomeDaEtapa(String etapa) {
    String _temp0 = intl.Intl.selectLogic(etapa, {
      'relembrar': 'Relembrar',
      'aprender': 'Aprender',
      'testar': 'Testar',
      'other': 'Corrigir',
    });
    return '$_temp0';
  }

  @override
  String etapaFalada(int numero, int total, String nome) {
    return 'Etapa $numero de $total: $nome';
  }

  @override
  String get relembre => 'Relembre.';

  @override
  String get jogueOLanceQueSabe => 'Jogue o lance que você já sabe.';

  @override
  String get deMemoria => 'De memória.';

  @override
  String get paraCorrigir => 'Para corrigir.';

  @override
  String lanceNDeM(int numero, int total) {
    return 'Lance $numero de $total';
  }

  @override
  String oNovoEO(int numero) {
    return 'o novo é o $numero';
  }

  @override
  String get indoAteAPergunta => 'Indo até a próxima pergunta.';

  @override
  String get indoAteOLance => 'Indo até o lance para corrigir.';

  @override
  String get toqueParaPular => 'Toque no tabuleiro para pular.';

  @override
  String get agoraTestar => 'Agora, testar';

  @override
  String voceGuardou(int quantos) {
    String _temp0 = intl.Intl.pluralLogic(
      quantos,
      locale: localeName,
      other: '$quantos lances novos',
      one: '1 lance novo',
    );
    return 'Você guardou $_temp0.';
  }

  @override
  String get jogueDeMemoria => 'Jogue a variante de memória, do lance 1:';

  @override
  String linhasELancesDoTeste(String linhas, String lances) {
    return '$linhas, $lances.';
  }

  @override
  String get comecarOTeste => 'Começar';

  @override
  String corrigirOsLances(int quantidade) {
    String _temp0 = intl.Intl.pluralLogic(
      quantidade,
      locale: localeName,
      other: 'Corrigir os $quantidade lances',
      one: 'Corrigir 1 lance',
    );
    return '$_temp0';
  }

  @override
  String get legendaDoLivro => 'está no livro; estas vêm primeiro';

  @override
  String nomeDadoPeloApp(String tipo, String casa) {
    String _temp0 = intl.Intl.selectLogic(tipo, {
      'linhaPrincipal': 'Linha principal',
      'estiloChigorin': 'Estilo Chigorin',
      'simetrica': 'Simétrica',
      'estiloEslava': 'Estilo Eslava',
      'englishDefense': 'English Defense',
      'estiloCatala': 'Estilo Catalã',
      'estiloLondon': 'Estilo London',
      'estiloColle': 'Estilo Colle',
      'xeque': 'Xeque em $casa',
      'roque': 'Roque',
      'roqueGrande': 'Roque grande',
      'captura': 'Captura em $casa',
      'avanco': 'Avanço em $casa',
      'cavalo': 'Cavalo em $casa',
      'bispo': 'Bispo em $casa',
      'torre': 'Torre em $casa',
      'dama': 'Dama em $casa',
      'rei': 'Rei em $casa',
      'other': 'Peão em $casa',
    });
    return '$_temp0';
  }

  @override
  String nomeComOLance(String nome, String lance) {
    return '$nome ($lance)';
  }

  @override
  String nomeEDoApp(String lance) {
    return '$lance · nome dado pelo app';
  }

  @override
  String comecaAssim(String abertura) {
    return '$abertura começa assim.';
  }

  @override
  String jogueOLance(String lance) {
    return 'Jogue $lance.';
  }

  @override
  String oLanceQueEscolhe(int numero) {
    return 'o $numero você escolhe';
  }

  @override
  String analiseComSinal(String analise, int porcento) {
    return '$analise, análise em $porcento%';
  }

  @override
  String porcento(int porcento) {
    return '$porcento%';
  }

  @override
  String get pausadaPeloCalor =>
      'Pausada: o celular está quente. Volta sozinha quando ele esfriar.';

  @override
  String get pausadaPeloCalorNoCartao => 'Pausada: o celular está quente';

  @override
  String get notificacaoPausada => 'Análise pausada';

  @override
  String get notificacaoPausadaTexto =>
      'O celular está quente. Volta sozinha quando ele esfriar.';

  @override
  String get usoDoProcessador => 'Uso do processador';

  @override
  String get stockfishAgora => 'Stockfish agora';

  @override
  String get stockfishParado => 'Parado';

  @override
  String get stockfishParadoEAberto => 'Parado, fecha em até 1 minuto';

  @override
  String stockfishTrabalhando(String uso) {
    return 'Trabalhando: $uso';
  }

  @override
  String get stockfishNaoFechou => 'Não fechou. Feche o app e abra de novo.';

  @override
  String usoDoStockfish(String uso) {
    String _temp0 = intl.Intl.selectLogic(uso, {
      'analise': 'Análise',
      'conferir': 'Conferir',
      'aprender': 'Aprender',
      'montar': 'Montar',
      'treinar': 'Treinar',
      'estudo': 'Estudo',
      'tabuleiro': 'Tabuleiro',
      'other': '$uso',
    });
    return '$_temp0';
  }

  @override
  String get stockfishHoje => 'Stockfish hoje';

  @override
  String get stockfishNaoTrabalhou => 'Não trabalhou hoje';

  @override
  String stockfishMinutosPorUso(int total, String usos) {
    return '$total min · $usos';
  }

  @override
  String usoEMinutos(String uso, int minutos) {
    return '$uso $minutos';
  }

  @override
  String get appInteiroAgora => 'App inteiro agora';

  @override
  String get medindoOProcessador => 'Medindo…';

  @override
  String get menosDeUmPorcento => 'Menos de 1% de um núcleo';

  @override
  String porcentoDeUmNucleo(int porcento) {
    return '$porcento% de um núcleo';
  }

  @override
  String get naoDeuParaMedir => 'Não deu para medir';

  @override
  String get calorDoCelular => 'Calor do celular';

  @override
  String get calorNormal => 'Normal';

  @override
  String get calorMorno => 'Morno';

  @override
  String get calorQuente => 'Quente';

  @override
  String get calorNaoInformado => 'Este Android não informa';

  @override
  String get trabalhoSemMotivo => 'Trabalho sem motivo';

  @override
  String get nenhumaVez => 'Nenhuma vez';

  @override
  String semMotivoNaAba(int porcento, String aba, String stockfish) {
    return 'O app usou $porcento% de um núcleo por 2 minutos sem ninguém pedir, com a aba $aba aberta. $stockfish';
  }

  @override
  String semMotivoForaDaTela(int porcento, String stockfish) {
    return 'O app usou $porcento% de um núcleo por 2 minutos sem ninguém pedir, com o app fora da tela. $stockfish';
  }

  @override
  String get stockfishEstavaParado => 'O Stockfish estava parado.';

  @override
  String get stockfishFoiFechado =>
      'O Stockfish estava parado, mas aberto, e foi fechado.';

  @override
  String get stockfishNaoFechouQuandoDevia =>
      'O Stockfish não fechou quando devia.';

  @override
  String tituloEValor(String titulo, String valor) {
    return '$titulo: $valor';
  }

  @override
  String get abaMedalhas => 'Medalhas';

  @override
  String get abaLivro => 'Livro';

  @override
  String get contandoATeoria => 'Contando a teoria…';

  @override
  String get teoriaNaoPassaDaqui => 'A teoria da base não passa desta posição.';

  @override
  String livroAndamento(int treinados, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total lances',
      one: '1 lance',
    );
    return '$treinados de $_temp0';
  }

  @override
  String livroVariantesCompletas(int completas, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total variantes completas',
      one: '1 variante completa',
    );
    return '$completas de $_temp0.';
  }

  @override
  String livroFicaAgora(int agora, int comTudo) {
    String _temp0 = intl.Intl.pluralLogic(
      agora,
      locale: localeName,
      other: 'uns $agora lances',
      one: '1 lance',
    );
    String _temp1 = intl.Intl.pluralLogic(
      comTudo,
      locale: localeName,
      other: 'uns $comTudo',
      one: '1',
    );
    return 'Se o adversário seguir a teoria, você fica no livro $_temp0. Com tudo, $_temp1.';
  }

  @override
  String quantosLancesDoLivro(int quantos) {
    String _temp0 = intl.Intl.pluralLogic(
      quantos,
      locale: localeName,
      other: '$quantos lances',
      one: '1 lance',
    );
    return '$_temp0';
  }

  @override
  String livroNenhumTreinado(int comTudo) {
    String _temp0 = intl.Intl.pluralLogic(
      comTudo,
      locale: localeName,
      other: 'uns $comTudo',
      one: '1',
    );
    return 'Você ainda não treinou nenhum lance do livro. Com tudo, fica nele $_temp0.';
  }

  @override
  String livroSoComTudo(int comTudo) {
    String _temp0 = intl.Intl.pluralLogic(
      comTudo,
      locale: localeName,
      other: 'uns $comTudo lances',
      one: '1 lance',
    );
    return 'Com tudo, você fica no livro $_temp0.';
  }

  @override
  String livroCompleto(int lances) {
    String _temp0 = intl.Intl.pluralLogic(
      lances,
      locale: localeName,
      other: 'uns $lances lances',
      one: '1 lance',
    );
    return 'Livro completo. Você fica nele $_temp0.';
  }

  @override
  String livroLancesQueSaem(int quantos, String primeiro) {
    String _temp0 = intl.Intl.pluralLogic(
      quantos,
      locale: localeName,
      other: '$quantos lances seus saem do livro; o primeiro é $primeiro.',
      one:
          'Um lance seu sai do livro: $primeiro. A teoria dali em diante não entra.',
    );
    return '$_temp0';
  }

  @override
  String get legendaDosMestres => 'em quantas partidas de mestres ela aparece';

  @override
  String livroDaVariante(int treinados, int total, int ultimo) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total lances',
      one: '1 lance',
    );
    return '$treinados de $_temp0 · até o lance $ultimo';
  }

  @override
  String livroVarianteCompleta(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total lances',
      one: '1 lance',
    );
    return 'Completa · $_temp0';
  }

  @override
  String livroVarianteFalada(String nome, String lances, String parte) {
    return '$nome, $lances, em $parte das partidas de mestres';
  }

  @override
  String livroFaltam(int faltam) {
    String _temp0 = intl.Intl.pluralLogic(
      faltam,
      locale: localeName,
      other: 'Faltam $faltam lances, do mais comum entre mestres ao mais raro.',
      one: 'Falta 1 lance.',
    );
    return '$_temp0';
  }

  @override
  String livroFaltamPorVez(int faltam, int porVez) {
    return 'Faltam $faltam lances, até $porVez por vez, do mais comum entre mestres ao mais raro.';
  }

  @override
  String aprenderMaisLances(int quantos) {
    String _temp0 = intl.Intl.pluralLogic(
      quantos,
      locale: localeName,
      other: '$quantos lances',
      one: '1 lance',
    );
    return 'Aprender mais $_temp0';
  }

  @override
  String livroAbreComONivel(String nivel) {
    String _temp0 = intl.Intl.selectLogic(nivel, {
      'bronze': 'o Bronze',
      'prata': 'a Prata',
      'ouro': 'o Ouro',
      'platina': 'a Platina',
      'other': 'o Diamante',
    });
    return 'O Livro abre com $_temp0';
  }

  @override
  String livroTeoriaInteira(int total, int sabe) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total lances',
      one: '1 lance',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sabe,
      locale: localeName,
      other: ', e você já sabe $sabe.',
      zero: '.',
    );
    return 'As medalhas ensinam o que os seus adversários mais jogam. O Livro tem a teoria inteira: $_temp0$_temp1';
  }

  @override
  String livroFaltaParaAbrir(int variantes) {
    String _temp0 = intl.Intl.pluralLogic(
      variantes,
      locale: localeName,
      other: 'Faltam $variantes variantes e a prova',
      one: 'Falta 1 variante e a prova',
      zero: 'Falta só a prova',
    );
    return '$_temp0';
  }

  @override
  String continuarONivel(String nivel) {
    String _temp0 = intl.Intl.selectLogic(nivel, {
      'bronze': 'o Bronze',
      'prata': 'a Prata',
      'ouro': 'o Ouro',
      'platina': 'a Platina',
      'other': 'o Diamante',
    });
    return 'Continuar $_temp0';
  }

  @override
  String get abrirMesmoAssim => 'Abrir mesmo assim';

  @override
  String get livroAbriu => 'O Livro abriu';

  @override
  String livroJaComecaCom(int sabe, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total lances',
      one: '1 lance',
    );
    return 'Você já começa com $sabe de $_temp0.';
  }

  @override
  String get livroNoSeuRitmo => 'A teoria inteira da abertura, no seu ritmo.';

  @override
  String noLivroAAprender(int quantos) {
    String _temp0 = intl.Intl.pluralLogic(
      quantos,
      locale: localeName,
      other: '$quantos lances',
      one: '1 lance',
    );
    return 'No livro: $_temp0 a aprender';
  }

  @override
  String get ajudaDoLivro =>
      'Livro: a teoria inteira da abertura, com a porcentagem das partidas de mestres. O total muda conforme os lances que você escolhe.';

  @override
  String jogaramComParteDosMestres(String cor, String lance, String parte) {
    String _temp0 = intl.Intl.selectLogic(cor, {
      'brancas': 'brancas',
      'other': 'pretas',
    });
    return 'As $_temp0 jogaram $lance ($parte dos mestres).';
  }

  @override
  String get dosMestres => 'dos mestres';

  @override
  String parteDosMestres(String parte) {
    return '$parte dos mestres';
  }

  @override
  String get oSeuLanceSo => 'o seu lance';

  @override
  String get oMelhorDoStockfishSo => 'o melhor do Stockfish';

  @override
  String get maisJogadoTextoNoLivro =>
      'O lance mais comum aqui na sua faixa de rating, e não entre mestres.';

  @override
  String quantoEJogadoTextoNoLivro(int quantas) {
    return 'De cada 100 partidas de mestres que seguem a teoria nesta posição, $quantas foram por aqui.';
  }
}
