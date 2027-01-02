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
update-forge-snapshot:
    ./pkg/forge-snapshot/update-snapshot.sh

[group('nix')]
check:
    nix flake check --all-systems
