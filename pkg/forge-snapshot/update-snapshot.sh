#!/usr/bin/env bash
set -euo pipefail

pin="$(dirname "${BASH_SOURCE[0]}")/snapshot.json"
release=https://api.github.com/repos/Card-Forge/forge/releases/tags/daily-snapshots
download=https://github.com/Card-Forge/forge/releases/download/daily-snapshots

# Expect one uploaded desktop installer with an MM.DD or YYYY.MM.DD suffix.
# Upstream removes old assets when publishing a new snapshot, so historical pins
# can require a cached source or build to remain usable.
# https://github.com/Card-Forge/forge/wiki/Snapshots-and-Releases#snapshots
asset=$(curl --fail --silent --show-error --location --retry 3 --max-time 30 "$release" |
    jq -ce '
        [.assets[] | select(.name | test("^forge-installer-[0-9]+\\.[0-9]+\\.[0-9]+-SNAPSHOT-([0-9]{4}\\.)?[0-9]{2}\\.[0-9]{2}\\.tar\\.bz2$"))]
        | if length == 1 and .[0].state == "uploaded" then .[0]
          else error("Expected exactly one uploaded Forge snapshot tarball") end
    ')
name=$(jq -er .name <<< "$asset")
url=$(jq -er .browser_download_url <<< "$asset")
digest=$(jq -er .digest <<< "$asset")
if [[ $url != "$download/$name" || ! $digest =~ ^sha256:[0-9a-f]{64}$ ]]; then
    echo "Unexpected Forge snapshot download URL or SHA-256 digest" >&2
    exit 1
fi

version=${name#forge-installer-}
version=${version%.tar.bz2}
hash=$(nix hash convert --hash-algo sha256 --from base16 --to sri "${digest#sha256:}")
candidate=$(jq -cn --arg version "$version" --arg url "$url" --arg hash "$hash" '{version: $version, url: $url, hash: $hash}')
current=$(jq -ce '{version, url, hash}' "$pin")
if [[ $current == "$candidate" ]]; then
    echo "Forge snapshot $version is up to date"
    exit 0
fi

# Verify the downloaded bytes before changing the pin.
nix store prefetch-file --hash-type sha256 --expected-hash "$hash" "$url" > /dev/null

tmp=$(mktemp "$pin.XXXXXX")
trap 'rm -f "$tmp"' EXIT
jq . <<< "$candidate" > "$tmp"
chmod 644 "$tmp"
mv -f "$tmp" "$pin"
echo "Updated Forge snapshot to $version ($hash)"
