# nix-apps

Personal selection of applications for `x86_64-linux`.

```sh
nix run github:verifiedtm/nix-apps#starsector
```

Import the catalogue with your own nixpkgs package set. Enable unfree
packages in `pkgs` to use the full catalogue.

```nix
import ./nix-apps { inherit pkgs; }
```

When consuming it from another flake, declare the source as a non-flake input
and use `import nix-apps { inherit pkgs; }` in the outputs.

```nix
inputs.nix-apps = {
  url = "github:verifiedtm/nix-apps";
  flake = false;
};
```
