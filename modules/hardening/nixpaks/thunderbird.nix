{
  config,
  lib,
  sloth,
  ...
}:

let
  exe = lib.getExe config.finalScript;
  inherit (config.flatpak) appId;
in
{
  app.binPath = "bin/thunderbird";
  flatpak.appId = "org.mozilla.Thunderbird";

  desktopEntry = {
    desktopName = "Thunderbird";
    genericName = "Email Client";
    comment = "Read and write e-mails or RSS feeds, or manage tasks on calendars.";
    exec = "${exe} --name ${appId} %U";
    icon = "thunderbird";
    startupNotify = true;
    startupWMClass = appId;
    categories = [
      "Network"
      "Chat"
      "Email"
      "Feed"
      "GTK"
      "News"
    ];
    keywords = [
      "mail"
      "email"
      "e-mail"
      "messages"
      "rss"
      "calendar"
      "address book"
      "addressbook"
      "chat"
    ];
    mimeTypes = [
      "message/rfc822"
      "x-scheme-handler/mailto"
      "text/calendar"
      "text/x-vcard"
    ];
    actions.profile-manager-window = {
      name = "Profile Manager";
      exec = "${exe} --ProfileManager";
    };
  };

  dbus.policies."org.mozilla.thunderbird.*" = "own";

  desktopIntegration = {
    notifications = true;
    tray = true;
    accessibility = true;
  };
  portalGroups = {
    fileChooser = true;
    openUri = true;
    notifications = true;
    inhibit = true;
    inputMethod = true;
  };

  bubblewrap = {
    bind.rw = lib.mkAfter (
      with sloth;
      [
        [
          (mkdir (concat' appDir "/thunderbird"))
          (concat' homeDir "/.thunderbird")
        ]
      ]
    );

    env.MOZ_DBUS_REMOTE = "1";
  };
}
