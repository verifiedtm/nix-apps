{ pkgs }:
{
  type = "app";
  program = "${pkgs.writeShellScript "starsector-launcher" ''
    export ALSOFT_DRIVERS=alsa
    export ALSOFT_ALSA_DEVICE=pipewire
    exec ${pkgs.starsector}/bin/starsector "$@"
  ''}";
}
