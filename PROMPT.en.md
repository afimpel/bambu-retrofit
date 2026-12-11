# Prompt: Bambu Studio on a CPU without AVX2

[🇪🇸 Español](PROMPT.md) · 🇬🇧 **English**

A prompt to paste into an AI assistant **with terminal access** (e.g. Claude
Code) on a machine whose CPU predates x86-64-v3: Xeon E5 v1/v2, 2nd/3rd-gen
Core i, Xeon X5600/X5500, AMD FX/Opteron, etc.

Copy from the line below, replace what's inside `<…>` and paste it.

---

```text
I want to run the latest Bambu Studio on this machine, whose CPU lacks the
x86-64-v3 set (AVX2/FMA/BMI). Start from the bambu-retrofit project
(https://github.com/afimpel/bambu-retrofit), which already solves this for a
Xeon E5-2687W (Sandy Bridge) on Debian 13: read README.en.md and
docs/TECHNICAL.md first.

My machine: <model / CPU / GPU / distro and version / desktop X11 or Wayland>.
UI language I want: <en / es / de / pt_BR / …>.

Work in this order and show me the result of each step before moving on:

1. Diagnostics (without changing anything):
   - CPU model, sockets/threads, RAM, which of
     sse4_2 avx avx2 fma bmi1 bmi2 f16c movbe are present and missing,
     microcode version.
   - What `gcc -march=native -Q --help=target` returns as -march.
   - GPU and OpenGL version (glxinfo -B). Bambu needs OpenGL >= 3.2.
   - Distro and host versions of GTK3, WebKit2GTK 4.1 and GStreamer.
   - Filesystem of the disk where it will be built (findmnt). If it's
     NTFS/FUSE, vfat or exfat, propose another one: building there is tens of
     times slower.
   - Whether Docker is installed and my user is in the docker group.
   - Whether a Bambu Studio Flatpak is already installed, and which version.

2. Adaptation (only what's needed, explaining why):
   - -march: leave it on `auto` unless gcc doesn't detect it correctly.
   - docker/Dockerfile: the base must be the SAME distro and version as the
     host (ARG BASE), so the binary links against the same GTK/WebKit/
     GStreamer. Adjust -dev package names that don't exist in that distro
     (check them with apt-cache/dnf first, don't guess).
   - Locales: if the UI shows up in another language, check which locale the
     translation needs (es -> es_ES, de -> de_DE, etc.) and that the launcher
     generates it.

3. Build: ./build.sh, showing me progress by stage (dependencies that finish,
   Bambu Studio percentage, errors). If something fails, find the real cause in
   the log before changing anything.

4. Verification, with evidence and not assumptions:
   - ldd with no missing libraries.
   - AVX2/FMA/BMI instructions outside dispatch functions = 0
     (watch out for false positives such as pextrw vs pext).
   - CLI slice of the cube in share/test-cube.stl.
   - Open the GUI with my data folder and confirm that
     libbambu_networking.so and libBambuSource.so are loaded (/proc/<pid>/maps).
   - That the UI is in the requested language.

Rules:
- Verifiable facts only: anything that couldn't be tested (e.g. printing or the
  camera without a printer) is reported as "not tested".
- Don't use sudo without asking me; prefer solutions without root.
- Don't delete anything you didn't create without asking me.
- Don't take screenshots of my other windows: if you need to see the app,
  tell me first.
- If the CPU has NO AVX (Nehalem/Westmere or older), tell me: also check that
  Mesa/the GPU driver work, and that no dependency requires AVX.
- At the end: a summary of what was changed, what was verified and what's pending.
```

---

## Tips

- **Speed**: with 8 threads, the first build takes several hours; later ones are
  much faster thanks to the cache.
- **Other distros** (Fedora, Arch…): the main change is `docker/Dockerfile`
  (package manager and package names) and the base, which must match the host.
- **CPU with AVX2** (Haswell or newer): you don't need this project; use the
  official Flatpak `com.bambulab.BambuStudio`.
- **Share your result**: open a
  [Compatibility report](https://github.com/afimpel/bambu-retrofit/issues/new?template=compatibility.yml)
  so your CPU can be added to the compatibility table.
