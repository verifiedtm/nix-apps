{ pkgs }:
{
  type = "app";
  program = "${pkgs.writeShellScript "starsector-launcher" ''
    export ALSOFT_DRIVERS=alsa
    export ALSOFT_ALSA_DEVICE=pipewire
    export ALSA_PLUGIN_DIR=${pkgs.pipewire}/lib/alsa-lib
    exec ${pkgs.starsector}/bin/starsector "$@"
  ''}";
}
