#!/usr/bin/env bash
# install-desktop.sh — crea los accesos de "Bambu Retrofit" en el menú de
# aplicaciones y en el escritorio. Idempotente: se puede volver a correr.
#   ./install-desktop.sh            instala
#   ./install-desktop.sh --default  además la deja como app por defecto para
#                                   bambustudio:// (MakerWorld), .3mf, .stl, .step…
#   ./install-desktop.sh --remove   quita los accesos
set -euo pipefail

ROOT=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
NAME="bambu-retrofit"
APPS="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
DESK=$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")
ICON="$ROOT/share/BambuStudio.svg"

if [[ "${1:-}" == --remove ]]; then
  rm -f "$APPS/$NAME.desktop" "$DESK/$NAME.desktop" "$APPS/bambustudio-xeon.desktop" "$DESK/bambustudio-xeon.desktop"
  update-desktop-database "$APPS" 2>/dev/null || true
  echo "Accesos eliminados"; exit 0
fi

# Accesos del nombre anterior (v1.0.0)
rm -f "$APPS/bambustudio-xeon.desktop" "$DESK/bambustudio-xeon.desktop"

mkdir -p "$ROOT/share" "$APPS" "$DESK"
WORK="${BAMBU_WORK:-$HOME/.local/share/bambu-retrofit}"
for c in "$WORK/dist/current/resources/images/BambuStudio.svg" "$WORK/src/resources/images/BambuStudio.svg"; do
  [[ -f "$c" ]] && { cp -f "$c" "$ICON"; break; }
done
[[ -f "$ICON" ]] || ICON="com.bambulab.BambuStudio"   # icono del flatpak como respaldo

L="$ROOT/bambu-retrofit.sh"
cat > "$APPS/$NAME.desktop" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=Bambu Retrofit
GenericName=3D Printing Slicer
Comment=Bambu Studio compilado para CPUs sin AVX2
Comment[en]=Bambu Studio built for CPUs without AVX2
Comment[es]=Bambu Studio compilado para CPUs sin AVX2
Icon=$ICON
Exec="$L" %F
Terminal=false
Categories=Graphics;3DGraphics;Engineering;
Keywords=3D;printing;slicer;bambu;gcode;
MimeType=model/stl;model/3mf;application/vnd.ms-3mfdocument;application/prs.wavefront-obj;application/x-amf;model/step;x-scheme-handler/bambustudio;
StartupNotify=true
StartupWMClass=bambu-studio
Actions=update;sde;flatpak;

[Desktop Action update]
Name=Actualizar (recompilar última versión) y abrir
Name[en]=Update (build latest release) and open
Exec=x-terminal-emulator -e "$L" --update

[Desktop Action sde]
Name=Abrir con emulación Intel SDE (si crashea)
Name[en]=Open under Intel SDE emulation (if it crashes)
Exec="$L" --sde

[Desktop Action flatpak]
Name=Abrir versión Flatpak
Name[en]=Open the Flatpak version
Exec="$L" --flatpak
EOF

install -m 755 "$APPS/$NAME.desktop" "$DESK/$NAME.desktop"
# GNOME/Nautilus pide marcar el lanzador del escritorio como confiable
command -v gio >/dev/null && gio set "$DESK/$NAME.desktop" metadata::trusted true 2>/dev/null || true
desktop-file-validate "$APPS/$NAME.desktop" 2>/dev/null || true
update-desktop-database "$APPS" 2>/dev/null || true
if [[ "${1:-}" == --default ]]; then
  for m in x-scheme-handler/bambustudio model/3mf application/vnd.ms-3mfdocument \
           model/stl model/step application/prs.wavefront-obj application/x-amf; do
    xdg-mime default "$NAME.desktop" "$m" 2>/dev/null
  done
  echo "Por defecto para bambustudio:// y modelos 3D: $NAME.desktop"
fi
echo "Accesos creados:"
echo "  $APPS/$NAME.desktop"
echo "  $DESK/$NAME.desktop"
