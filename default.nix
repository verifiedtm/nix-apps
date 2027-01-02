{ pkgs }:
let
  forge = pkgs.forge-mtg.overrideAttrs (oldAttrs: {
    meta = oldAttrs.meta // {
      mainProgram = "forge";
    };
  });
  forge-snapshot = import ./pkg/forge-snapshot { inherit pkgs; };
in
{
  inherit (pkgs) openmw;
  inherit forge forge-snapshot;
  forge-adventure = forge.overrideAttrs {
    meta = forge.meta // {
      mainProgram = "forge-adventure";
    };
  };
  forge-adventure-snapshot = forge-snapshot.overrideAttrs {
    meta = forge-snapshot.meta // {
      mainProgram = "forge-adventure";
    };
  };
}
// pkgs.lib.optionalAttrs (pkgs.stdenv.hostPlatform.system == "x86_64-linux") {
  inherit (pkgs)
    losslesscut
    modrinth-app
    orca-slicer
    vintagestory
    ;
  rimsort = import ./pkg/rimsort.nix { inherit pkgs; };
  starsector = import ./pkg/starsector.nix { inherit pkgs; };
}
