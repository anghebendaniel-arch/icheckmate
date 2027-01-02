#!/usr/bin/env bash
# Roda no job "emulador" do .github/workflows/android.yml, dentro do
# reactivecircus/android-emulator-runner (o campo script do runner roda linha
# a linha, por isso o roteiro fica neste arquivo). Recebe a parte (TEC-11):
#   1: abre o APK de teste, mede o app parado e roda cenarios_test.dart. Pede, na
#      raiz, o icheckmate-emulador-x86_64.apk, já baixado da pré-release teste (o
#      icheckmate-teste.apk é só arm64, para o celular);
#   2: simula o calor e roda cenarios_parte_2_test.dart, sem o APK.
set -euo pipefail

parte="${1:-}"
case "$parte" in
  1) alvo=integration_test/cenarios_test.dart ;;
  2) alvo=integration_test/cenarios_parte_2_test.dart ;;
  *) echo "::error::rodar.sh pede a parte, 1 ou 2; veio '$parte'."; exit 1 ;;
esac

pacote=app.icheckmate.teste
mkdir -p capturas

abrir_e_medir_o_apk() {
  # 1. O APK de teste de verdade (o x86_64 da pré-release, da mesma compilação
  # do APK do celular) abre e fica aberto.
  adb install -r icheckmate-emulador-x86_64.apk
  adb shell monkey -p "$pacote" -c android.intent.category.LAUNCHER 1
  sleep 15
  if ! adb shell pidof "$pacote" >/dev/null; then
    echo "::error::O APK de teste fechou: o processo $pacote não está vivo 15 s depois de abrir."
    adb logcat -d -t 300 || true
    exit 1
  fi
  adb exec-out screencap -p > capturas/01-apk-aberto.png
  echo "Captura 01-apk-aberto.png salva."

  # 2. O app aberto e parado quase não usa o processador (TEC-10): 30 s dele, com o
  # Stockfish e tudo o que roda no mesmo processo. A pré-release já saiu: o vermelho
  # avisa sem segurar o APK.
  limite_parado=20
  # "<segundos desde que o emulador ligou> <centésimos de processador do app>". O
  # nome entre parênteses sai antes: pode ter espaço. Sobram utime e stime em 12 e 13.
  ler_processador() {
    adb shell "cat /proc/uptime /proc/$1/stat" | tr -d '\r' |
      awk 'NR == 1 { ligado = $1 } NR == 2 { sub(/^.*\) /, ""); print ligado, $12 + $13 }'
  }
  processo=$(adb shell pidof "$pacote" | tr -d '\r' || true)
  antes=$(ler_processador "$processo" || true)
  sleep 30
  depois=$(ler_processador "$processo" || true)
  parado=$(echo "$antes $depois" | awk 'NF == 4 && $3 > $1 { printf "%.1f", ($4 - $2) / ($3 - $1) }')
  if [ -z "$parado" ]; then
    echo "::error::Não deu para medir o processador do app parado (antes: '$antes'; depois: '$depois')."
    exit 1
  fi
  echo "App parado: ${parado}% de um núcleo em 30 s (limite: ${limite_parado}%)."
  if awk "BEGIN { exit !($parado > $limite_parado) }"; then
    echo "::error::O APK de teste, aberto e parado, usou ${parado}% de um núcleo em 30 s (limite: ${limite_parado}%): o app está trabalhando sem ninguém pedir."
    exit 1
  fi
}

# 3. O Android passa a dizer que o celular está quente (MODERATE): o cenário
# parado_de_verdade confere que o app lê isso. Os outros usam um calor falso.
simular_o_calor() {
  calor_simulado=true
  if ! adb shell cmd thermalservice override-status 2; then
    calor_simulado=false
    echo "::warning::O emulador não aceitou o calor simulado: o cenário parado_de_verdade não confere a leitura do calor."
  fi
}

calor_simulado=false
if [ "$parte" = 1 ]; then
  abrir_e_medir_o_apk
else
  simular_o_calor
fi

# 4. Os cenários de tela da parte; o driver grava as capturas em
# capturas/<nome>.png, todas no fim. Se travar, para em 20 min (e mata o processo
# 30 s depois, se o SIGTERM não bastar); aí só a captura 01 da parte 1 sai pelos
# passos seguintes do job, que rodam sempre.
codigo=0
timeout --kill-after=30s 20m flutter drive \
  --driver=test_driver/integration_test.dart \
  --target="$alvo" \
  --dart-define=CALOR_SIMULADO=$calor_simulado || codigo=$?
# 124: parou com o SIGTERM; 137: precisou do SIGKILL do --kill-after.
if [ "$codigo" -eq 124 ] || [ "$codigo" -eq 137 ]; then
  echo "::error::O flutter drive passou de 20 min sem terminar."
fi
if [ "$codigo" -ne 0 ]; then
  exit "$codigo"
fi
