{ pkgs }:
pkgs.rimsort.overrideAttrs (oldAttrs: {
  nativeBuildInputs = oldAttrs.nativeBuildInputs ++ [ pkgs.patchelf ];

  buildInputs =
    builtins.concatMap (
      input:
      let
        pname = input.pname or null;
      in
      if pname == "steamworks" then
        [ ]
      else if pname == "steamfiles" then
        # RimSort's vendored steamfiles has its own release version.
        [ (input.overridePythonAttrs { version = "0.1.4"; }) ]
      else
        [ input ]
    ) oldAttrs.buildInputs
    ++ [ pkgs.python3Packages.click ];

  # RimSort ships matching SteamworksPy bindings and Linux libraries.
  postPatch = (oldAttrs.postPatch or "") + ''
    patchelf --add-rpath '$ORIGIN:${pkgs.lib.getLib pkgs.stdenv.cc.cc}/lib' \
      libs/SteamworksPy_x86_64.so
    ln -s SteamworksPy_x86_64.so libs/SteamworksPy.so
    ln -s ../../../libs/SteamworksPy.so ../../../libs/libsteam_api.so \
      submodules/SteamworksPy/steamworks/
  '';
})
