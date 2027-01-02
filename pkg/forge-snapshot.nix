{
  pkgs,
  version ? "2.0.17-SNAPSHOT-01.01",
  hash ? "sha256-U1BIBK4NgCzvBVfnsU4HfgjbhSlyx767dqGlqjv0l4I=",
}:
pkgs.forge-mtg.overrideAttrs (oldAttrs: {
  inherit version;
  src = pkgs.fetchurl {
    url = "https://github.com/Card-Forge/forge/releases/download/daily-snapshots/forge-installer-${version}.tar.bz2";
    inherit hash;
  };

  # Install the binary distribution and retain nixpkgs' runtime wrappers.
  patches = [ ];
  sourceRoot = ".";
  fetchedMavenDeps = null;
  dontBuild = true;
  buildPhase = "";
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/forge"
    cp -R *.jar *.sh *.txt docs res forge.profile.properties.example "$out/share/forge/"
    mv "$out/share/forge/adventure-editor.sh" "$out/share/forge/forge-adventure-editor.sh"
    runHook postInstall
  '';

  meta = oldAttrs.meta // { mainProgram = "forge"; };
})
