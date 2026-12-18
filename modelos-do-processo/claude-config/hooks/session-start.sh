#!/bin/bash
# Prepara a sessão do Code na nuvem: CI=true e dependências.
# Veio do iCan (Flutter). Para outra tecnologia, troque o bloco "Flutter" pelo equivalente.
set -euo pipefail

# Só na sessão na nuvem (claude.ai/code).
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}"

if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
  echo 'export CI=true' >> "$CLAUDE_ENV_FILE"
fi
export CI=true

# --- Flutter ---
# Sem projeto ainda (antes da TEC-02) ou sem Flutter na sessão: não faz nada.
if [ -f pubspec.yaml ] && command -v flutter >/dev/null 2>&1; then
  flutter config --no-analytics
  flutter pub get
  # O Flutter da sessão pode ser mais novo que o do Actions: desfaz o que o pub get
  # mudou nos arquivos versionados (no iCan: pubspec.lock e windows/flutter/*).
  git checkout -- pubspec.lock 2>/dev/null || true
fi
