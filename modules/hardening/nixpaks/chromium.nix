{
  config,
  lib,
  osConfig,
  sloth,
  ...
}:

let
  exe = lib.getExe config.finalScript;
  inherit (config.flatpak) appId;
  secretPath = osConfig.age.secrets.chromium.path or null;
in
{
  app.binPath = "bin/chromium";
  flatpak.appId = "org.chromium.Chromium";
  pasta.enable = false;

  preExec = lib.optionalString (secretPath != null) ''
    if [ -r ${lib.escapeShellArg secretPath} ]; then
      {
        IFS= read -r GOOGLE_API_KEY || true
        IFS= read -r GOOGLE_DEFAULT_CLIENT_ID || true
        IFS= read -r GOOGLE_DEFAULT_CLIENT_SECRET || true
      } < ${lib.escapeShellArg secretPath}
      export GOOGLE_API_KEY GOOGLE_DEFAULT_CLIENT_ID GOOGLE_DEFAULT_CLIENT_SECRET
    fi
  '';

  desktopEntry = {
    desktopName = "Chromium";
    genericName = "Web Browser";
    comment = "Access the Internet";
    icon = "chromium";
    startupNotify = true;
    startupWMClass = "chromium-browser";
    categories = [
      "Network"
      "WebBrowser"
    ];
    mimeTypes = [
      "application/pdf"
      "application/rdf+xml"
      "application/rss+xml"
      "application/xhtml+xml"
      "application/xhtml_xml"
      "application/xml"
      "image/gif"
      "image/jpeg"
      "image/png"
      "image/webp"
      "text/html"
      "text/xml"
      "x-scheme-handler/chromium"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
      "x-scheme-handler/mailto"
      "x-scheme-handler/webcal"
    ];
    actions = {
      new-window = {
        name = "New Window";
        exec = "${exe} --new-window";
      };
      new-private-window = {
        name = "New Incognito Window";
        exec = "${exe} --incognito";
      };
    };
  };

  dbus.policies."org.freedesktop.secrets" = "talk";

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

  bubblewrap = {
    bind.rw = lib.mkAfter (
      with sloth;
      [
        (mkdir (concat' xdgConfigHome "/chromium"))
        (mkdir xdgDownloadDir)
      ]
    );
    bind.ro = lib.mkAfter (
      with sloth;
      [
        (concat' xdgConfigHome "/user-dirs.dirs")
        # Pre-create the socket directory so KeePassXC can connect even if started after Chromium.
        (mkdir (concat' runtimeDir "/app/org.keepassxc.KeePassXC"))
      ]
    );

    env = {
      CHROME_DESKTOP = "${appId}.desktop";
      LANG = lib.mkForce "zh_CN.UTF-8";
      XDG_DOWNLOAD_DIR = sloth.xdgDownloadDir;
    }
    // lib.genAttrs [
      "GOOGLE_API_KEY"
      "GOOGLE_DEFAULT_CLIENT_ID"
      "GOOGLE_DEFAULT_CLIENT_SECRET"
    ] (name: sloth.envOr name "");
  };
}
