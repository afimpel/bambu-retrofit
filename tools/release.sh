#!/usr/bin/env bash
# release.sh — publica una versión del proyecto (no de Bambu Studio).
#
#   ./tools/release.sh 1.1.0
#
# 1. Exige árbol limpio (salvo VERSION/CHANGELOG) y una sección "## [X.Y.Z]" en CHANGELOG.md.
# 2. Valida sintaxis de todos los scripts (bash -n; shellcheck si está).
# 3. Escribe VERSION, hace commit "release: vX.Y.Z" y tag anotado vX.Y.Z
#    con las notas de esa versión del CHANGELOG.
# 4. Genera dist-release/bambu-retrofit-vX.Y.Z.tgz (git archive) + .sha256
#    y las notas en dist-release/RELEASE-vX.Y.Z.md.
# No hace push: eso queda a tu criterio (git push && git push --tags).
set -euo pipefail

ROOT=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
cd "$ROOT"
V="${1:-}"
[[ "$V" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Uso: $0 X.Y.Z" >&2; exit 1; }
T="v$V"

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "No es un repo git" >&2; exit 1; }
git rev-parse -q --verify "refs/tags/$T" >/dev/null && { echo "El tag $T ya existe" >&2; exit 1; }
dirty=$(git status --porcelain | grep -vE ' (VERSION|CHANGELOG\.md)$' || true)
[[ -z "$dirty" ]] || { echo "Hay cambios sin commitear:"; echo "$dirty"; exit 1; } >&2

notes=$(awk -v v="$V" '
  $0 ~ "^## \\[" v "\\]" {f=1; next}
  f && /^## \[/ {exit}
  f && /^\[[0-9.]+\]:/ {next}
  f {print}' CHANGELOG.md)
[[ -n "${notes//[[:space:]]/}" ]] || { echo "Falta la sección '## [$V]' en CHANGELOG.md" >&2; exit 1; }

for s in build.sh bambu-retrofit.sh install-desktop.sh tools/*.sh; do
  bash -n "$s" || { echo "Error de sintaxis en $s" >&2; exit 1; }
done
if command -v shellcheck >/dev/null; then shellcheck -S error build.sh bambu-retrofit.sh install-desktop.sh tools/*.sh; fi

echo "$V" > VERSION
git add -A
git diff --cached --quiet || git commit -q -m "release: $T"
git tag -a "$T" -m "bambu-retrofit $T" -m "$notes"

mkdir -p dist-release
tgz="dist-release/bambu-retrofit-$T.tgz"
git archive --format=tar.gz --prefix="bambu-retrofit-$T/" -o "$tgz" "$T"
(cd dist-release && sha256sum "$(basename "$tgz")" > "$(basename "$tgz").sha256")
{ echo "# bambu-retrofit $T"; echo; echo "$notes"; echo;
  echo "**Artefacto / Artifact:** \`$(basename "$tgz")\`  "; echo "**SHA256:** \`$(cut -c1-64 "$tgz.sha256")\`"; } \
  > "dist-release/RELEASE-$T.md"

echo "Release $T lista:"
ls -la dist-release/*"$T"*
echo "Publicar: git push && git push origin $T   (y subir $tgz como asset)"
