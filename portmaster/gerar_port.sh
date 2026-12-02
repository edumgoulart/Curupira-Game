#!/bin/bash
# Gera o pacote do R36S (PortMaster) em game/build/r36s/:
#   - pasta pronta para copiar:  game/build/r36s/curupira/  (Curupira.sh + curupira/)
#   - zip:                       game/build/r36s/curupira.zip
# Uso: portmaster/gerar_port.sh [caminho do Godot 4.7.1]
set -e
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
GODOT="${1:-${GODOT:-$RAIZ/../../Godot_v4.7.1-stable_linux.x86_64}}"
SAIDA="$RAIZ/game/build/r36s"
PACOTE="$SAIDA/curupira"

rm -rf "$SAIDA"
mkdir -p "$PACOTE/curupira"
cp "$RAIZ/portmaster/Curupira.sh" "$PACOTE/"
chmod +x "$PACOTE/Curupira.sh"
cp "$RAIZ/portmaster/curupira/port.json" "$RAIZ/portmaster/curupira/curupira.gptk" "$PACOTE/curupira/"

"$GODOT" --headless --path "$RAIZ/game" --export-pack "R36S" "$PACOTE/curupira/curupira.pck"

(cd "$PACOTE" && zip -qr "$SAIDA/curupira.zip" Curupira.sh curupira)
echo "Pronto: $PACOTE  e  $SAIDA/curupira.zip"
