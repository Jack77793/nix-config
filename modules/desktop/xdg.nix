{
  config,
  lib,
  pkgs,
  ...
}:

let
  homeDir = config.users.users.${config.custom.mainUser}.home;
  isGnome = config.custom.desktop.gui == "gnome";
  keyValueFormat = pkgs.formats.keyValue { };

  userDirNames = {
    DESKTOP = "Desktop";
    DOCUMENTS = "Documents";
    DOWNLOAD = "Downloads";
    MUSIC = "Music";
    PICTURES = "Pictures";
    PROJECTS = "Projects";
    PUBLICSHARE = "Public";
    TEMPLATES = "Templates";
    VIDEOS = "Videos";
  };

  userDirs = lib.mapAttrs' (
    key: dir: lib.nameValuePair "XDG_${key}_DIR" "${homeDir}/${dir}"
  ) userDirNames;
in
lib.mkIf config.custom.desktop.enable {
  xdg.portal.xdgOpenUsePortal = true;

  hjem.users.${config.custom.mainUser} = {
    packages = with pkgs; [
      xdg-terminal-exec
      xdg-user-dirs
    ];

    environment.sessionVariables = userDirs;

    files = lib.genAttrs (lib.attrValues userDirNames) (_: {
      type = "directory";
    });

    xdg = {
      mime-apps = {
        added-associations = {
          "text/*" = "nvim.desktop";
        }
        // lib.optionalAttrs isGnome {
          "audio/midi" = "org.gnome.Decibels.desktop";
        };
        default-applications = {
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

      config.files = {
        "xdg-terminals.list".text = "com.mitchellh.ghostty.desktop\n";
        "user-dirs.conf" = {
          generator = keyValueFormat.generate "user-dirs.conf";
          value.enabled = "False";
        };
        "user-dirs.dirs" = {
          generator = keyValueFormat.generate "user-dirs.dirs";
          value = lib.mapAttrs (_: value: ''"${value}"'') userDirs;
        };
      };
    };
  };
}
