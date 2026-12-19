{
  lib,
  pkgs,
  sloth,
  ...
}:

{
  app.binPath = "bin/wemeet";
  flatpak.appId = "com.tencent.wemeet";

  desktopEntry = {
    desktopName = "WeMeet";
    genericName = "Video Conferencing";
    comment = "Tencent Video Conferencing";
    icon = "wemeet";
    startupNotify = true;
    startupWMClass = "wemeetapp";
    categories = [
      "Network"
      "AudioVideo"
      "VideoConference"
    ];
    mimeTypes = [ "x-scheme-handler/wemeet" ];
  };

  dbus.policies."org.freedesktop.ScreenSaver" = "talk";

  desktopIntegration = {
    notifications = true;
    tray = true;
  };
  portalGroups = {
    fileChooser = true;
    openUri = true;
    notifications = true;
    inhibit = true;
    inputMethod = true;
  };

  bubblewrap = {
    bind.rw = lib.mkBefore (
      with sloth;
      [
        [
          (mkdir (concat' appDir "/home"))
          homeDir
        ]
      ]
    );

    env = {
      LANG = lib.mkForce "zh_CN.UTF-8";
      PATH = lib.makeBinPath [ pkgs.coreutils ];
      QT_QPA_PLATFORM = "wayland";
    };
  };
}
