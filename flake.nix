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
        applications = [
          {
            pkgs = [ { inherit (pkgs) losslesscut; } ];
            desktopEntries = [
              {
                losslesscut = {
                  name = "LosslessCut";
                  categories = [
                    "AudioVideo"
                    "Video"
                  ];
                };
              }
            ];
          }
          {
            pkgs = [ { inherit (unfreePkgs) modrinth-app; } ];
            desktopEntries = [
              {
                modrinth-app = {
                  name = "Modrinth App";
                  categories = [ "Game" ];
                };
              }
            ];
          }
          {
            pkgs = [ { inherit (pkgs) orca-slicer; } ];
            desktopEntries = [
              {
                orca-slicer = {
                  name = "OrcaSlicer";
                  categories = [
                    "Graphics"
                    "3DGraphics"
                  ];
                };
              }
            ];
          }
          {
            pkgs = [ { rimsort = import ./pkg/rimsort.nix { pkgs = unfreePkgs; }; } ];
            desktopEntries = [
              {
                rimsort = {
                  name = "RimSort";
                  categories = [ "Game" ];
                };
              }
            ];
          }
          {
            apps = [ { starsector = import ./app/starsector.nix { pkgs = unfreePkgs; }; } ];
            pkgs = [ { inherit (unfreePkgs) starsector; } ];
            desktopEntries = [
              {
                starsector = {
                  name = "Starsector";
                  categories = [ "Game" ];
                };
              }
            ];
          }
        ];
        applicationOutputs = nixpkgs.lib.zipAttrsWith (
          _: entries: nixpkgs.lib.mergeAttrsList (builtins.concatLists entries)
        ) applications;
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
        apps = applicationOutputs.apps or { };
        packages = applicationOutputs.pkgs or { };
        desktopEntries = applicationOutputs.desktopEntries or { };
      }
    );
}
