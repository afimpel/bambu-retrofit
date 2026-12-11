# Explicación técnica

🇪🇸 **Español** · [🇬🇧 English](TECHNICAL.md)

Documento de referencia de **bambu-retrofit**. Todos los números salen de
mediciones hechas en el equipo de referencia el 10/12/2026:
Dell Precision T7610, 2× Intel Xeon E5-2687W (Sandy Bridge-EP, 8C/16T c/u),
110 GiB RAM, Radeon RX 550 (radeonsi, Mesa 26.1.6), Parrot 7.5 (base Debian 13),
KDE Plasma sobre Wayland.

---

## 1. El problema: x86-64-v3 y `SIGILL`

Desde 2020 la ABI x86-64 define niveles de microarquitectura:

| Nivel | Agrega | Primera CPU Intel / AMD |
|---|---|---|
| x86-64 (v1) | SSE2 | todas |
| x86-64-v2 | SSE3, SSSE3, SSE4.1/4.2, POPCNT | Nehalem (2008) / Bulldozer |
| x86-64-v3 | **AVX, AVX2, FMA, BMI1, BMI2, F16C, MOVBE, LZCNT** | **Haswell (2013)** / Excavator |
| x86-64-v4 | AVX-512 | Skylake-SP |

El E5-2687W tiene v2 + AVX, pero **no** v3. Diagnóstico desde `/proc/cpuinfo`:

```
presentes: sse4_2 avx
ausentes : avx2 fma bmi1 bmi2 f16c movbe
microcode: 0x71a (intel-microcode 3.20260925.1)
```

Si un binario ejecuta una instrucción que la CPU no decodifica, el kernel le
manda `SIGILL` y el proceso muere (exit 132 = 128 + 4). El microcode no puede
cambiar eso: corrige errores de instrucciones existentes, no agrega unidades
de ejecución.

### Dispatch en runtime: por qué el Flatpak "anda"

Muchas librerías compilan **varias variantes** de sus funciones críticas y eligen
una al arrancar según `cpuid`:

- OpenCV: `cv::opt_AVX2::…`, `cv::opt_AVX512_SKX::…`
- Blosc / bitshuffle: `bshuf_*_avx2`
- zstd: `HUF_decompress*_bmi2`
- libjpeg-turbo, FFmpeg, OpenSSL: mismo patrón

El binario del Flatpak 2.9.2.65 tiene ~8.600 instrucciones AVX2/FMA/BMI2 y
**sliceó bien** en esta CPU: estaban en ramas de dispatch. El riesgo es el código
que se compila *sin* dispatch para v3 (una decisión de build que puede cambiar
en cualquier versión) y los **plugins cerrados**, que no podemos recompilar:

| Plugin | Uso | Instrucciones AVX2/FMA/BMI |
|---|---|---|
| `libagora_rtc_sdk.so` | video/cámara remota | 1.426 |
| `libBambuSource.so` | cámara (RTSP/GStreamer) | 30 |
| `libagora-fdkaac.so` | audio | 84 |
| `liblive555.so` | streaming | 2 |
| `libbambu_networking.so` | nube, login, impresora | 0 |

No se pudo determinar estáticamente si esas instrucciones de los plugins tienen
dispatch; por eso existe el respaldo con Intel SDE.

## 2. La solución: compilar con `-march` de la CPU

Con `-march=sandybridge`, GCC **no puede** emitir AVX2/FMA/BMI en código normal:
el código propio de Bambu Studio y de sus dependencias queda libre de
instrucciones prohibidas por construcción. Las librerías con dispatch siguen
incluyendo sus variantes AVX2 (usan `__attribute__((target))` o archivos aparte),
pero solo las ejecutan si `cpuid` lo permite.

Flags: `-O2 -march=$ARCH -mtune=$ARCH -pipe`, vía `CFLAGS`/`CXXFLAGS` del entorno,
que CMake toma en el primer configure de cada proyecto (incluidos los
`ExternalProject` de dependencias).

Excepción: **GMP** pisa `CFLAGS` en su `configure`. `build.sh` agrega el
`-march` dentro de `deps/GMP/GMP.cmake` con `sed` sobre el árbol limpio, y
verifica que se aplicó.

### Verificación del binario

Después de cada build, `build.sh` desensambla el ejecutable y cuenta las
instrucciones x86-64-v3 **por función**:

```
mnemónicos: vextracti128 vinserti128 vperm2i128 vpbroadcast{b,w,d,q} vpgather*
            vf(n)madd/sub*  shlx shrx sarx pdep pext andn vcvtph2ps vcvtps2ph
funciones permitidas (dispatch): /opt_AVX|avx2|AVX2|avx512|_bmi2|haswell|_fma/
```

Resultado v02.09.02.65: **14.428** instrucciones, **todas** en funciones de
dispatch, **0 fuera** → se activa. Con 1 o más fuera de dispatch, `build.sh` no
activa la versión.

> Lección aprendida: el primer chequeo usaba un regex por prefijo y contaba
> `pextrw` (SSE2) como `pext` (BMI2). Ahora la coincidencia es exacta.

## 3. Build reproducible en Docker

```
host (Parrot/Debian 13)            contenedor bambu-retrofit-builder:trixie
┌────────────────────────┐         ┌──────────────────────────────┐
│ build.sh               │ docker  │ debian:trixie + toolchain    │
│ ~/.local/share/        │  run -v │ /work  ← bind mount          │
│   bambu-retrofit/ ─────┼────────▶│ cmake + ninja + ccache       │
│     src cache dist     │  --user │ (UID/GID del usuario)        │
└────────────────────────┘         └──────────────────────────────┘
```

- **Base Debian 13** (= base de Parrot 7): el binario enlaza dinámicamente contra
  GTK 3.24, WebKit2GTK 4.1, GStreamer 1.26 y Mesa; compilar con las mismas
  versiones del host garantiza que `ldd` no tenga faltantes.
  Upstream usa Ubuntu 22.04/24.04; para otra distro, cambiar `ARG BASE`.
- La imagen solo tiene herramientas y paquetes `-dev`; el código y los resultados
  viven en el host. Se reconstruye sola si cambia el `Dockerfile`.
- El contenedor corre con el UID/GID del usuario: no quedan archivos de root.
- Paquete de la lista de upstream que **no existe** en Debian 13:
  `libgstreamer-plugins-good1.0-dev` (se quitó; no hace falta).

### Cachés

| Caché | Clave | Efecto |
|---|---|---|
| `cache/deps/<hash>-<arch>` | `git rev-parse HEAD:deps` (árbol de `deps/`) + arch | Las 29 deps solo se recompilan si Bambu las cambia |
| `cache/ccache` (20 GB) | contenido del fuente + flags | Recompilar lo ya visto es casi instantáneo |
| `cache/downloads` | URL + SHA256 | Tarballs de deps sin volver a bajar |

Tiempos medidos (32 hilos):

| Etapa | Tiempo |
|---|---|
| 29 dependencias en ext4, con ccache tibio | ~2,5 min |
| Bambu Studio (848 pasos de ninja, LTO) | ~14,5 min |
| `./build.sh` sin release nuevo | 2 s |

## 4. Problemas reales encontrados

### 4.1 NTFS vía ntfs-3g (FUSE)

El primer build corrió sobre un disco NTFS. Síntomas medidos:

- `configure` de Boost: **1601 s**.
- Compiladores al **5–8 % de CPU**; `mount.ntfs-3g` entre los procesos más activos.
- Carga del sistema ≈ 5 con 32 hilos disponibles.

Causa: un build de C++ hace cientos de miles de `stat`/`open` sobre archivos
chicos; cada uno cruza al espacio de usuario en FUSE. Solución: carpeta de
trabajo en ext4 (`BAMBU_WORK`). Con ccache tibio, las 29 deps tardaron ~2,5 min.
`build.sh` rechaza `fuseblk`, `ntfs*`, `vfat` y `exfat`.

### 4.2 GitLab devuelve 403 a descargas automáticas

OpenMeshCraft (motor de booleanas desde Bambu 2.9.2) baja Eigen como zip de
`gitlab.com/libeigen/eigen/-/archive/<sha>/…zip` con SHA256 fijo. GitLab responde
**HTTP 403** (anti-bot), también cambiando el User-Agent. La API
(`/api/v4/projects/…/repository/archive.zip`) responde 200, pero **los zips se
regeneran**: el hash del archivo difiere del esperado aunque el contenido sea igual.

| Fuente | SHA256 del zip |
|---|---|
| Esperado por Bambu (GitLab web) | `41D12F1F…54C6A662` |
| GitLab API | `1585a3fe…f389ac62` |
| GitHub `eigen-mirror/eigen` | `36d34f46…cb8f62e08` |

Verificación: se descomprimieron los zips de la API de GitLab y del mirror de
GitHub y `diff -r` dio **contenido idéntico (1.805 archivos)**.

Solución genérica en `build.sh`: para cada commit de Eigen de GitLab que aparezca
en `deps/*.cmake`, baja ese commit del mirror de GitHub, calcula el SHA256 y
reescribe URL + hash (con `awk`, solo la línea de la URL y la siguiente). Si
cambia el formato, falla con un mensaje claro.

### 4.3 Interfaz en inglés pese a `language = es`

Bambu usa `wxLocale`, que para la traducción `es` necesita que exista el locale
del sistema `es_ES.UTF-8`. El host solo tenía `es_AR.utf8`, así que
`wxLocale::Init` fallaba y la app caía al inglés. El Flatpak no lo sufre porque
su runtime trae todos los locales.

Solución sin root: el lanzador compila con
`localedef -i es_ES -f UTF-8 …/locale/es_ES.UTF-8` (más el `$LANG` del usuario y
`en_US`) y exporta `LOCPATH`. Como `LOCPATH` *reemplaza* la ruta del sistema,
todos los locales necesarios se compilan en esa carpeta. No existe traducción
latinoamericana en Bambu: es una sola `es`.

### 4.4 `pipefail` + `awk … exit` = salida silenciosa

`gcc -Q --help=target | awk '{…; exit}'`: `awk` termina, `gcc` recibe `SIGPIPE`,
el pipeline falla y con `set -euo pipefail` el script sale sin mensaje. Se quitó
el `exit` temprano y se agregó `|| true`.

## 5. Paridad con el Flatpak

| Aspecto | Flatpak | Build local |
|---|---|---|
| Carpeta de datos | `~/.var/app/com.bambulab.BambuStudio/config/BambuStudio` | la misma, vía `--datadir` |
| Entorno | `LC_ALL=C.UTF-8`, `SSL_CERT_FILE` | lo mismo |
| Plugins de red/cámara | descargados en la carpeta de datos | los mismos `.so` (misma versión 2.9.2) |
| Login / WebView | WebKit2GTK del runtime | WebKit2GTK 4.1 del host |
| Cámara | GStreamer del runtime | GStreamer 1.26 del host (libav, bad, ugly) |
| Locales | todos en el runtime | generados con `localedef` |
| Links `bambustudio://` | `.desktop` del Flatpak | `install-desktop.sh --default` |

Verificado con el proceso corriendo (`/proc/<pid>/maps`): `libbambu_networking.so`
y `libBambuSource.so` cargados; `ldd` de cada plugin sin faltantes.

Probado además con la impresora conectada, todo con la build nativa y sin SDE:
un **trabajo enviado e impreso**, el **video en vivo** de la cámara fluido y el
**AMS** respondiendo a los comandos (rebobinado de filamento). MakerWorld
funciona dentro de la app con la cuenta de Bambu. Resultado: **100 % funcional**,
a la par del Flatpak oficial.

## 6. Intel SDE como respaldo

[Intel Software Development Emulator](https://www.intel.com/content/www/us/en/download/684897/intel-software-development-emulator.html)
ejecuta el binario sobre Pin (instrumentación dinámica) y emula **solo** las
instrucciones que la CPU no tiene. Se usa con `-hsw` (Haswell) y `-skip-int3`.
En el Flatpak necesita `--allow=devel` (ptrace dentro del sandbox) y
`--filesystem=<SDE>:ro`. Es notablemente más lento; con video RTSP sufre mucho.
Se activa solo si la app termina con exit 132 o el log contiene `SIGILL`.

## 7. Seguridad de la activación

```
dist/<tag>-<arch>.new   ← build nuevo
   │  ldd sin faltantes
   │  0 instrucciones v3 fuera de dispatch
   │  slice CLI del cubo con --datadir descartable → plate_1.gcode no vacío
   ▼
mv a dist/<tag>-<arch>  →  ln -sfn → dist/current
```

Cualquier falla corta antes del `ln`: la versión activa no cambia. Un `flock`
impide dos builds simultáneos. Se conservan las últimas 3 versiones para volver
atrás a mano (`ln -sfn <versión> dist/current`).

## 8. Térmica

Bajo carga total los dos sockets llegaron a **82 °C** (umbral *high*; crítico
92 °C) con los ventiladores en automático (~70 %). Con `dell_smm` en manual al
máximo (`pwmN_enable=1`, `pwmN=255`) bajaron a **77 °C**, sin intervención del
BIOS. `tools/ventiladores-dell.sh` lo hace y lo revierte (`pwmN_enable=2`),
detectando el `hwmon` por nombre.
