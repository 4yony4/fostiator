#!/bin/bash
# Captura SOLO la ventana del juego en macOS (nunca la pantalla entera).
# Uso: con el juego abierto (flutter run -d macos), tool/captura.sh salida.png
set -e
SALIDA="${1:?uso: tool/captura.sh salida.png}"
WID=$(swift - <<'SWIFT'
import CoreGraphics
let l = CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as! [[String: Any]]
for w in l {
  if (w["kCGWindowOwnerName"] as? String) == "fostiator",
     let b = w["kCGWindowBounds"] as? [String: Any],
     (b["Height"] as? Double ?? 0) > 200 {
    print(w["kCGWindowNumber"]!); break
  }
}
SWIFT
)
[ -n "$WID" ] || { echo "No hay ninguna ventana de fostiator abierta" >&2; exit 1; }
screencapture -x -o -l "$WID" "$SALIDA"
echo "$SALIDA"
