# Technical explanation

[🇪🇸 Español](TECNICO.md) · 🇬🇧 **English**

Reference document for **bambu-retrofit**. All numbers come from measurements
taken on the reference machine on 2026-12-10:
Dell Precision T7610, 2× Intel Xeon E5-2687W (Sandy Bridge-EP, 8C/16T each),
110 GiB RAM, Radeon RX 550 (radeonsi, Mesa 26.1.6), Parrot 7.5 (Debian 13 based),
KDE Plasma on Wayland.

---

## 1. The problem: x86-64-v3 and `SIGILL`

Since 2020 the x86-64 ABI defines microarchitecture levels:

| Level | Adds | First Intel / AMD CPU |
|---|---|---|
| x86-64 (v1) | SSE2 | all |
| x86-64-v2 | SSE3, SSSE3, SSE4.1/4.2, POPCNT | Nehalem (2008) / Bulldozer |
| x86-64-v3 | **AVX, AVX2, FMA, BMI1, BMI2, F16C, MOVBE, LZCNT** | **Haswell (2013)** / Excavator |
| x86-64-v4 | AVX-512 | Skylake-SP |

The E5-2687W has v2 + AVX, but **not** v3. Diagnostics from `/proc/cpuinfo`:

```
present: sse4_2 avx
missing: avx2 fma bmi1 bmi2 f16c movbe
microcode: 0x71a (intel-microcode 3.20260925.1)
```

If a binary executes an instruction the CPU can't decode, the kernel sends it
`SIGILL` and the process dies (exit 132 = 128 + 4). Microcode can't change that:
it fixes bugs in existing instructions, it doesn't add execution units.

### Runtime dispatch: why the Flatpak "works"

Many libraries compile **several variants** of their hot functions and pick one
at startup based on `cpuid`:

- OpenCV: `cv::opt_AVX2::…`, `cv::opt_AVX512_SKX::…`
- Blosc / bitshuffle: `bshuf_*_avx2`
- zstd: `HUF_decompress*_bmi2`
- libjpeg-turbo, FFmpeg, OpenSSL: same pattern

The Flatpak 2.9.2.65 binary has ~8,600 AVX2/FMA/BMI2 instructions and
**sliced fine** on this CPU: they were in dispatch branches. The risk is code
built for v3 *without* dispatch (a build decision that can change in any
release) and the **closed-source plugins**, which we can't rebuild:

| Plugin | Purpose | AVX2/FMA/BMI instructions |
|---|---|---|
| `libagora_rtc_sdk.so` | remote video/camera | 1,426 |
| `libBambuSource.so` | camera (RTSP/GStreamer) | 30 |
| `libagora-fdkaac.so` | audio | 84 |
| `liblive555.so` | streaming | 2 |
| `libbambu_networking.so` | cloud, login, printer | 0 |

It couldn't be determined statically whether those plugin instructions sit
behind dispatch; that's why the Intel SDE fallback exists. In practice, the live
camera worked without SDE on the reference machine.

## 2. The solution: build with the CPU's `-march`

With `-march=sandybridge`, GCC **cannot** emit AVX2/FMA/BMI in normal code:
Bambu Studio's own code and its dependencies are free of forbidden instructions
by construction. Libraries with dispatch still include their AVX2 variants
(via `__attribute__((target))` or separate files), but only run them if `cpuid`
allows it.

Flags: `-O2 -march=$ARCH -mtune=$ARCH -pipe`, through the environment's
`CFLAGS`/`CXXFLAGS`, which CMake picks up on the first configure of each project
(including the dependencies' `ExternalProject`s).

Exception: **GMP** overrides `CFLAGS` in its `configure`. `build.sh` adds the
`-march` inside `deps/GMP/GMP.cmake` with `sed` on the clean tree, and checks
that it was applied.

### Binary verification

After each build, `build.sh` disassembles the executable and counts x86-64-v3
instructions **per function**:

```
mnemonics: vextracti128 vinserti128 vperm2i128 vpbroadcast{b,w,d,q} vpgather*
           vf(n)madd/sub*  shlx shrx sarx pdep pext andn vcvtph2ps vcvtps2ph
allowed functions (dispatch): /opt_AVX|avx2|AVX2|avx512|_bmi2|haswell|_fma/
```

Result for v02.09.02.65: **14,428** instructions, **all** in dispatch functions,
**0 outside** → it gets activated. With 1 or more outside dispatch, `build.sh`
doesn't activate the version.

> Lesson learned: the first check used a prefix regex and counted `pextrw`
> (SSE2) as `pext` (BMI2). Matching is now exact.

## 3. Reproducible build in Docker

```
host (Parrot/Debian 13)            container bambu-retrofit-builder:trixie
┌────────────────────────┐         ┌──────────────────────────────┐
│ build.sh               │ docker  │ debian:trixie + toolchain    │
│ ~/.local/share/        │  run -v │ /work  ← bind mount          │
│   bambu-retrofit/ ─────┼────────▶│ cmake + ninja + ccache       │
│     src cache dist     │  --user │ (user's UID/GID)             │
└────────────────────────┘         └──────────────────────────────┘
```

- **Debian 13 base** (= Parrot 7's base): the binary links dynamically against
  GTK 3.24, WebKit2GTK 4.1, GStreamer 1.26 and Mesa; building against the same
  versions as the host guarantees `ldd` reports nothing missing.
  Upstream uses Ubuntu 22.04/24.04; for another distro, change `ARG BASE`.
- The image only holds tools and `-dev` packages; source and results live on
  the host. It rebuilds itself if the `Dockerfile` changes.
- The container runs with the user's UID/GID: no root-owned files left behind.
- Package from upstream's list that **doesn't exist** in Debian 13:
  `libgstreamer-plugins-good1.0-dev` (removed; not needed).

### Caches

| Cache | Key | Effect |
|---|---|---|
| `cache/deps/<hash>-<arch>` | `git rev-parse HEAD:deps` (the `deps/` tree) + arch | The 29 deps are only rebuilt if Bambu changes them |
| `cache/ccache` (20 GB) | source content + flags | Recompiling what was already seen is almost instant |
| `cache/downloads` | URL + SHA256 | Dependency tarballs aren't downloaded again |

Measured times (32 threads):

| Stage | Time |
|---|---|
| 29 dependencies on ext4, warm ccache | ~2.5 min |
| Bambu Studio (848 ninja steps, LTO) | ~14.5 min |
| `./build.sh` with no new release | 2 s |

## 4. Real problems encountered

### 4.1 NTFS through ntfs-3g (FUSE)

The first build ran on an NTFS disk. Measured symptoms:

- Boost's `configure`: **1601 s**.
- Compilers at **5–8 % CPU**; `mount.ntfs-3g` among the busiest processes.
- System load ≈ 5 with 32 threads available.

Cause: a C++ build performs hundreds of thousands of `stat`/`open` calls on small
files; each one crosses into user space with FUSE. Fix: work folder on ext4
(`BAMBU_WORK`). With a warm ccache, the 29 deps took ~2.5 min.
`build.sh` refuses `fuseblk`, `ntfs*`, `vfat` and `exfat`.

### 4.2 GitLab returns 403 to automated downloads

OpenMeshCraft (the boolean engine since Bambu 2.9.2) downloads Eigen as a zip
from `gitlab.com/libeigen/eigen/-/archive/<sha>/…zip` with a fixed SHA256. GitLab
answers **HTTP 403** (anti-bot), even with a different User-Agent. The API
(`/api/v4/projects/…/repository/archive.zip`) answers 200, but **zips are
regenerated**: the file hash differs from the expected one even though the
content is the same.

| Source | Zip SHA256 |
|---|---|
| Expected by Bambu (GitLab web) | `41D12F1F…54C6A662` |
| GitLab API | `1585a3fe…f389ac62` |
| GitHub `eigen-mirror/eigen` | `36d34f46…cb8f62e08` |

Verification: the zips from the GitLab API and the GitHub mirror were extracted
and `diff -r` showed **identical content (1,805 files)**.

Generic fix in `build.sh`: for every GitLab Eigen commit found in
`deps/*.cmake`, it downloads that commit from the GitHub mirror, computes the
SHA256 and rewrites URL + hash (with `awk`, only the URL line and the next one).
If the format changes, it fails with a clear message.

### 4.3 English UI despite `language = es`

Bambu uses `wxLocale`, which for the `es` translation needs the system locale
`es_ES.UTF-8` to exist. The host only had `es_AR.utf8`, so `wxLocale::Init`
failed and the app fell back to English. The Flatpak doesn't suffer from this
because its runtime ships every locale.

Fix without root: the launcher runs
`localedef -i es_ES -f UTF-8 …/locale/es_ES.UTF-8` (plus the user's `$LANG` and
`en_US`) and exports `LOCPATH`. Since `LOCPATH` *replaces* the system path,
every needed locale is compiled into that folder. Bambu has no Latin American
translation: there's a single `es`.

### 4.4 `pipefail` + `awk … exit` = silent exit

`gcc -Q --help=target | awk '{…; exit}'`: `awk` exits, `gcc` gets `SIGPIPE`,
the pipeline fails and with `set -euo pipefail` the script exits without a
message. The early `exit` was removed and `|| true` added.

## 5. Parity with the Flatpak

| Aspect | Flatpak | Local build |
|---|---|---|
| Data folder | `~/.var/app/com.bambulab.BambuStudio/config/BambuStudio` | the same, via `--datadir` |
| Environment | `LC_ALL=C.UTF-8`, `SSL_CERT_FILE` | the same |
| Network/camera plugins | downloaded into the data folder | the same `.so` files (same 2.9.2 version) |
| Login / WebView | runtime's WebKit2GTK | host's WebKit2GTK 4.1 |
| Camera | runtime's GStreamer | host's GStreamer 1.26 (libav, bad, ugly) |
| Locales | all in the runtime | generated with `localedef` |
| `bambustudio://` links | Flatpak's `.desktop` | `install-desktop.sh --default` |

Verified with the process running (`/proc/<pid>/maps`): `libbambu_networking.so`
and `libBambuSource.so` loaded; `ldd` of each plugin with nothing missing.

Also tested with the printer connected, all with the native build and without
SDE: a **job sent and printed**, smooth **live video** from the camera, and the
**AMS** responding to commands (filament rewind). MakerWorld works inside
the app with the Bambu account. Result: **100 % functional**, on par with the
official Flatpak.

## 6. Intel SDE as a fallback

[Intel Software Development Emulator](https://www.intel.com/content/www/us/en/download/684897/intel-software-development-emulator.html)
runs the binary on top of Pin (dynamic instrumentation) and emulates **only** the
instructions the CPU lacks. It's used with `-hsw` (Haswell) and `-skip-int3`.
In the Flatpak it needs `--allow=devel` (ptrace inside the sandbox) and
`--filesystem=<SDE>:ro`. It's noticeably slower; RTSP video suffers a lot.
It only kicks in if the app ends with exit 132 or the log contains `SIGILL`.

## 7. Activation safety

```
dist/<tag>-<arch>.new   ← new build
   │  ldd: nothing missing
   │  0 v3 instructions outside dispatch
   │  CLI slice of the cube with a throwaway --datadir → non-empty plate_1.gcode
   ▼
mv to dist/<tag>-<arch>  →  ln -sfn → dist/current
```

Any failure stops before the `ln`: the active version doesn't change. A `flock`
prevents two simultaneous builds. The last 3 versions are kept so you can roll
back by hand (`ln -sfn <version> dist/current`).

## 8. Thermals

Under full load both sockets reached **82 °C** (*high* threshold; critical
92 °C) with fans on automatic (~70 %). With `dell_smm` set to manual at maximum
(`pwmN_enable=1`, `pwmN=255`) they dropped to **77 °C**, with no BIOS
intervention. `tools/ventiladores-dell.sh` does that and reverts it
(`pwmN_enable=2`), finding the `hwmon` by name.
