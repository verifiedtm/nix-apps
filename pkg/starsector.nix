{ pkgs }:
pkgs.starsector.overrideAttrs (oldAttrs: {
  postFixup = (oldAttrs.postFixup or "") + ''
    wrapProgram "$out/bin/starsector" \
      --set ALSOFT_DRIVERS alsa \
      --set ALSOFT_ALSA_DEVICE pipewire \
      --set ALSA_PLUGIN_DIR ${pkgs.pipewire}/lib/alsa-lib

    substituteInPlace "$out/share/applications/starsector.desktop" \
      --replace-fail 'Exec=starsector' "Exec=$out/bin/starsector"
  '';
})
