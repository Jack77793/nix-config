{
  config,
  lib,
  pkgs,
  ...
}:

lib.mkIf config.custom.desktop.enable {
  hjem.users.${config.custom.mainUser} = {
    packages = [ pkgs.keepassxc ];

    xdg.config.files."keepassxc/keepassxc.ini" = {
      type = "copy";
      permissions = "600";
      generator = (pkgs.formats.ini { }).generate "keepassxc.ini";
      value = {
        Browser.Enabled = true;
        GUI = {
          ApplicationTheme = "classic";
          Language = "zh_CN";
          MinimizeOnClose = true;
          MinimizeToTray = false;
          ShowTrayIcon = true;
          TrayIconAppearance = "monochrome-light";
        };
      };
    };
  };
}
