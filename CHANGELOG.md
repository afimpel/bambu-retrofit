# Changelog

🇪🇸 Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/);
el proyecto usa [Versionado Semántico](https://semver.org/lang/es/).
La versión del proyecto (`VERSION`) es independiente de la de Bambu Studio que compila.

🇬🇧 Format based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/);
the project uses [Semantic Versioning](https://semver.org/).
The project version (`VERSION`) is independent of the Bambu Studio version it builds.

Cada versión tiene su bloque en castellano y en inglés.
Each version has a Spanish and an English block.

## [1.1.8] — 2026-12-11

**🇪🇸 Español**

### Cambiado
- Informes renombrados con el idioma en el nombre:
  `informe-bambu-retrofit-v4.pdf` → `informe-bambu-retrofit-v4-es.pdf` y
  `informe-bambu-retrofit-v4-en.pdf` → `report-bambu-retrofit-v4-en.pdf`.
  Mismo contenido; el informe en inglés cita el nombre nuevo del de castellano.

**🇬🇧 English**

### Changed
- Reports renamed with the language in the name:
  `informe-bambu-retrofit-v4.pdf` → `informe-bambu-retrofit-v4-es.pdf` and
  `informe-bambu-retrofit-v4-en.pdf` → `report-bambu-retrofit-v4-en.pdf`.
  Same content; the English report cites the Spanish one by its new name.

## [1.1.7] — 2026-12-11

**🇪🇸 Español**

### Cambiado
- Informe técnico v4, en castellano (`informe-bambu-retrofit-v4.pdf`) y en
  inglés (`informe-bambu-retrofit-v4-en.pdf`), que reemplaza a la v3: resultado
  «100 % funcional, incluso con MakerWorld», MakerWorld en la verificación,
  documentación en inglés y formularios de compatibilidad.
- `docs/TECNICO.md` y `docs/TECHNICAL.md`: MakerWorld y el resultado
  «100 % funcional» en la sección de paridad con el Flatpak.
- Descripción del repositorio en GitHub.

### Eliminado
- `informe-bambu-retrofit-v3.pdf` y `informe-bambu-retrofit-v3-en.pdf`
  (y sus copias en los assets de las releases anteriores).

**🇬🇧 English**

### Changed
- Technical report v4, in Spanish (`informe-bambu-retrofit-v4.pdf`) and in
  English (`informe-bambu-retrofit-v4-en.pdf`), replacing v3: "100 % functional,
  even with MakerWorld" result, MakerWorld in the verification, English
  documentation and compatibility forms.
- `docs/TECNICO.md` and `docs/TECHNICAL.md`: MakerWorld and the
  "100 % functional" result in the Flatpak parity section.
- GitHub repository description.

### Removed
- `informe-bambu-retrofit-v3.pdf` and `informe-bambu-retrofit-v3-en.pdf`
  (and their copies in the assets of earlier releases).

## [1.1.6] — 2026-12-10

**🇪🇸 Español**

### Verificado
- MakerWorld funcionando dentro de la app con la cuenta de Bambu, confirmado en
  uso real. Con eso, la build queda **100 % funcional** en el equipo de
  referencia, a la par del Flatpak oficial.

### Cambiado
- README (castellano e inglés): aviso destacado «100 % funcional, incluso con
  MakerWorld», badge de estado y filas MakerWorld / Resultado en la verificación.

**🇬🇧 English**

### Verified
- MakerWorld working inside the app with the Bambu account, confirmed in real
  use. With that, the build is **100 % functional** on the reference machine,
  on par with the official Flatpak.

### Changed
- README (Spanish and English): highlighted "100 % functional, even with
  MakerWorld" notice, status badge and MakerWorld / Result rows in the
  verification table.

## [1.1.5] — 2026-12-10

**🇪🇸 Español**

### Cambiado
- `CHANGELOG.md` y notas de las releases bilingües (castellano e inglés),
  incluidas las de las versiones anteriores ya publicadas.

**🇬🇧 English**

### Changed
- Bilingual `CHANGELOG.md` and release notes (Spanish and English),
  including those of the versions already published.

## [1.1.4] — 2026-12-10

**🇪🇸 Español**

### Agregado
- Documentación en inglés: `README.en.md`, `docs/TECHNICAL.md`, `PROMPT.en.md`,
  con selector de idioma en cada archivo.
- Formulario de issue «Compatibility report» en inglés (`compatibility.yml`).
- Informe técnico v3 en inglés (`informe-bambu-retrofit-v3-en.pdf`).
- Accesos directos con nombres en inglés (`Name[en]`, `Comment[en]`) según el idioma del sistema.

### Corregido
- El comentario del acceso directo ya no dice `-march=sandybridge` fijo.

**🇬🇧 English**

### Added
- English documentation: `README.en.md`, `docs/TECHNICAL.md`, `PROMPT.en.md`,
  with a language switcher in each file.
- English "Compatibility report" issue form (`compatibility.yml`).
- English edition of technical report v3 (`informe-bambu-retrofit-v3-en.pdf`).
- Desktop shortcuts with English names (`Name[en]`, `Comment[en]`) depending on the system language.

### Fixed
- The shortcut comment no longer hardcodes `-march=sandybridge`.

## [1.1.3] — 2026-12-10

**🇪🇸 Español**

### Agregado
- Formulario de issue «Reporte de compatibilidad» (`.github/ISSUE_TEMPLATE/`)
  para que quien lo pruebe en otra CPU informe CPU, arquitectura, distro y qué
  funcionó.
- Sección «¿Lo probaste en tu CPU?» en el README, con el link al formulario.

**🇬🇧 English**

### Added
- "Compatibility report" issue form (`.github/ISSUE_TEMPLATE/`) so anyone who
  tries it on another CPU can report CPU, architecture, distro and what worked.
- "Tried it on your CPU?" section in the README, linking to the form.

## [1.1.2] — 2026-12-10

**🇪🇸 Español**

### Verificado
- Con la impresora conectada, con la build nativa y sin Intel SDE: envío e
  impresión de un trabajo, video en vivo de la cámara y control del AMS
  (rebobinado de filamento).

### Cambiado
- Informe técnico v3 (`informe-bambu-retrofit-v3.pdf`), que reemplaza a la v2:
  suma esas pruebas a la verificación.

### Eliminado
- `informe-bambu-retrofit-v2.pdf`.

**🇬🇧 English**

### Verified
- With the printer connected, using the native build and without Intel SDE:
  sending and printing a job, live camera video and AMS control
  (filament rewind).

### Changed
- Technical report v3 (`informe-bambu-retrofit-v3.pdf`), replacing v2:
  adds those tests to the verification.

### Removed
- `informe-bambu-retrofit-v2.pdf`.

## [1.1.1] — 2026-12-10

**🇪🇸 Español**

### Cambiado
- Informe técnico v2 (`informe-bambu-retrofit-v2.pdf`), que reemplaza a la v1:
  nombre bambu-retrofit, guías paso a paso de instalación y de compilación,
  actualización y desinstalación, y sin rutas propias del equipo de referencia.

### Eliminado
- `informe-bambu-retrofit-v1.pdf` (y el informe v1 de los assets de las releases anteriores).

**🇬🇧 English**

### Changed
- Technical report v2 (`informe-bambu-retrofit-v2.pdf`), replacing v1:
  bambu-retrofit name, step-by-step install and build guides, update and
  uninstall, and no paths specific to the reference machine.

### Removed
- `informe-bambu-retrofit-v1.pdf` (and the v1 report from the assets of earlier releases).

## [1.1.0] — 2026-12-10

**🇪🇸 Español**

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

**🇬🇧 English**

Project name unified: everything is now called **bambu-retrofit**, like the
repository.

### Changed
- Launcher: `bambustudio-xeon.sh` → `bambu-retrofit.sh`.
- Menu/desktop shortcut: "Bambu Studio (Xeon)" → **"Bambu Retrofit"**
  (`bambu-retrofit.desktop`).
- Work folder: `~/.local/share/bambustudio-xeon` → `~/.local/share/bambu-retrofit`.
- Logs: `~/.cache/bambustudio-xeon` → `~/.cache/bambu-retrofit`.
- Docker image: `bambu-builder:trixie` → `bambu-retrofit-builder:trixie`.
- Report: `informe-bambustudio-xeon-v1.pdf` → `informe-bambu-retrofit-v1.pdf`
  (same content).
- Message prefix: `[bambu-xeon]` → `[bambu-retrofit]`.

### Added
- Automatic migration: `build.sh` and `bambu-retrofit.sh` move the folders with
  the old name if they exist; `install-desktop.sh` removes the old shortcuts.

### Verified
- Real migration of a 1.0.0 install: folders moved, active version intact
  (`build.sh --check` → "Al día" / up to date), shortcuts and associations
  (`bambustudio://`, `.3mf`, `.stl`) pointing to `bambu-retrofit.desktop`.

## [1.0.0] — 2026-12-10

**🇪🇸 Español**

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
- Envío de trabajos a la impresora y video en vivo de la cámara
  (se verificaron después, en la 1.1.2).

**🇬🇧 English**

First stable version. Tested with Bambu Studio **v02.09.02.65** on
2× Xeon E5-2687W (Sandy Bridge-EP), Parrot 7.5 / Debian 13, KDE Wayland.

### Added
- `build.sh`: builds the latest official Bambu Studio release in Docker
  (Debian 13) with the CPU's `-march` (`auto` by default, detected with gcc).
  - If `dist/current` is already that tag + arch, it does nothing (`--force` to force).
  - `--check`: exit 0 up to date / 10 needs a build.
  - Dependencies cached by hash of `deps/` + arch; 20 GB ccache.
  - Safe activation: `ldd` with nothing missing, 0 AVX2/FMA/BMI instructions
    outside dispatch and a slice of the test cube; if anything fails, the
    previous version stays.
  - `flock` against simultaneous builds; the last 3 versions are kept.
  - Refuses to build on NTFS/FUSE, vfat and exfat.
  - OpenMeshCraft's Eigen: generic GitLab (403) → GitHub mirror replacement of
    the same commit, with recomputed SHA256.
  - `-march` applied to GMP as well (it ignores the environment's `CFLAGS`).
- `bambustudio-xeon.sh`: launcher with diagnostics (`-i`), local build using
  the Flatpak's data folder, Flatpak as fallback, relaunch under Intel SDE on
  `SIGILL`, optional `numactl` and rotated logs.
  - Generates missing locales without root (`localedef` + `LOCPATH`) so the UI
    shows in the configured language.
- `install-desktop.sh`: menu and desktop shortcuts with actions (update, SDE,
  Flatpak); `--default` for `bambustudio://`, `.3mf`, `.stl`, `.step`, `.obj`,
  `.amf`; `--remove`.
- `tools/ventiladores-dell.sh`: fans to max / automatic / status via
  `dell_smm`, finding the hwmon by name.
- Documentation: `README.md`, `docs/TECNICO.md`, `PROMPT.md`,
  `informe-bambustudio-xeon-v1.pdf`.

### Verified
- 14,428 AVX2/FMA/BMI instructions, all in code with dispatch; 0 outside.
- `ldd` with nothing missing; cube slice in 0.54 s (8,172 lines of G-code).
- GUI logged in, MakerWorld, `libbambu_networking.so` and `libBambuSource.so`
  loaded; UI in Spanish.

### Not verified
- Sending jobs to the printer and live camera video
  (verified later, in 1.1.2).

[1.1.8]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.1.8
[1.1.7]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.1.7
[1.1.6]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.1.6
[1.1.5]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.1.5
[1.1.4]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.1.4
[1.1.3]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.1.3
[1.1.2]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.1.2
[1.1.1]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.1.1
[1.1.0]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.1.0
[1.0.0]: https://github.com/afimpel/bambu-retrofit/releases/tag/v1.0.0
