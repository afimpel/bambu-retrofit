# Changelog

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/);
el proyecto usa [Versionado Semántico](https://semver.org/lang/es/).
La versión del proyecto (`VERSION`) es independiente de la de Bambu Studio que compila.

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

[1.0.0]: #100--2026-12-10
