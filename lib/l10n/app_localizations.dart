import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('pt')];

  /// Nome do app na lista de tarefas e na tela de licenças.
  ///
  /// In pt, this message translates to:
  /// **'iCheckmate'**
  String get tituloDoApp;

  /// Nome da abertura na posição inicial (Tabuleiro livre e estudo) e dica do botão ⏮ do estudo.
  ///
  /// In pt, this message translates to:
  /// **'Posição inicial'**
  String get posicaoInicial;

  /// Título da tela do tabuleiro livre e rótulo do botão dela na barra de baixo.
  ///
  /// In pt, this message translates to:
  /// **'Tabuleiro livre'**
  String get tabuleiroLivre;

  /// Botão da barra e título da tela Meus treinos (R14).
  ///
  /// In pt, this message translates to:
  /// **'Treinar'**
  String get meusTreinos;

  /// Botão da barra e título das configurações (R14).
  ///
  /// In pt, this message translates to:
  /// **'Ajustar'**
  String get configuracoes;

  /// Botão da barra de Meus treinos e botão de confirmar do diálogo Novo repertório.
  ///
  /// In pt, this message translates to:
  /// **'Criar'**
  String get criar;

  /// Dica do campo de pesquisa de Meus treinos.
  ///
  /// In pt, this message translates to:
  /// **'Pesquisar'**
  String get pesquisar;

  /// Chip do filtro de cor: todos os repertórios.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get filtroTodos;

  /// Chip do filtro, botão de cor do diálogo e linha da cor do cartão.
  ///
  /// In pt, this message translates to:
  /// **'Brancas'**
  String get brancas;

  /// Chip do filtro, botão de cor do diálogo e linha da cor do cartão.
  ///
  /// In pt, this message translates to:
  /// **'Pretas'**
  String get pretas;

  /// Título da tela vazia de Meus treinos.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum repertório ainda'**
  String get nenhumRepertorioAinda;

  /// Texto da tela vazia de Meus treinos.
  ///
  /// In pt, this message translates to:
  /// **'Comece por um repertório pronto, com planos e explicações, ou toque em “Criar” para montar o seu ou importar um arquivo PGN.'**
  String get toqueEmCriar;

  /// Meus treinos com repertórios, mas nenhum passa na pesquisa ou no filtro.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum repertório encontrado.'**
  String get nenhumRepertorioEncontrado;

  /// Título do diálogo de criar repertório.
  ///
  /// In pt, this message translates to:
  /// **'Novo repertório'**
  String get novoRepertorio;

  /// Título do diálogo de editar repertório.
  ///
  /// In pt, this message translates to:
  /// **'Editar repertório'**
  String get editarRepertorio;

  /// Rótulo do campo do nome do repertório.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get nome;

  /// Rótulo do campo da descrição do repertório.
  ///
  /// In pt, this message translates to:
  /// **'Descrição (opcional)'**
  String get descricaoOpcional;

  /// Ajuda abaixo do campo da descrição.
  ///
  /// In pt, this message translates to:
  /// **'Até 200 caracteres'**
  String get ateDuzentosCaracteres;

  /// Botão que fecha o diálogo sem gravar.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancelar;

  /// Botão de confirmar do diálogo Editar repertório.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get salvar;

  /// Dica do botão ⋮ do cartão.
  ///
  /// In pt, this message translates to:
  /// **'Mais opções'**
  String get maisOpcoes;

  /// Item do menu ⋮ do cartão.
  ///
  /// In pt, this message translates to:
  /// **'Editar nome e descrição'**
  String get editarNomeEDescricao;

  /// Item do menu ⋮ do cartão.
  ///
  /// In pt, this message translates to:
  /// **'Mover para a lixeira'**
  String get moverParaALixeira;

  /// Ação dos avisos com desfazer (lixeira, lance gravado ou apagado).
  ///
  /// In pt, this message translates to:
  /// **'DESFAZER'**
  String get desfazer;

  /// Meus treinos quando o banco não abre.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir os repertórios.'**
  String get naoFoiPossivelAbrir;

  /// Aviso quando uma gravação no banco falha.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar. Tente de novo.'**
  String get naoFoiPossivelSalvar;

  /// Título de seção em Configurações.
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get sobre;

  /// Item de Configurações que abre a política no navegador (POL-04).
  ///
  /// In pt, this message translates to:
  /// **'Política de privacidade'**
  String get politicaDePrivacidade;

  /// Subtítulo do item Política de privacidade (POL-04).
  ///
  /// In pt, this message translates to:
  /// **'O que fica no aparelho e o que sai dele'**
  String get politicaSubtitulo;

  /// Aviso quando o navegador não abre a política (POL-04).
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir a página.'**
  String get naoFoiPossivelAbrirAPagina;

  /// Item de Configurações que abre a tela de licenças.
  ///
  /// In pt, this message translates to:
  /// **'Licenças'**
  String get licencas;

  /// Subtítulo do item Licenças.
  ///
  /// In pt, this message translates to:
  /// **'Código aberto (GPL-3) e licenças de terceiros'**
  String get licencasSubtitulo;

  /// Item de Configurações com a versão do app.
  ///
  /// In pt, this message translates to:
  /// **'Versão'**
  String get versao;

  /// Texto no topo da tela de licenças.
  ///
  /// In pt, this message translates to:
  /// **'Código aberto sob a licença GPL-3. Código-fonte: github.com/anghebendaniel-arch/icheckmate'**
  String get textoDaGpl;

  /// Nome da base de aberturas na lista da tela de licenças.
  ///
  /// In pt, this message translates to:
  /// **'Base de aberturas do Lichess (lichess-org/chess-openings, commit 48a8c0e)'**
  String get baseDeAberturasNome;

  /// Licença da base de aberturas na tela de licenças.
  ///
  /// In pt, this message translates to:
  /// **'CC0 1.0 Universal: dedicada ao domínio público. https://creativecommons.org/publicdomain/zero/1.0/'**
  String get baseDeAberturasLicenca;

  /// Nome do ícone das notificações na lista da tela de licenças (C02b3).
  ///
  /// In pt, this message translates to:
  /// **'Ícone das notificações (insights, Material Icons, do Google)'**
  String get iconeDaNotificacaoNome;

  /// Licença do ícone das notificações na tela de licenças (C02b3).
  ///
  /// In pt, this message translates to:
  /// **'Licença Apache, versão 2.0. https://www.apache.org/licenses/LICENSE-2.0'**
  String get iconeDaNotificacaoLicenca;

  /// Aviso depois de mover um repertório para a lixeira.
  ///
  /// In pt, this message translates to:
  /// **'“{nome}” foi para a lixeira'**
  String foiParaALixeira(String nome);

  /// Versão do app instalado, em Configurações e na tela de licenças.
  ///
  /// In pt, this message translates to:
  /// **'{versao} (build {build})'**
  String versaoEBuild(String versao, String build);

  /// Linha da cor no cartão: cor e contagem de posições.
  ///
  /// In pt, this message translates to:
  /// **'{cor} · {posicoes}'**
  String linhaDaCor(String cor, String posicoes);

  /// Quantas posições o repertório tem, na linha da cor do cartão (sem lances: nenhum lance ainda).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{nenhum lance ainda} =1{1 posição} other{{quantidade} posições}}'**
  String contagemDePosicoes(int quantidade);

  /// Botão da barra do estudo e título da folha que ele abre (T01b).
  ///
  /// In pt, this message translates to:
  /// **'Treinar'**
  String get treinar;

  /// 1º item do ⋮ do estudo e dica do ícone de comentário, num lance sem comentário ("Comentar 3… Bc5").
  ///
  /// In pt, this message translates to:
  /// **'Comentar {lance}'**
  String comentarLance(String lance);

  /// 1º item do ⋮ do estudo, num lance que já tem comentário.
  ///
  /// In pt, this message translates to:
  /// **'Editar comentário de {lance}'**
  String editarComentarioDoLance(String lance);

  /// 1º item do ⋮ do estudo, apagado: na posição inicial ou se a árvore não abriu.
  ///
  /// In pt, this message translates to:
  /// **'Comentar o lance'**
  String get comentarOLance;

  /// Título da janela do comentário ("Comentário de 3… Bc5").
  ///
  /// In pt, this message translates to:
  /// **'Comentário de {lance}'**
  String comentarioDoLance(String lance);

  /// Rótulo do campo da janela do comentário.
  ///
  /// In pt, this message translates to:
  /// **'Comentário'**
  String get comentario;

  /// Opção do ⋮ do estudo: a posição atual vira a capa do cartão.
  ///
  /// In pt, this message translates to:
  /// **'Usar esta posição como capa'**
  String get usarEstaPosicaoComoCapa;

  /// Opção do ⋮ do cartão e do ⋮ do estudo, e título da janela (P04).
  ///
  /// In pt, this message translates to:
  /// **'Exportar PGN'**
  String get exportarPgn;

  /// Aviso depois de escolher a capa no estudo.
  ///
  /// In pt, this message translates to:
  /// **'Esta posição virou a capa do cartão.'**
  String get posicaoVirouACapa;

  /// Outro caminho do repertório até a posição atual (toque troca a linha).
  ///
  /// In pt, this message translates to:
  /// **'Também se chega aqui por {caminho}'**
  String tambemSeChegaAquiPor(String caminho);

  /// Título da lista de lances guardados da posição, no estudo.
  ///
  /// In pt, this message translates to:
  /// **'LANCES GUARDADOS'**
  String get lancesGuardados;

  /// Quantas posições o repertório tem depois de um lance guardado.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{sem continuação} =1{1 posição depois} other{{quantidade} posições depois}}'**
  String posicoesDepois(int quantidade);

  /// Lista de lances guardados vazia no estudo.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lance guardado daqui. Jogue no tabuleiro para gravar.'**
  String get nenhumLanceGuardadoDaqui;

  /// Aviso depois de gravar um lance novo (com DESFAZER).
  ///
  /// In pt, this message translates to:
  /// **'{lance} entrou no repertório'**
  String entrouNoRepertorio(String lance);

  /// Aviso quando o lance jogado levaria a uma posição de onde se volta à atual.
  ///
  /// In pt, this message translates to:
  /// **'Esse lance repete uma posição anterior e não entra no repertório.'**
  String get lanceRepetePosicao;

  /// Confirmação do 🗑 quando nenhuma posição sai.
  ///
  /// In pt, this message translates to:
  /// **'Apagar só o lance {lance}? A posição continua por outro caminho.'**
  String apagarSoOLance(String lance);

  /// Confirmação do 🗑: depois = posições que saem depois do destino do lance.
  ///
  /// In pt, this message translates to:
  /// **'{depois, plural, =0{Apagar {lance}?} =1{Apagar {lance} e a posição depois dele?} other{Apagar {lance} e as {depois} posições depois dele?}}'**
  String apagarLanceEDepois(String lance, int depois);

  /// Botão que confirma apagar um lance e dica do 🗑.
  ///
  /// In pt, this message translates to:
  /// **'Apagar'**
  String get apagar;

  /// Aviso depois de apagar um lance (com DESFAZER).
  ///
  /// In pt, this message translates to:
  /// **'{lance} saiu do repertório'**
  String saiuDoRepertorio(String lance);

  /// Última linha de LANCES GUARDADOS, na vez do adversário (R08a).
  ///
  /// In pt, this message translates to:
  /// **'Anotar plano'**
  String get anotarPlano;

  /// O plano em LANCES GUARDADOS, no lugar do lance.
  ///
  /// In pt, this message translates to:
  /// **'Plano'**
  String get plano;

  /// Quantos passos o plano tem, na lista.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{nenhum passo} =1{1 passo} other{{quantidade} passos}}'**
  String contagemDePassos(int quantidade);

  /// Rótulo de acessibilidade da bandeira da espera nas fichas.
  ///
  /// In pt, this message translates to:
  /// **'As {cor, select, brancas{brancas} other{pretas}} esperam'**
  String esperam(String cor);

  /// Título da faixa do modo plano.
  ///
  /// In pt, this message translates to:
  /// **'Plano: jogue só os seus lances'**
  String get planoJogueSoOsSeus;

  /// 2ª linha da faixa do modo plano.
  ///
  /// In pt, this message translates to:
  /// **'As {cor, select, brancas{brancas} other{pretas}} esperam. {quantidade, plural, =0{Nenhum passo ainda.} =1{1 passo.} other{{quantidade} passos.}}'**
  String esperamEPassos(String cor, int quantidade);

  /// 2ª linha da faixa do modo plano depois de um passo que dá xeque ou acaba a partida.
  ///
  /// In pt, this message translates to:
  /// **'O plano termina aqui: as {cor, select, brancas{brancas} other{pretas}} não podem esperar.'**
  String planoTerminaAqui(String cor);

  /// Botão do modo plano: tira o último passo.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get desfazerPasso;

  /// Botão do modo plano: sai dele.
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get concluirPlano;

  /// Confirmação do 🗑 do plano.
  ///
  /// In pt, this message translates to:
  /// **'Apagar este plano e tudo o que vem depois dele?'**
  String get apagarOPlano;

  /// Aviso depois de apagar o plano (com DESFAZER).
  ///
  /// In pt, this message translates to:
  /// **'O plano saiu do repertório'**
  String get planoSaiuDoRepertorio;

  /// Mensagem do treino depois de uma espera, em negrito.
  ///
  /// In pt, this message translates to:
  /// **'Plano, passo {passo} de {total}.'**
  String planoPasso(int passo, int total);

  /// Mensagem do treino depois de uma espera.
  ///
  /// In pt, this message translates to:
  /// **'As {cor, select, brancas{brancas} other{pretas}} esperam.'**
  String esperamNoTreino(String cor);

  /// Aviso quando o DESFAZER não vale mais.
  ///
  /// In pt, this message translates to:
  /// **'Não deu para desfazer: o repertório mudou depois.'**
  String get naoDeuParaDesfazer;

  /// Painel do estudo quando a árvore não abre.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o repertório.'**
  String get naoFoiPossivelAbrirORepertorio;

  /// Dica do botão ⇅ do estudo.
  ///
  /// In pt, this message translates to:
  /// **'Virar o tabuleiro'**
  String get virarOTabuleiro;

  /// Dica do botão ◀ do estudo.
  ///
  /// In pt, this message translates to:
  /// **'Lance anterior'**
  String get lanceAnterior;

  /// Dica do botão ▶ do estudo.
  ///
  /// In pt, this message translates to:
  /// **'Próximo lance'**
  String get proximoLance;

  /// Dica do botão « do estudo (R07).
  ///
  /// In pt, this message translates to:
  /// **'Bifurcação anterior'**
  String get bifurcacaoAnterior;

  /// Dica do botão » do estudo (R07).
  ///
  /// In pt, this message translates to:
  /// **'Próxima bifurcação'**
  String get proximaBifurcacao;

  /// Dica do botão ⏭ do estudo.
  ///
  /// In pt, this message translates to:
  /// **'Até o fim da linha'**
  String get ateOFimDaLinha;

  /// Título de seção em Configurações (TEC-03).
  ///
  /// In pt, this message translates to:
  /// **'Ajuda'**
  String get ajuda;

  /// Item de Configurações e título da tela de Diagnóstico (TEC-03).
  ///
  /// In pt, this message translates to:
  /// **'Diagnóstico'**
  String get diagnostico;

  /// Subtítulo do Diagnóstico em Configurações: áreas com erro.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{Nenhum erro registrado} =1{1 erro registrado} other{{quantidade} erros registrados}}'**
  String errosRegistrados(int quantidade);

  /// Área do Diagnóstico sem erro, na tela e no texto copiado.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum erro registrado'**
  String get nenhumErroRegistrado;

  /// Título de seção do Diagnóstico.
  ///
  /// In pt, this message translates to:
  /// **'Último erro de cada área'**
  String get ultimoErroDeCadaArea;

  /// Área do Diagnóstico.
  ///
  /// In pt, this message translates to:
  /// **'Repertórios'**
  String get areaRepertorios;

  /// Área do Diagnóstico: a cópia do banco antes de migrar.
  ///
  /// In pt, this message translates to:
  /// **'Cópia antes de atualizar'**
  String get areaCopia;

  /// Área do Diagnóstico: a base de aberturas.
  ///
  /// In pt, this message translates to:
  /// **'Aberturas'**
  String get areaAberturas;

  /// Área do Diagnóstico.
  ///
  /// In pt, this message translates to:
  /// **'Outros'**
  String get areaOutros;

  /// Quando o erro aconteceu, no Diagnóstico: 22/12/2026 às 14:05.
  ///
  /// In pt, this message translates to:
  /// **'{data} às {hora}'**
  String dataEHora(String data, String hora);

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao abrir os repertórios'**
  String get acaoAbrirRepertorios;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao abrir os resumos das árvores'**
  String get acaoAbrirResumos;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao gravar um repertório'**
  String get acaoGravarRepertorio;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao abrir o repertório'**
  String get acaoAbrirRepertorio;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao gravar um lance'**
  String get acaoGravarLance;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao desfazer um lance'**
  String get acaoDesfazerLance;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao apagar um lance'**
  String get acaoApagarLance;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao desfazer um apagar'**
  String get acaoDesfazerApagar;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao gravar um comentário'**
  String get acaoGravarComentario;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao escolher a capa'**
  String get acaoEscolherCapa;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao copiar o banco antes de atualizar'**
  String get acaoCopiarBanco;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao carregar a base de aberturas'**
  String get acaoCarregarAberturas;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao ler a versão do app'**
  String get acaoLerVersao;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao abrir a política de privacidade'**
  String get acaoAbrirPolitica;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Durante o uso do app'**
  String get acaoUsoDoApp;

  /// Título de seção do Diagnóstico.
  ///
  /// In pt, this message translates to:
  /// **'Este app'**
  String get esteApp;

  /// Item do Diagnóstico.
  ///
  /// In pt, this message translates to:
  /// **'Banco de dados'**
  String get bancoDeDados;

  /// Versão do esquema do banco, no Diagnóstico.
  ///
  /// In pt, this message translates to:
  /// **'Versão {versao}'**
  String versaoDoBanco(int versao);

  /// Botão do Diagnóstico.
  ///
  /// In pt, this message translates to:
  /// **'Copiar tudo'**
  String get copiarTudo;

  /// Botão do Diagnóstico, que apaga os registros de erro, e de "Montar posição" (E03), que tira todas as peças.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get limpar;

  /// Aviso depois de "Copiar tudo".
  ///
  /// In pt, this message translates to:
  /// **'Copiado.'**
  String get copiado;

  /// 1ª linha do texto copiado do Diagnóstico.
  ///
  /// In pt, this message translates to:
  /// **'iCheckmate · Diagnóstico'**
  String get textoCopiadoTitulo;

  /// Linha do texto copiado do Diagnóstico.
  ///
  /// In pt, this message translates to:
  /// **'Versão do app: {versao}'**
  String textoCopiadoVersaoDoApp(String versao);

  /// Texto copiado do Diagnóstico quando a versão do app não foi lida.
  ///
  /// In pt, this message translates to:
  /// **'não lida'**
  String get versaoNaoLida;

  /// Linha do texto copiado do Diagnóstico.
  ///
  /// In pt, this message translates to:
  /// **'Banco de dados: versão {versao}'**
  String textoCopiadoVersaoDoBanco(int versao);

  /// Meus treinos quando o banco é de uma versão mais nova do app (TEC-03).
  ///
  /// In pt, this message translates to:
  /// **'Atualize o iCheckmate'**
  String get atualizeOICheckmate;

  /// Meus treinos quando o banco é de uma versão mais nova do app (TEC-03).
  ///
  /// In pt, this message translates to:
  /// **'Seus repertórios foram salvos por uma versão mais nova do app. Eles continuam guardados: instale a versão mais nova para abrir.'**
  String get bancoMaisNovo;

  /// Item do menu do botão Criar.
  ///
  /// In pt, this message translates to:
  /// **'Importar arquivo PGN'**
  String get menuImportarPgn;

  /// 2ª linha do item "Importar arquivo PGN".
  ///
  /// In pt, this message translates to:
  /// **'Do Chess Prep ou de outro app'**
  String get menuImportarPgnAjuda;

  /// Título da tela de importar.
  ///
  /// In pt, this message translates to:
  /// **'Importar repertório'**
  String get importarRepertorio;

  /// Botão da tela de importar.
  ///
  /// In pt, this message translates to:
  /// **'Importar'**
  String get importar;

  /// Botão da tela de importar enquanto grava.
  ///
  /// In pt, this message translates to:
  /// **'Importando…'**
  String get importando;

  /// Aviso quando a leitura do arquivo passa de 1 s.
  ///
  /// In pt, this message translates to:
  /// **'Lendo o arquivo…'**
  String get lendoOArquivo;

  /// Rótulo dos botões Brancas e Pretas na tela de importar.
  ///
  /// In pt, this message translates to:
  /// **'Cor do repertório'**
  String get corDoRepertorio;

  /// Cartão da tela de importar (R08b).
  ///
  /// In pt, this message translates to:
  /// **'Trocar esperas por planos'**
  String get trocarEsperasPorPlanos;

  /// 2ª linha do cartão "Trocar esperas por planos". lances: os lances do rei que saem, 2 ou mais; cor: a do adversário.
  ///
  /// In pt, this message translates to:
  /// **'{lances} idas e voltas do rei {cor, select, brancas{branco} other{preto}} viram {planos, plural, =1{1 plano} other{{planos} planos}}.'**
  String idasEVoltasViramPlanos(int lances, String cor, int planos);

  /// Resumo do arquivo na tela de importar.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{Nenhum comentário} =1{1 comentário} other{{quantidade} comentários}}'**
  String contagemDeComentarios(int quantidade);

  /// Resumo do arquivo na tela de importar (some quando é 0).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{1 transposição juntada} other{{quantidade} transposições juntadas}}'**
  String transposicoesJuntadas(int quantidade);

  /// Cabeçalho dos avisos na tela de importar.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{1 aviso} other{{quantidade} avisos}}'**
  String contagemDeAvisos(int quantidade);

  /// Aviso da importação.
  ///
  /// In pt, this message translates to:
  /// **'Jogo {jogo}: começa em outra posição e ficou de fora.'**
  String avisoPosicaoInicial(int jogo);

  /// Aviso da importação.
  ///
  /// In pt, this message translates to:
  /// **'Jogo {jogo}, {lance}: voltaria a uma posição anterior e não entrou.'**
  String avisoRepete(int jogo, String lance);

  /// Aviso da importação.
  ///
  /// In pt, this message translates to:
  /// **'Jogo {jogo}, {lance}: o mesmo lance tem outro comentário; ficou o 1º.'**
  String avisoComentarioDiferente(int jogo, String lance);

  /// Aviso da importação.
  ///
  /// In pt, this message translates to:
  /// **'Jogo {jogo}, {lance}: comentário fora de um lance; ficou de fora.'**
  String avisoComentarioIgnorado(int jogo, String lance);

  /// Aviso da importação, sem lance.
  ///
  /// In pt, this message translates to:
  /// **'Jogo {jogo}: comentário fora de um lance; ficou de fora.'**
  String avisoComentarioIgnoradoNoJogo(int jogo);

  /// Embaixo dos botões de cor, na tela de importar (P02).
  ///
  /// In pt, this message translates to:
  /// **'Sugestão: {cor, select, brancas{brancas} other{pretas}}. No arquivo, as brancas têm mais de um lance em {dasBrancas, plural, =0{0 posições} =1{1 posição} other{{dasBrancas} posições}}, e as pretas em {dasPretas}. O lado do repertório costuma ramificar menos.'**
  String sugestaoDeCor(String cor, int dasBrancas, int dasPretas);

  /// Embaixo dos botões de cor, quando não há sugestão (P02).
  ///
  /// In pt, this message translates to:
  /// **'Escolha a cor: no arquivo, brancas e pretas têm mais de um lance no mesmo número de posições ({quantidade}).'**
  String semSugestaoDeCor(int quantidade);

  /// Título do erro da importação.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível importar'**
  String get naoFoiPossivelImportar;

  /// 2ª linha do erro da importação.
  ///
  /// In pt, this message translates to:
  /// **'Nada foi importado.'**
  String get nadaFoiImportado;

  /// Botão que fecha o erro da importação.
  ///
  /// In pt, this message translates to:
  /// **'OK'**
  String get ok;

  /// Erro da importação.
  ///
  /// In pt, this message translates to:
  /// **'Jogo {jogo}, lance {lance}: lance ilegal ou que não se entende.'**
  String erroLanceIlegal(int jogo, String lance);

  /// Erro da importação.
  ///
  /// In pt, this message translates to:
  /// **'O arquivo não tem nenhum lance que comece na posição inicial.'**
  String get erroSemLances;

  /// Erro da importação.
  ///
  /// In pt, this message translates to:
  /// **'O arquivo passa de 2 MB. O iCheckmate importa repertórios, não bases de partidas.'**
  String get erroArquivoGrande;

  /// Erro da importação.
  ///
  /// In pt, this message translates to:
  /// **'O arquivo passa de 10.000 lances. O iCheckmate importa repertórios, não bases de partidas.'**
  String get erroMuitosLances;

  /// Erro da importação: o sistema não entregou o arquivo.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o arquivo.'**
  String get erroAoAbrirArquivo;

  /// Pergunta do voltar do Android na janela do comentário (P03c).
  ///
  /// In pt, this message translates to:
  /// **'Descartar o comentário?'**
  String get descartarOComentario;

  /// Texto da pergunta "Descartar o comentário?".
  ///
  /// In pt, this message translates to:
  /// **'O que você escreveu não será salvo.'**
  String get naoSeraSalvo;

  /// Botão da pergunta "Descartar o comentário?".
  ///
  /// In pt, this message translates to:
  /// **'Continuar editando'**
  String get continuarEditando;

  /// Botão da pergunta "Descartar o comentário?".
  ///
  /// In pt, this message translates to:
  /// **'Descartar'**
  String get descartar;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Abrir arquivo'**
  String get acaoAbrirArquivo;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Importar repertório'**
  String get acaoImportarRepertorio;

  /// Texto da janela Exportar PGN; posicoes é o contagemDePosicoes.
  ///
  /// In pt, this message translates to:
  /// **'{nome} · {posicoes}. O arquivo sai no formato do Chess Prep, que outros apps de xadrez também leem.'**
  String explicacaoDoExportar(String nome, String posicoes);

  /// Chave da janela Exportar PGN.
  ///
  /// In pt, this message translates to:
  /// **'Incluir comentários'**
  String get incluirComentarios;

  /// Botão da janela Exportar PGN.
  ///
  /// In pt, this message translates to:
  /// **'Exportar'**
  String get exportar;

  /// Aviso depois de exportar.
  ///
  /// In pt, this message translates to:
  /// **'PGN salvo.'**
  String get pgnSalvo;

  /// Aviso depois de exportar um repertório com planos que não cabem no PGN (R08b).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{PGN salvo.} =1{PGN salvo. 1 plano ficou de fora.} other{PGN salvo. {quantidade} planos ficaram de fora.}}'**
  String pgnSalvoSemPlanos(int quantidade);

  /// Aviso quando gerar ou gravar o PGN falha.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível exportar. Tente de novo.'**
  String get naoFoiPossivelExportar;

  /// Aviso ao exportar pelo cartão um repertório vazio.
  ///
  /// In pt, this message translates to:
  /// **'Este repertório ainda não tem lances.'**
  String get repertorioSemLances;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Exportar PGN'**
  String get acaoExportarPgn;

  /// Botão do Tabuleiro livre que abre a janela de colar um FEN ou um PGN.
  ///
  /// In pt, this message translates to:
  /// **'Colar'**
  String get colar;

  /// Título da janela do botão Colar.
  ///
  /// In pt, this message translates to:
  /// **'Colar FEN ou PGN'**
  String get colarFenOuPgn;

  /// Janela "Colar FEN ou PGN" do Tabuleiro livre.
  ///
  /// In pt, this message translates to:
  /// **'Abre a posição ou a linha no Tabuleiro livre. Nada é gravado.'**
  String get colarExplicacao;

  /// Ajuda do campo que já vem preenchido.
  ///
  /// In pt, this message translates to:
  /// **'Veio da área de transferência'**
  String get veioDaAreaDeTransferencia;

  /// Ajuda ou erro do campo: mais de 20.000 caracteres.
  ///
  /// In pt, this message translates to:
  /// **'O texto copiado é grande demais. Use “Importar arquivo PGN” em Treinar.'**
  String get textoCopiadoGrandeDemais;

  /// Botão da janela de colar.
  ///
  /// In pt, this message translates to:
  /// **'Abrir'**
  String get abrir;

  /// Erro da janela "Colar FEN ou PGN".
  ///
  /// In pt, this message translates to:
  /// **'Lance {lance}: lance ilegal ou que não se entende.'**
  String colarLanceIlegal(String lance);

  /// Erro da janela "Colar FEN ou PGN".
  ///
  /// In pt, this message translates to:
  /// **'FEN inválido: confira as peças e quem joga.'**
  String get colarFenInvalido;

  /// Erro da janela "Colar FEN ou PGN".
  ///
  /// In pt, this message translates to:
  /// **'Não deu para ler. Cole um FEN ou um PGN.'**
  String get colarNaoEntendido;

  /// Aviso depois de abrir um PGN com variantes.
  ///
  /// In pt, this message translates to:
  /// **'Linha aberta. As variantes ficaram de fora.'**
  String get linhaSemVariantes;

  /// Aviso depois de abrir um PGN com mais de um jogo.
  ///
  /// In pt, this message translates to:
  /// **'Linha aberta. Só o 1º jogo entrou.'**
  String get linhaSoOPrimeiroJogo;

  /// No lugar do nome da abertura, numa linha que começa fora da posição inicial e sem nome na base.
  ///
  /// In pt, this message translates to:
  /// **'Posição colada'**
  String get posicaoColada;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao ler a área de transferência'**
  String get acaoLerAreaDeTransferencia;

  /// Folha "Treinar": 1ª opção.
  ///
  /// In pt, this message translates to:
  /// **'Repertório inteiro'**
  String get repertorioInteiro;

  /// Folha "Treinar": 2ª opção, a partir da posição do estudo.
  ///
  /// In pt, this message translates to:
  /// **'Daqui para a frente'**
  String get daquiParaAFrente;

  /// Linhas de um treino.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} linhas} =1{1 linha} other{{quantidade} linhas}}'**
  String contagemDeLinhas(int quantidade);

  /// Lances da pessoa num treino, na opção "Daqui para a frente".
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} lances} =1{1 lance} other{{quantidade} lances}}'**
  String contagemDeLances(int quantidade);

  /// Lances da pessoa num treino.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} lances seus} =1{1 lance seu} other{{quantidade} lances seus}}'**
  String contagemDeLancesSeus(int quantidade);

  /// "12 linhas · 64 lances seus": na folha "Treinar" e no fim do treino.
  ///
  /// In pt, this message translates to:
  /// **'{linhas} · {lances}'**
  String linhasELances(String linhas, String lances);

  /// "De 4… Nf6 · 5 linhas · 21 lances", na folha "Treinar".
  ///
  /// In pt, this message translates to:
  /// **'De {lance} · {resto}'**
  String deOnde(String lance, String resto);

  /// "Daqui para a frente" apagada na posição inicial.
  ///
  /// In pt, this message translates to:
  /// **'Ande até uma posição no estudo para treinar a partir dela.'**
  String get andeAteUmaPosicao;

  /// Opção da folha "Treinar" sem nada a pedir.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lance seu para treinar.'**
  String get nenhumLanceSeuParaTreinar;

  /// "Treinos anteriores": o tipo dos treinos de antes da T07 só com os lances cuja última resposta não foi certa.
  ///
  /// In pt, this message translates to:
  /// **'A rever'**
  String get treinarARever;

  /// Folha "Treinar" e "Treinos anteriores": os lances nunca respondidos (T08).
  ///
  /// In pt, this message translates to:
  /// **'Novos'**
  String get treinarNovos;

  /// Embaixo de "Novos", na folha "Treinar".
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} lances que você ainda não treinou} =1{1 lance que você ainda não treinou} other{{quantidade} lances que você ainda não treinou}}'**
  String lancesAindaNaoTreinados(int quantidade);

  /// "Novos" apagada, na folha "Treinar".
  ///
  /// In pt, this message translates to:
  /// **'Você já treinou todos os seus lances.'**
  String get voceJaTreinouTodos;

  /// Antes das fichas 20, 50 e Tudo, na folha "Treinar" (T16).
  ///
  /// In pt, this message translates to:
  /// **'Tamanho'**
  String get tamanhoDoTreino;

  /// Ficha do tamanho do treino: sem limite (T16).
  ///
  /// In pt, this message translates to:
  /// **'Tudo'**
  String get tamanhoTudo;

  /// Antes das fichas "Da bifurcação" e "Do começo", na folha "Treinar" (T20).
  ///
  /// In pt, this message translates to:
  /// **'Próxima linha'**
  String get deOndeSaiAProxima;

  /// Ficha da folha "Treinar": a próxima linha sai da bifurcação que falta (T20).
  ///
  /// In pt, this message translates to:
  /// **'Da bifurcação'**
  String get daBifurcacao;

  /// Ficha da folha "Treinar": o app repete a linha desde o começo do treino (T20).
  ///
  /// In pt, this message translates to:
  /// **'Do começo'**
  String get doComeco;

  /// Dica do ✕ da barra do treino e do fim do treino.
  ///
  /// In pt, this message translates to:
  /// **'Sair do treino'**
  String get fecharOTreino;

  /// Dica do botão da barra do treino que repete os lances da linha.
  ///
  /// In pt, this message translates to:
  /// **'Rever a linha'**
  String get reverALinha;

  /// Progresso do treino (T12).
  ///
  /// In pt, this message translates to:
  /// **'Linha {atual} de {total}'**
  String linhaNDeM(int atual, int total);

  /// Progresso do treino, à direita (T12).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{faltam 0 lances} =1{falta 1 lance} other{faltam {quantidade} lances}}'**
  String faltamLances(int quantidade);

  /// Embaixo de "Continuar", no fim do treino interrompido.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{Faltam 0 lances} =1{Falta 1 lance} other{Faltam {quantidade} lances}}'**
  String faltamLancesParaContinuar(int quantidade);

  /// Embaixo de "Continuar", no fim do treino do repertório inteiro que acabou pelo tamanho (T16).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{Faltam 0 lances do repertório} =1{Falta 1 lance do repertório} other{Faltam {quantidade} lances do repertório}}'**
  String faltamLancesDoRepertorio(int quantidade);

  /// Opção do fim do treino (T19).
  ///
  /// In pt, this message translates to:
  /// **'Treinar o ramo mais fraco'**
  String get treinarORamoMaisFraco;

  /// Embaixo de "Treinar o ramo mais fraco": "Advance Variation · 4 para rever". São sempre 2 ou mais.
  ///
  /// In pt, this message translates to:
  /// **'{ramo} · {quantidade} para rever'**
  String ramoParaRever(String ramo, int quantidade);

  /// O tipo do treino em "Treinos anteriores" (T19).
  ///
  /// In pt, this message translates to:
  /// **'Ramo: {ramo}'**
  String ramoDoTreino(String ramo);

  /// Botão do treino: marca a peça (T04).
  ///
  /// In pt, this message translates to:
  /// **'Dica'**
  String get dica;

  /// O botão "Dica" depois do 1º toque: mostra a seta (T04).
  ///
  /// In pt, this message translates to:
  /// **'Ver resposta'**
  String get verResposta;

  /// Dica do botão 1x, 2x, 3x do treino (T03).
  ///
  /// In pt, this message translates to:
  /// **'Velocidade'**
  String get velocidadeDoTreino;

  /// Mensagem do treino na vez da pessoa.
  ///
  /// In pt, this message translates to:
  /// **'As {cor, select, brancas{brancas} other{pretas}} jogaram {lance}.'**
  String jogaramOLance(String cor, String lance);

  /// Mensagem do treino na vez da pessoa, em negrito.
  ///
  /// In pt, this message translates to:
  /// **'Qual é o seu lance?'**
  String get qualEOSeuLance;

  /// Mensagem do treino: lance errado.
  ///
  /// In pt, this message translates to:
  /// **'{lance} não está neste repertório.'**
  String naoEstaNesteRepertorio(String lance);

  /// Mensagem do treino, depois do lance errado.
  ///
  /// In pt, this message translates to:
  /// **'Tente de novo.'**
  String get tenteDeNovo;

  /// Mensagem do treino: lance guardado que não é o pedido.
  ///
  /// In pt, this message translates to:
  /// **'{lance} também está no repertório. Agora jogue o outro lance.'**
  String tambemEstaNoRepertorio(String lance);

  /// Mensagem do treino, em negrito.
  ///
  /// In pt, this message translates to:
  /// **'Dica:'**
  String get dicaRotulo;

  /// Depois de "Dica:".
  ///
  /// In pt, this message translates to:
  /// **'mexa a peça marcada.'**
  String get dicaTexto;

  /// Começo da mensagem do treino depois de abrir o motor na pergunta, em negrito (E01b). Depois dela vêm "contaComoComDica" e "Qual é o seu lance?".
  ///
  /// In pt, this message translates to:
  /// **'Com o motor aberto,'**
  String get comOMotorAberto;

  /// Depois de "Com o motor aberto,".
  ///
  /// In pt, this message translates to:
  /// **'este lance conta como “com dica”.'**
  String get contaComoComDica;

  /// Mensagem do treino, em negrito.
  ///
  /// In pt, this message translates to:
  /// **'Resposta:'**
  String get respostaRotulo;

  /// Depois de "Resposta:".
  ///
  /// In pt, this message translates to:
  /// **'{lance}. Jogue esse lance.'**
  String respostaTexto(String lance);

  /// Mensagem do treino no fim da linha, em negrito.
  ///
  /// In pt, this message translates to:
  /// **'Linha completa.'**
  String get linhaCompleta;

  /// De onde sai a próxima linha do treino.
  ///
  /// In pt, this message translates to:
  /// **'A próxima sai de {lance}.'**
  String aProximaSaiDe(String lance);

  /// De onde sai a próxima linha do treino.
  ///
  /// In pt, this message translates to:
  /// **'A próxima sai da posição inicial.'**
  String get aProximaSaiDaInicial;

  /// De onde sai a próxima linha do treino, com "Do começo" (T20).
  ///
  /// In pt, this message translates to:
  /// **'A próxima sai do começo.'**
  String get aProximaSaiDoComeco;

  /// Botão do fim da linha do treino (T20).
  ///
  /// In pt, this message translates to:
  /// **'Mudar para o começo'**
  String get mudarParaOComeco;

  /// Botão do fim da linha do treino (T20).
  ///
  /// In pt, this message translates to:
  /// **'Mudar para a bifurcação'**
  String get mudarParaABifurcacao;

  /// Mensagem do treino enquanto o app joga sozinho até a bifurcação (T20).
  ///
  /// In pt, this message translates to:
  /// **'Repetindo até {lance}.'**
  String repetindoAte(String lance);

  /// Botão do treino depois do comentário (T14).
  ///
  /// In pt, this message translates to:
  /// **'Seguir'**
  String get seguir;

  /// Botão do treino no fim da linha.
  ///
  /// In pt, this message translates to:
  /// **'Próxima linha'**
  String get proximaLinha;

  /// Título do fim do treino: 100%.
  ///
  /// In pt, this message translates to:
  /// **'Perfeito!'**
  String get fimPerfeito;

  /// Título do fim do treino: 80% ou mais.
  ///
  /// In pt, this message translates to:
  /// **'Muito bom!'**
  String get fimMuitoBom;

  /// Título do fim do treino: 50% ou mais.
  ///
  /// In pt, this message translates to:
  /// **'Bom treino!'**
  String get fimBomTreino;

  /// Título do fim do treino: menos de 50%.
  ///
  /// In pt, this message translates to:
  /// **'Continue treinando'**
  String get fimContinueTreinando;

  /// Título do fim do treino interrompido.
  ///
  /// In pt, this message translates to:
  /// **'Treino em pausa'**
  String get fimEmPausa;

  /// No meio do anel do fim do treino.
  ///
  /// In pt, this message translates to:
  /// **'{valor}%'**
  String porcentagem(int valor);

  /// Fim do treino interrompido.
  ///
  /// In pt, this message translates to:
  /// **'Parou em {respondidos} de {total} lances seus'**
  String parouEm(int respondidos, int total);

  /// Embaixo do número, no fim do treino.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{certos} =1{certo} other{certos}}'**
  String legendaCertos(int quantidade);

  /// Embaixo do número, no fim do treino.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{errados} =1{errado} other{errados}}'**
  String legendaErrados(int quantidade);

  /// Resultado de um lance: no fim do treino e na lista.
  ///
  /// In pt, this message translates to:
  /// **'com dica'**
  String get comDica;

  /// Resultado de um lance: no fim do treino e na lista.
  ///
  /// In pt, this message translates to:
  /// **'viu a resposta'**
  String get viuAResposta;

  /// No description provided for @legendaViuAResposta.
  ///
  /// In pt, this message translates to:
  /// **'viu a\nresposta'**
  String get legendaViuAResposta;

  /// Volta ao treino interrompido.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get continuar;

  /// Opção do fim do treino que abre a lista (T15).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{Ver os {quantidade} lances para rever} =1{Ver o lance para rever} other{Ver os {quantidade} lances para rever}}'**
  String verLancesParaRever(int quantidade);

  /// Embaixo de "Ver os N lances para rever" (T22).
  ///
  /// In pt, this message translates to:
  /// **'Um toque abre a posição'**
  String get umToqueAbreAPosicao;

  /// Embaixo de "Ver os N lances para rever", com lances marcados (T22).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} marcados por você} =1{{quantidade} marcado por você} other{{quantidade} marcados por você}}'**
  String marcadosPorVoce(int quantidade);

  /// Selo do lance fora do repertório que não perde vantagem (T22).
  ///
  /// In pt, this message translates to:
  /// **'Também é bom'**
  String get tambemEBom;

  /// Botão do aviso do lance fora do repertório (T22).
  ///
  /// In pt, this message translates to:
  /// **'Rever no fim'**
  String get reverNoFim;

  /// O botão "Rever no fim" depois do toque (T22).
  ///
  /// In pt, this message translates to:
  /// **'Marcado'**
  String get marcado;

  /// Título na lista de lances para rever (T22).
  ///
  /// In pt, this message translates to:
  /// **'MARCADOS POR VOCÊ ({quantidade})'**
  String tituloDosMarcados(int quantidade);

  /// Título na lista de lances para rever (T22).
  ///
  /// In pt, this message translates to:
  /// **'OUTROS ({quantidade})'**
  String tituloDosOutros(int quantidade);

  /// Depois do lance guardado, na posição para rever (T22).
  ///
  /// In pt, this message translates to:
  /// **'o do seu repertório'**
  String get oDoSeuRepertorio;

  /// Depois do lance da pessoa, na posição para rever (T22).
  ///
  /// In pt, this message translates to:
  /// **'o que você jogou'**
  String get oQueVoceJogou;

  /// Depois do lance da pessoa já guardado, na posição para rever (T22).
  ///
  /// In pt, this message translates to:
  /// **'agora também no seu repertório'**
  String get agoraTambemNoSeuRepertorio;

  /// Selo do lance da pessoa já guardado (T22).
  ///
  /// In pt, this message translates to:
  /// **'✓ Guardado'**
  String get jaGuardado;

  /// Botão da posição para rever (T22).
  ///
  /// In pt, this message translates to:
  /// **'Guardar {lance} também'**
  String guardarTambem(String lance);

  /// Aviso com DESFAZER, na posição para rever (T22), e no lugar da pergunta da montagem depois de guardar, com o lance em negrito (R09d).
  ///
  /// In pt, this message translates to:
  /// **'{lance} guardado.'**
  String lanceFoiGuardado(String lance);

  /// Botão do fim da etapa, na montagem aberta pelo treino (T22).
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao treino'**
  String get voltarAoTreino;

  /// Fecha o fim do treino.
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get concluir;

  /// Botão do fim do treino e da lista (T15).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{Repetir os {quantidade}} =1{Repetir o lance} other{Repetir os {quantidade}}}'**
  String repetirOsLances(int quantidade);

  /// Título da lista do fim do treino (T15).
  ///
  /// In pt, this message translates to:
  /// **'Lances para rever'**
  String get lancesParaRever;

  /// Lista de lances para rever: o lance errado.
  ///
  /// In pt, this message translates to:
  /// **'você jogou {lance}'**
  String voceJogou(String lance);

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao ler as preferências'**
  String get acaoLerPreferencias;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao guardar uma preferência'**
  String get acaoGravarPreferencias;

  /// Título da tela e item do "⋮" do cartão e do estudo (T18).
  ///
  /// In pt, this message translates to:
  /// **'Treinos anteriores'**
  String get treinosAnteriores;

  /// No cartão e em Treinos anteriores (T13).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} treinos} =1{1 treino} other{{quantidade} treinos}}'**
  String contagemDeTreinos(int quantidade);

  /// 1ª linha do treino no cartão: contagemDeTreinos e último.
  ///
  /// In pt, this message translates to:
  /// **'{treinos} · {ultimo}'**
  String treinosEUltimo(String treinos, String ultimo);

  /// No cartão, depois do número de treinos.
  ///
  /// In pt, this message translates to:
  /// **'último hoje'**
  String get ultimoHoje;

  /// No cartão, depois do número de treinos.
  ///
  /// In pt, this message translates to:
  /// **'último ontem'**
  String get ultimoOntem;

  /// No cartão, depois do número de treinos; data é 16/12 ou 16/12/2025.
  ///
  /// In pt, this message translates to:
  /// **'último em {data}'**
  String ultimoEm(String data);

  /// No cartão de um repertório sem nenhum treino.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não treinado'**
  String get aindaNaoTreinado;

  /// Lances certos na última vez, no cartão e no gráfico.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} certos} =1{1 certo} other{{quantidade} certos}}'**
  String contagemDeCertos(int quantidade);

  /// Lances a rever na última vez, no cartão, no gráfico e em Treinos anteriores.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade} a rever'**
  String contagemARever(int quantidade);

  /// 2ª linha do treino no cartão: contagemDeCertos e contagemARever.
  ///
  /// In pt, this message translates to:
  /// **'{certos} · {aRever}'**
  String certosEARever(String certos, String aRever);

  /// Depois do nome do repertório, em Treinos anteriores; o nome corta, isto não.
  ///
  /// In pt, this message translates to:
  /// **' · {treinos}'**
  String nomeETreinos(String treinos);

  /// Depois do nome do repertório, em Lances para rever; o nome corta, isto não.
  ///
  /// In pt, this message translates to:
  /// **' · {data}'**
  String nomeEData(String data);

  /// Data de um treino.
  ///
  /// In pt, this message translates to:
  /// **'Hoje, {hora}'**
  String hojeAs(String hora);

  /// Data de um treino.
  ///
  /// In pt, this message translates to:
  /// **'Ontem, {hora}'**
  String ontemAs(String hora);

  /// Data de um treino: 21/12, 13:05.
  ///
  /// In pt, this message translates to:
  /// **'{data}, {hora}'**
  String dataAs(String data, String hora);

  /// Data de um treino no meio da frase.
  ///
  /// In pt, this message translates to:
  /// **'hoje, {hora}'**
  String hojeAsNoMeio(String hora);

  /// Data de um treino no meio da frase.
  ///
  /// In pt, this message translates to:
  /// **'ontem, {hora}'**
  String ontemAsNoMeio(String hora);

  /// Rótulo de um treino que não partiu da posição inicial.
  ///
  /// In pt, this message translates to:
  /// **'Desde {lance}'**
  String desdeOLance(String lance);

  /// Título do fim de um treino antigo que parou no meio.
  ///
  /// In pt, this message translates to:
  /// **'Treino interrompido'**
  String get treinoInterrompido;

  /// Etiqueta com a chama no fim do treino, a partir de 2 dias (T17).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{1 dia seguido} other{{quantidade} dias seguidos}}'**
  String contagemDeDiasSeguidos(int quantidade);

  /// Título do gráfico no fim do treino (T17).
  ///
  /// In pt, this message translates to:
  /// **'ÚLTIMOS TREINOS'**
  String get ultimosTreinos;

  /// Legenda do gráfico dos últimos treinos.
  ///
  /// In pt, this message translates to:
  /// **'certos'**
  String get legendaDosCertos;

  /// Legenda do gráfico dos últimos treinos.
  ///
  /// In pt, this message translates to:
  /// **'a rever'**
  String get legendaARever;

  /// O que o leitor de tela diz de uma coluna do gráfico.
  ///
  /// In pt, this message translates to:
  /// **'Treino {numero}: {certos}, {aRever}'**
  String colunaDoGrafico(int numero, String certos, String aRever);

  /// No fim do treino, quando alguma resposta não foi gravada (T06).
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível guardar este treino.'**
  String get naoFoiPossivelGuardarOTreino;

  /// Em Treinos anteriores e no treino antigo, quando a leitura falha.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir os treinos.'**
  String get naoFoiPossivelAbrirOsTreinos;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao gravar um treino'**
  String get acaoGravarTreino;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao abrir os treinos'**
  String get acaoAbrirTreinos;

  /// Seção de Configurações e área do Diagnóstico (E05).
  ///
  /// In pt, this message translates to:
  /// **'Stockfish'**
  String get stockfish;

  /// O que o app fazia quando o erro aconteceu (Diagnóstico).
  ///
  /// In pt, this message translates to:
  /// **'Ao analisar uma posição'**
  String get acaoAnalisarPosicao;

  /// Dica do ícone do motor, desligado (E01).
  ///
  /// In pt, this message translates to:
  /// **'Ligar o Stockfish'**
  String get ligarOStockfish;

  /// Dica do ícone do motor, ligado (E01).
  ///
  /// In pt, this message translates to:
  /// **'Desligar o Stockfish'**
  String get desligarOStockfish;

  /// Título do bloco do motor no painel.
  ///
  /// In pt, this message translates to:
  /// **'STOCKFISH'**
  String get tituloDoMotor;

  /// No bloco do motor, antes do 1º resultado.
  ///
  /// In pt, this message translates to:
  /// **'calculando…'**
  String get motorCalculando;

  /// No bloco do motor, durante o cálculo.
  ///
  /// In pt, this message translates to:
  /// **'calculando · profundidade {profundidade}'**
  String motorCalculandoNaProfundidade(int profundidade);

  /// No bloco do motor, no fim do cálculo.
  ///
  /// In pt, this message translates to:
  /// **'profundidade {profundidade}'**
  String motorProfundidade(int profundidade);

  /// No bloco do motor, quando ele falha.
  ///
  /// In pt, this message translates to:
  /// **'O Stockfish não respondeu.'**
  String get motorNaoRespondeu;

  /// Botão ao lado de "O Stockfish não respondeu.".
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get tentarDeNovoOMotor;

  /// No bloco do motor, no fim da partida.
  ///
  /// In pt, this message translates to:
  /// **'Xeque-mate. Não há o que calcular.'**
  String get motorXequeMate;

  /// No bloco do motor, no fim da partida.
  ///
  /// In pt, this message translates to:
  /// **'Empate. Não há o que calcular.'**
  String get motorEmpate;

  /// No bloco do motor, numa posição com peças demais.
  ///
  /// In pt, this message translates to:
  /// **'O Stockfish não analisa esta posição.'**
  String get motorPosicaoRecusada;

  /// O que o leitor de tela diz da barra do motor. avaliacao: "+0.2", "M3", "calculando…".
  ///
  /// In pt, this message translates to:
  /// **'Avaliação do Stockfish: {avaliacao}'**
  String motorAvaliacao(String avaliacao);

  /// O que o leitor de tela diz do ✓ numa linha do motor, no estudo.
  ///
  /// In pt, this message translates to:
  /// **'guardado'**
  String get motorLanceGuardado;

  /// O que o leitor de tela diz do + numa linha do motor, no estudo.
  ///
  /// In pt, this message translates to:
  /// **'novo'**
  String get motorLanceNovo;

  /// Item de Configurações, seção Stockfish (E05).
  ///
  /// In pt, this message translates to:
  /// **'Tempo de análise'**
  String get tempoDeAnalise;

  /// Texto embaixo de "Tempo de análise".
  ///
  /// In pt, this message translates to:
  /// **'Por posição. Mais tempo dá um resultado mais confiável e gasta mais bateria.'**
  String get tempoDeAnaliseSubtitulo;

  /// Opção do tempo de análise: "15 s".
  ///
  /// In pt, this message translates to:
  /// **'{segundos} s'**
  String segundosDeAnalise(int segundos);

  /// Item de Configurações, seção Stockfish (E05).
  ///
  /// In pt, this message translates to:
  /// **'Linhas'**
  String get linhasDoMotor;

  /// Texto embaixo de "Linhas".
  ///
  /// In pt, this message translates to:
  /// **'Quantos lances o motor mostra. No treino, até 3.'**
  String get linhasDoMotorSubtitulo;

  /// No lugar do nome da abertura, no Tabuleiro livre, quando a posição veio de "Montar posição" e não está na base (E03).
  ///
  /// In pt, this message translates to:
  /// **'Posição montada'**
  String get posicaoMontada;

  /// Título da tela e dica de toque do lápis no Tabuleiro livre (E03).
  ///
  /// In pt, this message translates to:
  /// **'Montar posição'**
  String get montarPosicao;

  /// Tela "Montar posição" (E03): o botão do alto.
  ///
  /// In pt, this message translates to:
  /// **'Abrir'**
  String get abrirPosicao;

  /// Tela "Montar posição" (E03).
  ///
  /// In pt, this message translates to:
  /// **'Quem joga'**
  String get quemJoga;

  /// Tela "Montar posição" (E03).
  ///
  /// In pt, this message translates to:
  /// **'Roque'**
  String get roque;

  /// Tela "Montar posição" (E03): botão do roque curto.
  ///
  /// In pt, this message translates to:
  /// **'O-O'**
  String get roqueCurto;

  /// Tela "Montar posição" (E03): botão do roque longo.
  ///
  /// In pt, this message translates to:
  /// **'O-O-O'**
  String get roqueLongo;

  /// Tela "Montar posição" (E03): embaixo dos dois botões de roque das brancas.
  ///
  /// In pt, this message translates to:
  /// **'brancas'**
  String get roquesDasBrancas;

  /// Tela "Montar posição" (E03): embaixo dos dois botões de roque das pretas.
  ///
  /// In pt, this message translates to:
  /// **'pretas'**
  String get roquesDasPretas;

  /// Tela "Montar posição" (E03): o que o leitor de tela diz do botão. lado: "curto" ou "longo"; cor: "white" ou "black".
  ///
  /// In pt, this message translates to:
  /// **'{lado, select, curto{Roque curto} other{Roque longo}} {cor, select, white{das brancas} other{das pretas}}'**
  String nomeDoRoque(String lado, String cor);

  /// Tela "Montar posição" (E03): o que o leitor de tela diz da peça na faixa. cor: "white" ou "black".
  ///
  /// In pt, this message translates to:
  /// **'{peca, select, king{{cor, select, white{Rei branco} other{Rei preto}}} queen{{cor, select, white{Dama branca} other{Dama preta}}} rook{{cor, select, white{Torre branca} other{Torre preta}}} bishop{{cor, select, white{Bispo branco} other{Bispo preto}}} knight{{cor, select, white{Cavalo branco} other{Cavalo preto}}} other{{cor, select, white{Peão branco} other{Peão preto}}}}'**
  String nomeDaPeca(String peca, String cor);

  /// Tela "Montar posição" (E03): o que o leitor de tela diz da mão.
  ///
  /// In pt, this message translates to:
  /// **'Mover peças'**
  String get moverPecas;

  /// Tela "Montar posição" (E03): o que o leitor de tela diz da lixeira.
  ///
  /// In pt, this message translates to:
  /// **'Tirar peças'**
  String get tirarPecas;

  /// Tela "Montar posição" (E03): botão que vira o tabuleiro.
  ///
  /// In pt, this message translates to:
  /// **'Virar'**
  String get virar;

  /// Tela "Montar posição" (E03), embaixo de tudo.
  ///
  /// In pt, this message translates to:
  /// **'Toque numa peça e nas casas, ou arraste com a mão. Nada é gravado.'**
  String get ajudaDeMontar;

  /// Tela "Montar posição" (E03): por que a posição não vale.
  ///
  /// In pt, this message translates to:
  /// **'Falta o rei das brancas.'**
  String get faltaOReiDasBrancas;

  /// Tela "Montar posição" (E03): por que a posição não vale.
  ///
  /// In pt, this message translates to:
  /// **'Falta o rei das pretas.'**
  String get faltaOReiDasPretas;

  /// Tela "Montar posição" (E03): por que a posição não vale.
  ///
  /// In pt, this message translates to:
  /// **'Faltam os dois reis.'**
  String get faltamOsDoisReis;

  /// Tela "Montar posição" (E03): por que a posição não vale.
  ///
  /// In pt, this message translates to:
  /// **'Os reis não podem ficar lado a lado.'**
  String get reisLadoALado;

  /// Tela "Montar posição" (E03): por que a posição não vale.
  ///
  /// In pt, this message translates to:
  /// **'Peão não pode ficar na 1ª nem na 8ª fileira.'**
  String get peaoNaPonta;

  /// Tela "Montar posição" (E03): por que a posição não vale.
  ///
  /// In pt, this message translates to:
  /// **'As brancas estão em xeque, mas quem joga são as pretas.'**
  String get brancasEmXeque;

  /// Tela "Montar posição" (E03): por que a posição não vale.
  ///
  /// In pt, this message translates to:
  /// **'As pretas estão em xeque, mas quem joga são as brancas.'**
  String get pretasEmXeque;

  /// Tela "Montar posição" (E03): por que a posição não vale.
  ///
  /// In pt, this message translates to:
  /// **'Este xeque não acontece numa partida.'**
  String get xequeImpossivel;

  /// Pergunta ao sair de "Montar posição" com mudança (E03).
  ///
  /// In pt, this message translates to:
  /// **'Descartar a posição?'**
  String get descartarAPosicao;

  /// Texto da pergunta "Descartar a posição?".
  ///
  /// In pt, this message translates to:
  /// **'O que você montou não será guardado.'**
  String get oQueMontouNaoSeraGuardado;

  /// Botão da tela vazia de Meus treinos (R05).
  ///
  /// In pt, this message translates to:
  /// **'Ver repertórios prontos'**
  String get verRepertoriosProntos;

  /// Item do menu do botão Criar e título da lista dos cursos (R05).
  ///
  /// In pt, this message translates to:
  /// **'Repertórios prontos'**
  String get repertoriosProntos;

  /// 2ª linha do item "Repertórios prontos" do menu.
  ///
  /// In pt, this message translates to:
  /// **'10 aberturas, com planos'**
  String get menuProntosAjuda;

  /// Alto da lista dos repertórios prontos; planos é o planosEmDestaque.
  ///
  /// In pt, this message translates to:
  /// **'Lances explicados e {planos} passo a passo, para saber o que fazer depois da abertura. O curso vira um repertório seu.'**
  String apresentacaoDosProntos(String planos);

  /// A palavra em destaque da apresentacaoDosProntos.
  ///
  /// In pt, this message translates to:
  /// **'planos'**
  String get planosEmDestaque;

  /// Título de seção da lista dos repertórios prontos.
  ///
  /// In pt, this message translates to:
  /// **'COM AS BRANCAS'**
  String get comAsBrancas;

  /// Título de seção da lista dos repertórios prontos.
  ///
  /// In pt, this message translates to:
  /// **'COM AS PRETAS'**
  String get comAsPretas;

  /// Nível de um repertório pronto.
  ///
  /// In pt, this message translates to:
  /// **'Iniciante'**
  String get nivelIniciante;

  /// Nível de um repertório pronto.
  ///
  /// In pt, this message translates to:
  /// **'Intermediário'**
  String get nivelIntermediario;

  /// Nível de um repertório pronto.
  ///
  /// In pt, this message translates to:
  /// **'Avançado'**
  String get nivelAvancado;

  /// Quantos planos um repertório pronto tem.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{nenhum plano} =1{1 plano} other{{quantidade} planos}}'**
  String contagemDePlanos(int quantidade);

  /// Quantos lances de um repertório pronto têm comentário.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{nenhuma explicação} =1{1 explicação} other{{quantidade} explicações}}'**
  String contagemDeExplicacoes(int quantidade);

  /// Marca, na lista, do repertório pronto que a pessoa já tem.
  ///
  /// In pt, this message translates to:
  /// **'Nos seus treinos'**
  String get nosSeusTreinos;

  /// Fim da lista dos repertórios prontos.
  ///
  /// In pt, this message translates to:
  /// **'Oito cursos vêm do OpenRep, de mje07, traduzidos e adaptados. Os planos, a Najdorf e a French são do iCheckmate. Textos: CC BY-SA 4.0.'**
  String get creditoDosProntos;

  /// Tela do repertório pronto: a cor e os lances de onde ele parte.
  ///
  /// In pt, this message translates to:
  /// **'Brancas, com {lances}'**
  String brancasCom(String lances);

  /// Tela do repertório pronto: a cor e os lances de onde ele parte.
  ///
  /// In pt, this message translates to:
  /// **'Pretas, contra {lances}'**
  String pretasContra(String lances);

  /// Título dos capítulos, na tela do repertório pronto.
  ///
  /// In pt, this message translates to:
  /// **'O QUE TEM DENTRO'**
  String get oQueTemDentro;

  /// Botão da tela do repertório pronto.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar aos meus treinos'**
  String get adicionarAosMeusTreinos;

  /// O botão de adicionar enquanto o repertório pronto é gravado.
  ///
  /// In pt, this message translates to:
  /// **'Adicionando…'**
  String get adicionando;

  /// Tela do repertório pronto que a pessoa já tem.
  ///
  /// In pt, this message translates to:
  /// **'Você já tem este repertório.'**
  String get voceJaTem;

  /// Botão da tela do repertório pronto que a pessoa já tem.
  ///
  /// In pt, this message translates to:
  /// **'Abrir o que já tenho'**
  String get abrirOQueJaTenho;

  /// Botão da tela do repertório pronto que a pessoa já tem.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar outra cópia'**
  String get adicionarOutraCopia;

  /// Crédito embaixo do botão, na tela do repertório pronto.
  ///
  /// In pt, this message translates to:
  /// **'Curso do OpenRep, de mje07, traduzido e adaptado.'**
  String get cursoDoOpenRep;

  /// Crédito embaixo do botão, na tela do repertório pronto.
  ///
  /// In pt, this message translates to:
  /// **'Curso do iCheckmate.'**
  String get cursoDoICheckmate;

  /// 2ª linha do crédito, na tela do repertório pronto.
  ///
  /// In pt, this message translates to:
  /// **'Textos: CC BY-SA 4.0'**
  String get licencaDosTextos;

  /// Descrição gravada no repertório que veio de um curso do OpenRep.
  ///
  /// In pt, this message translates to:
  /// **'Do OpenRep (CC BY-SA 4.0), traduzido.'**
  String get descricaoDoOpenRep;

  /// Descrição gravada no repertório que veio de um curso do iCheckmate.
  ///
  /// In pt, this message translates to:
  /// **'Do iCheckmate (CC BY-SA 4.0).'**
  String get descricaoDoICheckmate;

  /// No lugar da lista, quando o catálogo não abre.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir os repertórios prontos.'**
  String get erroAoAbrirProntos;

  /// Diagnóstico: ação.
  ///
  /// In pt, this message translates to:
  /// **'Ao abrir os repertórios prontos'**
  String get acaoAbrirProntos;

  /// Diagnóstico: ação.
  ///
  /// In pt, this message translates to:
  /// **'Ao adicionar um repertório pronto'**
  String get acaoAdicionarPronto;

  /// Entrada da tela de licenças (R05).
  ///
  /// In pt, this message translates to:
  /// **'Repertórios prontos (OpenRep, commit 10aa162)'**
  String get prontosNome;

  /// Texto da entrada na tela de licenças: 5 parágrafos.
  ///
  /// In pt, this message translates to:
  /// **'Oito cursos vêm do OpenRep, de mje07: github.com/mje07/openrep\n\nLicença: Creative Commons Atribuição-CompartilhaIgual 4.0 Internacional (CC BY-SA 4.0). https://creativecommons.org/licenses/by-sa/4.0/\n\nO que mudou: textos traduzidos para o português do Brasil, com ajustes; planos acrescentados; linhas juntadas num repertório só; sem setas, testes e vídeos.\n\nA tradução, os planos e os cursos French Defense e Sicilian Najdorf, do iCheckmate, têm a mesma licença.\n\nO OpenRep não participa do iCheckmate nem o recomenda.'**
  String get prontosLicenca;

  /// Faixa de Meus treinos, 1ª opção da folha "Treinar" e tipo em "Treinos anteriores" (T07).
  ///
  /// In pt, this message translates to:
  /// **'Revisão do dia'**
  String get revisaoDoDia;

  /// Faixa de Meus treinos sem nenhum lance para hoje (T07).
  ///
  /// In pt, this message translates to:
  /// **'Revisão em dia'**
  String get revisaoEmDia;

  /// Na faixa da revisão (T07).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} repertórios} =1{1 repertório} other{{quantidade} repertórios}}'**
  String contagemDeRepertorios(int quantidade);

  /// Faixa da revisão: "31 lances em 2 repertórios", de contagemDeLances e contagemDeRepertorios.
  ///
  /// In pt, this message translates to:
  /// **'{lances} em {repertorios}'**
  String lancesEmRepertorios(String lances, String repertorios);

  /// Faixa da revisão em dia e opção apagada da folha "Treinar" (T07).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} lances voltam amanhã} =1{1 lance volta amanhã} other{{quantidade} lances voltam amanhã}}'**
  String lancesVoltamAmanha(int quantidade);

  /// Como lancesVoltamAmanha, com 2 dias ou mais.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} lances voltam em {dias} dias} =1{1 lance volta em {dias} dias} other{{quantidade} lances voltam em {dias} dias}}'**
  String lancesVoltamEmDias(int quantidade, int dias);

  /// No cartão do repertório sem lances na revisão de hoje (T07).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} voltam amanhã} =1{1 volta amanhã} other{{quantidade} voltam amanhã}}'**
  String voltamAmanha(int quantidade);

  /// Como voltamAmanha, com 2 dias ou mais.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} voltam em {dias} dias} =1{1 volta em {dias} dias} other{{quantidade} voltam em {dias} dias}}'**
  String voltamEmDias(int quantidade, int dias);

  /// No cartão do repertório (T07).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade} na revisão do dia'**
  String naRevisaoDoDia(int quantidade);

  /// Embaixo de "Revisão do dia", na folha "Treinar", só com este grupo.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} lances com erro ou ajuda} =1{1 lance com erro ou ajuda} other{{quantidade} lances com erro ou ajuda}}'**
  String lancesComErroOuAjuda(int quantidade);

  /// Embaixo de "Revisão do dia", na folha "Treinar", só com este grupo.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} lances para não esquecer} =1{1 lance para não esquecer} other{{quantidade} lances para não esquecer}}'**
  String lancesParaNaoEsquecer(int quantidade);

  /// Embaixo de "Revisão do dia", na folha "Treinar"; lances vem de contagemDeLances.
  ///
  /// In pt, this message translates to:
  /// **'{lances}: {comErro} com erro ou ajuda e {outros} para não esquecer'**
  String lancesDosDoisGrupos(String lances, int comErro, int outros);

  /// "Revisão do dia" apagada, na folha "Treinar"; voltam vem de lancesVoltamAmanha ou lancesVoltamEmDias.
  ///
  /// In pt, this message translates to:
  /// **'Nada para revisar hoje. {voltam}.'**
  String nadaParaRevisarHoje(String voltam);

  /// "Revisão do dia" apagada, na folha "Treinar", sem nenhuma resposta.
  ///
  /// In pt, this message translates to:
  /// **'Treine uma vez para a revisão começar.'**
  String get treineParaARevisaoComecar;

  /// Título do quadro no fim da Revisão do dia (T07).
  ///
  /// In pt, this message translates to:
  /// **'Quando estes lances voltam'**
  String get quandoEstesLancesVoltam;

  /// Coluna do quadro do fim da revisão.
  ///
  /// In pt, this message translates to:
  /// **'hoje'**
  String get voltaHoje;

  /// Coluna do quadro do fim da revisão.
  ///
  /// In pt, this message translates to:
  /// **'amanhã'**
  String get voltaAmanha;

  /// Coluna do quadro do fim da revisão, com 2 dias ou mais.
  ///
  /// In pt, this message translates to:
  /// **'em {dias} dias'**
  String voltaEmDias(int dias);

  /// Última coluna do quadro do fim da revisão, quando ela junta as de depois (é a 5ª: sempre 4 dias ou mais).
  ///
  /// In pt, this message translates to:
  /// **'em {dias} dias ou mais'**
  String voltaEmDiasOuMais(int dias);

  /// Leitura de tela de uma coluna do quadro do fim da revisão: "5 lances: em 3 dias".
  ///
  /// In pt, this message translates to:
  /// **'{lances}: {quando}'**
  String colunaDaVolta(String lances, String quando);

  /// Opção do fim da revisão: o próximo repertório (T07).
  ///
  /// In pt, this message translates to:
  /// **'Próximo: {nome}'**
  String proximoRepertorio(String nome);

  /// Embaixo de proximoRepertorio.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{Mais {quantidade} lances na revisão do dia} =1{Mais 1 lance na revisão do dia} other{Mais {quantidade} lances na revisão do dia}}'**
  String maisLancesNaRevisao(int quantidade);

  /// Título da explicação e dica do botão "?" (T07).
  ///
  /// In pt, this message translates to:
  /// **'Como funciona a Revisão do dia'**
  String get comoFuncionaARevisao;

  /// Explicação da Revisão do dia.
  ///
  /// In pt, this message translates to:
  /// **'Em vez de repetir tudo de uma vez, você revê cada lance em dias espaçados. Quanto mais você acerta, mais ele demora a voltar.'**
  String get comoFuncionaResumo;

  /// Embaixo das 7 barras da explicação da Revisão do dia.
  ///
  /// In pt, this message translates to:
  /// **'dias até o lance voltar, a cada acerto'**
  String get diasAteOLanceVoltar;

  /// Explicação da Revisão do dia.
  ///
  /// In pt, this message translates to:
  /// **'Acertou'**
  String get revisaoAcertou;

  /// Explicação da Revisão do dia.
  ///
  /// In pt, this message translates to:
  /// **'O lance sobe um degrau e volta mais tarde.'**
  String get revisaoAcertouTexto;

  /// Explicação da Revisão do dia.
  ///
  /// In pt, this message translates to:
  /// **'Errou ou pediu ajuda'**
  String get revisaoErrou;

  /// Explicação da Revisão do dia.
  ///
  /// In pt, this message translates to:
  /// **'Fica na revisão até você acertar e volta ao 1º degrau.'**
  String get revisaoErrouTexto;

  /// Explicação da Revisão do dia.
  ///
  /// In pt, this message translates to:
  /// **'Lances novos'**
  String get revisaoLancesNovos;

  /// Explicação da Revisão do dia.
  ///
  /// In pt, this message translates to:
  /// **'Entram na revisão depois do primeiro treino.'**
  String get revisaoLancesNovosTexto;

  /// Explicação da Revisão do dia.
  ///
  /// In pt, this message translates to:
  /// **'O que diz a ciência'**
  String get oQueDizACiencia;

  /// Explicação da Revisão do dia.
  ///
  /// In pt, this message translates to:
  /// **'O método se chama repetição espaçada. Centenas de experimentos mostram que espalhar o estudo em vários dias ajuda a lembrar por mais tempo. Os intervalos acima são uma escolha do app.'**
  String get oQueDizACienciaTexto;

  /// Explicação da Revisão do dia.
  ///
  /// In pt, this message translates to:
  /// **'Fontes: Cepeda e outros, 2006; Dunlosky e outros, 2013.'**
  String get fontesDaCiencia;

  /// Botão que fecha a explicação da Revisão do dia.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get entendi;

  /// Item do "⋮" do cartão e do estudo (E06).
  ///
  /// In pt, this message translates to:
  /// **'Conferir com o Stockfish'**
  String get conferirComOStockfish;

  /// Título da tela que confere o repertório com o Stockfish (E06).
  ///
  /// In pt, this message translates to:
  /// **'Conferir lances'**
  String get conferirLances;

  /// Quantos lances há a conferir, antes de começar (E06).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{1 lance seu} other{{quantidade} lances seus}}'**
  String lancesSeus(int quantidade);

  /// Embaixo de lancesSeus (E06).
  ///
  /// In pt, this message translates to:
  /// **'O Stockfish compara cada um com o melhor lance da posição e lista os que perdem vantagem.'**
  String get conferirResumo;

  /// Quanto a conferência demora; no mínimo 2 (E06).
  ///
  /// In pt, this message translates to:
  /// **'Cerca de {minutos} minutos'**
  String conferirCercaDe(int minutos);

  /// Quanto a conferência demora (E06).
  ///
  /// In pt, this message translates to:
  /// **'Menos de 1 minuto'**
  String get conferirMenosDeUmMinuto;

  /// Antes de começar a conferência (E06).
  ///
  /// In pt, this message translates to:
  /// **'Funciona com esta tela aberta. A tela não apaga durante a conferência.'**
  String get conferirComATelaAberta;

  /// Antes de começar a conferência (E06).
  ///
  /// In pt, this message translates to:
  /// **'Dá para parar e continuar depois, de onde parou.'**
  String get conferirDaParaParar;

  /// Embaixo do quadro, antes de começar a conferência (E06).
  ///
  /// In pt, this message translates to:
  /// **'Lances do adversário e passos de planos não entram.'**
  String get conferirOQueNaoEntra;

  /// Botão que começa a conferência (E06).
  ///
  /// In pt, this message translates to:
  /// **'Começar'**
  String get conferirComecar;

  /// Repertório só com lances do adversário ou de planos (E06).
  ///
  /// In pt, this message translates to:
  /// **'Nenhum lance seu para conferir.'**
  String get nenhumLanceSeuParaConferir;

  /// Durante a conferência (E06).
  ///
  /// In pt, this message translates to:
  /// **'{conferidos} de {total} lances'**
  String conferidosDeTotal(int conferidos, int total);

  /// Durante a conferência; no mínimo 2 (E06).
  ///
  /// In pt, this message translates to:
  /// **'Faltam uns {minutos} minutos'**
  String faltamUnsMinutos(int minutos);

  /// Durante a conferência (E06).
  ///
  /// In pt, this message translates to:
  /// **'Falta menos de 1 minuto'**
  String get faltaMenosDeUmMinuto;

  /// Botão que para a conferência (E06).
  ///
  /// In pt, this message translates to:
  /// **'Parar'**
  String get conferirParar;

  /// Botão que continua a conferência (E06).
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get conferirContinuar;

  /// Conferência parada antes de terminar (E06).
  ///
  /// In pt, this message translates to:
  /// **'Parado em {conferidos} de {total}'**
  String paradoEm(int conferidos, int total);

  /// Lances gravados depois da última conferência (E06).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{1 lance novo} other{{quantidade} lances novos}}'**
  String conferirLancesNovos(int quantidade);

  /// Botão que confere só os lances novos (E06).
  ///
  /// In pt, this message translates to:
  /// **'Conferir'**
  String get conferirOsNovos;

  /// Tudo conferido (E06). Com 0, também no centro da tela vazia.
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{Nenhum lance perde vantagem} =1{1 lance perde vantagem} other{{quantidade} lances perdem vantagem}}'**
  String lancesPerdemVantagem(int quantidade);

  /// Embaixo de lancesPerdemVantagem. quando: "hoje, 11:52" ou "em 21/12" (E06).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{1 conferido} other{{quantidade} conferidos}} {quando}'**
  String conferidosEm(int quantidade, String quando);

  /// No centro da tela, sem nenhum lance que perde vantagem (E06).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{1 lance conferido} other{{quantidade} lances conferidos}} {quando}'**
  String lancesConferidosEm(int quantidade, String quando);

  /// A data de uma conferência de antes de ontem, no meio da frase (E06).
  ///
  /// In pt, this message translates to:
  /// **'em {data}'**
  String noDia(String data);

  /// Título de grupo (E06).
  ///
  /// In pt, this message translates to:
  /// **'ERROS GRAVES ({quantidade})'**
  String errosGraves(int quantidade);

  /// Título de grupo (E06).
  ///
  /// In pt, this message translates to:
  /// **'ERROS ({quantidade})'**
  String erros(int quantidade);

  /// Título de grupo (E06).
  ///
  /// In pt, this message translates to:
  /// **'IMPRECISÕES ({quantidade})'**
  String imprecisoes(int quantidade);

  /// Título de grupo (E06).
  ///
  /// In pt, this message translates to:
  /// **'MANTIDOS POR VOCÊ ({quantidade})'**
  String mantidosPorVoce(int quantidade);

  /// Sinal do xadrez para erro grave (E06).
  ///
  /// In pt, this message translates to:
  /// **'??'**
  String get seloDoErroGrave;

  /// Sinal do xadrez para erro (E06).
  ///
  /// In pt, this message translates to:
  /// **'?'**
  String get seloDoErro;

  /// Sinal do xadrez para imprecisão (E06).
  ///
  /// In pt, this message translates to:
  /// **'?!'**
  String get seloDaImprecisao;

  /// Gravidade de um lance (E06).
  ///
  /// In pt, this message translates to:
  /// **'Erro grave'**
  String get erroGrave;

  /// Gravidade de um lance (E06).
  ///
  /// In pt, this message translates to:
  /// **'Erro'**
  String get erroDoLance;

  /// Gravidade de um lance (E06).
  ///
  /// In pt, this message translates to:
  /// **'Imprecisão'**
  String get imprecisao;

  /// O adversário passa a ter mate (E06).
  ///
  /// In pt, this message translates to:
  /// **'leva mate'**
  String get levaMate;

  /// Só a pessoa tinha mate, e o lance o perde (E06).
  ///
  /// In pt, this message translates to:
  /// **'perde o mate'**
  String get perdeOMate;

  /// Embaixo do lance na lista. perda: "+0.3 → +2.5"; melhor: "12… Nd7" (E06).
  ///
  /// In pt, this message translates to:
  /// **'{perda} · melhor: {melhor}'**
  String perdaEMelhor(String perda, String melhor);

  /// Na tela do lance: "Erro · −0.1 → +1.2" (E06).
  ///
  /// In pt, this message translates to:
  /// **'{gravidade} · {perda}'**
  String gravidadeEPerda(String gravidade, String perda);

  /// Título da tela do lance: o lugar dele na lista (E06).
  ///
  /// In pt, this message translates to:
  /// **'{posicao} de {total}'**
  String posicaoNaLista(int posicao, int total);

  /// Botão ‹ da tela do lance (E06).
  ///
  /// In pt, this message translates to:
  /// **'Lance anterior'**
  String get lanceAnteriorDaLista;

  /// Botão › da tela do lance (E06).
  ///
  /// In pt, this message translates to:
  /// **'Próximo lance'**
  String get proximoLanceDaLista;

  /// Embaixo do lance da pessoa (E06).
  ///
  /// In pt, this message translates to:
  /// **'o seu lance'**
  String get oSeuLance;

  /// Embaixo do melhor lance (E06).
  ///
  /// In pt, this message translates to:
  /// **'o melhor do Stockfish'**
  String get oMelhorDoStockfish;

  /// Na tela do lance (E06).
  ///
  /// In pt, this message translates to:
  /// **'No estudo, o + guarda o lance do Stockfish e a lixeira apaga o seu. “Manter” tira este lance da lista.'**
  String get comoTrocarOLance;

  /// Botão que tira o lance da lista (E06).
  ///
  /// In pt, this message translates to:
  /// **'Manter'**
  String get manterOLance;

  /// Botão que devolve um lance mantido ao grupo dele (E06).
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get desfazerOManter;

  /// Botão da tela do lance (E06).
  ///
  /// In pt, this message translates to:
  /// **'Abrir no estudo'**
  String get abrirNoEstudo;

  /// Título da explicação e dica do botão "?" (E06).
  ///
  /// In pt, this message translates to:
  /// **'Como funciona a conferência'**
  String get comoFuncionaAConferencia;

  /// Explicação da conferência (E06).
  ///
  /// In pt, this message translates to:
  /// **'O Stockfish avalia a posição antes do seu lance e depois dele. “+0.3 → +2.5” quer dizer que a vantagem das brancas passou de 0.3 para 2.5 peões. Com o sinal de menos, a vantagem é das pretas.'**
  String get comoFuncionaAConferenciaTexto;

  /// Explicação da conferência (E06).
  ///
  /// In pt, this message translates to:
  /// **'Perto de meio peão numa posição igual. Algumas são teoria conhecida: vale olhar, não precisa trocar.'**
  String get imprecisaoTexto;

  /// Explicação da conferência (E06).
  ///
  /// In pt, this message translates to:
  /// **'Perto de um peão numa posição igual.'**
  String get erroTexto;

  /// Explicação da conferência (E06).
  ///
  /// In pt, this message translates to:
  /// **'Perto de um peão e meio ou mais.'**
  String get erroGraveTexto;

  /// Explicação da conferência (E06).
  ///
  /// In pt, this message translates to:
  /// **'Com muita vantagem, a mesma perda pesa menos, porque muda pouco o resultado da partida. É a mesma régua da análise do Lichess.'**
  String get conferenciaComVantagem;

  /// Explicação da conferência (E06).
  ///
  /// In pt, this message translates to:
  /// **'Num gambito, o Stockfish pode não gostar de um lance que você joga de propósito. Use “Manter”.'**
  String get conferenciaNumGambito;

  /// Diagnóstico (E06).
  ///
  /// In pt, this message translates to:
  /// **'Ao ler a conferência do repertório'**
  String get acaoLerConferencia;

  /// Diagnóstico (TEC-10): também ler o calor e encerrar o app com o Stockfish preso.
  ///
  /// In pt, this message translates to:
  /// **'Ao medir o uso do processador'**
  String get acaoMedirProcessador;

  /// Diagnóstico (E06).
  ///
  /// In pt, this message translates to:
  /// **'Ao gravar a conferência do repertório'**
  String get acaoGravarConferencia;

  /// Diagnóstico (E06).
  ///
  /// In pt, this message translates to:
  /// **'Ao manter a tela acesa'**
  String get acaoManterTelaAcesa;

  /// Item do menu Criar e do cartão, seção de Configurações e título das telas do rating (R09b) e do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Montar com ajuda'**
  String get montarComAjuda;

  /// Embaixo do item do menu Criar (R09b).
  ///
  /// In pt, this message translates to:
  /// **'O app sugere os lances'**
  String get menuMontarAjuda;

  /// Título da lista de aberturas da montagem (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Escolha a abertura'**
  String get escolhaAAbertura;

  /// Botão da lista de aberturas (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Jogo de brancas'**
  String get jogoDeBrancas;

  /// Botão da lista de aberturas (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Jogo de pretas'**
  String get jogoDePretas;

  /// Dica da busca da lista de aberturas (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Nome da abertura'**
  String get buscarAbertura;

  /// Busca sem resultado (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma abertura com esse nome.'**
  String get nenhumaAberturaComEsseNome;

  /// No lugar da lista de aberturas (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir a base de lances.'**
  String get naoFoiPossivelAbrirABaseDeLances;

  /// Seção da lista de aberturas (R09b).
  ///
  /// In pt, this message translates to:
  /// **'MAIS JOGADAS COM 1. e4'**
  String get maisJogadasComE4;

  /// Seção da lista de aberturas (R09b).
  ///
  /// In pt, this message translates to:
  /// **'MAIS JOGADAS COM 1. d4'**
  String get maisJogadasComD4;

  /// Seção da lista de aberturas (R09b).
  ///
  /// In pt, this message translates to:
  /// **'OUTRAS'**
  String get outrasAberturas;

  /// Seção da lista de aberturas (R09b).
  ///
  /// In pt, this message translates to:
  /// **'MAIS JOGADAS CONTRA 1. e4'**
  String get maisJogadasContraE4;

  /// Seção da lista de aberturas (R09b).
  ///
  /// In pt, this message translates to:
  /// **'MAIS JOGADAS CONTRA 1. d4'**
  String get maisJogadasContraD4;

  /// Estilo da abertura (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Sólida'**
  String get estiloSolida;

  /// Estilo da abertura (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Equilibrada'**
  String get estiloEquilibrada;

  /// Estilo da abertura (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Agressiva'**
  String get estiloAgressiva;

  /// Embaixo do nome: "1. e4 c6 · 9%" (R09b).
  ///
  /// In pt, this message translates to:
  /// **'{lances} · {parte}'**
  String lancesEParte(String lances, String parte);

  /// Parte das partidas, sem casas (R09b).
  ///
  /// In pt, this message translates to:
  /// **'{quanto}%'**
  String porCento(int quanto);

  /// Parte das partidas menor que 1% (R09b).
  ///
  /// In pt, this message translates to:
  /// **'<1%'**
  String get menosDeUmPorCento;

  /// Na tela do rating (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Brancas, com {lances}'**
  String brancasComALinha(String lances);

  /// Na tela do rating: "Pretas, com 1. e4 c6" (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Pretas, com {lances}'**
  String pretasComALinha(String lances);

  /// Pergunta da 1ª vez (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Qual é o rating dos seus adversários?'**
  String get qualORating;

  /// Embaixo da pergunta do rating (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Veja na coluna do site em que você joga. É ele que decide quais respostas do adversário aparecem.'**
  String get ratingExplicacao;

  /// Embaixo das faixas de rating (R09b).
  ///
  /// In pt, this message translates to:
  /// **'A conta entre os dois sites é aproximada. Fica guardado; para mudar depois, vá em Ajustar.'**
  String get ratingFicaGuardado;

  /// Etiqueta da faixa de rating da própria pessoa (R12).
  ///
  /// In pt, this message translates to:
  /// **'a sua'**
  String get aSuaFaixa;

  /// "1000–1300 no Chess.com"; faixa é o ratingEntre, ratingAte ou ratingOuMais, ou, no leitor de tela, faixaDeRatings ou faixaOuMais (R12).
  ///
  /// In pt, this message translates to:
  /// **'{faixa} no {site}'**
  String faixaNoSite(String faixa, String site);

  /// A 1ª faixa de rating, sozinha ou depois de "entre adversários" (R12).
  ///
  /// In pt, this message translates to:
  /// **'até {rating}'**
  String ratingAte(int rating);

  /// Faixa de rating (R12).
  ///
  /// In pt, this message translates to:
  /// **'{de}–{ate}'**
  String ratingEntre(int de, int ate);

  /// A última faixa de rating (R12).
  ///
  /// In pt, this message translates to:
  /// **'{rating}+'**
  String ratingOuMais(int rating);

  /// Item e janela de Configurações (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Rating dos adversários'**
  String get ratingDosAdversarios;

  /// Embaixo do item de Configurações, sem escolha (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Ainda não escolhido'**
  String get aindaNaoEscolhido;

  /// Dica do X (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Sair da montagem'**
  String get sairDaMontagem;

  /// Embaixo do nome, na tela do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{Nenhum lance guardado} =1{1 lance seu guardado} other{{quantidade} lances seus guardados}}'**
  String lancesSeusGuardados(int quantidade);

  /// A pergunta da montagem; o lance sai em negrito (R09b).
  ///
  /// In pt, this message translates to:
  /// **'As brancas jogaram {lance} ({parte}). Sua vez.'**
  String asBrancasJogaram(String lance, String parte);

  /// A pergunta da montagem; o lance sai em negrito (R09b).
  ///
  /// In pt, this message translates to:
  /// **'As pretas jogaram {lance} ({parte}). Sua vez.'**
  String asPretasJogaram(String lance, String parte);

  /// Na montagem, com o motor em falha (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Sem o Stockfish agora: as sugestões não foram conferidas.'**
  String get semOStockfishAgora;

  /// No lugar da avaliação que não chegou (R09b).
  ///
  /// In pt, this message translates to:
  /// **'…'**
  String get avaliacaoPendente;

  /// Leitor de tela: a avaliação não chegou (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Ainda conferindo'**
  String get aindaConferindo;

  /// Dica do "+" (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Guardar {lance}'**
  String guardarOLance(String lance);

  /// Dica do ✓ (R09b).
  ///
  /// In pt, this message translates to:
  /// **'{lance} já está guardado. Toque para seguir.'**
  String lanceJaGuardado(String lance);

  /// Etiqueta de uma sugestão e item da explicação (R09b, R09c).
  ///
  /// In pt, this message translates to:
  /// **'Teoria'**
  String get legendaTeoria;

  /// Etiqueta de uma sugestão e item da explicação (R09b, R09c).
  ///
  /// In pt, this message translates to:
  /// **'Mais jogado'**
  String get legendaMaisJogado;

  /// Etiqueta de uma sugestão e item da explicação (R09b, R09c).
  ///
  /// In pt, this message translates to:
  /// **'Máquina'**
  String get legendaMaquina;

  /// Abre as outras sugestões (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Mais {quantas}'**
  String maisSugestoes(int quantas);

  /// Rodapé da montagem: a pergunta anterior (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get voltarAPergunta;

  /// Rodapé da montagem (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Pular este'**
  String get pularEste;

  /// Rodapé da montagem: abre o estudo (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Parar aqui'**
  String get pararAqui;

  /// Embaixo do lance ruim (R09b).
  ///
  /// In pt, this message translates to:
  /// **'o seu lance · {parte}'**
  String oSeuLanceEAParte(String parte);

  /// Embaixo da 1ª sugestão, no lance ruim (R09b).
  ///
  /// In pt, this message translates to:
  /// **'teoria e o mais jogado · {parte}'**
  String teoriaEOMaisJogado(String parte);

  /// Embaixo da 1ª sugestão, no lance ruim (R09b).
  ///
  /// In pt, this message translates to:
  /// **'teoria · {parte}'**
  String teoriaEAParte(String parte);

  /// Embaixo da 1ª sugestão, no lance ruim (R09b).
  ///
  /// In pt, this message translates to:
  /// **'o mais jogado · {parte}'**
  String oMaisJogadoEAParte(String parte);

  /// Embaixo da 1ª sugestão, no lance ruim (R09b).
  ///
  /// In pt, this message translates to:
  /// **'o melhor do Stockfish · {parte}'**
  String oMelhorDoStockfishEAParte(String parte);

  /// No aviso do lance ruim, sem nenhuma sugestão (R09b, R09d).
  ///
  /// In pt, this message translates to:
  /// **'Nada foi gravado.'**
  String get nadaFoiGravado;

  /// Botão do aviso do lance ruim (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Guardar mesmo assim'**
  String get guardarMesmoAssim;

  /// Botão do aviso do lance ruim (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Escolher outro'**
  String get escolherOutro;

  /// Título da janela da troca (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Você já guardou {lance}'**
  String voceJaGuardou(String lance);

  /// Janela da troca (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Quer guardar {lance} também ou trocar?'**
  String querGuardarTambem(String lance);

  /// Janela da troca (R09b).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{Trocar apaga {lance}.} =1{Trocar apaga {lance} e o lance seu que vem depois dele.} other{Trocar apaga {lance} e os {quantidade} lances seus que vêm depois dele.}}'**
  String trocarApaga(int quantidade, String lance);

  /// Botão da janela da troca (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Guardar os dois'**
  String get guardarOsDois;

  /// Botão da janela da troca (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Trocar por {lance}'**
  String trocarPor(String lance);

  /// Título do fim da etapa (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Etapa {etapa} pronta'**
  String etapaPronta(int etapa);

  /// No fim da etapa (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Você já tem resposta para o que aparece em 1 de cada {quantas} partidas ou mais, entre adversários {faixa} no Lichess.'**
  String oQueAEtapaCobre(int quantas, String faixa);

  /// Depois de "entre adversários" (R12).
  ///
  /// In pt, this message translates to:
  /// **'de {de} a {ate}'**
  String adversariosEntre(int de, int ate);

  /// Depois de "entre adversários", a última faixa (R12).
  ///
  /// In pt, this message translates to:
  /// **'de {rating} ou mais'**
  String adversariosOuMais(int rating);

  /// No fim da etapa (R09b).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} pulados} =1{1 pulado} other{{quantidade} pulados}}'**
  String pulados(int quantidade);

  /// Botão do fim da etapa (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Treinar agora'**
  String get treinarAgora;

  /// Botão do fim da etapa (R09b).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{Continuar: etapa {etapa}} =1{Continuar: etapa {etapa}, 1 lance} other{Continuar: etapa {etapa}, uns {quantidade} lances}}'**
  String continuarNaEtapa(int quantidade, int etapa);

  /// Botão do fim da etapa (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Ver no estudo'**
  String get verNoEstudo;

  /// Diagnóstico (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Ao abrir a base de lances'**
  String get acaoAbrirBaseDeLances;

  /// Entrada na tela de licenças (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Base de lances'**
  String get baseDeLancesNome;

  /// Texto da entrada na tela de licenças: 5 parágrafos (R09b).
  ///
  /// In pt, this message translates to:
  /// **'Partidas do Lichess, de database.lichess.org: domínio público (CC0 1.0). Delas saem a base de lances e a tabela por rating da análise completa.\n\nTransmissões de torneios do Lichess, de database.lichess.org: Creative Commons Atribuição-CompartilhaIgual 4.0 Internacional (CC BY-SA 4.0). https://creativecommons.org/licenses/by-sa/4.0/\n\nLista de aberturas do Scid (scid.eco): GPL, sem número de versão. Copyright (C) 1999-2003 Shane Hudson.\n\nO que mudou: as partidas foram contadas, e a base guarda só as posições, os lances e quantas vezes eles aparecem. A tabela por rating guarda só as contas de uma amostra delas, avaliada com o Stockfish.\n\nO Lichess e o Scid não participam do iCheckmate nem o recomendam.'**
  String get baseDeLancesLicenca;

  /// A pergunta na posição de partida; o lance sai em negrito (R09c).
  ///
  /// In pt, this message translates to:
  /// **'As brancas jogaram {lance}. Sua vez.'**
  String asBrancasJogaramSo(String lance);

  /// A pergunta na posição de partida; o lance sai em negrito (R09c).
  ///
  /// In pt, this message translates to:
  /// **'As pretas jogaram {lance}. Sua vez.'**
  String asPretasJogaramSo(String lance);

  /// A pergunta sem lance antes (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Sua vez.'**
  String get suaVezSo;

  /// Embaixo do nome, na barra da montagem (R09c).
  ///
  /// In pt, this message translates to:
  /// **'{quantos, plural, =0{Montagem · etapa {etapa}} =1{Montagem · etapa {etapa} · falta 1} other{Montagem · etapa {etapa} · faltam uns {quantos}}}'**
  String etapaEFaltam(int quantos, int etapa);

  /// Botão embaixo da lista de aberturas e título da tela (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Começar de outra posição'**
  String get comecarDeOutraPosicao;

  /// Campo de "Começar de outra posição" (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Nome do repertório'**
  String get nomeDoRepertorio;

  /// Na posição inicial, em "Começar de outra posição" (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Jogue os lances até onde quer começar.'**
  String get jogueAteOndeComecar;

  /// Em "Começar de outra posição", sem o que perguntar (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Poucas partidas daqui na sua faixa. Volte um lance.'**
  String get poucasPartidasVolte;

  /// Embaixo das fichas; a quantidade sai em negrito (R09c).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade} {escala, select, milhao{de partidas} other{partidas}} {onde} · etapa {etapa}, {lances, plural, =1{1 lance} other{uns {lances} lances}}'**
  String partidasDaPosicao(
    String quantidade,
    String escala,
    String onde,
    int etapa,
    int lances,
  );

  /// No meio de partidasDaPosicao (R09c).
  ///
  /// In pt, this message translates to:
  /// **'na sua faixa'**
  String get naSuaFaixa;

  /// No meio de partidasDaPosicao, sem rating escolhido (R09c).
  ///
  /// In pt, this message translates to:
  /// **'na faixa {faixa} do Lichess'**
  String naFaixaDe(String faixa);

  /// Quantidade de partidas (R09c).
  ///
  /// In pt, this message translates to:
  /// **'{quantos} mil'**
  String quantosMil(String quantos);

  /// Quantidade de partidas, menos de 2 milhões (R09c).
  ///
  /// In pt, this message translates to:
  /// **'{quantos} milhão'**
  String quantosMilhao(String quantos);

  /// Quantidade de partidas (R09c).
  ///
  /// In pt, this message translates to:
  /// **'{quantos} milhões'**
  String quantosMilhoes(String quantos);

  /// Item do "⋮" do estudo (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Montar daqui com ajuda'**
  String get montarDaquiComAjuda;

  /// Na tela do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Brancas, a partir de {lances}'**
  String brancasAPartirDe(String lances);

  /// Na tela do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Pretas, a partir de {lances}'**
  String pretasAPartirDe(String lances);

  /// Nas telas do rating e do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Brancas, da posição inicial'**
  String get brancasDaPosicaoInicial;

  /// Nas telas do rating e do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Pretas, da posição inicial'**
  String get pretasDaPosicaoInicial;

  /// Título da lista do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Falta resposta sua para'**
  String get faltaRespostaSua;

  /// Embaixo do título da lista do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Entre adversários {faixa} no Lichess.'**
  String entreAdversariosNoLichess(String faixa);

  /// Na lista do que falta, a própria posição de partida (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Esta posição'**
  String get estaPosicao;

  /// Chance de uma posição, na lista do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'{quantas} em 100'**
  String tantasEmCem(int quantas);

  /// Embaixo da lista do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'E outras, menos comuns.'**
  String get outrasMenosComuns;

  /// Embaixo da lista do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'E outras, menos comuns, na etapa {etapa}.'**
  String outrasNaEtapa(int etapa);

  /// Embaixo da lista do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'E outras, menos comuns, nas etapas {uma} e {outra}.'**
  String outrasNasEtapas(int uma, int outra);

  /// Quadro com cadeado, na tela do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'O que você já guardou não muda. O app só acrescenta lances.'**
  String get oQueGuardouNaoMuda;

  /// Botão da tela do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{Começar: etapa {etapa}, 1 lance} other{Começar: etapa {etapa}, uns {quantidade} lances}}'**
  String comecarNaEtapa(int quantidade, int etapa);

  /// No lugar da lista do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Nada falta aqui: você já tem resposta para o que aparece em 1 de cada {quantas} partidas ou mais, entre adversários {faixa} no Lichess.'**
  String nadaFaltaAqui(int quantas, String faixa);

  /// No lugar da lista do que falta (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Poucas partidas daqui na sua faixa: o app não tem o que sugerir.'**
  String get poucasPartidasDaqui;

  /// No fim da etapa, num repertório que já existia (R09c).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} lances novos} =1{1 lance novo} other{{quantidade} lances novos}}'**
  String lancesNovos(int quantidade);

  /// Título da explicação e dica do "?" da montagem (R09c).
  ///
  /// In pt, this message translates to:
  /// **'O que cada coisa quer dizer'**
  String get oQueCadaCoisaQuerDizer;

  /// Explicação da etiqueta "Teoria" (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Está nas listas de aberturas ou é repetido por mestres.'**
  String get teoriaTexto;

  /// Explicação da etiqueta "Mais jogado" (R09c).
  ///
  /// In pt, this message translates to:
  /// **'O lance mais comum aqui, na sua faixa de rating.'**
  String get maisJogadoTexto;

  /// Explicação da etiqueta "Máquina" (R09c).
  ///
  /// In pt, this message translates to:
  /// **'O melhor lance do Stockfish.'**
  String get maquinaTexto;

  /// Item da explicação das sugestões (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Avaliação'**
  String get avaliacaoNome;

  /// Explicação da caixa da avaliação (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Em peões. + é bom para as brancas; −, para as pretas.'**
  String get avaliacaoTexto;

  /// Item da explicação das sugestões (R09c).
  ///
  /// In pt, this message translates to:
  /// **'Quanto é jogado'**
  String get quantoEJogado;

  /// Explicação da porcentagem (R09c).
  ///
  /// In pt, this message translates to:
  /// **'De cada 100 partidas nesta posição, {quantas} seguiram por aqui.'**
  String quantoEJogadoTexto(int quantas);

  /// Seção de Configurações das partidas online (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Minhas partidas'**
  String get minhasPartidas;

  /// Botão da barra de baixo e título da aba (C02d).
  ///
  /// In pt, this message translates to:
  /// **'Analisar'**
  String get analise;

  /// "300 partidas" (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} partidas} =1{1 partida} other{{quantidade} partidas}}'**
  String contagemDePartidas(int quantidade);

  /// Nome do site (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Chess.com'**
  String get chessCom;

  /// Nome do site (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Lichess'**
  String get lichess;

  /// Tela das contas (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Ponha o seu nome de usuário. O app vê as suas aberturas, até onde vai a teoria e onde você sai do repertório.'**
  String get contasTexto;

  /// Dentro do campo vazio de uma conta (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Opcional'**
  String get opcional;

  /// Tela das contas (C02a).
  ///
  /// In pt, this message translates to:
  /// **'As últimas 300 partidas valendo rating: blitz, rápidas e clássicas.'**
  String get contasQuais;

  /// Quadro do cadeado, na tela das contas (C02a).
  ///
  /// In pt, this message translates to:
  /// **'O app envia só o nome de usuário e baixa partidas que já são públicas. Elas ficam no seu aparelho, sem o nome dos adversários.'**
  String get contasPrivacidade;

  /// Tela das contas (C02a).
  ///
  /// In pt, this message translates to:
  /// **'O iCheckmate não é ligado ao Chess.com nem ao Lichess.'**
  String get contasSemLigacao;

  /// Botão da tela das contas (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Buscar partidas'**
  String get buscarPartidas;

  /// Erro no campo da conta (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Use só letras, números, _ e -.'**
  String get contaInvalida;

  /// Erro no campo da conta, ou aviso no resumo (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Não existe esse nome no {site}.'**
  String contaNaoExiste(String site);

  /// Andamento da busca (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Buscando no {site}'**
  String buscandoNo(String site);

  /// Andamento da busca (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{quantas} de {limite} partidas'**
  String tantasDe(String quantas, int limite);

  /// Dois trechos na mesma linha: "Novembro · 180 de 300 partidas" (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{um} · {outro}'**
  String juntos(String um, String outro);

  /// mes: "m1" a "m12" (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{mes, select, m1{Janeiro} m2{Fevereiro} m3{Março} m4{Abril} m5{Maio} m6{Junho} m7{Julho} m8{Agosto} m9{Setembro} m10{Outubro} m11{Novembro} other{Dezembro}}'**
  String mesPorExtenso(String mes);

  /// Embaixo da barra do mês; mes: "m1" a "m12" (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{mes, select, m1{jan} m2{fev} m3{mar} m4{abr} m5{mai} m6{jun} m7{jul} m8{ago} m9{set} m10{out} m11{nov} other{dez}}'**
  String mesCurto(String mes);

  /// Dica do ícone de atualizar, no resumo (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Atualizar as partidas'**
  String get atualizarPartidas;

  /// Dica do ícone das contas, no resumo, e item de Configurações (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Suas contas'**
  String get suasContas;

  /// No alto das duas telas, com o limite cheio (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Suas {quantidade} partidas mais recentes'**
  String suasPartidasMaisRecentes(int quantidade);

  /// No alto das duas telas, com menos que o limite (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{Sua única partida} other{Suas {quantidade} partidas}}'**
  String suasPartidas(int quantidade);

  /// "210 do Chess.com", no alto das duas telas (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade} do {site}'**
  String tantasDoSite(int quantidade, String site);

  /// No alto das duas telas, com partidas de um site só (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Todas do {site}'**
  String todasDoSite(String site);

  /// "15/10 a 27/12", no alto das duas telas (C02a, C02b5).
  ///
  /// In pt, this message translates to:
  /// **'{de} a {ate}'**
  String periodoDasPartidas(String de, String ate);

  /// O resumo enquanto os cálculos não chegam (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Preparando o resumo…'**
  String get preparandoOResumo;

  /// Cartão do resumo (C02a).
  ///
  /// In pt, this message translates to:
  /// **'RESULTADO'**
  String get partidasResultado;

  /// Ao lado da porcentagem grande (C02a).
  ///
  /// In pt, this message translates to:
  /// **'dos pontos'**
  String get dosPontos;

  /// Uma abertura; quanto é o porCento (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{quanto} dos pontos'**
  String quantoDosPontos(String quanto);

  /// Legenda da barra do resultado (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} vitórias} =1{1 vitória} other{{quantidade} vitórias}}'**
  String contagemDeVitorias(int quantidade);

  /// Legenda da barra do resultado (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} empates} =1{1 empate} other{{quantidade} empates}}'**
  String contagemDeEmpates(int quantidade);

  /// Legenda da barra do resultado (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} derrotas} =1{1 derrota} other{{quantidade} derrotas}}'**
  String contagemDeDerrotas(int quantidade);

  /// No lugar da porcentagem de uma cor sem partidas (C02a).
  ///
  /// In pt, this message translates to:
  /// **'–'**
  String get semPontos;

  /// Cartão do resumo (C02a).
  ///
  /// In pt, this message translates to:
  /// **'SUAS ABERTURAS'**
  String get suasAberturasTitulo;

  /// Título da tela (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Suas aberturas'**
  String get suasAberturas;

  /// Botão do cartão SUAS ABERTURAS (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Ver todas'**
  String get verTodas;

  /// Veredito de uma abertura com menos de 30 partidas (C02a).
  ///
  /// In pt, this message translates to:
  /// **'poucas partidas'**
  String get poucasPartidas;

  /// Veredito no resumo (C02a).
  ///
  /// In pt, this message translates to:
  /// **'na média'**
  String get naMedia;

  /// Veredito no resumo (C02a).
  ///
  /// In pt, this message translates to:
  /// **'acima da média'**
  String get acimaDaMedia;

  /// Veredito no resumo (C02a).
  ///
  /// In pt, this message translates to:
  /// **'abaixo da média'**
  String get abaixoDaMedia;

  /// Veredito na lista e nas variantes (C02a).
  ///
  /// In pt, this message translates to:
  /// **'na sua média'**
  String get naSuaMedia;

  /// Veredito na lista e nas variantes (C02a).
  ///
  /// In pt, this message translates to:
  /// **'acima da sua média'**
  String get acimaDaSuaMedia;

  /// Veredito na lista e nas variantes (C02a).
  ///
  /// In pt, this message translates to:
  /// **'abaixo da sua média'**
  String get abaixoDaSuaMedia;

  /// Veredito numa abertura; media é o porCento (C02a).
  ///
  /// In pt, this message translates to:
  /// **'na sua média de {cor, select, brancas{brancas} other{pretas}} ({media})'**
  String naSuaMediaDe(String cor, String media);

  /// Veredito numa abertura (C02a).
  ///
  /// In pt, this message translates to:
  /// **'acima da sua média de {cor, select, brancas{brancas} other{pretas}} ({media})'**
  String acimaDaSuaMediaDe(String cor, String media);

  /// Veredito numa abertura (C02a).
  ///
  /// In pt, this message translates to:
  /// **'abaixo da sua média de {cor, select, brancas{brancas} other{pretas}} ({media})'**
  String abaixoDaSuaMediaDe(String cor, String media);

  /// Cartão do resumo (C02a).
  ///
  /// In pt, this message translates to:
  /// **'RELÓGIO'**
  String get partidasRelogio;

  /// Frase do relógio (C02a).
  ///
  /// In pt, this message translates to:
  /// **'1 em cada {quantas} derrotas suas foi no tempo'**
  String umaEmCadaNoTempo(int quantas);

  /// Frase do relógio, fora de "1 em cada 2" a "1 em cada 10" (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{noTempo, plural, =1{1 das suas {derrotas} derrotas foi no tempo} other{{noTempo} das suas {derrotas} derrotas foram no tempo}}'**
  String derrotasNoTempo(int noTempo, int derrotas);

  /// Frase do relógio (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Sua única derrota foi no tempo'**
  String get unicaDerrotaNoTempo;

  /// Frase do relógio (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma derrota sua foi no tempo'**
  String get nenhumaDerrotaNoTempo;

  /// Barra da pessoa (C02a).
  ///
  /// In pt, this message translates to:
  /// **'você'**
  String get relogioVoce;

  /// Barra dos adversários (C02a).
  ///
  /// In pt, this message translates to:
  /// **'eles'**
  String get relogioEles;

  /// Par de barras do relógio (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Derrotas no tempo, em cada 100 derrotas'**
  String get noTempoEmCada100;

  /// Par de barras do relógio (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Tempo por lance'**
  String get tempoPorLance;

  /// Par de barras do relógio (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Tempo por lance, nos 10 primeiros'**
  String get tempoNosPrimeiros;

  /// "7,6 s" (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{segundos} s'**
  String tempoEmSegundos(String segundos);

  /// Cartão do resumo (C02a).
  ///
  /// In pt, this message translates to:
  /// **'COMO VOCÊ PERDEU'**
  String get comoVocePerdeu;

  /// Como a pessoa perdeu (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Desistiu'**
  String get fimDesistiu;

  /// Como a pessoa perdeu (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Xeque-mate'**
  String get fimMate;

  /// Como a pessoa perdeu (C02a).
  ///
  /// In pt, this message translates to:
  /// **'No tempo'**
  String get fimNoTempo;

  /// Como a pessoa perdeu (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Saiu da partida'**
  String get fimSaiu;

  /// Como a pessoa perdeu (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Outro motivo'**
  String get fimOutro;

  /// No alto da lista das aberturas (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Sua média de {cor, select, brancas{brancas} other{pretas}}: {media} dos pontos, em {partidas}'**
  String suaMediaDe(String cor, String media, String partidas);

  /// Linha de uma abertura, na lista (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{partidas} · contra {rating}, em média'**
  String contraQuem(String partidas, String rating);

  /// Uma abertura (C02a).
  ///
  /// In pt, this message translates to:
  /// **'contra adversários de {rating}, em média'**
  String contraAdversarios(String rating);

  /// Uma abertura com partidas dos dois sites (C02a).
  ///
  /// In pt, this message translates to:
  /// **'contra {noChessCom} no Chess.com e {noLichess} no Lichess, em média'**
  String contraNosDois(String noChessCom, String noLichess);

  /// No fim da lista (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{E mais {quantidade} partidas em outras aberturas.} =1{E mais 1 partida em outras aberturas.} other{E mais {quantidade} partidas em outras aberturas.}}'**
  String maisEmOutrasAberturas(int quantidade);

  /// A lista de uma cor sem nenhuma linha (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Ainda não há abertura com 3 partidas.'**
  String get semAberturaPropria;

  /// Cartão de uma abertura (C02a).
  ///
  /// In pt, this message translates to:
  /// **'TEORIA'**
  String get partidasTeoria;

  /// Ao lado do número grande (C02a).
  ///
  /// In pt, this message translates to:
  /// **'lances de teoria por partida, em média'**
  String get lancesDeTeoria;

  /// suas é o contagemDePartidas (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Quem sai da teoria primeiro: você em {suas}, o adversário em {dele}.'**
  String quemSaiPrimeiro(String suas, int dele);

  /// Cartão de uma abertura (C02a).
  ///
  /// In pt, this message translates to:
  /// **'VARIANTES'**
  String get partidasVariantes;

  /// No fim das variantes (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{E mais {quantidade} partidas em outras variantes.} =1{E mais 1 partida em outras variantes.} other{E mais {quantidade} partidas em outras variantes.}}'**
  String maisEmOutrasVariantes(int quantidade);

  /// Título de aviso da busca (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Sem internet'**
  String get avisoSemInternet;

  /// Sem internet, com partidas guardadas (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Ficam as partidas já baixadas, até {data}. Tente de novo mais tarde.'**
  String avisoFicamAsBaixadas(String data);

  /// Sem internet, sem partidas guardadas (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Confira a conexão e tente de novo.'**
  String get avisoConfiraAConexao;

  /// Título de aviso da busca (C02a).
  ///
  /// In pt, this message translates to:
  /// **'O site pediu para esperar'**
  String get avisoEsperar;

  /// Aviso da busca (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Tente de novo em alguns minutos.'**
  String get avisoEsperarTexto;

  /// Título de aviso da busca (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma partida nova'**
  String get avisoNenhumaNova;

  /// Só com conta do Chess.com (C02a).
  ///
  /// In pt, this message translates to:
  /// **'O Chess.com pode levar até 12 horas para mostrar as últimas.'**
  String get avisoNenhumaNovaTexto;

  /// Título de aviso da busca (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma partida para avaliar'**
  String get avisoNenhumaServe;

  /// Aviso da busca (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Contam as que valem rating: blitz, rápidas e clássicas.'**
  String get avisoNenhumaServeTexto;

  /// Título de aviso da busca (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível buscar agora'**
  String get avisoFalhou;

  /// Aviso da busca (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Tente de novo mais tarde.'**
  String get avisoFalhouTexto;

  /// "Lichess: Sem internet" e "Lichess: nome" (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{site}: {texto}'**
  String noSite(String site, String texto);

  /// Embaixo de "Suas contas", em Configurações (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma conta'**
  String get nenhumaConta;

  /// Item de Configurações (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Apagar contas e partidas'**
  String get apagarContas;

  /// Embaixo de "Apagar contas e partidas" (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{partidas} neste aparelho'**
  String partidasNoAparelho(String partidas);

  /// Embaixo de "Apagar contas e partidas", sem partidas (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma partida neste aparelho'**
  String get nenhumaPartidaNoAparelho;

  /// Título da confirmação (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Apagar contas e partidas?'**
  String get apagarContasPergunta;

  /// Texto da confirmação (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Os nomes, as partidas e a análise delas saem deste aparelho. Suas contas nos sites não mudam.'**
  String get apagarContasTexto;

  /// Aviso em Configurações, depois da busca (C02a).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{{quantidade} partidas prontas. Veja em Analisar.} =1{1 partida pronta. Veja em Analisar.} other{{quantidade} partidas prontas. Veja em Analisar.}}'**
  String partidasProntas(int quantidade);

  /// Aviso em Configurações, depois da busca (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma partida nova.'**
  String get nenhumaPartidaNova;

  /// Área do Diagnóstico (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Partidas'**
  String get areaPartidas;

  /// Ação do Diagnóstico (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Ao buscar as partidas'**
  String get acaoBuscarPartidas;

  /// Ação do Diagnóstico (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Ao ler as partidas guardadas'**
  String get acaoLerPartidas;

  /// Ação do Diagnóstico (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Ao guardar as partidas'**
  String get acaoGravarPartidas;

  /// Ação do Diagnóstico (C02a).
  ///
  /// In pt, this message translates to:
  /// **'Ao apagar as contas e as partidas'**
  String get acaoApagarPartidas;

  /// Título do cartão, no resumo das partidas (C03).
  ///
  /// In pt, this message translates to:
  /// **'SEU REPERTÓRIO NAS PARTIDAS'**
  String get repertorioNasPartidas;

  /// No cartão, enquanto a 1ª comparação não chega (C03).
  ///
  /// In pt, this message translates to:
  /// **'Comparando com os seus repertórios…'**
  String get comparandoComOsRepertorios;

  /// No cartão, antes da barra (C03).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{1 partida passou por um repertório seu. Quem saiu dele primeiro:} other{{quantidade} partidas passaram por um repertório seu. Quem saiu dele primeiro:}}'**
  String partidasPassaram(int quantidade);

  /// Linha do cartão, com o número à direita (C03).
  ///
  /// In pt, this message translates to:
  /// **'você'**
  String get saiuVoce;

  /// Linha do cartão, com o número à direita (C03).
  ///
  /// In pt, this message translates to:
  /// **'o adversário, sem resposta sua guardada'**
  String get saiuAdversario;

  /// Linha do cartão, com o número à direita (C03).
  ///
  /// In pt, this message translates to:
  /// **'ninguém: a linha acabou'**
  String get saiuNinguem;

  /// Botão do cartão (C03).
  ///
  /// In pt, this message translates to:
  /// **'Ver as posições'**
  String get verAsPosicoes;

  /// Linha do cartão que abre "Onde você demorou" (C03).
  ///
  /// In pt, this message translates to:
  /// **'Você acertou, mas demorou'**
  String get acertouMasDemorou;

  /// Embaixo de "Você acertou, mas demorou" (C03).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{em 1 posição do repertório} other{em {quantidade} posições do repertório}}'**
  String emPosicoesDoRepertorio(int quantidade);

  /// No cartão, sem nenhuma partida comparada (C03).
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma partida passou por um repertório seu. Monte um a partir das aberturas que você mais joga.'**
  String get nenhumaPassou;

  /// Botão do cartão sem nenhuma partida comparada (C03).
  ///
  /// In pt, this message translates to:
  /// **'Ver as aberturas'**
  String get verAsAberturas;

  /// Título da lista (C03).
  ///
  /// In pt, this message translates to:
  /// **'Fora do repertório'**
  String get foraDoRepertorio;

  /// Botão de uma abertura, com o número de posições (C03).
  ///
  /// In pt, this message translates to:
  /// **'Fora do repertório ({quantidade})'**
  String foraDoRepertorioTantas(int quantidade);

  /// Aba da lista, com o número de posições (C03).
  ///
  /// In pt, this message translates to:
  /// **'Você saiu ({quantidade})'**
  String voceSaiuTantas(int quantidade);

  /// Aba da lista, com o número de posições (C03).
  ///
  /// In pt, this message translates to:
  /// **'O adversário saiu ({quantidade})'**
  String adversarioSaiuTantas(int quantidade);

  /// Embaixo das abas, na lista aberta de uma abertura (C03).
  ///
  /// In pt, this message translates to:
  /// **'Só as partidas de {abertura}'**
  String soAsPartidasDe(String abertura);

  /// Botão no fim da lista (C03).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{Mostrar a de uma partida só} other{Mostrar as {quantidade} de uma partida só}}'**
  String mostrarAsDeUmaSo(int quantidade);

  /// Aba vazia (C03).
  ///
  /// In pt, this message translates to:
  /// **'Você não saiu do repertório em nenhuma partida.'**
  String get voceNaoSaiu;

  /// Aba vazia (C03).
  ///
  /// In pt, this message translates to:
  /// **'Nenhum adversário saiu dos seus repertórios.'**
  String get nenhumAdversarioSaiu;

  /// Dois lances guardados na mesma posição: "3… c5 ou Nf6" (C03).
  ///
  /// In pt, this message translates to:
  /// **'{um} ou {outro}'**
  String umOuOutro(String um, String outro);

  /// Um lance e mais de um além dele: "3… c5 e outros" (C03).
  ///
  /// In pt, this message translates to:
  /// **'{um} e outros'**
  String umEOutros(String um);

  /// Num item da lista: "7 partidas · última 14/12" (C03).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{1 partida · {data}} other{{quantidade} partidas · última {data}}}'**
  String partidasEAUltima(int quantidade, String data);

  /// Linha da posição que abre a lista das partidas (C03).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{Ver a partida} other{Ver as {quantidade} partidas}}'**
  String verAsPartidas(int quantidade);

  /// Embaixo de "Ver as 7 partidas" (C03).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{em {data}} other{a última em {data}}}'**
  String quandoFoiAUltima(int quantidade, String data);

  /// Botão da posição (C03).
  ///
  /// In pt, this message translates to:
  /// **'Treinar daqui'**
  String get treinarDaqui;

  /// Na posição em que o adversário saiu; o lance fica em negrito (C03).
  ///
  /// In pt, this message translates to:
  /// **'{lado, select, brancas{As brancas} other{As pretas}} jogaram {lance}, e o seu repertório não tem resposta.'**
  String ladoJogouSemResposta(String lado, String lance);

  /// No alto da lista das partidas (C03).
  ///
  /// In pt, this message translates to:
  /// **'{lado, select, brancas{As brancas} other{As pretas}} jogaram {lance}.'**
  String ladoJogou(String lado, String lance);

  /// Num item, com respostas diferentes à mesma posição (C03).
  ///
  /// In pt, this message translates to:
  /// **'você jogou {lance} e outros'**
  String voceJogouEOutros(String lance);

  /// Um lance e em quantas partidas: "4… Nc6 em 4" (C03).
  ///
  /// In pt, this message translates to:
  /// **'{lance} em {quantidade}'**
  String lanceEmTantas(String lance, int quantidade);

  /// "você jogou 4… Nc6 em 4 e 4… e6 em 2" (C03).
  ///
  /// In pt, this message translates to:
  /// **'você jogou {um} e {outro}'**
  String voceJogouOsDois(String um, String outro);

  /// "você jogou 4… Nc6 em 4, 4… e6 em 2 e outros em 1" (C03).
  ///
  /// In pt, this message translates to:
  /// **'você jogou {um}, {outro} e outros em {quantidade}'**
  String voceJogouEOutrosEm(String um, String outro, int quantidade);

  /// No alto da lista das partidas (C03).
  ///
  /// In pt, this message translates to:
  /// **'Você jogou {jogado}, e o repertório tem {guardado}.'**
  String voceJogouEORepertorioTem(String jogado, String guardado);

  /// No alto da lista das partidas em que a pessoa demorou (C03).
  ///
  /// In pt, this message translates to:
  /// **'Você jogou {lance}.'**
  String voceJogouOLance(String lance);

  /// Quando a partida foi: "14/12, 21:40" (C03).
  ///
  /// In pt, this message translates to:
  /// **'{dia}, {hora}'**
  String diaEHora(String dia, String hora);

  /// "Blitz 5 min" (C03).
  ///
  /// In pt, this message translates to:
  /// **'{ritmo, select, blitz{Blitz} rapida{Rápida} other{Clássica}} {tempo}'**
  String ritmoETempo(String ritmo, String tempo);

  /// O tempo de uma partida sem acréscimo (C03).
  ///
  /// In pt, this message translates to:
  /// **'{minutos} min'**
  String tempoEmMinutos(int minutos);

  /// O tempo de uma partida: "3+2" (C03).
  ///
  /// In pt, this message translates to:
  /// **'{inicial}+{acrescimo}'**
  String tempoComAcrescimo(String inicial, int acrescimo);

  /// Como a partida acabou (C03).
  ///
  /// In pt, this message translates to:
  /// **'{fim, select, desistencia{desistência} mate{xeque-mate} tempo{no tempo} saiu{abandono} empate{empate} other{outro motivo}}'**
  String acabouComo(String fim);

  /// O rating do adversário de uma partida (C03).
  ///
  /// In pt, this message translates to:
  /// **'contra {rating}'**
  String contraORating(int rating);

  /// Na bolinha da partida: vitória, empate ou derrota (C03).
  ///
  /// In pt, this message translates to:
  /// **'{resultado, select, vitoria{V} empate{E} other{D}}'**
  String letraDoResultado(String resultado);

  /// A bolinha da partida, para o leitor de tela (C03).
  ///
  /// In pt, this message translates to:
  /// **'{resultado, select, vitoria{Vitória} empate{Empate} other{Derrota}}'**
  String nomeDoResultado(String resultado);

  /// Título da lista (C03).
  ///
  /// In pt, this message translates to:
  /// **'Onde você demorou'**
  String get ondeVoceDemorou;

  /// Um tempo em segundos inteiros (C03).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{menos de 1 s} other{{quantidade} s}}'**
  String tantosSegundos(int quantidade);

  /// No alto de "Onde você demorou", com um ritmo só (C03).
  ///
  /// In pt, this message translates to:
  /// **'Você jogou o lance do repertório, mas pensou mais que o triplo do seu normal, que é de {tempo} por lance.'**
  String demorouMaisQueONormal(String tempo);

  /// No alto de "Onde você demorou", com mais de um ritmo (C03).
  ///
  /// In pt, this message translates to:
  /// **'Você jogou o lance do repertório, mas pensou mais que o triplo do seu normal para o ritmo da partida.'**
  String get demorouMaisQueONormalDoRitmo;

  /// A mediana do tempo numa posição: "14 s, em geral" (C03).
  ///
  /// In pt, this message translates to:
  /// **'{tempo}, em geral'**
  String tempoEmGeral(String tempo);

  /// Embaixo do tempo, na posição (C03).
  ///
  /// In pt, this message translates to:
  /// **'o seu normal no repertório é {tempo}'**
  String oSeuNormalE(String tempo);

  /// Depois do lance, na posição em que a pessoa demorou (C03).
  ///
  /// In pt, this message translates to:
  /// **'o do seu repertório, e você jogou'**
  String get doRepertorioEVoceJogou;

  /// No lugar de como a partida acabou (C03).
  ///
  /// In pt, this message translates to:
  /// **'pensou {tempo}'**
  String pensouTanto(String tempo);

  /// Botão do fim da etapa da montagem aberta de uma posição das partidas (C03).
  ///
  /// In pt, this message translates to:
  /// **'Voltar às partidas'**
  String get voltarAsPartidas;

  /// Ação do Diagnóstico (C03).
  ///
  /// In pt, this message translates to:
  /// **'Ao comparar as partidas com os repertórios'**
  String get acaoCompararComRepertorio;

  /// Ação do Diagnóstico (C03).
  ///
  /// In pt, this message translates to:
  /// **'Ao abrir uma partida no site'**
  String get acaoAbrirPartida;

  /// A avaliação de antes e a de depois do lance, com sinal (R09d).
  ///
  /// In pt, this message translates to:
  /// **'{antes} → {depois}'**
  String antesEDepois(String antes, String depois);

  /// No aviso do lance ruim: "Avaliação: −0.1 → +0.7" (R09d).
  ///
  /// In pt, this message translates to:
  /// **'Avaliação: {perda}'**
  String avaliacaoDoLance(String perda);

  /// No aviso do lance ruim, no lugar da avaliação (R09d).
  ///
  /// In pt, this message translates to:
  /// **'Leva mate'**
  String get avisoLevaMate;

  /// No aviso do lance ruim, no lugar da avaliação (R09d).
  ///
  /// In pt, this message translates to:
  /// **'Perde o mate'**
  String get avisoPerdeOMate;

  /// Título do aviso do lance ruim (R09d).
  ///
  /// In pt, this message translates to:
  /// **'{lance} não é recomendado.'**
  String naoERecomendado(String lance);

  /// No aviso do lance ruim, antes das sugestões (R09d).
  ///
  /// In pt, this message translates to:
  /// **'Nada foi gravado. Melhores aqui:'**
  String get nadaFoiGravadoMelhores;

  /// A pergunta de um lance que não estava à vista, em negrito (R09d).
  ///
  /// In pt, this message translates to:
  /// **'Este lance não estava à vista nas sugestões.'**
  String get naoEstavaAVista;

  /// No lugar de naoEstavaAVista, com a falha do Stockfish (R09d).
  ///
  /// In pt, this message translates to:
  /// **'Sem o Stockfish agora: este lance não foi conferido.'**
  String get esteLanceNaoFoiConferido;

  /// A pergunta de um lance que não estava à vista (R09d).
  ///
  /// In pt, this message translates to:
  /// **'Quer guardar no repertório?'**
  String get querGuardarNoRepertorio;

  /// A parte em negrito de agoraOutraLinha (R09d).
  ///
  /// In pt, this message translates to:
  /// **'outra linha'**
  String get outraLinha;

  /// A próxima pergunta é de outro lugar do repertório (R09d).
  ///
  /// In pt, this message translates to:
  /// **'Agora, outra linha.'**
  String get agoraOutraLinha;

  /// A próxima pergunta vem depois do lance guardado, mais adiante (R09d).
  ///
  /// In pt, this message translates to:
  /// **'Mais adiante, nesta linha.'**
  String get maisAdianteNestaLinha;

  /// Enquanto a peça do adversário anda (R09d).
  ///
  /// In pt, this message translates to:
  /// **'As brancas jogam…'**
  String get asBrancasJogam;

  /// Enquanto a peça do adversário anda (R09d).
  ///
  /// In pt, this message translates to:
  /// **'As pretas jogam…'**
  String get asPretasJogam;

  /// Embaixo do nome do repertório, no treino: "Treino · Repertório inteiro" (T03b).
  ///
  /// In pt, this message translates to:
  /// **'Treino · {tipo}'**
  String treinoETipo(String tipo);

  /// Tipo do treino que sai de "Repetir os N" (T03b).
  ///
  /// In pt, this message translates to:
  /// **'Repetição'**
  String get repeticao;

  /// Seção de Configurações (TEC-07).
  ///
  /// In pt, this message translates to:
  /// **'Aparência'**
  String get aparencia;

  /// Item de Configurações (TEC-07).
  ///
  /// In pt, this message translates to:
  /// **'Tema'**
  String get tema;

  /// Embaixo de "Tema" (TEC-07).
  ///
  /// In pt, this message translates to:
  /// **'De fábrica, claro.'**
  String get temaSubtitulo;

  /// Opção do tema (TEC-07).
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get temaClaro;

  /// Opção do tema (TEC-07).
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get temaEscuro;

  /// Opção do tema (TEC-07).
  ///
  /// In pt, this message translates to:
  /// **'Igual ao celular'**
  String get temaDoCelular;

  /// Diagnóstico (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Ao ler a análise das partidas'**
  String get acaoLerAnalise;

  /// Diagnóstico (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Ao guardar a análise das partidas'**
  String get acaoGravarAnalise;

  /// Diagnóstico (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Ao apagar a análise das partidas'**
  String get acaoApagarAnalise;

  /// Diagnóstico (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Ao abrir a tabela por rating'**
  String get acaoAbrirTabelaDeNiveis;

  /// Título da tela (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Análise completa'**
  String get analiseCompleta;

  /// Cartão no resumo das partidas (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'ANÁLISE COMPLETA'**
  String get analiseCompletaTitulo;

  /// 1ª linha do cartão (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Avaliação detalhada do seu perfil'**
  String get analiseDoPerfil;

  /// 2ª linha do cartão, antes de começar (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Análise em profundidade com o Stockfish'**
  String get analiseEmProfundidade;

  /// 2ª linha do cartão, com a análise em curso (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Analisando: {vistas} de {total} partidas'**
  String analisandoPartidas(int vistas, int total);

  /// No cartão e no quadro do alto (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Parado em {vistas} de {total} partidas'**
  String analiseParadaEm(int vistas, int total);

  /// Quadro do alto, com a análise em curso (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'{vistas} de {total} partidas'**
  String partidasVistas(int vistas, int total);

  /// Quadro de antes de começar (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'O Stockfish olha cada lance, seu e do adversário, e mostra em que parte do jogo você está melhor ou pior que gente do seu rating.'**
  String get analiseResumo;

  /// Quadro de antes de começar (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Cerca de {minutos} minutos.'**
  String analiseCercaDe(int minutos);

  /// Quadro de antes de começar (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Menos de 1 minuto.'**
  String get analiseMenosDeUmMinuto;

  /// Quadro de antes de começar (C02b3).
  ///
  /// In pt, this message translates to:
  /// **'Pode sair do app. A análise continua em segundo plano, até com a tela apagada.'**
  String get analisePodeSair;

  /// Quadro de antes de começar (C02b3).
  ///
  /// In pt, this message translates to:
  /// **'O celular avisa quando terminar. Enquanto isso, uma notificação mostra o andamento.'**
  String get analiseAvisaNoFim;

  /// Quadro de antes de começar (C02b3).
  ///
  /// In pt, this message translates to:
  /// **'Dá para parar e continuar depois. Fechar o app na lista de recentes também para a análise; nada se perde.'**
  String get analiseDaParaParar;

  /// Quadro de antes de começar (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Começa pelas partidas mais novas, e o seu nível aparece no caminho.'**
  String get analiseDasMaisNovas;

  /// Quadro de antes de começar (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Fica tudo no aparelho, sem internet.'**
  String get analiseNoAparelho;

  /// Análise rodando, com o serviço do Android ligado (C02b3). falta: faltamUnsMinutos ou faltaMenosDeUmMinuto.
  ///
  /// In pt, this message translates to:
  /// **'{falta}. Pode sair do app.'**
  String faltaEPodeSair(String falta);

  /// Notificação do andamento da análise (C02b3).
  ///
  /// In pt, this message translates to:
  /// **'Analisando as suas partidas'**
  String get notificacaoAnalisando;

  /// Notificação do andamento da análise (C02b3).
  ///
  /// In pt, this message translates to:
  /// **'{vistas} de {total} · faltam uns {minutos} minutos'**
  String notificacaoFaltamMinutos(int vistas, int total, int minutos);

  /// Notificação do andamento da análise (C02b3).
  ///
  /// In pt, this message translates to:
  /// **'{vistas} de {total} · falta menos de 1 minuto'**
  String notificacaoFaltaPouco(int vistas, int total);

  /// Notificação do fim da análise, com o app fora da tela (C02b3).
  ///
  /// In pt, this message translates to:
  /// **'Análise pronta'**
  String get notificacaoPronta;

  /// Notificação do fim da análise, sem a tabela por rating (C02b3).
  ///
  /// In pt, this message translates to:
  /// **'Abra o app para ver os seus números.'**
  String get notificacaoProntaSemFrases;

  /// Notificação de quando a análise para sem a pessoa pedir (C02b3).
  ///
  /// In pt, this message translates to:
  /// **'A análise parou em {vistas} de {total}'**
  String notificacaoParou(int vistas, int total);

  /// Notificação de quando a análise para sem a pessoa pedir (C02b3).
  ///
  /// In pt, this message translates to:
  /// **'Nada se perdeu. Abra o app para continuar.'**
  String get notificacaoParouTexto;

  /// Nome do canal de notificação nas configurações do Android (C02b3).
  ///
  /// In pt, this message translates to:
  /// **'Andamento da análise'**
  String get canalDoAndamento;

  /// Nome do canal de notificação nas configurações do Android (C02b3).
  ///
  /// In pt, this message translates to:
  /// **'Análise pronta'**
  String get canalDaPronta;

  /// Diagnóstico (C02b3).
  ///
  /// In pt, this message translates to:
  /// **'Ao analisar em segundo plano'**
  String get acaoAnalisarEmSegundoPlano;

  /// Botão do quadro das partidas novas (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Analisar'**
  String get analisarNovas;

  /// Quadro do alto (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{1 partida nova} other{{quantidade} partidas novas}}'**
  String partidasNovasPorVer(int quantidade);

  /// Quanto demoram as partidas novas (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Uns {minutos} minutos'**
  String unsMinutos(int minutos);

  /// Quadro do alto, com menos de 20 (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =0{Nenhuma partida} =1{Só 1 partida} other{Só {quantidade} partidas}}'**
  String soTantasPartidas(int quantidade);

  /// Quadro do alto, com menos de 20 (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'A análise começa com {minimo}. Jogue mais e toque em atualizar, em Analisar.'**
  String analiseComecaCom(int minimo);

  /// A tabela por rating não abriu (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir a comparação por rating.'**
  String get semComparacaoPorRating;

  /// A tabela por rating não abriu (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Os seus números continuam aqui, sem a comparação.'**
  String get semComparacaoPorRatingTexto;

  /// No alto da análise pronta; periodo é o periodoDasPartidas, e quando, hoje, 10:40 (C02b2, C02b5).
  ///
  /// In pt, this message translates to:
  /// **'{periodo} · analisadas {quando}'**
  String analisadas(String periodo, String quando);

  /// Ratings em centenas (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'{de} a {ate}'**
  String faixaDeRatings(int de, int ate);

  /// Ratings em centenas (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'{ate} ou menos'**
  String faixaOuMenos(int ate);

  /// Ratings em centenas (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'{de} ou mais'**
  String faixaOuMais(int de);

  /// O que está entre ** fica em negrito; faixa é 1800 a 2000 (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Você joga a abertura como **alguém de {faixa}**.'**
  String fraseDaAbertura(String faixa);

  /// A abertura foge do normal e não há nível (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'A sua abertura está **{como}**.'**
  String fraseDaAberturaSemNivel(String como);

  /// O que está entre ** fica em negrito (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Você comete erros graves como **alguém de {faixa}**.'**
  String fraseDosErrosGraves(String faixa);

  /// Os erros graves fogem do normal e não há nível (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Em erros graves, você está **{como}**.'**
  String fraseDosErrosGravesSemNivel(String como);

  /// como é melhor que o normal ou pior que o normal (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'O seu meio-jogo está **{como}**.'**
  String fraseDoMeioJogo(String como);

  /// como é melhor que o normal ou pior que o normal (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Você pune os erros do adversário **{como}**.'**
  String fraseDePunir(String como);

  /// como é melhor que o normal ou pior que o normal (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'O seu final está **{como}**.'**
  String fraseDoFinal(String como);

  /// como é melhor que o normal ou pior que o normal (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Você converte vantagem **{como}**.'**
  String fraseDeConverter(String como);

  /// como é melhor que o normal ou pior que o normal (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Você salva posições perdidas **{como}**.'**
  String fraseDeSalvar(String como);

  /// como é melhor que o normal ou pior que o normal (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'O relógio está **{como}**.'**
  String fraseDoRelogio(String como);

  /// Nenhuma medida foge do normal (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Você joga **no nível do seu rating** em todas as partes.'**
  String get fraseNoNivel;

  /// Nenhuma medida, ou a do detalhe, tem casos que bastem (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Ainda são poucas partidas para comparar.'**
  String get frasePoucas;

  /// Nas frases e no leitor de tela (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'melhor que o normal'**
  String get melhorQueONormal;

  /// Lido pelo leitor de tela (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'no normal'**
  String get noNormal;

  /// Nas frases e no leitor de tela (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'pior que o normal'**
  String get piorQueONormal;

  /// Etiqueta do detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Melhor que o normal'**
  String get etiquetaMelhor;

  /// Etiqueta do detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'No normal'**
  String get etiquetaNormal;

  /// Etiqueta do detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Pior que o normal'**
  String get etiquetaPior;

  /// O cartão das medidas (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'VOCÊ E GENTE DO SEU RATING'**
  String get voceESeuRatingTitulo;

  /// O cartão das medidas, sem a tabela por rating (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'SEUS NÚMEROS'**
  String get seusNumerosTitulo;

  /// No alto do cartão das medidas (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Comparado com quem tem {rating} no Lichess, o seu rating.'**
  String comparadoCom(int rating);

  /// No alto do cartão das medidas, com o rating estimado pelo do Chess.com (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Comparado com quem tem {rating} no Lichess, o seu rating estimado.'**
  String comparadoComEstimado(int rating);

  /// Em cima da régua, à esquerda (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'pior'**
  String get legendaPior;

  /// Em cima da régua, no meio (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'normal'**
  String get legendaNormal;

  /// Em cima da régua, à direita (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'melhor'**
  String get legendaMelhor;

  /// 1º grupo de medidas (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Fases do jogo'**
  String get fasesDoJogo;

  /// 2º grupo de medidas (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Momentos que decidem'**
  String get momentosQueDecidem;

  /// Embaixo da régua; faixa é o faixaDeRatings, faixaOuMenos ou faixaOuMais (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Nível de {faixa}'**
  String nivelDe(String faixa);

  /// Detalhe de uma medida (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Na régua, a parte cinza é a margem: dentro dela, a diferença pode ser sorte.'**
  String get margemNaRegua;

  /// Nome da medida (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Abertura'**
  String get medidaAbertura;

  /// Nome da medida (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Erros graves'**
  String get medidaErrosGraves;

  /// Nome da medida (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Meio-jogo'**
  String get medidaMeioJogo;

  /// Nome da medida (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Final'**
  String get medidaFinal;

  /// Nome da medida (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Punir erros'**
  String get medidaPunir;

  /// Nome da medida (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Converter vantagem'**
  String get medidaConverter;

  /// Nome da medida (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Salvar posição perdida'**
  String get medidaSalvar;

  /// Nome da medida (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Relógio'**
  String get medidaRelogio;

  /// Depois do número da abertura, do meio-jogo e do final (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'erros em 100 lances'**
  String get unidadeErros;

  /// Depois do número (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'erros graves em 100 lances'**
  String get unidadeErrosGraves;

  /// Depois do número (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'de 100 erros punidos'**
  String get unidadePunir;

  /// Depois do número (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'de 100 partidas vencidas'**
  String get unidadeConverter;

  /// Depois do número (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'de 100 partidas salvas'**
  String get unidadeSalvar;

  /// Depois do número (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'de 100 com pouco tempo'**
  String get unidadeRelogio;

  /// Depois do número, na linha dos erros graves (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'em 100 lances'**
  String get unidadeCurtaDosErrosGraves;

  /// Depois do número, nas linhas de punir, converter e salvar (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'de 100'**
  String get unidadeCurtaDe100;

  /// 3,9 erros em 100 lances (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'{numero} {unidade}'**
  String numeroEUnidade(String numero, String unidade);

  /// Detalhe de uma medida com nível, fora do normal (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Você está jogando como alguém de {faixa} no Lichess.'**
  String jogandoComo(String faixa);

  /// Detalhe da abertura, no normal ou sem nível (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Gente do seu rating comete {numero} erros em 100 lances.'**
  String normalDaAbertura(String numero);

  /// Depois do normalDaAbertura, no normal (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Você está jogando a abertura como eles.'**
  String get aberturaComoEles;

  /// Detalhe dos erros graves, no normal ou sem nível (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Gente do seu rating comete {numero} erros graves em 100 lances.'**
  String normalDosErrosGraves(String numero);

  /// Depois do normalDosErrosGraves, no normal (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Você está como eles.'**
  String get errosGravesComoEles;

  /// Detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Você errou {x} dos {n} lances de meio-jogo.'**
  String contaDoMeioJogo(int x, int n);

  /// Detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Você errou {x} dos {n} lances de final.'**
  String contaDoFinal(int x, int n);

  /// Detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Você aproveitou {x} dos {n} erros graves do adversário.'**
  String contaDePunir(int x, int n);

  /// Detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Você venceu {x} das {n} partidas em que teve uma peça a mais.'**
  String contaDeConverter(int x, int n);

  /// Detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Você venceu ou empatou {x} das {n} partidas em que teve uma peça a menos.'**
  String contaDeSalvar(int x, int n);

  /// Detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Você jogou {x} dos {n} lances com pouco tempo.'**
  String contaDoRelogio(int x, int n);

  /// Detalhe do meio-jogo e do final (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Gente do seu rating erra {numero} de cada 100.'**
  String normalDeErrar(String numero);

  /// Detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Gente do seu rating aproveita {numero} de cada 100.'**
  String normalDePunir(String numero);

  /// Detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Gente do seu rating vence {numero} de cada 100.'**
  String normalDeConverter(String numero);

  /// Detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Gente do seu rating salva {numero} de cada 100.'**
  String normalDeSalvar(String numero);

  /// Detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Gente do seu rating joga {numero} de cada 100.'**
  String normalDoRelogio(String numero);

  /// Duas frases seguidas (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'{uma} {outra}'**
  String duasFrases(String uma, String outra);

  /// 2º cartão do detalhe da abertura (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'ERROS EM 100 LANCES, POR RATING'**
  String get errosPorRating;

  /// 2º cartão do detalhe dos erros graves (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'ERROS GRAVES EM 100 LANCES, POR RATING'**
  String get errosGravesPorRating;

  /// Embaixo das barras por rating (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Rating no Lichess, em blitz e rápidas.'**
  String get ratingEmBlitzERapidas;

  /// 2º cartão do detalhe do meio-jogo e do final (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'ERROS EM 100 LANCES'**
  String get em100Lances;

  /// 2º cartão do detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'ERROS PUNIDOS EM 100'**
  String get em100Punidos;

  /// 2º cartão do detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'EM 100 PARTIDAS COM VANTAGEM'**
  String get em100ComVantagem;

  /// 2º cartão do detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'EM 100 PARTIDAS PERDIDAS'**
  String get em100Perdidas;

  /// 2º cartão do detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'LANCES COM POUCO TEMPO, EM 100'**
  String get em100ComPoucoTempo;

  /// Rótulo da barra da pessoa (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'você'**
  String get voceNaBarra;

  /// Rótulo da outra barra (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'gente do seu rating'**
  String get genteDoSeuRating;

  /// 2º cartão do detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Com {n} lances, a margem é de {margem}.'**
  String margemDeLances(int n, String margem);

  /// 2º cartão do detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Com {n} partidas, a margem é de {margem}.'**
  String margemDePartidas(int n, String margem);

  /// 2º cartão do detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Com {n} erros graves, a margem é de {margem}.'**
  String margemDeErrosGraves(int n, String margem);

  /// Dentro da margem (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'A diferença de {diferenca} pode ser sorte.'**
  String diferencaPodeSerSorte(String diferenca);

  /// Dentro da margem, quando arredondada daria 0 (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'A diferença é menor que {quanto} e pode ser sorte.'**
  String diferencaMenorQue(String quanto);

  /// Fora da margem (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'A diferença de {diferenca} é maior que ela.'**
  String diferencaMaior(String diferenca);

  /// Fora da margem, com os dois números iguais depois de arredondar (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'A diferença é um pouco maior que ela.'**
  String get diferencaPoucoMaior;

  /// 3º cartão do detalhe (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'O QUE CONTA'**
  String get oQueConta;

  /// No que conta (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{1 lance} other{{quantidade} lances}}'**
  String lancesContados(int quantidade);

  /// No que conta (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{1 vez} other{{quantidade} vezes}}'**
  String vezesContadas(int quantidade);

  /// No que conta (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Erro é o lance que tira 10 pontos ou mais da sua chance de ganhar.'**
  String get oQueEErro;

  /// lances é o lancesContados (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Os seus 10 primeiros lances de cada partida: {lances}.'**
  String contaNaAbertura(String lances);

  /// lances é o lancesContados (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Do 11º lance até sobrarem 6 peças, sem contar peões e reis: {lances}.'**
  String contaNoMeioJogo(String lances);

  /// lances é o lancesContados (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Com 6 peças ou menos, sem contar peões e reis: {lances}.'**
  String contaNoFinal(String lances);

  /// lances é só o número (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Todos os seus lances: {lances}. Erro grave é o que tira 15 pontos ou mais da sua chance de ganhar.'**
  String contaNosErrosGraves(int lances);

  /// vezes é o vezesContadas (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'O seu lance logo depois de um erro grave do adversário: {vezes}. Punir é perder menos de 5 pontos nele.'**
  String contaEmPunir(String vezes);

  /// (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'As partidas em que, em algum momento, a sua vantagem chegou ao valor de uma peça (+3.0), e quantas delas você venceu.'**
  String get contaEmConverter;

  /// (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'As partidas em que, em algum momento, a vantagem do adversário chegou ao valor de uma peça (−3.0), e quantas delas você venceu ou empatou.'**
  String get contaEmSalvar;

  /// (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Do 2º lance em diante, os que você jogou com menos de 10% do tempo inicial. Só partidas com relógio.'**
  String get contaNoRelogio;

  /// Dica do ? e título da folha (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Como funciona a análise'**
  String get comoFuncionaAAnalise;

  /// Folha do ? (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'O mesmo Stockfish viu partidas do Lichess de gente de cada rating. O app põe os seus números ao lado dos delas.'**
  String get comoFuncionaAAnaliseTexto;

  /// Folha do ? (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'A régua'**
  String get ajudaDaRegua;

  /// Folha do ? (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Direita é melhor, esquerda é pior. A parte cinza é a margem: dentro dela, você está no normal do seu rating. Com mais partidas, a margem diminui.'**
  String get ajudaDaReguaTexto;

  /// Folha do ? (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Nível'**
  String get ajudaDoNivel;

  /// Folha do ? (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'Só em abertura e erros graves: o rating de quem erra tanto quanto você.'**
  String get ajudaDoNivelTexto;

  /// Folha do ? (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Abertura, meio-jogo e final'**
  String get ajudaDasPartes;

  /// Folha do ? (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Erros nos seus 10 primeiros lances; depois deles; e com 6 peças ou menos, sem contar peões e reis.'**
  String get ajudaDasPartesTexto;

  /// Folha do ? (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Erros graves e punir erros'**
  String get ajudaDosErrosGraves;

  /// Folha do ? (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Erro grave tira 15 pontos ou mais da chance de ganhar. Punir é o seu lance seguinte aproveitar o do adversário.'**
  String get ajudaDosErrosGravesTexto;

  /// Folha do ? (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Converter e salvar'**
  String get ajudaDeConverter;

  /// Folha do ? (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Das partidas em que você teve o valor de uma peça a mais (+3.0), quantas venceu. Das em que teve a menos (−3.0), quantas venceu ou empatou.'**
  String get ajudaDeConverterTexto;

  /// Folha do ? (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'Lances que você jogou com menos de 10% do tempo inicial.'**
  String get ajudaDoRelogioTexto;

  /// Folha do ?, depois da linha (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'As suas partidas são as dos dois sites. A escala é a do Lichess, porque só ele publica as partidas de todos os ratings. Só com conta do Chess.com, o app estima o seu rating no Lichess.'**
  String get ajudaDaEscala;

  /// O que o leitor de tela diz de uma medida (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'{nome}, {numero}, {como}'**
  String linhaLida(String nome, String numero, String como);

  /// O que o leitor de tela diz de uma medida sem comparação (C02b2).
  ///
  /// In pt, this message translates to:
  /// **'{nome}, {numero}'**
  String linhaLidaSemComo(String nome, String numero);

  /// O fim do que o leitor de tela diz de uma medida com nível (C02b5).
  ///
  /// In pt, this message translates to:
  /// **'{como}, nível de {faixa}'**
  String comoComNivel(String como, String faixa);

  /// Botão da barra do Tabuleiro livre (R14).
  ///
  /// In pt, this message translates to:
  /// **'Tabuleiro'**
  String get tabuleiro;

  /// Botão da barra, título da aba e da tela do rating no caminho dela (R14).
  ///
  /// In pt, this message translates to:
  /// **'Aprender'**
  String get aprender;

  /// Botão "+" da aba Aprender (R14).
  ///
  /// In pt, this message translates to:
  /// **'Abertura'**
  String get novaAbertura;

  /// Cabeçalho da lista de Aprender (R14).
  ///
  /// In pt, this message translates to:
  /// **'Aberturas de brancas'**
  String get aprenderDeBrancas;

  /// Cabeçalho da lista de Aprender (R14).
  ///
  /// In pt, this message translates to:
  /// **'Defesas de pretas'**
  String get aprenderDePretas;

  /// Título de Aprender sem nenhuma abertura (R14).
  ///
  /// In pt, this message translates to:
  /// **'O que você quer aprender?'**
  String get oQueVoceQuerAprender;

  /// Texto de Aprender sem nenhuma abertura (R14).
  ///
  /// In pt, this message translates to:
  /// **'Escolha uma abertura e aprenda uma variante por vez, da mais comum para a mais rara.'**
  String get escolhaEAprenda;

  /// No cartão de Aprender e no de um nível (R14).
  ///
  /// In pt, this message translates to:
  /// **'{total, plural, =1{{feitas} de 1 variante} other{{feitas} de {total} variantes}}'**
  String variantesFeitas(int feitas, int total);

  /// No cartão de Aprender, sem nenhuma variante feita (R14).
  ///
  /// In pt, this message translates to:
  /// **'Por começar'**
  String get porComecar;

  /// No lugar da % de Aprender, enquanto a conta não chega (R14).
  ///
  /// In pt, this message translates to:
  /// **'…'**
  String get contandoVariantes;

  /// Item do menu do cartão, em Treinar (R14).
  ///
  /// In pt, this message translates to:
  /// **'Passar para Aprender'**
  String get passarParaAprender;

  /// Item do menu do cartão, em Aprender (R14).
  ///
  /// In pt, this message translates to:
  /// **'Passar para Treinar'**
  String get passarParaTreinar;

  /// Aviso (R14).
  ///
  /// In pt, this message translates to:
  /// **'Agora está em Aprender.'**
  String get agoraEmAprender;

  /// Aviso (R14).
  ///
  /// In pt, this message translates to:
  /// **'Agora está em Treinar.'**
  String get agoraEmTreinar;

  /// O treino de uma variante de Aprender, em "Treinos anteriores" e embaixo do nome no treino (R14).
  ///
  /// In pt, this message translates to:
  /// **'Variante: {nome}'**
  String varianteDoTreino(String nome);

  /// A variante que é a própria posição de partida (R14).
  ///
  /// In pt, this message translates to:
  /// **'Primeiro lance'**
  String get primeiroLance;

  /// Os cinco níveis de uma abertura, que são as medalhas (R14, R12c).
  ///
  /// In pt, this message translates to:
  /// **'{nivel, select, bronze{Bronze} prata{Prata} ouro{Ouro} platina{Platina} other{Diamante}}'**
  String nomeDoNivel(String nivel);

  /// No alto do cartão de um nível (R14).
  ///
  /// In pt, this message translates to:
  /// **'{nivel} · até o lance {lance}'**
  String nivelAteOLance(String nivel, int lance);

  /// Legenda do ícone de pessoas, na tela de uma abertura (R14).
  ///
  /// In pt, this message translates to:
  /// **'em quantas partidas desta abertura ela aparece'**
  String get legendaDaChance;

  /// Legenda da seta para baixo, na tela de uma abertura (R14).
  ///
  /// In pt, this message translates to:
  /// **'variante que você já sabe, agora com mais lances'**
  String get legendaDaVolta;

  /// Embaixo de uma variante que tem um lance só no nível (R14).
  ///
  /// In pt, this message translates to:
  /// **'lance {numero}'**
  String noLance(int numero);

  /// Embaixo de uma variante (R14).
  ///
  /// In pt, this message translates to:
  /// **'lances {de}–{ate}'**
  String nosLances(int de, int ate);

  /// O mesmo, para o leitor de tela (R14).
  ///
  /// In pt, this message translates to:
  /// **'lances {de} a {ate}'**
  String nosLancesPorExtenso(int de, int ate);

  /// Uma variante, para o leitor de tela (R14).
  ///
  /// In pt, this message translates to:
  /// **'{nome}, {parte}, {lances}, {estado, select, feita{feita} volta{já sabe, agora com mais lances} other{por fazer}}{noLivro, select, true{, está no livro} other{}}'**
  String varianteFalada(
    String nome,
    String parte,
    String lances,
    String estado,
    String noLivro,
  );

  /// No cartão de baixo (R14).
  ///
  /// In pt, this message translates to:
  /// **'Aparece em todas as partidas desta abertura.'**
  String get apareceEmTodas;

  /// No cartão de baixo (R14).
  ///
  /// In pt, this message translates to:
  /// **'Aparece em {quantas} de cada 100 partidas desta abertura.'**
  String apareceEmCadaCem(int quantas);

  /// No cartão de baixo, abaixo de 2% (R14).
  ///
  /// In pt, this message translates to:
  /// **'Aparece em 1 de cada {quantas} partidas desta abertura.'**
  String apareceEmUmaDeCada(int quantas);

  /// No cartão de baixo (R14).
  ///
  /// In pt, this message translates to:
  /// **'Profundidade {quantos}: vai até o lance {lance}.'**
  String profundidadeDaVariante(int quantos, int lance);

  /// No cartão de baixo, numa variante que voltou (R14).
  ///
  /// In pt, this message translates to:
  /// **'Você já sabe até o lance {lance}.'**
  String jaSabeAteOLance(int lance);

  /// Depois de jaSabeAteOLance (R14).
  ///
  /// In pt, this message translates to:
  /// **'Agora vai até o {lance}.'**
  String agoraVaiAteO(int lance);

  /// Depois de jaSabeAteOLance, se a variante não desce (R14).
  ///
  /// In pt, this message translates to:
  /// **'{quantas, plural, =1{Agora, mais 1 resposta.} other{Agora, mais {quantas} respostas.}}'**
  String agoraMaisRespostas(int quantas);

  /// No cartão de baixo, numa variante que voltou (R14).
  ///
  /// In pt, this message translates to:
  /// **'Começa do lance 1, de memória, e segue com os novos.'**
  String get comecaDoLanceUm;

  /// No cartão de baixo, com mais lances por escolher do que cabem numa vez (R14).
  ///
  /// In pt, this message translates to:
  /// **'Faltam {faltam} lances. Agora, {agora}.'**
  String faltamEAgora(int faltam, int agora);

  /// No cartão de baixo (R14).
  ///
  /// In pt, this message translates to:
  /// **'Você já treinou esta variante.'**
  String get jaTreinouAVariante;

  /// Botão do cartão de baixo, numa variante feita (R14).
  ///
  /// In pt, this message translates to:
  /// **'Treinar de novo'**
  String get treinarDeNovo;

  /// Embaixo do nome do repertório, na montagem presa a uma variante (R14).
  ///
  /// In pt, this message translates to:
  /// **'{quantos, plural, =0{{nome}} =1{{nome} · falta 1} other{{nome} · faltam uns {quantos}}}'**
  String varianteEFaltam(int quantos, String nome);

  /// Em "Começar de outra posição", no caminho de Aprender (R14).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade} {escala, select, milhao{de partidas} other{partidas}} {onde}'**
  String partidasNaFaixa(String quantidade, String escala, String onde);

  /// No lugar dos níveis de uma abertura (R14).
  ///
  /// In pt, this message translates to:
  /// **'Poucas partidas desta posição na sua faixa. Escolha outra faixa em Ajustar ou treine pelo estudo.'**
  String get poucasPartidasParaAprender;

  /// Embaixo do nome do repertório, na passagem até o lance novo (R14b).
  ///
  /// In pt, this message translates to:
  /// **'{nome} · relembrando'**
  String relembrando(String nome);

  /// Botão da passagem até o lance novo (R14b).
  ///
  /// In pt, this message translates to:
  /// **'Mostrar o lance'**
  String get mostrarOLance;

  /// Na passagem até o lance novo, com a seta do lance; ele sai em negrito (R14b).
  ///
  /// In pt, this message translates to:
  /// **'Nesta linha, jogue {lance}.'**
  String nestaLinhaJogue(String lance);

  /// Na passagem até o lance novo, antes de "Nesta linha, jogue…" (R14b).
  ///
  /// In pt, this message translates to:
  /// **'Também está no seu repertório.'**
  String get tambemNoSeuRepertorio;

  /// O começo da faixa da pergunta, na montagem presa a uma variante (R14b).
  ///
  /// In pt, this message translates to:
  /// **'Lance novo.'**
  String get lanceNovo;

  /// Na faixa do lance novo, depois de "Lance novo." (R14b).
  ///
  /// In pt, this message translates to:
  /// **'As {cor, select, brancas{brancas} other{pretas}} jogaram {lance} ({parte}).'**
  String jogaramComParte(String cor, String lance, String parte);

  /// Na faixa do lance novo, sem lance do adversário antes (R14b).
  ///
  /// In pt, this message translates to:
  /// **'Escolha o seu.'**
  String get escolhaOSeu;

  /// No lugar da frase, antes do resultado (R14b).
  ///
  /// In pt, this message translates to:
  /// **'Variante completa'**
  String get varianteCompleta;

  /// No lugar da frase, antes do resultado (R14b).
  ///
  /// In pt, this message translates to:
  /// **'Revisão completa'**
  String get revisaoCompleta;

  /// No lugar da frase, antes do resultado (R14b).
  ///
  /// In pt, this message translates to:
  /// **'Treino completo'**
  String get treinoCompleto;

  /// Num nível coberto (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Aparece quando você ganhar a medalha de {nivel}'**
  String apareceAoGanhar(String nivel);

  /// O título da prova, no cartão de baixo, no alto dela e em "Treinos anteriores" (R12b, R12c).
  ///
  /// In pt, this message translates to:
  /// **'Prova da medalha de {nivel}'**
  String provaDoNivel(String nivel);

  /// Embaixo da medalha por ganhar, no fim do caminho de um nível (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Prova'**
  String get provaCurta;

  /// Embaixo da medalha ganha, no fim do caminho de um nível (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Prova feita'**
  String get provaFeita;

  /// No alto do cartão de um nível completo e sem medalha (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Falta a prova'**
  String get faltaAProva;

  /// No alto do cartão de um nível com medalha (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Conquistado'**
  String get nivelConquistado;

  /// Leitor de tela (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Medalha de {nivel}, {ganha, select, sim{ganha} other{por ganhar}}'**
  String medalhaDoNivel(String nivel, String ganha);

  /// No cartão de baixo, com a prova de um nível completo (R12b).
  ///
  /// In pt, this message translates to:
  /// **'{total, plural, =1{1 posição, sem dica. Passa com {minimo}.} other{{total} posições misturadas, sem dica. Passa com {minimo}.}}'**
  String comoEAProva(int total, int minimo);

  /// No cartão de baixo, com a prova de um nível por completar (R12b).
  ///
  /// In pt, this message translates to:
  /// **'{quantas, plural, =1{Falta 1 variante para a prova.} other{Faltam {quantas} variantes para a prova.}}'**
  String faltamParaAProva(int quantas);

  /// No cartão de baixo, com a prova de um nível com medalha (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Você já ganhou esta medalha.'**
  String get jaGanhouAMedalha;

  /// Botão do cartão de baixo (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Fazer a prova da medalha de {nivel}'**
  String fazerAProva(String nivel);

  /// Botão da prova de um nível com medalha (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Fazer de novo'**
  String get fazerDeNovo;

  /// Nome do desenho das medalhas na lista da tela de licenças (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Peças das medalhas (jogo cburnett, de Colin M. L. Burnett)'**
  String get medalhasNome;

  /// Licença do desenho das medalhas na tela de licenças (R12b).
  ///
  /// In pt, this message translates to:
  /// **'As medalhas foram desenhadas para o iCheckmate. As peças nelas são as do jogo cburnett, de Colin M. L. Burnett, com a licença GPL, versão 2 ou posterior (entre outras). https://www.gnu.org/licenses/gpl-3.0.html'**
  String get medalhasLicenca;

  /// No alto da prova, à esquerda (R12b).
  ///
  /// In pt, this message translates to:
  /// **'{n} de {total}'**
  String perguntaNDeM(int n, int total);

  /// No alto da prova, à direita (R12b).
  ///
  /// In pt, this message translates to:
  /// **'{quantas, plural, =0{{quantas} certas} =1{1 certa} other{{quantas} certas}}'**
  String certasNaProva(int quantas);

  /// Leitor de tela, no alto da prova (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Pergunta {n} de {total}, {certas}'**
  String perguntaFalada(int n, int total, String certas);

  /// Embaixo da pergunta da prova (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Vale o primeiro lance que você fizer.'**
  String get valeOPrimeiroLance;

  /// Botão da prova: conta como errado (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Não sei'**
  String get naoSei;

  /// Na prova, depois de um erro ou de "Não sei", com a seta do lance (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Era {lance}.'**
  String eraOLance(String lance);

  /// No lugar da frase, antes do resultado (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Prova completa'**
  String get provaCompleta;

  /// Dica do ✕ da prova (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Fechar a prova'**
  String get fecharAProva;

  /// Título da janela (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Sair da prova?'**
  String get sairDaProva;

  /// Texto da janela "Sair da prova?" (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Ela recomeça do zero. O que você já respondeu vale na Revisão do dia.'**
  String get sairDaProvaTexto;

  /// Botão da janela "Sair da prova?" (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Continuar a prova'**
  String get continuarAProva;

  /// Botão da janela "Sair da prova?" (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get sair;

  /// Embaixo do título do resultado; o nome é o do repertório (R12b).
  ///
  /// In pt, this message translates to:
  /// **'{certas} de {total} na prova · {nome}'**
  String notaNaProva(int certas, int total, String nome);

  /// No resultado da prova (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Próxima: medalha de {nivel}'**
  String proximaMedalha(String nivel);

  /// Embaixo do número, no resultado da prova (R12b).
  ///
  /// In pt, this message translates to:
  /// **'{quantas, plural, =1{variante} other{variantes}}'**
  String legendaVariantes(int quantas);

  /// Embaixo do número, no resultado da prova (R12b).
  ///
  /// In pt, this message translates to:
  /// **'{quantos, plural, =0{lances novos} =1{lance novo} other{lances novos}}'**
  String legendaLancesNovos(int quantos);

  /// No resultado da prova, em cima de "até onde vai" (R12b).
  ///
  /// In pt, this message translates to:
  /// **'lance {numero}'**
  String lanceDeNumero(int numero);

  /// Embaixo de "lance 7", no resultado da prova (R12b).
  ///
  /// In pt, this message translates to:
  /// **'até onde vai'**
  String get ateOndeVai;

  /// Botão do resultado da prova (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Começar o nível {nivel}'**
  String comecarONivel(String nivel);

  /// No resultado da prova que não passou (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Passa com {minimo}. Os lances errados voltam na Revisão do dia.'**
  String passaCom(int minimo);

  /// No resultado da prova refeita que não passou (R12b).
  ///
  /// In pt, this message translates to:
  /// **'A medalha continua sua. Os lances errados voltam na Revisão do dia.'**
  String get medalhaContinuaSua;

  /// Botão do resultado da prova que não passou (R12b).
  ///
  /// In pt, this message translates to:
  /// **'{quantos, plural, =1{Repetir o lance} other{Repetir os {quantos} lances}}'**
  String repetirOsNLances(int quantos);

  /// Botão do resultado da prova que não passou (R12b).
  ///
  /// In pt, this message translates to:
  /// **'Fazer a prova de novo'**
  String get fazerAProvaDeNovo;

  /// Título do resultado da prova em que a pessoa passou (R12c).
  ///
  /// In pt, this message translates to:
  /// **'Parabéns!'**
  String get parabens;

  /// Embaixo de "Parabéns!" (R12c).
  ///
  /// In pt, this message translates to:
  /// **'Você conquistou a medalha de {nivel}'**
  String conquistouAMedalha(String nivel);

  /// O "?" da tela da abertura e o título da folha dele (R12c).
  ///
  /// In pt, this message translates to:
  /// **'Como funcionam as medalhas'**
  String get comoFuncionamAsMedalhas;

  /// Na folha "Como funcionam as medalhas" (R12c).
  ///
  /// In pt, this message translates to:
  /// **'Treine as variantes do nível e faça a prova: até {perguntas} posições, sem dica. Passa com {porCento}% de acerto.'**
  String medalhasTexto(int perguntas, int porCento);

  /// A linha do 1º nível na folha das medalhas (R12c).
  ///
  /// In pt, this message translates to:
  /// **'variantes de 1 em {partidas} partidas, até o lance {lance} ou mais'**
  String medalhaPrimeira(int partidas, int lance);

  /// A linha dos outros níveis na folha das medalhas (R12c).
  ///
  /// In pt, this message translates to:
  /// **'1 em {partidas}, até o lance {lance} ou mais'**
  String medalhaSeguinte(int partidas, int lance);

  /// No fim da folha das medalhas, em destaque (R12c).
  ///
  /// In pt, this message translates to:
  /// **'A medalha é sua para sempre.'**
  String get medalhaParaSempre;

  /// Depois de "A medalha é sua para sempre." (R12c).
  ///
  /// In pt, this message translates to:
  /// **'Para não esquecer os lances, faça a Revisão do dia.'**
  String get medalhaRevisao;

  /// Na legenda da montagem (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Seta forte'**
  String get setaForte;

  /// Na legenda da montagem (R14c).
  ///
  /// In pt, this message translates to:
  /// **'A 1ª da lista: a teoria que dura mais; depois, a maior vantagem.'**
  String get setaForteTexto;

  /// Acima dos lances de uma variante ainda não treinada, no cartão de baixo (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Lances mais comuns:'**
  String get lancesMaisComuns;

  /// Título da aba Aprender (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Aprenda aberturas'**
  String get tituloDeAprender;

  /// Título da aba Treinar (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Treine seus repertórios'**
  String get tituloDeTreinar;

  /// Título da aba Analisar (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Analise suas partidas'**
  String get tituloDeAnalisar;

  /// Uma etapa do trilho de Aprender (R14c).
  ///
  /// In pt, this message translates to:
  /// **'{etapa, select, relembrar{Relembrar} aprender{Aprender} testar{Testar} other{Corrigir}}'**
  String nomeDaEtapa(String etapa);

  /// O trilho das etapas no leitor de tela (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Etapa {numero} de {total}: {nome}'**
  String etapaFalada(int numero, int total, String nome);

  /// Começo da faixa do relembrar (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Relembre.'**
  String get relembre;

  /// Fim da faixa do relembrar (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Jogue o lance que você já sabe.'**
  String get jogueOLanceQueSabe;

  /// Começo da faixa da pergunta do treino de uma variante (R14c).
  ///
  /// In pt, this message translates to:
  /// **'De memória.'**
  String get deMemoria;

  /// Começo da faixa da pergunta da repetição de uma variante (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Para corrigir.'**
  String get paraCorrigir;

  /// No relembrar: o número, na partida, do lance da vez e o do lance novo (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Lance {numero} de {total}'**
  String lanceNDeM(int numero, int total);

  /// No relembrar: o número, na partida, do lance novo (R14c).
  ///
  /// In pt, this message translates to:
  /// **'o novo é o {numero}'**
  String oNovoEO(int numero);

  /// No treino, enquanto o app joga os lances até a pergunta (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Indo até a próxima pergunta.'**
  String get indoAteAPergunta;

  /// O mesmo, na repetição de uma variante (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Indo até o lance para corrigir.'**
  String get indoAteOLance;

  /// Embaixo do tabuleiro, enquanto o app joga os lances até a pergunta (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Toque no tabuleiro para pular.'**
  String get toqueParaPular;

  /// Título do cartão entre escolher os lances e o treino deles (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Agora, testar'**
  String get agoraTestar;

  /// No cartão "Agora, testar" (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Você guardou {quantos, plural, =1{1 lance novo} other{{quantos} lances novos}}.'**
  String voceGuardou(int quantos);

  /// No cartão "Agora, testar" (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Jogue a variante de memória, do lance 1:'**
  String get jogueDeMemoria;

  /// No cartão "Agora, testar": "2 linhas, 6 lances seus." (R14c).
  ///
  /// In pt, this message translates to:
  /// **'{linhas}, {lances}.'**
  String linhasELancesDoTeste(String linhas, String lances);

  /// Botão do cartão "Agora, testar" (R14c).
  ///
  /// In pt, this message translates to:
  /// **'Começar'**
  String get comecarOTeste;

  /// Botão do fim do treino de uma variante e da lista dele, no lugar de "Repetir os N" (R14c).
  ///
  /// In pt, this message translates to:
  /// **'{quantidade, plural, =1{Corrigir 1 lance} other{Corrigir os {quantidade} lances}}'**
  String corrigirOsLances(int quantidade);

  /// Legenda do livrinho na tela da abertura (R14e).
  ///
  /// In pt, this message translates to:
  /// **'está no livro; estas vêm primeiro'**
  String get legendaDoLivro;

  /// O nome da variante que a base do Lichess não nomeia (R14e).
  ///
  /// In pt, this message translates to:
  /// **'{tipo, select, linhaPrincipal{Linha principal} estiloChigorin{Estilo Chigorin} simetrica{Simétrica} estiloEslava{Estilo Eslava} englishDefense{English Defense} estiloCatala{Estilo Catalã} estiloLondon{Estilo London} estiloColle{Estilo Colle} xeque{Xeque em {casa}} roque{Roque} roqueGrande{Roque grande} captura{Captura em {casa}} avanco{Avanço em {casa}} cavalo{Cavalo em {casa}} bispo{Bispo em {casa}} torre{Torre em {casa}} dama{Dama em {casa}} rei{Rei em {casa}} other{Peão em {casa}}}'**
  String nomeDadoPeloApp(String tipo, String casa);

  /// Duas variantes com o mesmo nome dado pelo app: "Cavalo em d2 (Nbd2)" (R14e).
  ///
  /// In pt, this message translates to:
  /// **'{nome} ({lance})'**
  String nomeComOLance(String nome, String lance);

  /// No cartão da variante sem nome próprio, embaixo do nome: "2… Nf6 · nome dado pelo app" (R14e).
  ///
  /// In pt, this message translates to:
  /// **'{lance} · nome dado pelo app'**
  String nomeEDoApp(String lance);

  /// Ao ensinar o 1º lance da pessoa: "London System começa assim." (R14e).
  ///
  /// In pt, this message translates to:
  /// **'{abertura} começa assim.'**
  String comecaAssim(String abertura);

  /// Ao ensinar um lance: "Jogue 2. Bf4." (R14e).
  ///
  /// In pt, this message translates to:
  /// **'Jogue {lance}.'**
  String jogueOLance(String lance);

  /// À direita, embaixo da barra de pedaços, enquanto o app ensina: o número do lance da 1ª pergunta (R14e).
  ///
  /// In pt, this message translates to:
  /// **'o {numero} você escolhe'**
  String oLanceQueEscolhe(int numero);

  /// Leitor de tela: o botão Analisar com a análise completa em curso (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'{analise}, análise em {porcento}%'**
  String analiseComSinal(String analise, int porcento);

  /// A etiqueta do botão Analisar (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'{porcento}%'**
  String porcento(int porcento);

  /// Quadro do andamento da análise e da conferência, na pausa por calor (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Pausada: o celular está quente. Volta sozinha quando ele esfriar.'**
  String get pausadaPeloCalor;

  /// Cartão da análise completa na aba Analisar, na pausa por calor (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Pausada: o celular está quente'**
  String get pausadaPeloCalorNoCartao;

  /// Título da notificação do andamento, na pausa por calor (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Análise pausada'**
  String get notificacaoPausada;

  /// Notificação do andamento, na pausa por calor (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'O celular está quente. Volta sozinha quando ele esfriar.'**
  String get notificacaoPausadaTexto;

  /// Seção do Diagnóstico (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Uso do processador'**
  String get usoDoProcessador;

  /// Diagnóstico (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Stockfish agora'**
  String get stockfishAgora;

  /// Stockfish agora: o processo está fechado (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Parado'**
  String get stockfishParado;

  /// Stockfish agora: ninguém pede, e o processo ainda está aberto (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Parado, fecha em até 1 minuto'**
  String get stockfishParadoEAberto;

  /// Stockfish agora. uso: usoDoStockfish (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Trabalhando: {uso}'**
  String stockfishTrabalhando(String uso);

  /// Stockfish agora: mandado fechar, o processo continua (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Não fechou. Feche o app e abra de novo.'**
  String get stockfishNaoFechou;

  /// Quem pediu ao Stockfish; os nomes são os do enum UsoDoMotor (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'{uso, select, analise{Análise} conferir{Conferir} aprender{Aprender} montar{Montar} treinar{Treinar} estudo{Estudo} tabuleiro{Tabuleiro} other{{uso}}}'**
  String usoDoStockfish(String uso);

  /// Diagnóstico (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Stockfish hoje'**
  String get stockfishHoje;

  /// Stockfish hoje (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Não trabalhou hoje'**
  String get stockfishNaoTrabalhou;

  /// Stockfish hoje. usos: usoEMinutos separados por vírgula (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'{total} min · {usos}'**
  String stockfishMinutosPorUso(int total, String usos);

  /// Um uso do Stockfish e os minutos dele (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'{uso} {minutos}'**
  String usoEMinutos(String uso, int minutos);

  /// Diagnóstico: quanto o app usa do processador (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'App inteiro agora'**
  String get appInteiroAgora;

  /// App inteiro agora, até a 1ª conta (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Medindo…'**
  String get medindoOProcessador;

  /// App inteiro agora (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Menos de 1% de um núcleo'**
  String get menosDeUmPorcento;

  /// App inteiro agora (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'{porcento}% de um núcleo'**
  String porcentoDeUmNucleo(int porcento);

  /// App inteiro agora, quando o Android não responde (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Não deu para medir'**
  String get naoDeuParaMedir;

  /// Diagnóstico (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Calor do celular'**
  String get calorDoCelular;

  /// Calor do celular (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Normal'**
  String get calorNormal;

  /// Calor do celular (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Morno'**
  String get calorMorno;

  /// Calor do celular (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Quente'**
  String get calorQuente;

  /// Calor do celular: antes do Android 10, ou falha ao ler (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Este Android não informa'**
  String get calorNaoInformado;

  /// Diagnóstico: o app usou o processador sem ninguém pedir (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Trabalho sem motivo'**
  String get trabalhoSemMotivo;

  /// Trabalho sem motivo (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma vez'**
  String get nenhumaVez;

  /// Trabalho sem motivo. stockfish: uma das três frases (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'O app usou {porcento}% de um núcleo por 2 minutos sem ninguém pedir, com a aba {aba} aberta. {stockfish}'**
  String semMotivoNaAba(int porcento, String aba, String stockfish);

  /// Trabalho sem motivo. stockfish: uma das três frases (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'O app usou {porcento}% de um núcleo por 2 minutos sem ninguém pedir, com o app fora da tela. {stockfish}'**
  String semMotivoForaDaTela(int porcento, String stockfish);

  /// Fim do trabalho sem motivo (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'O Stockfish estava parado.'**
  String get stockfishEstavaParado;

  /// Fim do trabalho sem motivo (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'O Stockfish estava parado, mas aberto, e foi fechado.'**
  String get stockfishFoiFechado;

  /// Fim do trabalho sem motivo (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'O Stockfish não fechou quando devia.'**
  String get stockfishNaoFechouQuandoDevia;

  /// Uma linha do uso do processador no texto copiado (TEC-10).
  ///
  /// In pt, this message translates to:
  /// **'{titulo}: {valor}'**
  String tituloEValor(String titulo, String valor);

  /// No seletor da tela de uma abertura de Aprender (R17).
  ///
  /// In pt, this message translates to:
  /// **'Medalhas'**
  String get abaMedalhas;

  /// No seletor da tela de uma abertura de Aprender (R17): a teoria inteira dela.
  ///
  /// In pt, this message translates to:
  /// **'Livro'**
  String get abaLivro;

  /// Na aba Livro, enquanto a conta dela anda (R17).
  ///
  /// In pt, this message translates to:
  /// **'Contando a teoria…'**
  String get contandoATeoria;

  /// Na aba Livro de uma abertura sem nenhum lance de teoria adiante (R17).
  ///
  /// In pt, this message translates to:
  /// **'A teoria da base não passa desta posição.'**
  String get teoriaNaoPassaDaqui;

  /// No alto da aba Livro: os lances já treinados, em letra grande, e quantos ele tem (R17).
  ///
  /// In pt, this message translates to:
  /// **'{treinados} de {total, plural, =1{1 lance} other{{total} lances}}'**
  String livroAndamento(int treinados, int total);

  /// No alto da aba Livro, em negrito (R17).
  ///
  /// In pt, this message translates to:
  /// **'{completas} de {total, plural, =1{1 variante completa} other{{total} variantes completas}}.'**
  String livroVariantesCompletas(int completas, int total);

  /// No alto da aba Livro: quantos lances a pessoa joga sem sair da teoria, hoje e com o Livro completo (R17). O "3 lances" fica em negrito.
  ///
  /// In pt, this message translates to:
  /// **'Se o adversário seguir a teoria, você fica no livro {agora, plural, =1{1 lance} other{uns {agora} lances}}. Com tudo, {comTudo, plural, =1{1} other{uns {comTudo}}}.'**
  String livroFicaAgora(int agora, int comTudo);

  /// O trecho em negrito de livroFicaAgora (R17).
  ///
  /// In pt, this message translates to:
  /// **'{quantos, plural, =1{1 lance} other{{quantos} lances}}'**
  String quantosLancesDoLivro(int quantos);

  /// No alto da aba Livro, sem nenhum lance treinado (R17).
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não treinou nenhum lance do livro. Com tudo, fica nele {comTudo, plural, =1{1} other{uns {comTudo}}}.'**
  String livroNenhumTreinado(int comTudo);

  /// No alto da aba Livro, quando há lances treinados, mas não o primeiro da linha (R17).
  ///
  /// In pt, this message translates to:
  /// **'Com tudo, você fica no livro {comTudo, plural, =1{1 lance} other{uns {comTudo} lances}}.'**
  String livroSoComTudo(int comTudo);

  /// No alto da aba Livro, com tudo treinado (R17).
  ///
  /// In pt, this message translates to:
  /// **'Livro completo. Você fica nele {lances, plural, =1{1 lance} other{uns {lances} lances}}.'**
  String livroCompleto(int lances);

  /// No alto da aba Livro: lances guardados que não são de teoria. {primeiro} é um lance numerado, como "5. h4" (R17).
  ///
  /// In pt, this message translates to:
  /// **'{quantos, plural, =1{Um lance seu sai do livro: {primeiro}. A teoria dali em diante não entra.} other{{quantos} lances seus saem do livro; o primeiro é {primeiro}.}}'**
  String livroLancesQueSaem(int quantos, String primeiro);

  /// Ao lado do livrinho, na aba Livro: a porcentagem de cada variante (R17).
  ///
  /// In pt, this message translates to:
  /// **'em quantas partidas de mestres ela aparece'**
  String get legendaDosMestres;

  /// Embaixo do nome da variante, na aba Livro (R17).
  ///
  /// In pt, this message translates to:
  /// **'{treinados} de {total, plural, =1{1 lance} other{{total} lances}} · até o lance {ultimo}'**
  String livroDaVariante(int treinados, int total, int ultimo);

  /// Embaixo do nome de uma variante completa, na aba Livro (R17).
  ///
  /// In pt, this message translates to:
  /// **'Completa · {total, plural, =1{1 lance} other{{total} lances}}'**
  String livroVarianteCompleta(int total);

  /// Leitor de tela: uma linha da aba Livro (R17). {lances} é livroDaVariante ou livroVarianteCompleta.
  ///
  /// In pt, this message translates to:
  /// **'{nome}, {lances}, em {parte} das partidas de mestres'**
  String livroVarianteFalada(String nome, String lances, String parte);

  /// No cartão de baixo da aba Livro, quando cabem numa vez (R17).
  ///
  /// In pt, this message translates to:
  /// **'{faltam, plural, =1{Falta 1 lance.} other{Faltam {faltam} lances, do mais comum entre mestres ao mais raro.}}'**
  String livroFaltam(int faltam);

  /// No cartão de baixo da aba Livro (R17).
  ///
  /// In pt, this message translates to:
  /// **'Faltam {faltam} lances, até {porVez} por vez, do mais comum entre mestres ao mais raro.'**
  String livroFaltamPorVez(int faltam, int porVez);

  /// O botão da aba Livro: escolher e treinar os próximos lances (R17).
  ///
  /// In pt, this message translates to:
  /// **'Aprender mais {quantos, plural, =1{1 lance} other{{quantos} lances}}'**
  String aprenderMaisLances(int quantos);

  /// Na aba Livro de uma abertura sem medalha (R17).
  ///
  /// In pt, this message translates to:
  /// **'O Livro abre com {nivel, select, bronze{o Bronze} prata{a Prata} ouro{o Ouro} platina{a Platina} other{o Diamante}}'**
  String livroAbreComONivel(String nivel);

  /// Na aba Livro de uma abertura sem medalha (R17).
  ///
  /// In pt, this message translates to:
  /// **'As medalhas ensinam o que os seus adversários mais jogam. O Livro tem a teoria inteira: {total, plural, =1{1 lance} other{{total} lances}}{sabe, plural, =0{.} other{, e você já sabe {sabe}.}}'**
  String livroTeoriaInteira(int total, int sabe);

  /// Na aba Livro de uma abertura sem medalha: o que falta no 1º nível (R17).
  ///
  /// In pt, this message translates to:
  /// **'{variantes, plural, =0{Falta só a prova} =1{Falta 1 variante e a prova} other{Faltam {variantes} variantes e a prova}}'**
  String livroFaltaParaAbrir(int variantes);

  /// O botão da aba Livro de uma abertura sem medalha: volta às medalhas (R17).
  ///
  /// In pt, this message translates to:
  /// **'Continuar {nivel, select, bronze{o Bronze} prata{a Prata} ouro{o Ouro} platina{a Platina} other{o Diamante}}'**
  String continuarONivel(String nivel);

  /// Embaixo do botão, na aba Livro de uma abertura sem medalha (R17).
  ///
  /// In pt, this message translates to:
  /// **'Abrir mesmo assim'**
  String get abrirMesmoAssim;

  /// No resultado da prova que dá a 1ª medalha da abertura (R17).
  ///
  /// In pt, this message translates to:
  /// **'O Livro abriu'**
  String get livroAbriu;

  /// Embaixo de "O Livro abriu" (R17).
  ///
  /// In pt, this message translates to:
  /// **'Você já começa com {sabe} de {total, plural, =1{1 lance} other{{total} lances}}.'**
  String livroJaComecaCom(int sabe, int total);

  /// Embaixo de "O Livro abriu", enquanto a conta não chega (R17).
  ///
  /// In pt, this message translates to:
  /// **'A teoria inteira da abertura, no seu ritmo.'**
  String get livroNoSeuRitmo;

  /// No cartão de uma variante em Medalhas, com o Livro já aberto (R17).
  ///
  /// In pt, this message translates to:
  /// **'No livro: {quantos, plural, =1{1 lance} other{{quantos} lances}} a aprender'**
  String noLivroAAprender(int quantos);

  /// No fim de "Como funcionam as medalhas" (R17).
  ///
  /// In pt, this message translates to:
  /// **'Livro: a teoria inteira da abertura, com a porcentagem das partidas de mestres. O total muda conforme os lances que você escolhe.'**
  String get ajudaDoLivro;

  /// Na faixa do lance novo, no Livro (R17).
  ///
  /// In pt, this message translates to:
  /// **'As {cor, select, brancas{brancas} other{pretas}} jogaram {lance} ({parte} dos mestres).'**
  String jogaramComParteDosMestres(String cor, String lance, String parte);

  /// Embaixo da porcentagem de um lance, no Livro (R17).
  ///
  /// In pt, this message translates to:
  /// **'dos mestres'**
  String get dosMestres;

  /// A porcentagem de um lance do Livro dentro de outro texto (R17).
  ///
  /// In pt, this message translates to:
  /// **'{parte} dos mestres'**
  String parteDosMestres(String parte);

  /// Embaixo de um lance jogado no tabuleiro que não é de teoria, no Livro (R17): sem porcentagem.
  ///
  /// In pt, this message translates to:
  /// **'o seu lance'**
  String get oSeuLanceSo;

  /// Embaixo do lance da máquina, no Livro (R17): sem porcentagem.
  ///
  /// In pt, this message translates to:
  /// **'o melhor do Stockfish'**
  String get oMelhorDoStockfishSo;

  /// No "?" da montagem, no Livro (R17).
  ///
  /// In pt, this message translates to:
  /// **'O lance mais comum aqui na sua faixa de rating, e não entre mestres.'**
  String get maisJogadoTextoNoLivro;

  /// No "?" da montagem, no Livro (R17).
  ///
  /// In pt, this message translates to:
  /// **'De cada 100 partidas de mestres que seguem a teoria nesta posição, {quantas} foram por aqui.'**
  String quantoEJogadoTextoNoLivro(int quantas);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
