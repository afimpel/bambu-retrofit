<div align="center">

<img src="share/BambuStudio.svg" width="96" alt="Bambu Studio">

# bambu-retrofit

### Bambu Studio para CPUs sin AVX2

**La última Bambu Studio, compilada desde el código oficial para tu procesador,<br>
con un solo comando para actualizar y una prueba automática antes de activar cada versión.**

[![release](https://img.shields.io/github/v/release/afimpel/bambu-retrofit?label=release&color=2f6da3)](https://github.com/afimpel/bambu-retrofit/releases)
![Bambu Studio](https://img.shields.io/badge/Bambu%20Studio-02.09.02.65-00ae42)
![CPU](https://img.shields.io/badge/CPU-x86--64%20sin%20AVX2-5fc3e4)
![host](https://img.shields.io/badge/host-Debian%2013%20%2F%20Parrot%207-a80030)
![build](https://img.shields.io/badge/build-Docker-2496ed)
![licencia](https://img.shields.io/badge/licencia-MIT-lightgrey)
![estado](https://img.shields.io/badge/estado-100%25%20funcional-brightgreen)

🇪🇸 **Español** · [🇬🇧 English](README.en.md)

</div>

> ✅ **100 % funcional**, incluso con **MakerWorld**. En el equipo de referencia
> anda todo igual que el Flatpak oficial: sesión de Bambu, MakerWorld, laminado,
> envío e impresión de trabajos, cámara en vivo y AMS. Todo con la build nativa,
> sin emulación. Detalle en [Verificación](#verificación-de-esta-versión).

---

## Índice

- [Por qué existe](#por-qué-existe)
- [Qué hace](#qué-hace)
- [Requisitos](#requisitos)
- [Inicio rápido](#inicio-rápido)
- [Uso diario](#uso-diario)
- [Cómo funciona](#cómo-funciona)
- [Estructura del proyecto](#estructura-del-proyecto)
- [Compatibilidad con otras CPUs](#compatibilidad-con-otras-cpus)
- [¿Lo probaste en tu CPU?](#lo-probaste-en-tu-cpu)
- [Verificación de esta versión](#verificación-de-esta-versión)
- [Solución de problemas](#solución-de-problemas)
- [Preguntas frecuentes](#preguntas-frecuentes)
- [Recomendaciones](#recomendaciones)
- [Usarlo con otro procesador (PROMPT.md)](#usarlo-con-otro-procesador)
- [Versiones y releases](#versiones-y-releases)
- [Licencia y créditos](#licencia-y-créditos)

---

## Por qué existe

Las CPUs x86-64 anteriores a Intel Haswell (2013) y AMD Excavator no tienen el
conjunto de instrucciones **x86-64-v3** (AVX2, FMA, BMI1/2, F16C, MOVBE). Muchas
estaciones de trabajo con Xeon E5 v1/v2 siguen siendo muy capaces (16+ núcleos,
100+ GB de RAM), pero el software moderno empieza a asumir esas instrucciones.
Cuando un binario las usa sin verificar la CPU, el proceso muere con
**`SIGILL` (instrucción ilegal)**.

> El microcode **no puede** agregar instrucciones: solo corrige errores del
> procesador. La única forma de tener AVX2 en hardware es cambiar de plataforma.

Este proyecto evita el problema de raíz: **compila Bambu Studio para tu CPU**
(`-march=sandybridge`, `ivybridge`, …), así el compilador nunca genera
instrucciones que el procesador no tiene.

## Qué hace

| | |
|---|---|
| 🔧 **Compila** | La última versión oficial de [bambulab/BambuStudio](https://github.com/bambulab/BambuStudio), en Docker, con `-march` de tu CPU |
| ✅ **Prueba antes de activar** | Librerías completas, 0 instrucciones prohibidas fuera de dispatch, slice real de un cubo. Si algo falla, sigue la versión anterior |
| ♻️ **Actualiza con un comando** | `./build.sh` detecta si hay release nueva; si no, termina en 2 s |
| ⚡ **Rápido en updates** | Dependencias cacheadas por hash + ccache: ~15 min si cambió solo Bambu |
| 🔐 **Igual que el Flatpak** | Misma sesión, impresoras, perfiles y plugins de red/cámara (comparte la carpeta de datos) |
| 🇦🇷 **En castellano** | Genera sin root los locales que falten para que la interfaz no caiga al inglés |
| 🛟 **Red de seguridad** | Si un plugin cerrado de Bambu da `SIGILL`, relanza bajo Intel SDE |
| 🖥️ **Integrado al escritorio** | Accesos en menú y escritorio; abre `bambustudio://` (MakerWorld), `.3mf`, `.stl`, `.step` |

## Requisitos

| Componente | Detalle |
|---|---|
| SO | Linux x86-64. Probado en **Parrot 7.5 / Debian 13**, KDE Plasma (Wayland) |
| Docker | Con el usuario en el grupo `docker` |
| Disco | ~25 GB libres en un **filesystem nativo de Linux** (ext4/xfs/btrfs). **No NTFS** |
| RAM | 16 GB mínimo; más núcleos = build más rápido |
| Paquetes del host | `git`, `gcc` (solo para detectar la arch), `binutils` (`objdump`), `curl`, `flatpak` (opcional), `libwebkit2gtk-4.1-0`, GStreamer (`gstreamer1.0-libav`, `-plugins-bad`, `-plugins-ugly`) para la cámara |
| Opcional | [Intel SDE](https://www.intel.com/content/www/us/en/download/684897/intel-software-development-emulator.html) en `/opt/intel-sde` (respaldo ante `SIGILL`) |

## Inicio rápido

```bash
git clone https://github.com/afimpel/bambu-retrofit.git && cd bambu-retrofit

./bambu-retrofit.sh -i          # 1. diagnóstico: qué instrucciones le faltan a tu CPU
./build.sh                        # 2. compila la última versión (la primera vez ~1 h)
./install-desktop.sh --default    # 3. accesos en menú y escritorio + abre links/archivos
./bambu-retrofit.sh             # 4. abrir
```

> 💡 Si ya usás el **Flatpak** de Bambu Studio con tu cuenta, la versión
> compilada abre directamente con tu sesión, impresoras y perfiles.

## Uso diario

| Quiero… | Comando |
|---|---|
| Abrir | Menú → **Bambu Retrofit**, el ícono del escritorio, o `./bambu-retrofit.sh` |
| Actualizar | `./build.sh` (no hace nada si ya estás al día) |
| Saber si hay versión nueva | `./build.sh --check` → exit `0` al día, `10` hay que compilar |
| Actualizar y abrir | Clic derecho en el ícono → *Actualizar y abrir*, o `./bambu-retrofit.sh -u` |
| Ver diagnóstico | `./bambu-retrofit.sh -i` |
| Usar el Flatpak | `./bambu-retrofit.sh -f` |
| Forzar Intel SDE | `./bambu-retrofit.sh -s` |
| Config separada del Flatpak | `./bambu-retrofit.sh -o` |
| Compilar una versión puntual | `./build.sh v02.09.01.70` · listar: `./build.sh -l` |
| Ventiladores (Dell) | `./tools/ventiladores-dell.sh max` · `auto` · `estado` |

<details>
<summary><b>Todas las opciones de <code>build.sh</code></b></summary>

```
./build.sh [opciones] [TAG]
  TAG               ej. v02.09.02.65 (default: último release publicado)
  -a, --arch ARCH   auto (default) | sandybridge | ivybridge | westmere | nehalem | …
  -c, --clean       borra el build de la app (no las deps)
  -D, --clean-deps  recompila también las dependencias
  -j N              hilos (default: nproc)
  -f, --force       compilar aunque ya esté esa versión activa
  -C, --check       sólo informar si hay que compilar (exit 0 / 10)
  -l, --list        últimos releases
Variables: BAMBU_WORK (carpeta de trabajo), BAMBU_ARCH
```
</details>

<details>
<summary><b>Todas las opciones de <code>bambu-retrofit.sh</code></b></summary>

```
./bambu-retrofit.sh [opciones] [-- args para bambu-studio]
  -u  actualizar antes de abrir      -f  usar el Flatpak
  -o  config propia (no la del Flatpak)
  -s  forzar Intel SDE               -n  no reintentar con SDE ante SIGILL
  -N  numactl --interleave=all (multi-socket)
  -i  diagnóstico
Variables: SDE_DIR, SDE_CHIP (-hsw), LOG_DIR, DATA_DIR, BAMBU_WORK
```
</details>

## Cómo funciona

```mermaid
flowchart TD
    A[./build.sh] --> B{¿dist/current ya es<br>el último tag + arch?}
    B -- sí --> Z[Fin en 2 s]
    B -- no --> C[git checkout del tag oficial]
    C --> D[Ajustes locales:<br>-march en GMP · Eigen GitLab→GitHub]
    D --> E{¿deps con este hash<br>ya compiladas?}
    E -- sí --> G
    E -- no --> F[Compilar 29 dependencias<br>Docker Debian 13 + ccache]
    F --> G[Compilar Bambu Studio<br>-O2 -march=ARCH]
    G --> H[Empaquetar en dist/TAG-ARCH.new]
    H --> T{Pruebas}
    T -- ldd sin faltantes<br>0 AVX2 fuera de dispatch<br>slice del cubo OK --> I[Activar: dist/current]
    T -- falla --> J[Queda la versión anterior]
```

```mermaid
flowchart LR
    L[bambu-retrofit.sh] --> M{¿build local?}
    M -- sí --> N[dist/current<br>+ datadir del Flatpak<br>+ LOCPATH]
    M -- no --> O[Flatpak]
    N & O --> P{¿SIGILL?}
    P -- sí --> Q[Relanzar bajo Intel SDE -hsw]
```

La explicación técnica completa (dispatch en runtime, por qué Docker con
Debian 13, el problema de NTFS, el bloqueo de GitLab, los locales, el análisis
del binario) está en **[docs/TECNICO.md](docs/TECNICO.md)**.

## Estructura del proyecto

```
.
├── build.sh                  compila, prueba y activa (idempotente)
├── bambu-retrofit.sh       lanzador con diagnóstico, locales y respaldo SDE
├── install-desktop.sh        accesos .desktop y asociaciones de archivos
├── tools/
│   ├── release.sh            publica una versión: tag, tarball y SHA256
│   └── ventiladores-dell.sh  ventiladores al máximo / automático (dell_smm)
├── .github/ISSUE_TEMPLATE/   formularios «Reporte de compatibilidad» (ES / EN)
├── docker/
│   └── Dockerfile            toolchain Debian 13 (sin código fuente adentro)
├── share/
│   ├── BambuStudio.svg       ícono
│   └── test-cube.stl         cubo de 20 mm para la prueba post-build
├── docs/
│   ├── TECNICO.md            explicación técnica detallada
│   └── TECHNICAL.md          la misma, en inglés
├── PROMPT.md · PROMPT.en.md  prompt para adaptarlo a otra CPU con un asistente de IA
├── CHANGELOG.md · VERSION · LICENSE
├── informe-bambu-retrofit-v4-es.pdf   informe técnico (v4)
└── report-bambu-retrofit-v4-en.pdf    el mismo informe, en inglés
```

Carpeta de trabajo (fuera del repo, `~/.local/share/bambu-retrofit`):

```
src/              clon de bambulab/BambuStudio (checkout del tag)
cache/deps/<h>    dependencias compiladas; <h> = hash git de deps/ + arch
cache/ccache      objetos compilados (máx. 20 GB)
cache/downloads   tarballs de dependencias
dist/<tag>-<arch> versiones compiladas (se guardan las últimas 3)
dist/current      la activa
locale/           locales generados sin root (es_ES, es_AR, en_US)
logs/             un log por build
```

## Compatibilidad con otras CPUs

`./build.sh` usa por defecto `-a auto`: le pregunta a `gcc` el nombre de tu
microarquitectura. Cada arquitectura tiene su caché y su carpeta en `dist/`.

| Familia | Ejemplos | `-march` | Faltan | Estado |
|---|---|---|---|---|
| Intel Sandy Bridge | Xeon E5-2600 v1, i7-2600 | `sandybridge` | AVX2, FMA, BMI, F16C | ✅ **Probado** (E5-2687W) |
| Intel Ivy Bridge | Xeon E5-2600 v2, i7-3770 | `ivybridge` | AVX2, FMA, BMI | 🟡 Esperado OK (no probado) |
| Intel Westmere / Nehalem | Xeon X5600 / X5500, i7-920 | `westmere` / `nehalem` | AVX, AVX2… | 🟡 Esperado OK (no probado) |
| AMD Bulldozer / Piledriver | FX-8350, Opteron 6300 | `bdver1` / `bdver2` | AVX2, BMI2 | 🟡 Esperado OK (no probado) |
| AMD Jaguar | Athlon 5350 | `btver2` | AVX2, FMA | 🟡 Esperado OK (no probado) |
| Haswell o posterior | cualquier CPU con AVX2 | — | nada | Usá el Flatpak oficial |

> "Esperado OK" = el mecanismo es el mismo, pero no se compiló ni se probó en
> esas CPUs. Para CPUs **sin AVX** (Nehalem/Westmere) el GPU y Mesa también
> importan: ver [PROMPT.md](PROMPT.md).

## ¿Lo probaste en tu CPU?

La única CPU probada es la del equipo de referencia (Xeon E5-2687W, Sandy Bridge).
Si lo usás en otra, **contá cómo te fue, haya andado o no**: con cada reporte la
tabla de arriba pasa de 🟡 «esperado OK» a ✅ probado, o se documenta el problema.

1. Corré `./bambu-retrofit.sh -i` y copiá la salida.
2. Abrí un [**Reporte de compatibilidad**](https://github.com/afimpel/bambu-retrofit/issues/new?template=compatibilidad.yml).
3. Completá CPU, arquitectura, distro y qué funcionó (compilar, abrir, imprimir,
   cámara, AMS). Lleva unos minutos.

Antes de pegar la salida, revisala: incluye rutas de tu carpeta personal y
podés reemplazar tu usuario por `~`. No pegues tokens ni datos de tu cuenta.

## Verificación de esta versión

Equipo: Dell Precision T7610 · 2× Xeon E5-2687W · Radeon RX 550 · Parrot 7.5 · 10/12/2026.

| Prueba | Resultado |
|---|---|
| Instrucciones AVX2/FMA/BMI en el binario | 14.428 — **todas** en código con dispatch (OpenCV `opt_AVX2`, Blosc `*_avx2`, zstd `*_bmi2`) |
| Fuera de dispatch | **0** |
| Librerías faltantes en el host (`ldd`) | 0 |
| Slice CLI del cubo | 0,54 s · 8.172 líneas de G-code |
| GUI | Abre con sesión iniciada, proyectos recientes y MakerWorld |
| Plugins | `libbambu_networking.so` y `libBambuSource.so` cargados |
| Idioma | Interfaz en castellano |
| Cámara | Video en vivo de la impresora, fluido (`libBambuSource.so` + GStreamer del host, sin SDE) |
| Impresora | Trabajo enviado e impreso; control del AMS (rebobinado de filamento) desde la app |
| MakerWorld | Funcionando dentro de la app con la cuenta de Bambu, confirmado en uso real |
| **Resultado** | ✅ **100 % funcional**, a la par del Flatpak oficial |

Detalle en [informe-bambu-retrofit-v4-es.pdf](informe-bambu-retrofit-v4-es.pdf) (en inglés: [report-bambu-retrofit-v4-en.pdf](report-bambu-retrofit-v4-en.pdf)).

## Solución de problemas

<details>
<summary><b>El build es lentísimo / los compiladores están al 5 % de CPU</b></summary>

La carpeta de trabajo está en NTFS (ntfs-3g, FUSE) u otro FS lento. `build.sh`
se niega a correr en `fuseblk`/`ntfs`/`vfat`/`exfat`. Usá un disco ext4:
`BAMBU_WORK=/ruta/ext4 ./build.sh`. Medido: el configure de Boost tardó 1601 s
en NTFS y ~2 min en ext4.
</details>

<details>
<summary><b>Falla la descarga de Eigen con HTTP 403</b></summary>

GitLab bloquea descargas automáticas. `build.sh` ya reemplaza cualquier commit de
Eigen de `gitlab.com` por el mismo commit del mirror `github.com/eigen-mirror/eigen`
y recalcula el SHA256. Si Bambu cambia de origen, el script avisa o falla con un
mensaje claro: revisá `deps/OpenMeshCraft/OpenMeshCraft.cmake`.
</details>

<details>
<summary><b>La interfaz sale en inglés</b></summary>

Falta el locale del país principal de la traducción (`es_ES` para `es`). El
lanzador lo compila solo en `~/.local/share/bambu-retrofit/locale` y usa
`LOCPATH`. Si querés hacerlo a nivel sistema: `sudo locale-gen es_ES.UTF-8`.
El panel web de inicio (Library, Online Models) lo sirve Bambu y puede verse en inglés.
</details>

<details>
<summary><b>Se cierra con «Illegal instruction»</b></summary>

El código propio no tiene instrucciones prohibidas (lo verifica `build.sh`), así
que el sospechoso es un plugin cerrado (`libagora_rtc_sdk.so`, `libBambuSource.so`).
El lanzador reintenta solo con Intel SDE. Log: `~/.cache/bambu-retrofit/`.
</details>

<details>
<summary><b>«faltan librerías en el host; no se activa»</b></summary>

El binario enlaza contra GTK/WebKit/GStreamer del sistema. Instalá lo que
indique `ldd` (normalmente `libwebkit2gtk-4.1-0` o plugins de GStreamer). Si tu
distro no es Debian 13, cambiá la base en `docker/Dockerfile` por la tuya
(`ARG BASE=`).
</details>

<details>
<summary><b>La CPU llega a 82 °C durante el build</b></summary>

Normal bajo carga total en Xeon con disipación de fábrica (crítico: 92 °C).
En Dell: `./tools/ventiladores-dell.sh max` antes y `auto` después
(medido: −5 °C). O limitá hilos: `./build.sh -j 16`.
</details>

## Preguntas frecuentes

**¿Puedo activar AVX2 por microcode, BIOS o kernel?**
No. Son unidades de ejecución físicas. Para AVX2 real: plataforma Haswell-EP o
posterior (Xeon E5 v3/v4, socket LGA2011-3, DDR4).

**¿Por qué no basta con el Flatpak oficial?**
El código principal del Flatpak elige la variante según la CPU y suele andar,
pero no está garantizado en cada versión, y los plugins cerrados pueden no
hacerlo. Compilando para tu CPU, el código propio queda libre de instrucciones
prohibidas por construcción, y eso se **verifica** en cada build.

**¿Es más rápido que el Flatpak?**
No se midió. La meta es compatibilidad y control, no rendimiento.

**¿Comparte la cuenta con el Flatpak?**
Sí, por defecto usa `~/.var/app/com.bambulab.BambuStudio/config/BambuStudio`.
Con `-o` usa `~/.config/BambuStudio`. No abras las dos a la vez.

**¿Cuánto ocupa?**
~20 GB entre caché de deps, ccache y versiones. Todo en la carpeta de trabajo;
se puede borrar `cache/` sin romper la versión activa.

## Recomendaciones

1. **Compilá siempre en ext4/xfs/btrfs**, nunca en NTFS o discos USB lentos.
2. **Actualizá con `./build.sh`** cuando salga un release; si algo falla, la
   versión anterior sigue activa. Para automatizarlo: un `systemd --user` timer
   semanal con `./build.sh` es suficiente.
3. **Mantené el Flatpak instalado** como respaldo: el lanzador lo usa si no hay
   build local, y también aporta los plugins de red/cámara ya descargados.
4. **No abras el Flatpak y la build local a la vez**: comparten la carpeta de datos.
5. **Intel SDE como respaldo**, no como modo normal: es mucho más lento,
   especialmente con video.
6. **Si tenés que comprar hardware**: un Xeon E5 v2 en tu placa LGA2011 **no**
   agrega AVX2. El salto mínimo es a E5 v3/v4 (placa X99/C612 + DDR4).
7. **Ventiladores**: si los ponés en manual, **devolvelos a `auto`** al terminar.

## Usarlo con otro procesador

[**PROMPT.md**](PROMPT.md) tiene un prompt listo para pegar en un asistente de IA
con acceso a terminal (por ejemplo Claude Code). Guía el diagnóstico de la CPU, la
adaptación de `-march`, de la base Docker y de los locales, y las pruebas, con las
mismas reglas de verificación que se usaron acá.

## Versiones y releases

El proyecto usa [versionado semántico](https://semver.org/lang/es/), independiente
de la versión de Bambu Studio que compila:

| Archivo | Rol |
|---|---|
| `VERSION` | versión actual del proyecto (la muestran `build.sh` y `bambu-retrofit.sh -i`) |
| `CHANGELOG.md` | qué cambió en cada versión, qué se verificó y qué no (castellano + inglés) |
| tags `vX.Y.Z` | anotados, con las notas del CHANGELOG |
| `dist-release/` | tarball `git archive` + `.sha256` + notas (no se versiona) |

Publicar una versión nueva:

```bash
# 1. agregar "## [1.1.0] — AAAA-MM-DD" con los cambios en CHANGELOG.md
./tools/release.sh 1.1.0      # valida, commitea, taguea y arma el tarball
git push && git push origin v1.1.0
```

| Versión | Fecha | Bambu Studio probado | Notas |
|---|---|---|---|
| [1.1.8](CHANGELOG.md) | 2026-12-11 | v02.09.02.65 | Informes renombrados: `-es` / `report-…-en` |
| [1.1.7](CHANGELOG.md) | 2026-12-11 | v02.09.02.65 | Informe v4 (castellano e inglés): 100 % funcional, incluso con MakerWorld |
| [1.1.6](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | Aclarado: 100 % funcional, incluso con MakerWorld |
| [1.1.5](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | CHANGELOG y notas de las releases bilingües |
| [1.1.4](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | Documentación, formulario e informe en inglés |
| [1.1.3](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | Formulario «Reporte de compatibilidad» para otras CPUs |
| [1.1.2](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | Verificado con la impresora: impresión, cámara en vivo y AMS; informe v3 |
| [1.1.1](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | Informe técnico v2 con guías paso a paso |
| [1.1.0](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | Todo unificado como **bambu-retrofit** (con migración automática) |
| [1.0.0](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | Primera versión estable |

## Licencia y créditos

- Scripts y documentación de este repo: **MIT** — © 2026 Alvaro Fimpel. Ver [LICENSE](LICENSE).
- **Bambu Studio** es de Bambu Lab, bajo **AGPL-3.0**
  ([repositorio](https://github.com/bambulab/BambuStudio)); los binarios que genera
  `build.sh` heredan esa licencia. Este repo no incluye código de Bambu Studio.
- Los plugins `libbambu_networking`, `libBambuSource` y `libagora_rtc_sdk` son
  propietarios: los descarga la propia aplicación y no se redistribuyen acá.
- Intel SDE es de Intel, bajo su propia licencia; no se incluye.
