#!/usr/bin/env bash
# Bump Formula/phraze.rb to the latest `sts10/phraze` release.
# Downloads every release tarball referenced by the formula,
# verifies it against the upstream .sha256 file,
# and rewrites the URLs and sha256 values in place.
# Prints the new version on stdout when the formula changed; prints nothing otherwise.
set -euo pipefail

formula="${1:-Formula/phraze.rb}"
repo="sts10/phraze"

current=$(grep -oE '/releases/download/v[^/]+/' "$formula" | head -1 | sed -E 's|.*/v([^/]+)/|\1|')
latest=$(curl -fsSL ${GH_TOKEN:+-H "Authorization: Bearer $GH_TOKEN"} \
  "https://api.github.com/repos/$repo/releases/latest" | jq -r .tag_name)
latest=${latest#v}

if [[ -z "$current" || -z "$latest" || "$latest" == "null" ]]; then
  echo "could not determine versions (current='$current' latest='$latest')" >&2
  exit 1
fi

if [[ "$(printf '%s\n' "$current" "$latest" | sort -V | tail -1)" == "$current" ]]; then
  echo "up to date: $current" >&2
  exit 0
fi

echo "updating $current -> $latest" >&2

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp "$formula" "$work/formula.rb"
sed -i.bak "s|/releases/download/v$current/|/releases/download/v$latest/|g" "$work/formula.rb"

for asset in $(grep -oE 'phraze-[^/"]+\.tar\.xz' "$formula" | sort -u); do
  base="https://github.com/$repo/releases/download/v$latest/$asset"
  curl -fsSL -o "$work/$asset" "$base"
  curl -fsSL -o "$work/$asset.sha256" "$base.sha256"
  (cd "$work" && grep . "$asset.sha256" | sha256sum -c - >&2)
  sha=$(sha256sum "$work/$asset" | cut -d' ' -f1)

  # Replace the sha256 on the first line following this asset's url.
  awk -v asset="/$asset\"" -v sha="$sha" '
    index($0, asset) { hit = 1; print; next }
    hit && /sha256 "/ { sub(/"[0-9a-f]+"/, "\"" sha "\""); hit = 0 }
    { print }
  ' "$work/formula.rb" > "$work/formula.new"
  mv "$work/formula.new" "$work/formula.rb"
done

cp "$work/formula.rb" "$formula"
echo "$latest"
