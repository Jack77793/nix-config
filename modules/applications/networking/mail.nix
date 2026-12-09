{ lib, pkgs, ... }:

lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
  programs.thunderbird = {
    enable = true;
    languagePacks = [ "zh-CN" ];
    policies.DisableTelemetry = true;
  };
}
