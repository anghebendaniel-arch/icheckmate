#!/usr/bin/env bash
# Roda no job "emulador" do .github/workflows/android.yml, dentro do
# reactivecircus/android-emulator-runner (o campo script do runner roda linha
# a linha, por isso o roteiro fica neste arquivo). Pede icheckmate-teste.apk
# na raiz, já baixado da pré-release teste.
set -euo pipefail

pacote=app.icheckmate.teste
mkdir -p capturas

# 1. O APK de teste de verdade (o mesmo da pré-release) abre e fica aberto.
adb install -r icheckmate-teste.apk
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
# grava as capturas em capturas/<nome>.png.
flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/cenarios_test.dart
