let
  snapshot = builtins.fromJSON (builtins.readFile ./snapshot.json);
in
{
  pkgs,
  version ? snapshot.version,
  hash ? snapshot.hash,
}:
pkgs.forge-mtg.overrideAttrs (oldAttrs: {
  inherit version;
  src = pkgs.fetchurl {
    url =
      if version == snapshot.version then
        snapshot.url
      else
        "https://github.com/Card-Forge/forge/releases/download/daily-snapshots/forge-installer-${version}.tar.bz2";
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

  meta = oldAttrs.meta // {
    mainProgram = "forge";
  };
})
