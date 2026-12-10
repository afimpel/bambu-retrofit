#!/usr/bin/env bash
# bambu-retrofit.sh — lanza Bambu Studio en CPUs sin AVX2/FMA/BMI2
# (Xeon Sandy/Ivy Bridge y anteriores).
#
# Orden de preferencia:
#   1. Build local optimizado (dist/current, generado por ./build.sh con
#      -march=sandybridge): no usa instrucciones que la CPU no tenga.
#   2. Flatpak de Flathub (com.bambulab.BambuStudio) si no hay build local.
#   Si cualquiera muere con SIGILL (p. ej. por un plugin cerrado de Bambu:
#   libagora_rtc_sdk / libBambuSource, que vienen con AVX2), relanza dentro de
#   Intel SDE emulando Haswell sólo para las instrucciones que faltan.
#
# Uso: bambu-retrofit.sh [opciones] [-- args para bambu-studio]
#   -u, --update      actualizar antes de lanzar (build local: ./build.sh;
#                     flatpak: flatpak update)
#   -f, --flatpak     usar el flatpak aunque exista el build local
#   -o, --own-config  build local con su propia config (~/.config/BambuStudio)
#                     en vez de compartir la del flatpak
#   -s, --sde         forzar Intel SDE desde el arranque
#   -n, --no-sde      no reintentar con SDE ante SIGILL
#   -N, --numa        intercalar memoria entre sockets (numactl --interleave=all)
#   -i, --info        sólo mostrar diagnóstico y salir
#   -h, --help
#
# Variables:
#   SDE_DIR   carpeta de Intel SDE (default: /opt/intel-sde o ~/.local/opt/sde)
#   SDE_CHIP  CPU a emular (default: -hsw = Haswell)
#   LOG_DIR   logs (default: ~/.cache/bambu-retrofit)
#   DATA_DIR  carpeta de datos del build local (default: la del flatpak,
#             ~/.var/app/com.bambulab.BambuStudio/config/BambuStudio: mismo
#             login, perfiles, impresoras y plugin de red que el flatpak)

set -uo pipefail

ROOT=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
# Migración desde el nombre anterior (bambustudio-xeon, v1.0.0)
for _old in "$HOME/.local/share/bambustudio-xeon" "$HOME/.cache/bambustudio-xeon"; do
  _new="${_old/bambustudio-xeon/bambu-retrofit}"
  if [[ -d "$_old" && ! -e "$_new" ]]; then mv "$_old" "$_new" && echo "[bambu-retrofit] migrado: $_old -> $_new"; fi
done
WORK="${BAMBU_WORK:-$HOME/.local/share/bambu-retrofit}"   # donde compila ./build.sh
LOCAL_APP="$WORK/dist/current"
APP_ID="com.bambulab.BambuStudio"
if [[ -z "${SDE_DIR:-}" ]]; then
  for d in /opt/intel-sde "$HOME/.local/opt/sde"; do [[ -x "$d/sde64" ]] && { SDE_DIR=$d; break; }; done
  SDE_DIR="${SDE_DIR:-/opt/intel-sde}"
fi
SDE_CHIP="${SDE_CHIP:--hsw}"
LOG_DIR="${LOG_DIR:-$HOME/.cache/bambu-retrofit}"
SDE_URL_INFO="https://www.intel.com/content/www/us/en/download/684897/intel-software-development-emulator.html"

FLATPAK_DATA="$HOME/.var/app/$APP_ID/config/BambuStudio"
DATA_DIR="${DATA_DIR:-$FLATPAK_DATA}"
DO_UPDATE=0 OWN_CONFIG=0 FORCE_FLATPAK=0 FORCE_SDE=0 ALLOW_SDE=1 USE_NUMA=0 ONLY_INFO=0
APP_ARGS=()

c_ok=$'\e[32m' c_warn=$'\e[33m' c_err=$'\e[31m' c_off=$'\e[0m'
[[ -t 1 ]] || { c_ok= c_warn= c_err= c_off=; }
info() { printf '%s[bambu-retrofit]%s %s\n' "$c_ok" "$c_off" "$*"; }
warn() { printf '%s[bambu-retrofit]%s %s\n' "$c_warn" "$c_off" "$*" >&2; }
die()  { printf '%s[bambu-retrofit]%s %s\n' "$c_err" "$c_off" "$*" >&2; exit 1; }

while (($#)); do
  case "$1" in
    -u|--update)  DO_UPDATE=1 ;;
    -f|--flatpak) FORCE_FLATPAK=1 ;;
    -o|--own-config) OWN_CONFIG=1 ;;
    -s|--sde)     FORCE_SDE=1 ;;
    -n|--no-sde)  ALLOW_SDE=0 ;;
    -N|--numa)    USE_NUMA=1 ;;
    -i|--info)    ONLY_INFO=1 ;;
    -h|--help)    sed -n '2,32p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    --)           shift; APP_ARGS+=("$@"); break ;;
    *)            APP_ARGS+=("$1") ;;
  esac
  shift
done

MODE=flatpak
[[ -x "$LOCAL_APP/bin/bambu-studio" ]] && ((!FORCE_FLATPAK)) && MODE=local

# ---------- diagnóstico ----------
cpu_flags=" $(grep -m1 '^flags' /proc/cpuinfo | cut -d: -f2) "
has() { [[ "$cpu_flags" == *" $1 "* ]]; }
cpu_model=$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2- | sed 's/^ *//')
ucode=$(grep -m1 '^microcode' /proc/cpuinfo | awk '{print $3}')
missing=()
for f in sse4_2 avx avx2 fma bmi1 bmi2 f16c movbe; do has "$f" || missing+=("$f"); done

show_info() {
  info "bambu-retrofit $(cat "$ROOT/VERSION" 2>/dev/null || echo dev)"
  info "CPU:       $cpu_model"
  info "Microcode: ${ucode:-?}  $(dpkg-query -W -f='(intel-microcode ${Version})' intel-microcode 2>/dev/null || echo '(intel-microcode no instalado)')"
  info "Sockets/hilos: $(lscpu | awk -F: '/^Socket\(s\)/{gsub(/ /,"",$2);print $2}') / $(nproc)"
  if ((${#missing[@]})); then
    warn "Faltan instrucciones: ${missing[*]}"
  else
    info "CPU con x86-64-v3 completo"
  fi
  if command -v glxinfo >/dev/null; then
    info "GPU: $(glxinfo -B 2>/dev/null | awk -F': ' '/OpenGL renderer/{print $2}')"
  fi
  if [[ -f "$LOCAL_APP/BUILD_INFO" ]]; then
    info "Build local: $(tr '\n' ' ' < "$LOCAL_APP/BUILD_INFO")"
  else
    info "Build local: no hay (correr ./build.sh)"
  fi
  if command -v flatpak >/dev/null && flatpak info "$APP_ID" &>/dev/null; then
    info "Flatpak: $(LC_ALL=C flatpak info "$APP_ID" | awk -F': ' '/Version/{print $2; exit}')"
  fi
  [[ -x "$SDE_DIR/sde64" ]] && info "Intel SDE: $SDE_DIR/sde64" || info "Intel SDE: no instalado ($SDE_DIR)"
  info "Modo de lanzamiento: $MODE"
  [[ $MODE == local ]] && info "Datos: ${DATA_DIR:-~/.config/BambuStudio (propia)}"
}
((OWN_CONFIG)) && DATA_DIR=""
show_info
((ONLY_INFO)) && exit 0

# ---------- actualización ----------
if ((DO_UPDATE)); then
  if [[ $MODE == local ]]; then
    info "Actualizando build local (./build.sh)…"
    "$ROOT/build.sh" || warn "falló el build, sigo con el que ya está"
  else
    flatpak update -y "$APP_ID" || warn "falló flatpak update"
  fi
fi
if [[ $MODE == flatpak ]] && ! flatpak info "$APP_ID" &>/dev/null; then
  info "No hay build local ni flatpak: instalando $APP_ID…"
  flatpak install -y --user flathub "$APP_ID" || die "no se pudo instalar"
fi

mkdir -p "$LOG_DIR"
LOG="$LOG_DIR/$(date +%Y%m%d-%H%M%S)-$MODE.log"
ls -1t "$LOG_DIR"/*.log 2>/dev/null | tail -n +11 | xargs -r rm -f

PREFIX=()
if ((USE_NUMA)); then
  command -v numactl >/dev/null && PREFIX=(numactl --interleave=all) || warn "numactl no instalado, ignoro --numa"
fi

export mesa_glthread=true   # driver GL en otro hilo: ayuda con CPUs de poco IPC

# Idioma: Bambu (wxWidgets) necesita el locale del país "principal" de cada
# traducción (es -> es_ES, pt_BR, fr_FR…). Si el sistema no lo tiene generado,
# cae al inglés. En vez de pedir root (locale-gen), se compilan con localedef
# en $WORK/locale y se pasan por LOCPATH. Se incluye también el locale del
# usuario ($LANG, ej. es_AR) para fechas y números.
prepare_locales() {
  local dir="$WORK/locale" want=() l lang
  lang=$(grep -oE '"language": *"[^"]+"' "${DATA_DIR:-$HOME/.config/BambuStudio}/BambuStudio.conf" 2>/dev/null \
         | sed -E 's/.*"([^"]+)"$/\1/')
  case "${lang:-${LANG%%_*}}" in
    es) want+=(es_ES) ;; pt_BR) want+=(pt_BR) ;; zh_CN) want+=(zh_CN) ;; zh_TW) want+=(zh_TW) ;;
    en|C|"") ;; *) l=${lang:-${LANG%%_*}}; want+=("${l}_${l^^}") ;;
  esac
  [[ -n "${LANG:-}" && "$LANG" != C* ]] && want+=("${LANG%%.*}")
  want+=(en_US)
  local need=0
  for l in "${want[@]}"; do
    locale -a 2>/dev/null | grep -qiE "^${l}\.utf-?8$" && continue
    need=1
    [[ -d "$dir/$l.UTF-8" ]] && continue
    [[ -f "/usr/share/i18n/locales/$l" ]] || { warn "no hay fuente de locale para $l"; continue; }
    mkdir -p "$dir"
    localedef -i "$l" -f UTF-8 "$dir/$l.UTF-8" 2>/dev/null && info "Locale $l.UTF-8 compilado en $dir"
  done
  # LOCPATH reemplaza la ruta del sistema: sólo se usa si hizo falta, y con
  # todos los locales pedidos adentro (los que ya existen se compilan también).
  if ((need)); then
    for l in "${want[@]}"; do
      [[ -d "$dir/$l.UTF-8" || ! -f "/usr/share/i18n/locales/$l" ]] || localedef -i "$l" -f UTF-8 "$dir/$l.UTF-8" 2>/dev/null
    done
    export LOCPATH="$dir"
  fi
}

run() {   # $1 = native|sde
  local sde=()
  if [[ $1 == sde ]]; then
    if [[ ! -x "$SDE_DIR/sde64" ]]; then
      warn "Intel SDE no está en $SDE_DIR. Bajalo de: $SDE_URL_INFO"
      warn "  mkdir -p $SDE_DIR && tar xf sde-external-*-lin.tar.xz -C $SDE_DIR --strip-components=1"
      return 1
    fi
    sde=("$SDE_DIR/sde64" "$SDE_CHIP" -skip-int3 --)
    info "Bajo Intel SDE ($SDE_CHIP): más lento, sin SIGILL"
  fi
  info "Lanzando ($MODE/$1) — log: $LOG"
  if [[ $MODE == local ]]; then
    local dd=()
    if [[ -n "$DATA_DIR" ]]; then mkdir -p "$DATA_DIR"; dd=(--datadir "$DATA_DIR"); fi
    prepare_locales
    # Mismo entorno que el flatpak (ver /app/bin/entrypoint y su [Environment])
    LD_LIBRARY_PATH="$LOCAL_APP/bin${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
    LC_ALL=C.UTF-8 SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt \
      "${PREFIX[@]}" "${sde[@]}" "$LOCAL_APP/bin/bambu-studio" "${dd[@]}" "${APP_ARGS[@]}" 2>&1 | tee -a "$LOG"
  elif [[ $1 == sde ]]; then
    # Pin necesita ptrace dentro del sandbox -> --allow=devel
    "${PREFIX[@]}" flatpak run --env=LC_ALL=C.UTF-8 --env=mesa_glthread=true --allow=devel \
      --filesystem="$SDE_DIR":ro --command="$SDE_DIR/sde64" "$APP_ID" \
      "$SDE_CHIP" -skip-int3 -- /app/bin/bambu-studio "${APP_ARGS[@]}" 2>&1 | tee -a "$LOG"
  else
    "${PREFIX[@]}" flatpak run --env=LC_ALL=C.UTF-8 --env=mesa_glthread=true \
      "$APP_ID" "${APP_ARGS[@]}" 2>&1 | tee -a "$LOG"
  fi
  return "${PIPESTATUS[0]}"
}

if ((FORCE_SDE)); then run sde; exit $?; fi

run native; rc=$?
if (( rc == 132 )) || grep -qiE 'illegal instruction|SIGILL' "$LOG"; then
  warn "Murió por instrucción ilegal (rc=$rc)"
  ((ALLOW_SDE)) && { run sde; rc=$?; } || warn "reintento con SDE desactivado"
elif (( rc != 0 )); then
  warn "Salió con código $rc — ver $LOG"
fi
exit "$rc"
