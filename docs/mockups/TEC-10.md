# TEC-10 · Celular frio (mockup aprovado pelo Daniel em 31/12/2026)

- **Botão Analisar:** etiqueta arredondada no canto de cima, à direita do ícone, fundo `primary`, texto `onPrimary`, "33%". Leitor de tela: "Analisar, análise em 33%". Os outros botões, a altura da barra e os rótulos não mudam.
- **Pausa, no quadro do andamento da análise e no da conferência:** o título de hoje ("40 de 120 partidas"); embaixo, no lugar do tempo que falta, "Pausada: o celular está quente. Volta sozinha quando ele esfriar."; "Parar" à direita; a barra com a cor de aviso. Cores: no claro, texto #8A4B12 e barra #B9862F; no escuro, os dois #FFB866, que o app já usa.
- **Cartão da análise na aba Analisar, pausada:** "Pausada: o celular está quente".
- **Notificação:** título "Análise pausada"; texto "O celular está quente. Volta sozinha quando ele esfriar."; a barra e o "Parar" de hoje.
- **Diagnóstico, "Uso do processador"**, linhas como as das áreas (ícone em `primary`, título e valor):
  - `Icons.memory`, "Stockfish agora": "Parado"; com o processo ainda aberto, "Parado, fecha em até 1 minuto"; calculando, "Trabalhando: Análise" (o nome do uso); se não fechou, "Não fechou. Feche o app e abra de novo.", na cor `error`.
  - `Icons.schedule`, "Stockfish hoje": "Não trabalhou hoje"; ou "12 min · Análise 9, Aprender 2, Tabuleiro 1": cada uso em minutos, arredondado para cima, do maior para o menor; o total é a soma do que aparece.
  - `Icons.speed`, "App inteiro agora": "Medindo…" até a 1ª conta; "Menos de 1% de um núcleo"; "2% de um núcleo"; se falhar, "Não deu para medir".
  - `Icons.device_thermostat`, "Calor do celular": "Normal", "Morno", "Quente" ou "Este Android não informa".
  - `Icons.check_circle_outline`, "Trabalho sem motivo": "Nenhuma vez". Se houve, o cartão de erro das áreas, com o título, a data e a hora no formato de hoje e o texto: "O app usou 92% de um núcleo por 2 minutos sem ninguém pedir, com a aba Aprender aberta. O Stockfish estava parado." Fora da tela: "…sem ninguém pedir, com o app fora da tela." Se o processo ainda estava aberto, a última frase é "O Stockfish estava parado, mas aberto, e foi fechado."; se não fechou, "O Stockfish não fechou quando devia."
