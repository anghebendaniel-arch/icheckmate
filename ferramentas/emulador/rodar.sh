#!/usr/bin/env bash
# Roda no job "emulador" do .github/workflows/android.yml, dentro do
# reactivecircus/android-emulator-runner (o campo script do runner roda linha
# a linha, por isso o roteiro fica neste arquivo). Pede, na raiz, o
# icheckmate-emulador-x86_64.apk, já baixado da pré-release teste (o
# icheckmate-teste.apk é só arm64, para o celular).
set -euo pipefail

pacote=app.icheckmate.teste
mkdir -p capturas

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

# 2. Os cenários de tela (integration_test/cenarios_test.dart); o driver
# grava as capturas em capturas/<nome>.png, todas no fim. Se travar, para em
# 20 min (e mata o processo 30 s depois, se o SIGTERM não bastar); aí só a
# captura 01 sai pelos passos seguintes do job, que rodam sempre.
codigo=0
timeout --kill-after=30s 20m flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/cenarios_test.dart || codigo=$?
# 124: parou com o SIGTERM; 137: precisou do SIGKILL do --kill-after.
if [ "$codigo" -eq 124 ] || [ "$codigo" -eq 137 ]; then
  echo "::error::O flutter drive passou de 20 min sem terminar."
fi
if [ "$codigo" -ne 0 ]; then
  exit "$codigo"
fi
