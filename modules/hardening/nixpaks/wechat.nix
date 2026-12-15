{
  lib,
  pkgs,
  sloth,
  ...
}:

{
  app.binPath = "bin/wechat";
  flatpak.appId = "com.tencent.WeChat";

  desktopEntry = {
    desktopName = "WeChat";
    icon = "wechat";
    startupWMClass = "wechat";
    categories = [
      "Network"
      "InstantMessaging"
    ];
    mimeTypes = [ "x-scheme-handler/weixin" ];
  };

  desktopIntegration = {
    notifications = true;
    tray = true;
  };
  portalGroups = {
    fileChooser = true;
    openUri = true;
    notifications = true;
    screenCast = true;
    camera = true;
    inputMethod = true;
  };

  bubblewrap = {
    # Pre-create xdgDataHome/wechat before redirecting HOME into it.
    bind.rw = [
      [
        (sloth.mkdir (sloth.concat' sloth.appDataDir "/wechat"))
        (sloth.concat' sloth.xdgDataHome "/wechat")
      ]
    ];
    env = {
      HOME = lib.mkForce (sloth.concat' sloth.xdgDataHome "/wechat");
      LANG = lib.mkForce "zh_CN.UTF-8";
      PATH = lib.makeBinPath [ pkgs.coreutils ];
    };
  };
}
