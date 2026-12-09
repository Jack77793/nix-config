{
  config,
  lib,
  ...
}:

let
  exe = lib.getExe config.finalScript;
  inherit (config.flatpak) appId;
in
{
  app.binPath = "bin/Telegram";
  flatpak.appId = "org.telegram.desktop";

  desktopEntry = {
    desktopName = "Telegram";
    comment = "New era of messaging";
    tryExec = exe;
    exec = "${exe} -- %u";
    icon = appId;
    startupNotify = true;
    startupWMClass = appId;
    type = "Application";
    categories = [
      "Chat"
      "Network"
      "InstantMessaging"
      "Qt"
    ];
    mimeTypes = [
      "x-scheme-handler/tg"
      "x-scheme-handler/tonsite"
    ];
    keywords = [
      "tg"
      "chat"
      "im"
      "messaging"
      "messenger"
      "sms"
      "tdesktop"
    ];
    actions.quit = {
      name = "Quit Telegram";
      exec = "${exe} -quit";
      icon = "application-exit";
    };
    extraConfig = {
      SingleMainWindow = "true";
      X-GNOME-UsesNotifications = "true";
      X-GNOME-SingleWindow = "true";
    };
  };

  dbus.policies = {
    "com.canonical.indicator.application" = "talk";
    "org.ayatana.indicator.application" = "talk";
    "org.sigxcpu.Feedback" = "talk";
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

  # nixpak exposes /.flatpak-info, so Telegram uses FLATPAK_ID as its Wayland app ID.
  bubblewrap.env.FLATPAK_ID = appId;
}
