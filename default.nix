{ pkgs }:
pkgs.lib.optionalAttrs (pkgs.stdenv.hostPlatform.system == "x86_64-linux") {
  inherit (pkgs) losslesscut modrinth-app orca-slicer;
  rimsort = import ./pkg/rimsort.nix { inherit pkgs; };
  starsector = import ./pkg/starsector.nix { inherit pkgs; };
}
