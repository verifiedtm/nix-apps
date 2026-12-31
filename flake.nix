{
  description = "nix-apps";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };
    systems.url = "github:nix-systems/default";
  };

  outputs =
    { nixpkgs, flake-utils, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
    in
    flake-utils.lib.eachSystem systems (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        unfreePkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
        starsector = import ./pkg/starsector.nix { pkgs = unfreePkgs; };
      in
      {
        formatter = pkgs.nixfmt;
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            nixfmt
            just
            fd
          ];
        };
      }
      // nixpkgs.lib.optionalAttrs (system == "x86_64-linux") {
        packages = {
          inherit (pkgs) losslesscut orca-slicer;
          inherit (unfreePkgs) modrinth-app;
          inherit starsector;
          rimsort = import ./pkg/rimsort.nix { pkgs = unfreePkgs; };
        };

        desktopEntries = {
          losslesscut = {
            name = "LosslessCut";
            categories = [
              "AudioVideo"
              "Video"
            ];
          };
          modrinth-app = {
            name = "Modrinth App";
            categories = [ "Game" ];
          };
          orca-slicer = {
            name = "OrcaSlicer";
            categories = [
              "Graphics"
              "3DGraphics"
            ];
          };
          rimsort = {
            name = "RimSort";
            categories = [ "Game" ];
          };
          starsector = {
            name = "Starsector";
            exec = "${starsector}/bin/starsector";
            icon = "${./icons/starsector.png}";
            categories = [ "Game" ];
          };
        };
      }
    );
}
