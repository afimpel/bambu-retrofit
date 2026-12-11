# Changelog

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/);
el proyecto usa [Versionado Semántico](https://semver.org/lang/es/).
La versión del proyecto (`VERSION`) es independiente de la de Bambu Studio que compila.

## [1.1.4] — 2026-12-10

### Agregado
- Documentación en inglés: `README.en.md`, `docs/TECHNICAL.md`, `PROMPT.en.md`,
  con selector de idioma en cada archivo.
- Formulario de issue «Compatibility report» en inglés (`compatibility.yml`).
- Informe técnico v3 en inglés (`informe-bambu-retrofit-v3-en.pdf`).
- Accesos directos con nombres en inglés (`Name[en]`, `Comment[en]`) según el idioma del sistema.

### Corregido
- El comentario del acceso directo ya no dice `-march=sandybridge` fijo.

## [1.1.3] — 2026-12-10

### Agregado
- Formulario de issue «Reporte de compatibilidad» (`.github/ISSUE_TEMPLATE/`)
  para que quien lo pruebe en otra CPU informe CPU, arquitectura, distro y qué
  funcionó.
- Sección «¿Lo probaste en tu CPU?» en el README, con el link al formulario.

## [1.1.2] — 2026-12-10

### Verificado
- Con la impresora conectada, con la build nativa y sin Intel SDE: envío e
  impresión de un trabajo, video en vivo de la cámara y control del AMS
  (rebobinado de filamento).

### Cambiado
- Informe técnico v3 (`informe-bambu-retrofit-v3.pdf`), que reemplaza a la v2:
  suma esas pruebas a la verificación.

### Eliminado
- `informe-bambu-retrofit-v2.pdf`.

## [1.1.1] — 2026-12-10

### Cambiado
- Informe técnico v2 (`informe-bambu-retrofit-v2.pdf`), que reemplaza a la v1:
  nombre bambu-retrofit, guías paso a paso de instalación y de compilación,
  actualización y desinstalación, y sin rutas propias del equipo de referencia.

### Eliminado
- `informe-bambu-retrofit-v1.pdf` (y el informe v1 de los assets de las releases anteriores).

## [1.1.0] — 2026-12-10

Unificación del nombre del proyecto: todo pasa a llamarse **bambu-retrofit**,
igual que el repositorio.

### Cambiado
- Lanzador: `bambustudio-xeon.sh` → `bambu-retrofit.sh`.
- Acceso de menú/escritorio: «Bambu Studio (Xeon)» → **«Bambu Retrofit»**
  (`bambu-retrofit.desktop`).
- Carpeta de trabajo: `~/.local/share/bambustudio-xeon` → `~/.local/share/bambu-retrofit`.
- Logs: `~/.cache/bambustudio-xeon` → `~/.cache/bambu-retrofit`.
- Imagen Docker: `bambu-builder:trixie` → `bambu-retrofit-builder:trixie`.
- Informe: `informe-bambustudio-xeon-v1.pdf` → `informe-bambu-retrofit-v1.pdf`
  (mismo contenido).
- Prefijo de mensajes: `[bambu-xeon]` → `[bambu-retrofit]`.

### Agregado
- Migración automática: `build.sh` y `bambu-retrofit.sh` mueven las carpetas
  del nombre anterior si existen; `install-desktop.sh` borra los accesos viejos.

### Verificado
- Migración real de una instalación 1.0.0: carpetas movidas, versión activa
  intacta (`build.sh --check` → «Al día»), accesos y asociaciones
  (`bambustudio://`, `.3mf`, `.stl`) apuntando a `bambu-retrofit.desktop`.

## [1.0.0] — 2026-12-10

Primera versión estable. Probada con Bambu Studio **v02.09.02.65** en
2× Xeon E5-2687W (Sandy Bridge-EP), Parrot 7.5 / Debian 13, KDE Wayland.

### Agregado
- `build.sh`: compila el último release oficial de Bambu Studio en Docker
  (Debian 13) con `-march` de la CPU (`auto` por defecto, detectado con gcc).
  - Si `dist/current` ya es ese tag + arch, no hace nada (`--force` para forzar).
  - `--check`: exit 0 al día / 10 hay que compilar.
  - Dependencias cacheadas por hash de `deps/` + arch; ccache de 20 GB.
  - Activación segura: `ldd` sin faltantes, 0 instrucciones AVX2/FMA/BMI fuera
    de dispatch y slice del cubo de prueba; si algo falla, sigue la anterior.
  - `flock` contra builds simultáneos; se guardan las últimas 3 versiones.
  - Se niega a compilar sobre NTFS/FUSE, vfat y exfat.
  - Eigen de OpenMeshCraft: reemplazo genérico GitLab (403) → mirror de GitHub
    del mismo commit, con SHA256 recalculado.
  - `-march` aplicado también a GMP (ignora el `CFLAGS` del entorno).
- `bambustudio-xeon.sh`: lanzador con diagnóstico (`-i`), build local con la
  carpeta de datos del Flatpak, Flatpak como respaldo, relanzamiento bajo
  Intel SDE ante `SIGILL`, `numactl` opcional y logs rotados.
  - Genera sin root (`localedef` + `LOCPATH`) los locales que falten para que
    la interfaz salga en el idioma configurado.
- `install-desktop.sh`: accesos en menú y escritorio con acciones (actualizar,
  SDE, Flatpak); `--default` para `bambustudio://`, `.3mf`, `.stl`, `.step`,
  `.obj`, `.amf`; `--remove`.
- `tools/ventiladores-dell.sh`: ventiladores al máximo / automático / estado
  vía `dell_smm`, detectando el hwmon por nombre.
- Documentación: `README.md`, `docs/TECNICO.md`, `PROMPT.md`,
  `informe-bambustudio-xeon-v1.pdf`.

### Verificado
- 14.428 instrucciones AVX2/FMA/BMI, todas en código con dispatch; 0 fuera.
- `ldd` sin faltantes; slice del cubo en 0,54 s (8.172 líneas de G-code).
- GUI con sesión iniciada, MakerWorld, `libbambu_networking.so` y
  `libBambuSource.so` cargados; interfaz en castellano.

### No verificado
- Envío de trabajos a la impresora y video en vivo de la cámara.

[1.1.4]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.1.4
[1.1.3]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.1.3
[1.1.2]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.1.2
[1.1.1]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.1.1
[1.1.0]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.1.0
[1.0.0]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.0.0
