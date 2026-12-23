{
  config,
  lib,
  pkgs,
  ...
}:

let
  jsonFormat = pkgs.formats.json { };

  chromiumArgs = [
    "--ozone-platform=wayland"
    "--enable-wayland-ime"
    "--wayland-text-input-version=3"
    "--password-store=gnome-libsecret"
    "--enable-features=UseOzonePlatform,MiddleClickAutoscroll,TouchpadOverscrollHistoryNavigation,AcceleratedVideoDecodeLinuxGL,VaapiVideoDecoder,VaapiIgnoreDriverChecks"
  ];

  # Use the NixPak-sandboxed Chromium when available so pkgs.chromium stays unwrapped for headless tools (e.g. MCP).
  chromiumBase = pkgs.chromium-sandboxed or pkgs.chromium;
  chromiumPackage = chromiumBase.override {
    commandLineArgs = lib.concatStringsSep " " chromiumArgs;
  };
in
lib.mkIf config.custom.desktop.enable (
  lib.mkMerge [
    # Chromium + KeePassXC native messaging host
    {
      home-manager.users.${config.custom.mainUser} = {
        home.packages = [ chromiumPackage ];
        xdg.configFile."chromium/NativeMessagingHosts/org.keepassxc.keepassxc_browser.json".source =
          jsonFormat.generate "org.keepassxc.keepassxc_browser.json"
            {
              name = "org.keepassxc.keepassxc_browser";
              description = "KeePassXC integration with native messaging support";
              path = "${pkgs.keepassxc}/bin/keepassxc-proxy";
              type = "stdio";
              allowed_origins = [
                "chrome-extension://oboonakemofpalcgghocfoadofidjkkk/"
              ];
            };
      };
    }

    # Profile-sync-daemon
    {
      services.psd.enable = true;

      home-manager.users.${config.custom.mainUser} = {
        home.packages = [ pkgs.profile-sync-daemon ];
        xdg.configFile."psd/psd.conf".text = ''
          BROWSERS=(chromium)
          USE_BACKUP="yes"
          BACKUP_LIMIT=3
        '';
      };
    }
  ]
)
