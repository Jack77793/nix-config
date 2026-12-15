{ lib, pkgs, ... }:

let
  inherit (pkgs.stdenv.hostPlatform) isLinux;
in
{
  imports = [
    ./mpv.nix
  ];

  home.packages = lib.optionals isLinux [ pkgs.soundfont-fluid ];

  programs.obs-studio.enable = isLinux;

  services = {
    fluidsynth = lib.mkIf isLinux {
      enable = true;
      extraOptions = [ "--sample-rate 48000" ];
      soundFont = "${pkgs.soundfont-fluid}/share/soundfonts/FluidR3_GM2-2.sf2";
      soundService = "pipewire-pulse";
    };
  };
}
