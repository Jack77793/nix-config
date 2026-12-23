{
  config,
  lib,
  pkgs,
  ...
}:

let
  homeDir = config.users.users.${config.custom.mainUser}.home;
  isGnome = config.custom.desktop.gui == "gnome";

  iniFormat = pkgs.formats.ini {
    listToValue = lib.concatStringsSep ";";
  };

  userDirs = {
    XDG_DESKTOP_DIR = "${homeDir}/Desktop";
    XDG_DOCUMENTS_DIR = "${homeDir}/Documents";
    XDG_DOWNLOAD_DIR = "${homeDir}/Downloads";
    XDG_MUSIC_DIR = "${homeDir}/Music";
    XDG_PICTURES_DIR = "${homeDir}/Pictures";
    XDG_PROJECTS_DIR = "${homeDir}/Projects";
    XDG_PUBLICSHARE_DIR = "${homeDir}/Public";
    XDG_TEMPLATES_DIR = "${homeDir}/Templates";
    XDG_VIDEOS_DIR = "${homeDir}/Videos";
  };
in
lib.mkIf config.custom.desktop.enable {
  xdg.portal.xdgOpenUsePortal = true;

  home-manager.users.${config.custom.mainUser} = lib.mkMerge [
    # MIME associations
    {
      xdg.configFile."mimeapps.list".source = iniFormat.generate "mimeapps.list" {
        "Added Associations" = {
          "text/*" = "nvim.desktop";
        }
        // lib.optionalAttrs isGnome {
          "audio/midi" = "org.gnome.Decibels.desktop";
        };
        "Default Applications" = {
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
        }
        // lib.optionalAttrs isGnome {
          "application/pdf" = "org.gnome.Papers.desktop";
          "audio/*" = "org.gnome.Decibels.desktop";
          "image/*" = "org.gnome.Loupe.desktop";
          "text/x-bibtex" = "org.gnome.World.Citations.desktop";
        };
      };
    }

    # Default terminal
    {
      home.packages = [ pkgs.xdg-terminal-exec ];
      xdg.configFile."xdg-terminals.list".text = "com.mitchellh.ghostty.desktop\n";
    }

    # XDG user directories
    {
      home = {
        packages = [ pkgs.xdg-user-dirs ];
        sessionVariables = userDirs;
      };
      xdg.configFile = {
        "user-dirs.conf".text = "enabled=False\n";
        "user-dirs.dirs".text = lib.generators.toKeyValue { } (
          lib.mapAttrs (_: value: ''"${value}"'') userDirs
        );
      };
    }
  ];
}
