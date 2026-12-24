{
  config,
  lib,
  pkgs,
  ...
}:

let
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
lib.mkIf config.custom.desktop.enable {
  services.psd.enable = true;

  hjem.users.${config.custom.mainUser} = {
    packages = [
      chromiumPackage
      pkgs.profile-sync-daemon
    ];

    xdg.config.files = {
      "chromium/NativeMessagingHosts/org.keepassxc.keepassxc_browser.json" = {
        generator = (pkgs.formats.json { }).generate "org.keepassxc.keepassxc_browser.json";
        value = {
          name = "org.keepassxc.keepassxc_browser";
          description = "KeePassXC integration with native messaging support";
          path = "${pkgs.keepassxc}/bin/keepassxc-proxy";
          type = "stdio";
          allowed_origins = [
            "chrome-extension://oboonakemofpalcgghocfoadofidjkkk/"
          ];
        };
      };

      "psd/psd.conf".text = ''
        BROWSERS=(chromium)
        USE_BACKUP="yes"
        BACKUP_LIMIT=3
      '';
    };
  };
}
