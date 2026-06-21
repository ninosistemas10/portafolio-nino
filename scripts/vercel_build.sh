#!/usr/bin/env bash
set -euo pipefail

# Vercel no trae Flutter instalado: lo descargamos en el build.
FLUTTER_DIR="${FLUTTER_ROOT:-$HOME/flutter}"

if [ ! -d "$FLUTTER_DIR/bin" ]; then
  echo "→ Instalando Flutter (stable)..."
  git clone https://github.com/flutter/flutter.git -b stable --depth 1 "$FLUTTER_DIR"
fi

export PATH="$FLUTTER_DIR/bin:$PATH"

flutter config --enable-web --no-analytics
flutter --version
flutter pub get

# API del chat: define API_BASE_URL en Vercel → Environment Variables si tienes backend en producción.
flutter build web --release --base-href /

echo "→ Build listo en build/web"
