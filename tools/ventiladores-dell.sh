#!/usr/bin/env bash
# ventiladores-dell.sh — ventiladores al máximo durante un build largo y vuelta a
# automático, en equipos Dell con el driver dell_smm (Precision, OptiPlex…).
#
#   ./tools/ventiladores-dell.sh estado   RPM y temperaturas (sin root)
#   ./tools/ventiladores-dell.sh max      manual al máximo (sudo)
#   ./tools/ventiladores-dell.sh auto     devuelve el control al BIOS (sudo)
#
# Busca el hwmon por nombre: el número (hwmon3…) cambia entre reinicios.
# Ojo: en modo manual los ventiladores quedan fijos hasta "auto" o reinicio.
set -euo pipefail

HW=""
for h in /sys/class/hwmon/hwmon*; do
  [[ "$(cat "$h/name" 2>/dev/null)" == dell_smm ]] && { HW=$h; break; }
done
[[ -n "$HW" ]] || { echo "No hay dell_smm (¿no es Dell o falta 'modprobe dell_smm_hwmon'?)" >&2; exit 1; }

estado() {
  sensors dell_smm-isa-* 2>/dev/null | grep -E 'Fan' || true
  sensors coretemp-isa-* 2>/dev/null | grep -E 'Package' || true
  for e in "$HW"/pwm*_enable; do
    printf '%s = %s\n' "$(basename "$e")" "$(cat "$e" 2>/dev/null || echo '?')"
  done | sed 's/= 1$/= 1 (manual)/; s/= 2$/= 2 (automático)/'
}

case "${1:-estado}" in
  estado) estado ;;
  max)
    for e in "$HW"/pwm*_enable; do
      echo 1   | sudo tee "$e" >/dev/null
      echo 255 | sudo tee "${e%_enable}" >/dev/null
    done
    sleep 3; estado ;;
  auto)
    for e in "$HW"/pwm*_enable; do echo 2 | sudo tee "$e" >/dev/null; done
    sleep 3; estado ;;
  *) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
