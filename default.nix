{ pkgs }:
let
  forge = pkgs.forge-mtg.overrideAttrs (oldAttrs: {
    meta = oldAttrs.meta // { mainProgram = "forge"; };
  });
in
{
  inherit forge;
  forge-adventure = forge.overrideAttrs {
    meta = forge.meta // { mainProgram = "forge-adventure"; };
  };
}
// pkgs.lib.optionalAttrs (pkgs.stdenv.hostPlatform.system == "x86_64-linux") {
  inherit (pkgs) losslesscut modrinth-app orca-slicer;
  rimsort = import ./pkg/rimsort.nix { inherit pkgs; };
  starsector = import ./pkg/starsector.nix { inherit pkgs; };
}
