# Prompt: Bambu Studio en una CPU sin AVX2

🇪🇸 **Español** · [🇬🇧 English](PROMPT.en.md)

Prompt para pegar en un asistente de IA **con acceso a terminal** (por ejemplo
Claude Code) en una máquina con una CPU anterior a x86-64-v3: Xeon E5 v1/v2,
Core i 2ª/3ª generación, Xeon X5600/X5500, AMD FX/Opteron, etc.

Copiá desde la línea de abajo, reemplazá lo que está entre `<…>` y pegalo.

---

```text
Quiero correr la última versión de Bambu Studio en esta máquina, cuya CPU no
tiene el set x86-64-v3 (AVX2/FMA/BMI). Partí del proyecto bambu-retrofit
(<URL o ruta del repo>), que ya lo resuelve para un Xeon E5-2687W (Sandy Bridge)
en Debian 13: leé primero README.md y docs/TECNICO.md.

Mi equipo: <modelo / CPU / GPU / distro y versión / escritorio X11 o Wayland>.
Idioma de la interfaz que quiero: <es / pt_BR / en / …>.

Trabajá en este orden y mostrame el resultado de cada paso antes de seguir:

1. Diagnóstico (sin cambiar nada):
   - Modelo de CPU, sockets/hilos, RAM, flags presentes y ausentes de
     sse4_2 avx avx2 fma bmi1 bmi2 f16c movbe, versión de microcode.
   - Qué devuelve `gcc -march=native -Q --help=target` como -march.
   - GPU y versión de OpenGL (glxinfo -B). Bambu necesita OpenGL >= 3.2.
   - Distro y versiones de GTK3, WebKit2GTK 4.1 y GStreamer del host.
   - Filesystem del disco donde se va a compilar (findmnt). Si es NTFS/FUSE,
     vfat o exfat, proponé otro: ahí compilar es decenas de veces más lento.
   - Si hay Docker y si mi usuario está en el grupo docker.
   - Si ya hay un Flatpak de Bambu Studio instalado y en qué versión.

2. Adaptación (solo lo que haga falta, explicando por qué):
   - -march: dejá `auto` salvo que gcc no lo detecte bien.
   - docker/Dockerfile: la base debe ser la MISMA distro y versión del host
     (ARG BASE), para que el binario enlace contra las mismas GTK/WebKit/
     GStreamer. Ajustá nombres de paquetes -dev que no existan en esa distro
     (verificalos con apt-cache/dnf antes, no los adivines).
   - Locales: si la interfaz sale en otro idioma, verificá qué locale necesita
     la traducción (es -> es_ES, etc.) y que el lanzador lo genere.

3. Build: ./build.sh, mostrándome el avance por etapas (dependencias que
   terminan, porcentaje de Bambu Studio, errores). Si algo falla, buscá la
   causa real en el log antes de cambiar nada.

4. Verificación, con evidencia y no con suposiciones:
   - ldd sin librerías faltantes.
   - Instrucciones AVX2/FMA/BMI fuera de funciones con dispatch = 0
     (cuidado con falsos positivos como pextrw vs pext).
   - Slice por CLI del cubo de share/test-cube.stl.
   - Abrir la GUI con mi carpeta de datos y confirmar que cargan
     libbambu_networking.so y libBambuSource.so (/proc/<pid>/maps).
   - Que la interfaz esté en el idioma pedido.

Reglas:
- Solo hechos comprobables: lo que no se pudo probar (por ejemplo, imprimir
  o la cámara sin impresora) se informa como "no probado".
- No uses sudo sin pedirme permiso; preferí soluciones sin root.
- No borres nada que no hayas creado vos sin preguntarme.
- No me saques capturas de pantalla de otras ventanas: si necesitás ver la app,
  avisame antes.
- Si tu CPU NO tiene AVX (Nehalem/Westmere o anteriores), avisame: revisá además
  que Mesa/el driver de GPU funcionen, y que ninguna dependencia exija AVX.
- Al final: resumen con qué se cambió, qué se verificó y qué quedó pendiente.
```

---

## Tips

- **Más rápido**: con 8 hilos, la primera compilación lleva varias horas; las
  siguientes son mucho más rápidas gracias a la caché.
- **Otra distro** (Fedora, Arch…): el cambio principal es `docker/Dockerfile`
  (gestor de paquetes y nombres de paquetes) y la base, que debe coincidir con
  el host.
- **CPU con AVX2** (Haswell o posterior): no necesitás este proyecto; usá el
  Flatpak oficial `com.bambulab.BambuStudio`.
