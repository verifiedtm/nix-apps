{
  description = "nix-apps";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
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
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
        packages = import ./default.nix { inherit pkgs; };
      in
      {
        formatter = pkgs.nixfmt;
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            bash
            coreutils
            curl
            gnused
            jq
            nixfmt
            just
            fd
          ];
        };
      }
      // nixpkgs.lib.optionalAttrs (packages != { }) {
        inherit packages;
      }
    );
}
