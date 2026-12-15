{
  config,
  lib,
  ...
}:

{
  xdg.portal.xdgOpenUsePortal = lib.mkIf config.custom.desktop.enable true;

  home-manager.users.${config.custom.mainUser} = {
    xdg = lib.mkMerge [
      {
        enable = true;
      }

      (lib.mkIf config.custom.desktop.enable {
        mimeApps = {
          enable = true;
          associations.added = {
            "text/*" = "nvim.desktop";
          };
          defaultApplications = {
            "text/*" = "nvim.desktop";
            "video/*" = "mpv.desktop";

            "application/json" = "nvim.desktop";
            "application/x-desktop" = "nvim.desktop";
            "application/x-shellscript" = "nvim.desktop";
            "application/xml" = "nvim.desktop";
            "application/yaml" = "nvim.desktop";

            "application/*-compressed-tar" = "org.gnome.FileRoller.desktop";
            "application/java-archive" = "org.gnome.FileRoller.desktop";
            "application/vnd.rar" = "org.gnome.FileRoller.desktop";
            "application/x-7z-compressed" = "org.gnome.FileRoller.desktop";
            "application/x-rpm" = "org.gnome.FileRoller.desktop";
            "application/zip" = "org.gnome.FileRoller.desktop";

            "application/epub+zip" = "com.github.johnfactotum.Foliate.desktop";
            "application/x-musescore" = "org.musescore.MuseScore.desktop";
          };
        };

        terminal-exec = {
          enable = true;
          settings.default = [ "com.mitchellh.ghostty.desktop" ];
        };

        userDirs = {
          enable = true;
          createDirectories = true;
          setSessionVariables = true;
        };
      })

      (lib.mkIf (config.custom.desktop.gui == "gnome") {
        mimeApps = {
          associations.added = {
            "audio/midi" = "org.gnome.Decibels.desktop";
          };
          defaultApplications = {
            "application/pdf" = "org.gnome.Papers.desktop";
            "audio/*" = "org.gnome.Decibels.desktop";
            "image/*" = "org.gnome.Loupe.desktop";
            "text/x-bibtex" = "org.gnome.World.Citations.desktop";
          };
        };
      })
    ];
  };
}
