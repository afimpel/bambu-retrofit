#!/usr/bin/env bash
# build.sh — compila Bambu Studio desde el código oficial optimizado para una
# CPU concreta (default: la de esta máquina, ej. sandybridge), dentro de Docker.
#
# Uso: ./build.sh [opciones] [TAG]
#   TAG               ej. v02.09.02.65 (default: último release publicado)
#   -a, --arch ARCH   -march/-mtune: auto (default: la de esta CPU según gcc),
#                     sandybridge, ivybridge, westmere, nehalem, btver2…
#   -c, --clean       borra el build de la app (no las deps) antes de compilar
#   -D, --clean-deps  recompila también las dependencias
#   -j N              hilos de compilación (default: nproc)
#   -f, --force       compilar aunque dist/current ya sea esa versión
#   -C, --check       sólo decir si hay versión nueva (exit 0 = al día, 10 = hay nueva)
#   -l, --list        listar los últimos releases y salir
#   -h, --help
#
# Sin argumentos: si dist/current ya es el último release para esa arch, no
# hace nada. Si no, compila, prueba (slice de un cubo) y recién ahí activa.
#
# Trabaja en $BAMBU_WORK (default ~/.local/share/bambu-retrofit, debe ser
# ext4/xfs/btrfs, NO ntfs-3g). Ahí quedan src/, cache/, logs/ y dist/.
# Resultado: dist/<tag>-<arch>/ (app lista) y dist/current -> la última.
# Lo lanza ./bambu-retrofit.sh. Para actualizar: ./build.sh (y listo).
#
# Cachés (en cache/, se pueden borrar sin romper nada):
#   cache/downloads   tarballs de las deps
#   cache/deps/<hash> deps compiladas; el hash es el árbol git de deps/ + arch,
#                     así sólo se recompilan cuando Bambu las cambia
#   cache/ccache      ccache: un update chico recompila rápido

set -euo pipefail

ROOT=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
# Todo lo pesado (código, builds, cachés, dist) va a un filesystem nativo:
# compilar sobre NTFS/ntfs-3g (FUSE) es decenas de veces más lento.
# Migración desde el nombre anterior (bambustudio-xeon, v1.0.0)
for _old in "$HOME/.local/share/bambustudio-xeon" "$HOME/.cache/bambustudio-xeon"; do
  _new="${_old/bambustudio-xeon/bambu-retrofit}"
  if [[ -d "$_old" && ! -e "$_new" ]]; then mv "$_old" "$_new" && echo "[bambu-retrofit] migrado: $_old -> $_new"; fi
done
WORK="${BAMBU_WORK:-$HOME/.local/share/bambu-retrofit}"
REPO_URL="https://github.com/bambulab/BambuStudio.git"
IMAGE="bambu-retrofit-builder:trixie"
ARCH="${BAMBU_ARCH:-auto}"
VERSION=$(cat "$ROOT/VERSION" 2>/dev/null || echo dev)
JOBS=$(nproc)
CLEAN=0 CLEAN_DEPS=0 FORCE=0 CHECK=0 TAG=""

info() { printf '\e[32m[build]\e[0m %s\n' "$*"; }
die()  { printf '\e[31m[build]\e[0m %s\n' "$*" >&2; exit 1; }

latest_tags() {
  git ls-remote --tags --refs "$REPO_URL" | grep -oE 'v[0-9]{2}\.[0-9]{2}\.[0-9]{2}\.[0-9]+$' | sort -V | tail -n "${1:-1}"
}

while (($#)); do
  case "$1" in
    -a|--arch)       ARCH="$2"; shift ;;
    -c|--clean)      CLEAN=1 ;;
    -D|--clean-deps) CLEAN_DEPS=1 ;;
    -j)              JOBS="$2"; shift ;;
    -f|--force)      FORCE=1 ;;
    -C|--check)      CHECK=1 ;;
    -l|--list)       latest_tags 10; exit 0 ;;
    -h|--help)       sed -n '2,30p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    v*)              TAG="$1" ;;
    *)               die "opción desconocida: $1" ;;
  esac
  shift
done

command -v docker >/dev/null || die "docker no está instalado"
if [[ "$ARCH" == auto || "$ARCH" == native ]]; then
  # nombre concreto (no "native"): queda en el nombre de la carpeta y el hash de deps
  ARCH=$(gcc -march=native -Q --help=target 2>/dev/null | awk '$1=="-march="{print $2}' || true)
  [[ -n "$ARCH" && "$ARCH" != native ]] || die "no pude detectar la arch con gcc; usá -a <arch>"
fi
command -v git >/dev/null || die "git no está instalado"

[[ -n "$TAG" ]] || TAG=$(latest_tags 1)
[[ -n "$TAG" ]] || die "no pude obtener el último tag de $REPO_URL"
CUR_INFO="$WORK/dist/current/BUILD_INFO"
cur_tag=$(sed -n 's/^tag=//p' "$CUR_INFO" 2>/dev/null || true)
cur_arch=$(sed -n 's/^arch=//p' "$CUR_INFO" 2>/dev/null || true)
if ((CHECK)); then
  if [[ "$cur_tag" == "$TAG" && "$cur_arch" == "$ARCH" ]]; then
    info "Al día: $TAG ($ARCH)"; exit 0
  fi
  info "Hay que compilar: ${cur_tag:-ninguna} (${cur_arch:-–}) -> $TAG ($ARCH)"; exit 10
fi
if ((!FORCE)) && [[ "$cur_tag" == "$TAG" && "$cur_arch" == "$ARCH" ]]; then
  info "Ya está compilada y activa $TAG ($ARCH). Nada que hacer (--force para recompilar)."
  exit 0
fi

mkdir -p "$WORK"
exec 9>"$WORK/.build.lock"
flock -n 9 || die "ya hay otro build corriendo (lock: $WORK/.build.lock)"

fs=$(findmnt -no FSTYPE --target "$(dirname "$WORK")" 2>/dev/null || true)
[[ "$fs" == fuseblk || "$fs" == ntfs* || "$fs" == vfat || "$fs" == exfat ]] && \
  die "BAMBU_WORK=$WORK está en $fs: usá un filesystem nativo de Linux"
info "bambu-retrofit $VERSION · trabajo en: $WORK ($fs)"
info "Versión: $TAG   arch: $ARCH   hilos: $JOBS"

mkdir -p "$WORK"/{cache/downloads,cache/deps,cache/ccache,dist,logs}
LOG="$WORK/logs/build-$TAG-$ARCH-$(date +%Y%m%d-%H%M%S).log"
info "Log: $LOG"
exec > >(tee -a "$LOG") 2>&1

# ---------- código fuente ----------
SRC="$WORK/src"
if [[ ! -d "$SRC/.git" ]]; then
  git clone --filter=blob:none "$REPO_URL" "$SRC"
fi
git -C "$SRC" fetch --force --tags --depth 1 origin "refs/tags/$TAG:refs/tags/$TAG"
git -C "$SRC" reset --hard -q
git -C "$SRC" checkout -q --force "$TAG"
git -C "$SRC" clean -fdq -e /build -e /deps/build   # deja intactos los builds

# Ajustes locales (sobre el árbol limpio, se rehacen en cada build):
# GMP se configura con su propio CFLAGS e ignora el del entorno.
sed -i "s|-fomit-frame-pointer -fno-common\")|-fomit-frame-pointer -fno-common -march=$ARCH -mtune=$ARCH\")|" \
  "$SRC/deps/GMP/GMP.cmake"
grep -q "march=$ARCH" "$SRC/deps/GMP/GMP.cmake" || die "no pude aplicar -march a GMP (¿cambió GMP.cmake?)"

# GitLab responde 403 a descargas automáticas (anti-bot). OpenMeshCraft baja
# Eigen de ahí: se cambia por el mirror oficial en GitHub del MISMO commit.
# Los zips se regeneran en cada forja (cambia el hash del archivo, no el
# contenido), así que se baja el zip de GitHub, se calcula su SHA256 y se
# reescriben URL y hash. Verificado para 68f4e58c: contenido idéntico
# archivo por archivo al zip de la API de GitLab.
for f in $(grep -rl 'gitlab.com/libeigen/eigen/-/archive/' "$SRC/deps" --include='*.cmake' 2>/dev/null); do
  for sha in $(grep -oE 'gitlab\.com/libeigen/eigen/-/archive/[0-9a-f]{40}' "$f" | grep -oE '[0-9a-f]{40}' | sort -u); do
    zip="$WORK/cache/downloads/eigen-github-$sha.zip"
    if [[ ! -s "$zip" ]]; then
      curl -fsSL --retry 3 -o "$zip.part" "https://github.com/eigen-mirror/eigen/archive/$sha.zip" \
        || die "no pude bajar Eigen $sha del mirror de GitHub"
      mv "$zip.part" "$zip"
    fi
    new_hash=$(sha256sum "$zip" | cut -c1-64 | tr a-f A-F)
    # la línea siguiente a la URL es el hash esperado
    awk -v sha="$sha" -v h="$new_hash" '
      fix && /"[0-9A-Fa-f]{64}"/ { sub(/"[0-9A-Fa-f]{64}"/, "\"" h "\""); fix=0 }
      index($0, "gitlab.com/libeigen/eigen/-/archive/" sha) {
        sub(/https:\/\/gitlab\.com\/libeigen\/eigen\/-\/archive\/[0-9a-f]+\/eigen-[0-9a-f]+\.zip/,
            "https://github.com/eigen-mirror/eigen/archive/" sha ".zip"); fix=1 }
      { print }' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
    grep -q "eigen-mirror/eigen/archive/$sha" "$f" && grep -q "$new_hash" "$f" \
      || die "no pude reescribir la URL de Eigen en $f"
    info "Eigen $sha (${f#$SRC/}): GitLab -> mirror de GitHub"
  done
done

DEPS_HASH="$(git -C "$SRC" rev-parse "HEAD:deps" | cut -c1-12)-$ARCH"
DEPS_DIR="$WORK/cache/deps/$DEPS_HASH"
((CLEAN_DEPS)) && rm -rf "$DEPS_DIR"
((CLEAN)) && rm -rf "$SRC/build"

# ---------- imagen de build ----------
if ! docker image inspect "$IMAGE" &>/dev/null || [[ "$ROOT/docker/Dockerfile" -nt "$WORK/cache/.image-stamp" ]]; then
  info "Construyendo imagen $IMAGE…"
  docker build -t "$IMAGE" "$ROOT/docker"
  touch "$WORK/cache/.image-stamp"
fi

# ---------- compilación dentro del contenedor ----------
OPT="-O2 -march=$ARCH -mtune=$ARCH -pipe"
docker run --rm -i \
  --user "$(id -u):$(id -g)" \
  -v "$WORK:/work" -w /work/src \
  -e HOME=/tmp -e CCACHE_DIR=/work/cache/ccache -e CCACHE_MAXSIZE=20G \
  -e CMAKE_C_COMPILER_LAUNCHER=ccache -e CMAKE_CXX_COMPILER_LAUNCHER=ccache \
  -e CFLAGS="$OPT" -e CXXFLAGS="$OPT" \
  -e CMAKE_BUILD_PARALLEL_LEVEL="$JOBS" \
  -e DEPS_DIR="/work/cache/deps/$DEPS_HASH" -e TAG="$TAG" -e ARCH="$ARCH" \
  "$IMAGE" bash -euo pipefail -s <<'IN_CONTAINER'
git config --global --add safe.directory '*'   # los patches de deps usan git apply

if [[ ! -f "$DEPS_DIR/.done" ]]; then
  echo "==> Dependencias ($DEPS_DIR)"
  rm -rf deps/build "$DEPS_DIR"
  cmake -S deps -B deps/build -G Ninja \
        -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DDEP_WX_GTK3=ON \
        -DDEP_DOWNLOAD_DIR=/work/cache/downloads \
        -DDESTDIR="$DEPS_DIR"
  cmake --build deps/build
  touch "$DEPS_DIR/.done"
  rm -rf deps/build
else
  echo "==> Dependencias en caché: $DEPS_DIR"
fi

echo "==> Bambu Studio $TAG"
sed -i "s/+UNKNOWN/_$(date '+%F')/" version.inc
cmake -S . -B build -G Ninja \
      -DCMAKE_PREFIX_PATH="$DEPS_DIR/usr/local" \
      -DSLIC3R_STATIC=1 -DSLIC3R_GTK=3 \
      -DCMAKE_BUILD_TYPE=Release -DBBL_RELEASE_TO_PUBLIC=1 -DBBL_INTERNAL_TESTING=0
cmake --build build --target BambuStudio

echo "==> Empaquetando"
cd build && bash src/BuildLinuxImage.sh >/dev/null && cd ..
ccache -s | head -5 || true
IN_CONTAINER

# ---------- instalación en dist/ (se activa sólo si pasa la prueba) ----------
OUT="$WORK/dist/$TAG-$ARCH"
NEW="$OUT.new"
rm -rf "$NEW"
cp -a "$SRC/build/package" "$NEW"
printf '%s\n' "tag=$TAG" "arch=$ARCH" "cflags=-O2 -march=$ARCH -mtune=$ARCH" \
       "built=$(date -Is)" "deps=$DEPS_HASH" > "$NEW/BUILD_INFO"

# Chequeos: librerías faltantes en el host y que no haya AVX2/FMA/BMI2 en el binario
missing=$(LD_LIBRARY_PATH="$NEW/bin" ldd "$NEW/bin/bambu-studio" | grep 'not found' || true)
[[ -z "$missing" ]] || { printf '%s\n' "$missing"; die "faltan librerías en el host; no se activa"; }
# Instrucciones AVX2/FMA/BMI fuera de funciones con dispatch en runtime
# (OpenCV opt_AVX2/opt_AVX512_SKX, Blosc *_avx2, zstd *_bmi2: sólo corren si
# la CPU las tiene). Lo que quede fuera de esas daría SIGILL en esta CPU.
read -r v3_total v3_bad < <(objdump -d --no-show-raw-insn "$NEW/bin/bambu-studio" 2>/dev/null | awk '
  /^[0-9a-f]+ <.*>:$/ { fn=$2; next }
  $2 ~ /^(vextracti128|vinserti128|vperm2i128|vpbroadcast[bwdq]|vpgather[dq][dq]|vfn?m(add|sub)[0-9]+[ps][sd]|shlx|shrx|sarx|pdep|pext|andn|vcvtph2ps|vcvtps2ph)$/ {
    t++; if (fn !~ /opt_AVX|avx2|AVX2|avx512|_bmi2|haswell|_fma/) b++ }
  END { print t+0, b+0 }')
info "AVX2/FMA/BMI en el binario: $v3_total (todas en código con dispatch), fuera de dispatch: $v3_bad"
((v3_bad == 0)) || die "hay $v3_bad instrucciones AVX2/FMA/BMI sin dispatch: daría SIGILL en esta CPU; no se activa"

# Prueba real: slice por CLI de un cubo, con datadir descartable
T=$(mktemp -d "${TMPDIR:-/tmp}/bambu-smoke.XXXX")
if LD_LIBRARY_PATH="$NEW/bin" LC_ALL=C.UTF-8 timeout 300 "$NEW/bin/bambu-studio" \
     --datadir "$T/data" --slice 0 --arrange 1 --outputdir "$T/out" "$ROOT/share/test-cube.stl" \
     >"$T/smoke.log" 2>&1 && [[ -s "$T/out/plate_1.gcode" ]]; then
  info "Prueba OK: slice de cubo -> $(wc -l < "$T/out/plate_1.gcode") líneas de gcode"
  rm -rf "$T"
else
  tail -20 "$T/smoke.log"
  die "la prueba de slice FALLÓ; queda activa la versión anterior. Build sin activar: $NEW (log: $T/smoke.log)"
fi

rm -rf "$OUT" && mv "$NEW" "$OUT"
ln -sfn "$(basename "$OUT")" "$WORK/dist/current"
[[ -e "$ROOT/dist" && ! -L "$ROOT/dist" ]] || ln -sfn "$WORK/dist" "$ROOT/dist" 2>/dev/null || true

# Deja sólo las últimas 3 compilaciones
ls -1dt "$WORK"/dist/v*-* 2>/dev/null | grep -v "\.new$" | tail -n +4 | xargs -r rm -rf
info "Listo: $OUT  (dist/current)"
