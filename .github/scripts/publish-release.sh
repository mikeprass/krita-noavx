#!/usr/bin/env bash
# Publish a complete, verified release without another download/upload by the maintainer.
set -euo pipefail
export GH_REPO="$GITHUB_REPOSITORY"
: "Must run only in the publishing job with contents:write."
[[ "$VERSION" =~ ^6\.[0-9]{1,3}\.[0-9]{1,3}$ ]]
[[ "$GITHUB_REF_NAME" == "$DEFAULT_BRANCH" ]]
name="krita-$VERSION-noavx"
tag="v$VERSION-noavx"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/assets" "$work/source"
assets="$work/assets"
source_dir="$work/source"
binary="$assets/$name.zip"
srczip="$assets/$name-source.zip"
notes="$work/notes.md"
gh run download "$GITHUB_RUN_ID" -n "$name" -D "$assets"
gh run download "$GITHUB_RUN_ID" -n corresponding-source -D "$source_dir"
(cd "$assets" && sha256sum -c "$name.zip.sha256")
cat > "$notes" <<EOF
Unofficial Windows x64 portable build of Krita $VERSION, without the AVX/AVX2/FMA dispatch variants in Krita itself.

CI compilation and packaging succeeded. Runtime testing on a non-AVX computer is not established by CI. Extract the portable ZIP and run bin/krita.exe. AI Diffusion and its models/server are not included.

Build run: https://github.com/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID
Build revision: $GITHUB_SHA

The source archive contains patched Krita source, build script, patch, provenance, and KDE dependency recipes and package revisions. See the upstream [Krita source](https://github.com/KDE/krita) and [KDE dependency recipes](https://invent.kde.org/packaging/krita-deps-management) for component sources and licenses.

Неофициальная сборка Krita $VERSION для Windows x64. Распакуйте ZIP и запустите bin/krita.exe. AI Diffusion устанавливается отдельно. Контрольные суммы: SHA256SUMS.txt.
EOF
test -s "$source_dir/krita-source.zip"
test -s "$source_dir/noavx.patch"
test -s "$source_dir/provenance.txt"
test -s "$source_dir/dependency-revisions.tsv"
test -s "$binary"
python - "$binary" <<'PY'
import sys,zipfile
with zipfile.ZipFile(sys.argv[1]) as z:
    names = [n.lower().replace("\\", "/") for n in z.namelist()]
    assert any(n.endswith("kritapykrita.dll") for n in names), "Missing Python plugin"
    assert any(n.endswith("/pykrita/krita.pyd") for n in names), "Missing bindings"
    assert z.testzip() is None, "Corrupt portable ZIP"
PY
(cd "$source_dir" && zip -q -r "$srczip" .)
(cd "$assets" && sha256sum "$name.zip" "$name-source.zip" > SHA256SUMS.txt)
printf '\nThe release tag identifies the publishing repository revision. The actual binary build revision is listed above and preserved in the source bundle.\n' >> "$notes"

# GitHub's GITHUB_TOKEN cannot create a tag targeting an older commit that changes
# workflow files. Target the current default branch (not an old build SHA).
# The build SHA is explicitly preserved above; no extra token is necessary.
if gh release view "$tag" --json isDraft,body,assets,url > "$work/existing.json" 2>/dev/null; then
    if [[ "$(jq -r .isDraft "$work/existing.json")" == false ]]; then
        # A repeated build must not silently replace existing public release assets.
        jq -e --arg b "$name.zip" --arg s "$name-source.zip" \
          '[.assets[].name] | contains([$b,$s,"SHA256SUMS.txt"])' "$work/existing.json" >/dev/null
        echo "Already published: $(jq -r .url "$work/existing.json")" | tee -a "$GITHUB_STEP_SUMMARY"
        exit 0
    fi
    # Resume an incomplete draft only when its release notes match this build.
    [[ "$(jq -r .body "$work/existing.json")" == "$(cat "$notes")" ]] || {
        echo "Existing draft belongs to another build; not replacing it."
        exit 1
    }
    gh release upload "$tag" "$binary" "$srczip" "$assets/SHA256SUMS.txt" --clobber
else
    gh release create "$tag" "$binary" "$srczip" "$assets/SHA256SUMS.txt" \
        --draft --target "$DEFAULT_BRANCH" --title "Krita $VERSION No-AVX (Windows x64)" --notes-file "$notes"
fi
# Draft is only an internal staging step. Publish automatically once all assets exist.
gh release view "$tag" --json assets | jq -e --arg b "$name.zip" --arg s "$name-source.zip" \
    '[.assets[].name] | contains([$b,$s,"SHA256SUMS.txt"])' >/dev/null
gh release edit "$tag" --draft=false
gh release view "$tag" --json isDraft,url,assets > "$work/published.json"
jq -e '.isDraft == false' "$work/published.json" >/dev/null
echo "Published: $(jq -r .url "$work/published.json")" | tee -a "$GITHUB_STEP_SUMMARY"
