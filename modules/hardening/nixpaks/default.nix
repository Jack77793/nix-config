{
  config,
  lib,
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
          name: module:
          let
            wrapped = mkNixPak {
              config = {
                imports = [
                  ./common.nix
                  module
                ];
                app.package = prev.${name};
                machineId.salt = config.networking.hostName;
              };
            };
            inherit (wrapped.config) desktopEntry script;
            inherit (wrapped.config.flatpak) appId;
            app = wrapped.config.app.package;
            exe = lib.getExe script;

            assets = prev.runCommandLocal "${name}-desktop-assets" { } ''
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
            inherit (script) name meta passthru;
            paths = [
              script
              assets
              desktopItem
            ];
          };
      in
      {
        qq = wrap "qq" ./qq.nix;
        telegram-desktop = wrap "telegram-desktop" ./telegram-desktop.nix;
        wechat = wrap "wechat" ./wechat.nix;
      }
    )
  ];
}
