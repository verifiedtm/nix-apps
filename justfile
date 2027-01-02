[default]
[private]
list:
    just --list

[group('format')]
nixfmt:
    fd -e nix -t f -x nixfmt

[group('format')]
just-fmt:
    just --format

[group('format')]
format: nixfmt just-fmt

[group('nix')]
update *inputs:
    nix flake update {{ inputs }}

# Pin the tarball currently published in upstream's daily-snapshots release.
[group('nix')]
update-forge-mtg-snapshot:
    #!/usr/bin/env bash
    set -euo pipefail
    url=$(curl -fsSL https://api.github.com/repos/Card-Forge/forge/releases/tags/daily-snapshots |
        jq -er '[.assets[] | select(.name | test("^forge-installer-[0-9A-Za-z.-]+SNAPSHOT[0-9A-Za-z.-]*\\.tar\\.bz2$"))] |
            if length == 1 then .[0].browser_download_url else error("Expected one snapshot tarball") end')
    version=${url##*/forge-installer-}
    version=${version%.tar.bz2}
    hash=$(nix store prefetch-file --json --hash-type sha256 "$url" | jq -er .hash)
    sed -i.bak -E \
        -e "s|^(  version \\? )\"[^\"]*\"|\1\"$version\"|" \
        -e "s|^(  hash \\? )\"[^\"]*\"|\1\"$hash\"|" \
        pkg/forge-snapshot.nix
    rm pkg/forge-snapshot.nix.bak
    echo "Updated Forge snapshot to $version ($hash)"

[group('nix')]
check:
    nix flake check --all-systems
