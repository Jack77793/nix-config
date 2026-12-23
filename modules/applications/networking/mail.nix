{
  config,
  lib,
  pkgs,
  ...
}:

let
  release = builtins.head (lib.splitString "-" (lib.getVersion pkgs.thunderbird));

  thunderbirdPackage = pkgs.thunderbird.override {
    extraPolicies = {
      DisableTelemetry = true;
      RequestedLocales = "zh-CN";
      ExtensionSettings."langpack-zh-CN@thunderbird.mozilla.org" = {
        installation_mode = "normal_installed";
        install_url = "https://releases.mozilla.org/pub/thunderbird/releases/${release}/linux-x86_64/xpi/zh-CN.xpi";
      };
    };
  };
in
lib.mkIf config.custom.desktop.enable {
  home-manager.users.${config.custom.mainUser}.home.packages = [ thunderbirdPackage ];
}
