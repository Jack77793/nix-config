{
  lib,
  osConfig,
  pkgs,
  sloth,
  ...
}:

{
  app = {
    package = pkgs.steam.override {
      extraPkgs =
        p: with p; [
          gamescope
          mangohud
          sarasa-gothic
        ];
      extraLibraries =
        p:
        with osConfig.hardware.graphics;
        if p.stdenv.hostPlatform.is64bit then
          [ package ] ++ extraPackages
        else
          [ package32 ] ++ extraPackages32;
    };
    binPath = "bin/steam";
  };
  flatpak.appId = "com.valvesoftware.Steam";
  pasta.enable = false;

  desktopEntry = {
    desktopName = "Steam";
    comment = "Application for managing and playing games on Steam";
    icon = "steam";
    startupNotify = true;
    startupWMClass = "steam";
    categories = [
      "Network"
      "FileTransfer"
      "Game"
    ];
    mimeTypes = [
      "x-scheme-handler/steam"
      "x-scheme-handler/steamlink"
    ];
    extraConfig.PrefersNonDefaultGPU = "true";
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
    sockets = {
      x11 = true;
      pipewire = true;
    };

    bind.rw = lib.mkMerge [
      (lib.mkBefore (
        with sloth;
        [
          [
            (mkdir (concat' appDir "/home"))
            homeDir
          ]
        ]
      ))
      (lib.mkAfter [
        (sloth.concat' sloth.homeDir "/Games/steam")
      ])
    ];

    bind.ro = lib.mkAfter [
      "/run/opengl-driver-32"
      "/etc/passwd"
      "/etc/group"
      "/etc/nsswitch.conf"
      "/etc/os-release"
      "/etc/alsa"
      "/etc/asound.conf"
      "/etc/static/alsa"
      "/sys/bus/pci"
      "/sys/class/drm"
      "/sys/class/hwmon"
      "/sys/class/powercap"
      "/sys/class/thermal"
      "/sys/devices/system/cpu"
      (sloth.concat' sloth.xdgConfigHome "/MangoHud")
    ];

    env = lib.genAttrs [
      "DISPLAY"
      "XAUTHORITY"
    ] (name: sloth.envOr name "");
  };
}
