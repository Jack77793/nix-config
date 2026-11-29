{
  lib,
  pkgs,
  ...
}:

{
  app.binPath = "bin/qq";
  flatpak.appId = "com.qq.QQ";

  desktopEntry = {
    desktopName = "QQ";
    icon = "qq";
    startupNotify = true;
    startupWMClass = "QQ";
    categories = [
      "Network"
      "InstantMessaging"
    ];
  };

  desktopIntegration = {
    notifications = true;
    tray = true;
    mpris = true;
    accessibility = true;
  };
  portalGroups = {
    fileChooser = true;
    openUri = true;
    notifications = true;
    screenCast = true;
    camera = true;
    inhibit = true;
    inputMethod = true;
  };

  bubblewrap.env = {
    LANG = lib.mkForce "zh_CN.UTF-8";
    # qq's nixpkgs wrapper runs versionConfigScript using coreutils and sed.
    PATH = lib.makeBinPath [
      pkgs.coreutils
      pkgs.gnused
    ];
  };
}
