{
  config,
  lib,
  pkgs,
  ...
}:

lib.mkIf config.custom.desktop.enable {
  home-manager.users.${config.custom.mainUser} = {
    programs.chromium = {
      enable = true;
      commandLineArgs = [
        "--ozone-platform=wayland"
        "--enable-wayland-ime"
        "--wayland-text-input-version=3"
        "--password-store=gnome-libsecret"
        "--enable-features=UseOzonePlatform,MiddleClickAutoscroll,TouchpadOverscrollHistoryNavigation,AcceleratedVideoDecodeLinuxGL,VaapiVideoDecoder,VaapiIgnoreDriverChecks"
      ];
      nativeMessagingHosts = with pkgs; [
        (writeTextFile {
          name = "keepassxc-chromium-native-host";
          destination = "/etc/chromium/native-messaging-hosts/org.keepassxc.keepassxc_browser.json";
          text = builtins.toJSON {
            name = "org.keepassxc.keepassxc_browser";
            description = "KeePassXC integration with native messaging support";
            path = "${keepassxc}/bin/keepassxc-proxy";
            type = "stdio";
            allowed_origins = [
              "chrome-extension://oboonakemofpalcgghocfoadofidjkkk/"
            ];
          };
        })
      ];
    };

    services.psd = {
      enable = true;
      backupLimit = 3;
      browsers = [ "chromium" ];
    };
  };
}
