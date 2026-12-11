<div align="center">

<img src="share/BambuStudio.svg" width="96" alt="Bambu Studio">

# bambu-retrofit

### Bambu Studio for CPUs without AVX2

**The latest Bambu Studio, built from the official source code for your processor,<br>
updated with a single command and automatically tested before each version goes live.**

[![release](https://img.shields.io/github/v/release/afimpel/bambu-retrofit?label=release&color=2f6da3)](https://github.com/afimpel/bambu-retrofit/releases)
![Bambu Studio](https://img.shields.io/badge/Bambu%20Studio-02.09.02.65-00ae42)
![CPU](https://img.shields.io/badge/CPU-x86--64%20without%20AVX2-5fc3e4)
![host](https://img.shields.io/badge/host-Debian%2013%20%2F%20Parrot%207-a80030)
![build](https://img.shields.io/badge/build-Docker-2496ed)
![license](https://img.shields.io/badge/license-MIT-lightgrey)
![status](https://img.shields.io/badge/status-100%25%20functional-brightgreen)

[🇪🇸 Español](README.md) · 🇬🇧 **English**

</div>

> ✅ **100 % functional**, even with **MakerWorld**. On the reference machine
> everything works just like the official Flatpak: Bambu login, MakerWorld,
> slicing, sending and printing jobs, live camera and AMS. All with the native
> build, no emulation. Details in [Verification](#verification-of-this-version).

---

## Contents

- [Why it exists](#why-it-exists)
- [What it does](#what-it-does)
- [Requirements](#requirements)
- [Quick start](#quick-start)
- [Daily use](#daily-use)
- [How it works](#how-it-works)
- [Project layout](#project-layout)
- [Compatibility with other CPUs](#compatibility-with-other-cpus)
- [Tried it on your CPU?](#tried-it-on-your-cpu)
- [Verification of this version](#verification-of-this-version)
- [Troubleshooting](#troubleshooting)
- [FAQ](#faq)
- [Update and uninstall](#update-and-uninstall)
- [Recommendations](#recommendations)
- [Using it with another processor (PROMPT.en.md)](#using-it-with-another-processor)
- [Versions and releases](#versions-and-releases)
- [License and credits](#license-and-credits)

---

## Why it exists

x86-64 CPUs older than Intel Haswell (2013) and AMD Excavator lack the
**x86-64-v3** instruction set (AVX2, FMA, BMI1/2, F16C, MOVBE). Many
workstations with Xeon E5 v1/v2 are still very capable (16+ cores, 100+ GB of
RAM), but modern software is starting to assume those instructions. When a
binary uses them without checking the CPU, the process dies with
**`SIGILL` (illegal instruction)**.

> Microcode **cannot** add instructions: it only fixes processor bugs. The only
> way to get AVX2 in hardware is to change platforms.

This project avoids the problem at the root: it **builds Bambu Studio for your
CPU** (`-march=sandybridge`, `ivybridge`, …), so the compiler never emits
instructions the processor doesn't have.

## What it does

| | |
|---|---|
| 🔧 **Builds** | The latest official release of [bambulab/BambuStudio](https://github.com/bambulab/BambuStudio), in Docker, with your CPU's `-march` |
| ✅ **Tests before activating** | No missing libraries, 0 forbidden instructions outside dispatch, a real slice of a cube. If anything fails, the previous version stays active |
| ♻️ **One-command updates** | `./build.sh` checks for a new release; if there is none, it exits in 2 s |
| ⚡ **Fast updates** | Dependencies cached by hash + ccache: ~15 min when only Bambu changed |
| 🔐 **Same as the Flatpak** | Same login, printers, profiles and network/camera plugins (shares the data folder) |
| 🌐 **In your language** | Generates any missing locales without root, so the UI doesn't fall back to English |
| 🛟 **Safety net** | If a closed-source Bambu plugin raises `SIGILL`, it relaunches under Intel SDE |
| 🖥️ **Desktop integration** | Menu and desktop shortcuts; opens `bambustudio://` (MakerWorld), `.3mf`, `.stl`, `.step` |

## Requirements

| Component | Details |
|---|---|
| OS | Linux x86-64. Tested on **Parrot 7.5 / Debian 13**, KDE Plasma (Wayland) |
| Docker | With your user in the `docker` group |
| Disk | ~25 GB free on a **native Linux filesystem** (ext4/xfs/btrfs). **Not NTFS** |
| RAM | 16 GB minimum; more cores = faster build |
| Host packages | `git`, `gcc` (only to detect the arch), `binutils` (`objdump`), `curl`, `flatpak` (optional), `libwebkit2gtk-4.1-0`, GStreamer (`gstreamer1.0-libav`, `-plugins-bad`, `-plugins-ugly`) for the camera |
| Optional | [Intel SDE](https://www.intel.com/content/www/us/en/download/684897/intel-software-development-emulator.html) in `/opt/intel-sde` (fallback for `SIGILL`) |

On Debian 13:

```bash
sudo apt install docker.io git gcc binutils curl flatpak \
     libwebkit2gtk-4.1-0 gstreamer1.0-libav gstreamer1.0-plugins-good \
     gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly mesa-utils
sudo usermod -aG docker $USER      # log out and back in
```

## Quick start

```bash
git clone https://github.com/afimpel/bambu-retrofit.git && cd bambu-retrofit

./bambu-retrofit.sh -i            # 1. diagnostics: which instructions your CPU lacks
./build.sh                        # 2. build the latest release (~1 h the first time)
./install-desktop.sh --default    # 3. menu/desktop shortcuts + open links/files
./bambu-retrofit.sh               # 4. launch
```

> 💡 If you already use the Bambu Studio **Flatpak** with your account, the
> compiled build opens straight into your session, printers and profiles.

## Daily use

| I want to… | Command |
|---|---|
| Launch | Menu → **Bambu Retrofit**, the desktop icon, or `./bambu-retrofit.sh` |
| Update | `./build.sh` (does nothing if you're up to date) |
| Check for a new version | `./build.sh --check` → exit `0` up to date, `10` needs a build |
| Update and launch | Right-click the icon → *Update (build latest release) and open*, or `./bambu-retrofit.sh -u` |
| Show diagnostics | `./bambu-retrofit.sh -i` |
| Use the Flatpak | `./bambu-retrofit.sh -f` |
| Force Intel SDE | `./bambu-retrofit.sh -s` |
| Config separate from the Flatpak | `./bambu-retrofit.sh -o` |
| Build a specific version | `./build.sh v02.09.01.70` · list: `./build.sh -l` |
| Fans (Dell) | `./tools/ventiladores-dell.sh max` · `auto` · `estado` |

> The scripts' messages are in Spanish; options and behavior are the same.

<details>
<summary><b>All <code>build.sh</code> options</b></summary>

```
./build.sh [options] [TAG]
  TAG               e.g. v02.09.02.65 (default: latest published release)
  -a, --arch ARCH   auto (default) | sandybridge | ivybridge | westmere | nehalem | …
  -c, --clean       delete the app build (not the deps)
  -D, --clean-deps  rebuild the dependencies too
  -j N              threads (default: nproc)
  -f, --force       build even if that version is already active
  -C, --check       only report whether a build is needed (exit 0 / 10)
  -l, --list        latest releases
Variables: BAMBU_WORK (work folder), BAMBU_ARCH
```
</details>

<details>
<summary><b>All <code>bambu-retrofit.sh</code> options</b></summary>

```
./bambu-retrofit.sh [options] [-- args for bambu-studio]
  -u  update before launching        -f  use the Flatpak
  -o  own config (not the Flatpak's)
  -s  force Intel SDE                -n  don't retry under SDE on SIGILL
  -N  numactl --interleave=all (multi-socket)
  -i  diagnostics
Variables: SDE_DIR, SDE_CHIP (-hsw), LOG_DIR, DATA_DIR, BAMBU_WORK
```
</details>

## How it works

```mermaid
flowchart TD
    A[./build.sh] --> B{Is dist/current already<br>the latest tag + arch?}
    B -- yes --> Z[Done in 2 s]
    B -- no --> C[git checkout of the official tag]
    C --> D[Local tweaks:<br>-march in GMP · Eigen GitLab→GitHub]
    D --> E{Deps with this hash<br>already built?}
    E -- yes --> G
    E -- no --> F[Build 29 dependencies<br>Docker Debian 13 + ccache]
    F --> G[Build Bambu Studio<br>-O2 -march=ARCH]
    G --> H[Package into dist/TAG-ARCH.new]
    H --> T{Tests}
    T -- ldd: nothing missing<br>0 AVX2 outside dispatch<br>cube slice OK --> I[Activate: dist/current]
    T -- fail --> J[Previous version stays]
```

```mermaid
flowchart LR
    L[bambu-retrofit.sh] --> M{Local build?}
    M -- yes --> N[dist/current<br>+ Flatpak datadir<br>+ LOCPATH]
    M -- no --> O[Flatpak]
    N & O --> P{SIGILL?}
    P -- yes --> Q[Relaunch under Intel SDE -hsw]
```

The full technical explanation (runtime dispatch, why Docker with Debian 13,
the NTFS problem, the GitLab block, locales, binary analysis) is in
**[docs/TECHNICAL.md](docs/TECHNICAL.md)**.

## Project layout

```
.
├── build.sh                  builds, tests and activates (idempotent)
├── bambu-retrofit.sh         launcher with diagnostics, locales and SDE fallback
├── install-desktop.sh        .desktop shortcuts and file associations
├── tools/
│   ├── release.sh            publishes a version: tag, tarball and SHA256
│   └── ventiladores-dell.sh  fans to max / automatic (dell_smm)
├── .github/ISSUE_TEMPLATE/   "Compatibility report" forms (EN / ES)
├── docker/
│   └── Dockerfile            Debian 13 toolchain (no source code inside)
├── share/
│   ├── BambuStudio.svg       icon
│   └── test-cube.stl         20 mm cube for the post-build test
├── docs/
│   ├── TECHNICAL.md          detailed technical explanation (EN)
│   └── TECNICO.md            same, in Spanish
├── PROMPT.en.md · PROMPT.md  prompt to adapt it to another CPU with an AI assistant
├── CHANGELOG.md · VERSION · LICENSE
├── report-bambu-retrofit-v4-en.pdf    technical report (English)
└── informe-bambu-retrofit-v4-es.pdf   technical report (Spanish)
```

Work folder (outside the repo, `~/.local/share/bambu-retrofit`):

```
src/              clone of bambulab/BambuStudio (tag checkout)
cache/deps/<h>    built dependencies; <h> = git hash of deps/ + arch
cache/ccache      compiled objects (max. 20 GB)
cache/downloads   dependency tarballs
dist/<tag>-<arch> compiled versions (the last 3 are kept)
dist/current      the active one
locale/           locales generated without root (es_ES, es_AR, en_US)
logs/             one log per build
```

## Compatibility with other CPUs

`./build.sh` defaults to `-a auto`: it asks `gcc` for your microarchitecture's
name. Each architecture gets its own cache and its own folder in `dist/`.

| Family | Examples | `-march` | Missing | Status |
|---|---|---|---|---|
| Intel Sandy Bridge | Xeon E5-2600 v1, i7-2600 | `sandybridge` | AVX2, FMA, BMI, F16C | ✅ **Tested** (E5-2687W) |
| Intel Ivy Bridge | Xeon E5-2600 v2, i7-3770 | `ivybridge` | AVX2, FMA, BMI | 🟡 Expected OK (untested) |
| Intel Westmere / Nehalem | Xeon X5600 / X5500, i7-920 | `westmere` / `nehalem` | AVX, AVX2… | 🟡 Expected OK (untested) |
| AMD Bulldozer / Piledriver | FX-8350, Opteron 6300 | `bdver1` / `bdver2` | AVX2, BMI2 | 🟡 Expected OK (untested) |
| AMD Jaguar | Athlon 5350 | `btver2` | AVX2, FMA | 🟡 Expected OK (untested) |
| Haswell or newer | any CPU with AVX2 | — | nothing | Use the official Flatpak |

> "Expected OK" = same mechanism, but it hasn't been built or tested on those
> CPUs. For CPUs **without AVX** (Nehalem/Westmere) the GPU and Mesa also
> matter: see [PROMPT.en.md](PROMPT.en.md).

## Tried it on your CPU?

The only tested CPU is the reference machine's (Xeon E5-2687W, Sandy Bridge).
If you use it on another one, **tell us how it went, whether it worked or not**:
each report moves a row in the table above from 🟡 "expected OK" to ✅ tested,
or documents the problem.

1. Run `./bambu-retrofit.sh -i` and copy the output.
2. Open a [**Compatibility report**](https://github.com/afimpel/bambu-retrofit/issues/new?template=compatibility.yml).
3. Fill in CPU, architecture, distro and what worked (build, launch, print,
   camera, AMS). It takes a few minutes.

Review the output before pasting it: it includes paths in your home folder, and
you can replace your username with `~`. Don't paste tokens or account data.

## Verification of this version

Machine: Dell Precision T7610 · 2× Xeon E5-2687W · Radeon RX 550 · Parrot 7.5 · 2026-12-10.

| Test | Result |
|---|---|
| AVX2/FMA/BMI instructions in the binary | 14,428 — **all** in code with dispatch (OpenCV `opt_AVX2`, Blosc `*_avx2`, zstd `*_bmi2`) |
| Outside dispatch | **0** |
| Libraries missing on the host (`ldd`) | 0 |
| CLI slice of the cube | 0.54 s · 8,172 lines of G-code |
| GUI | Opens logged in, with recent projects and MakerWorld |
| Plugins | `libbambu_networking.so` and `libBambuSource.so` loaded |
| Language | UI in Spanish (the language configured) |
| Camera | Live video from the printer, smooth (`libBambuSource.so` + host GStreamer, no SDE) |
| Printer | Job sent and printed; AMS control (filament rewind) from the app |
| MakerWorld | Working inside the app with the Bambu account, confirmed in real use |
| **Result** | ✅ **100 % functional**, on par with the official Flatpak |

Details in the technical report [report-bambu-retrofit-v4-en.pdf](report-bambu-retrofit-v4-en.pdf) (Spanish: [informe-bambu-retrofit-v4-es.pdf](informe-bambu-retrofit-v4-es.pdf)).

## Troubleshooting

<details>
<summary><b>The build is extremely slow / compilers sit at 5 % CPU</b></summary>

The work folder is on NTFS (ntfs-3g, FUSE) or another slow FS. `build.sh`
refuses to run on `fuseblk`/`ntfs`/`vfat`/`exfat`. Use an ext4 disk:
`BAMBU_WORK=/path/ext4 ./build.sh`. Measured: Boost's configure took 1601 s on
NTFS and ~2 min on ext4.
</details>

<details>
<summary><b>The Eigen download fails with HTTP 403</b></summary>

GitLab blocks automated downloads. `build.sh` already replaces any Eigen commit
from `gitlab.com` with the same commit from the `github.com/eigen-mirror/eigen`
mirror and recomputes the SHA256. If Bambu changes the source, the script warns
or fails with a clear message: check `deps/OpenMeshCraft/OpenMeshCraft.cmake`.
</details>

<details>
<summary><b>The UI shows up in English</b></summary>

The system locale for the translation's main country is missing (`es_ES` for
`es`, `de_DE` for `de`…). The launcher compiles it automatically into
`~/.local/share/bambu-retrofit/locale` and uses `LOCPATH`. System-wide:
`sudo locale-gen es_ES.UTF-8`. The web home panel (Library, Online Models) is
served by Bambu and may show in English.
</details>

<details>
<summary><b>It closes with "Illegal instruction"</b></summary>

Our own code has no forbidden instructions (`build.sh` checks that), so the
suspect is a closed-source plugin (`libagora_rtc_sdk.so`, `libBambuSource.so`).
The launcher retries under Intel SDE on its own. Log: `~/.cache/bambu-retrofit/`.
</details>

<details>
<summary><b>"faltan librerías en el host; no se activa" (missing host libraries)</b></summary>

The binary links against the system's GTK/WebKit/GStreamer. Install whatever
`ldd` reports (usually `libwebkit2gtk-4.1-0` or GStreamer plugins). If your
distro isn't Debian 13, change the base in `docker/Dockerfile` to yours
(`ARG BASE=`).
</details>

<details>
<summary><b>The CPU hits 82 °C during the build</b></summary>

Normal under full load on Xeons with stock cooling (critical: 92 °C).
On Dell: `./tools/ventiladores-dell.sh max` before and `auto` after
(measured: −5 °C). Or limit threads: `./build.sh -j 16`.
</details>

## FAQ

**Can I enable AVX2 through microcode, BIOS or kernel?**
No. They're physical execution units. For real AVX2: Haswell-EP or newer
(Xeon E5 v3/v4, LGA2011-3 socket, DDR4).

**Why isn't the official Flatpak enough?**
The Flatpak's main code picks the variant based on the CPU and usually works,
but that isn't guaranteed for every release, and the closed-source plugins may
not do it. Building for your CPU makes our own code free of forbidden
instructions by construction, and that is **verified** on every build.

**Is it faster than the Flatpak?**
Not measured. The goal is compatibility and control, not performance.

**Does it share the account with the Flatpak?**
Yes, by default it uses `~/.var/app/com.bambulab.BambuStudio/config/BambuStudio`.
With `-o` it uses `~/.config/BambuStudio`. Don't open both at the same time.

**How much space does it take?**
~20 GB between deps cache, ccache and versions. All in the work folder;
`cache/` can be deleted without breaking the active version.

## Update and uninstall

```bash
./build.sh                      # update Bambu Studio (2 s if there's nothing new)
git pull                        # update bambu-retrofit itself

./install-desktop.sh --remove   # uninstall
rm -rf ~/.local/share/bambu-retrofit ~/.cache/bambu-retrofit
docker rmi bambu-retrofit-builder:trixie
```

## Recommendations

1. **Always build on ext4/xfs/btrfs**, never on NTFS or slow USB disks.
2. **Update with `./build.sh`** when a release comes out; if anything fails, the
   previous version stays active. To automate it, a weekly `systemd --user`
   timer running `./build.sh` is enough.
3. **Keep the Flatpak installed** as a fallback: the launcher uses it when there's
   no local build, and it also provides the already-downloaded network/camera plugins.
4. **Don't open the Flatpak and the local build at the same time**: they share the data folder.
5. **Intel SDE as a fallback**, not as the normal mode: it's much slower,
   especially with video.
6. **If you have to buy hardware**: a Xeon E5 v2 on your LGA2011 board does
   **not** add AVX2. The minimum jump is E5 v3/v4 (X99/C612 board + DDR4).
7. **Fans**: if you set them to manual, **put them back to `auto`** when done.

## Using it with another processor

[**PROMPT.en.md**](PROMPT.en.md) has a ready-to-paste prompt for an AI assistant
with terminal access (e.g. Claude Code). It guides the CPU diagnostics, adapting
`-march`, the Docker base and the locales, and the tests, with the same
verification rules used here.

## Versions and releases

The project uses [semantic versioning](https://semver.org/), independent of the
Bambu Studio version it builds:

| File | Role |
|---|---|
| `VERSION` | current project version (shown by `build.sh` and `bambu-retrofit.sh -i`) |
| `CHANGELOG.md` | what changed in each version, what was verified and what wasn't (Spanish + English) |
| `vX.Y.Z` tags | annotated, with the CHANGELOG notes |
| `dist-release/` | `git archive` tarball + `.sha256` + notes (not versioned) |

Download a release and verify it:

```bash
gh release download v1.1.8 --repo afimpel/bambu-retrofit -p 'bambu-retrofit-v1.1.8.tgz*'
sha256sum -c bambu-retrofit-v1.1.8.tgz.sha256      # must say "OK"
tar xzf bambu-retrofit-v1.1.8.tgz && cd bambu-retrofit-v1.1.8
```

| Version | Date | Bambu Studio tested | Notes |
|---|---|---|---|
| [1.1.8](CHANGELOG.md) | 2026-12-11 | v02.09.02.65 | Reports renamed: `-es` / `report-…-en` |
| [1.1.7](CHANGELOG.md) | 2026-12-11 | v02.09.02.65 | Report v4 (Spanish and English): 100 % functional, even with MakerWorld |
| [1.1.6](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | Clarified: 100 % functional, even with MakerWorld |
| [1.1.5](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | Bilingual CHANGELOG and release notes |
| [1.1.4](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | English documentation, compatibility form and report |
| [1.1.3](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | "Compatibility report" form for other CPUs |
| [1.1.2](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | Verified with the printer: printing, live camera and AMS; report v3 |
| [1.1.1](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | Technical report v2 with step-by-step guides |
| [1.1.0](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | Everything unified as **bambu-retrofit** (with automatic migration) |
| [1.0.0](CHANGELOG.md) | 2026-12-10 | v02.09.02.65 | First stable version |

## License and credits

- Scripts and documentation in this repo: **MIT** — © 2026 Alvaro Fimpel. See [LICENSE](LICENSE).
- **Bambu Studio** belongs to Bambu Lab, under **AGPL-3.0**
  ([repository](https://github.com/bambulab/BambuStudio)); the binaries produced by
  `build.sh` inherit that license. This repo contains no Bambu Studio code.
- The `libbambu_networking`, `libBambuSource` and `libagora_rtc_sdk` plugins are
  proprietary: the application itself downloads them and they aren't redistributed here.
- Intel SDE belongs to Intel, under its own license; it isn't included.
