{
  config,
  lib,
  pkgs,
  nixpak,
  ...
}:

lib.mkIf config.custom.desktop.enable {
  nixpkgs.overlays = [
    (
      _final: prev:
      let
        mkNixPak = nixpak.lib.nixpak {
          inherit (prev) lib;
          pkgs = prev;
        };

        wrap =
          package: module:
          let
            wrapped = mkNixPak {
              config = {
                _module.args.osConfig = config;
                imports = [
                  ./common.nix
                  module
                ];
                app.package = package;
                machineId.salt = config.networking.hostName;
              };
            };
            inherit (wrapped.config) desktopEntry finalScript;
            inherit (wrapped.config.flatpak) appId;
            app = wrapped.config.app.package;
            exe = lib.getExe finalScript;

            assets = prev.runCommandLocal "${app.pname or app.name}-desktop-assets" { } ''
              mkdir -p "$out/share"
              for dir in icons pixmaps metainfo; do
                if [ -e "${app}/share/$dir" ]; then
                  ln -s "${app}/share/$dir" "$out/share/$dir"
                fi
              done
            '';

            desktopItem = prev.makeDesktopItem (
              {
                name = appId;
                exec = "${exe} %U";
                terminal = false;
              }
              // desktopEntry
              // {
                extraConfig = (desktopEntry.extraConfig or { }) // {
                  X-Flatpak = appId;
                };
              }
            );
          in
          prev.buildEnv {
            inherit (finalScript) name meta passthru;
            paths = [
              finalScript
              assets
              desktopItem
            ];
          };

        wrapOverridable =
          package: module: lib.makeOverridable (args: wrap (package.override args) module) { };
      in
      {
        chromium-sandboxed = wrapOverridable prev.chromium ./chromium.nix;
        qq = wrap prev.qq ./qq.nix;
        steam = wrap (prev.steam.override {
          extraPkgs =
            p: with p; [
              gamescope
              mangohud
              sarasa-gothic
            ];
          extraLibraries =
            p:
            with config.hardware.graphics;
            if p.stdenv.hostPlatform.is64bit then
              [ package ] ++ extraPackages
            else
              [ package32 ] ++ extraPackages32;
        }) ./steam.nix;
        telegram-desktop = wrap prev.telegram-desktop ./telegram-desktop.nix;
        thunderbird = wrapOverridable prev.thunderbird ./thunderbird.nix;
        wechat = wrap prev.wechat ./wechat.nix;
        wemeet = wrap prev.wemeet ./wemeet.nix;
      }
    )
  ];

  # Sandbox Chromium via Home Manager so pkgs.chromium stays unwrapped for headless tools (e.g. MCP).
  home-manager.users.${config.custom.mainUser}.programs.chromium.package = pkgs.chromium-sandboxed;
}
