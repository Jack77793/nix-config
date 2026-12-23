{
  config,
  lib,
  pkgs,
  ...
}:

lib.mkIf config.custom.desktop.enable {
  home-manager.users.${config.custom.mainUser} = {
    home.packages = [ pkgs.keepassxc ];

    xdg.configFile."keepassxc/keepassxc.ini".text = ''
      [Browser]
      Enabled=true

      [GUI]
      ApplicationTheme=classic
      Language=zh_CN
      MinimizeOnClose=true
      MinimizeToTray=false
      ShowTrayIcon=true
      TrayIconAppearance=monochrome-light
    '';
  };
}
