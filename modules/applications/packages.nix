{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

lib.mkMerge [
  {
    home-manager.users = lib.mkIf config.custom.desktop.enable {
      ${config.custom.mainUser}.home.packages =
        with pkgs;
        [
          android-tools
          dig
          exiftool
          (ffmpeg.override (
            {
              withJxl = true;
              withUnfree = true;
            }
            // lib.optionalAttrs (_class == "nixos") {
              withVpl = true;
            }
          ))
          hugo
          imagemagick
          lilypond
          mediainfo
          nmap
          pnpm
          qpdf
          scrcpy
          shntool
          tokei
          vorbis-tools
        ]
        ++ lib.optionals (_class == "darwin") [
          coreutils
          git
          macmon
          nodejs
          wget
          zulu
        ]
        ++ lib.optionals (_class == "nixos") [
          audacity
          bleachbit
          caddy
          calibre
          cdrtools
          crosspipe
          davinci-resolve
          ddcutil
          dmidecode
          file-roller
          fio
          gimp-with-plugins
          gnome-power-manager
          goldendict-ng
          libreoffice
          libva-utils
          localsend
          mediainfo-gui
          meld
          mesa-demos
          moonlight-qt
          mpc
          musescore
          nvme-cli
          nvtopPackages.intel
          picard
          playerctl
          qalculate-gtk
          qbittorrent-enhanced
          qq
          remmina
          telegram-desktop
          wechat
          wemeet
          wineWow64Packages.staging
          wl-clipboard
          zotero
        ];
    };
  }
  (lib.optionalAttrs (_class == "darwin") {
    homebrew = {
      enable = true;
      enableZshIntegration = true;
      onActivation.cleanup = "zap";
      casks = [
        "adobe-acrobat-reader"
        "antigravity"
        "audacity"
        "caffeine"
        "calibre"
        "element"
        "ghostty"
        "gimp"
        "google-chrome"
        "iina"
        "kde-connect"
        "keepassxc"
        "keka"
        "libreoffice"
        {
          name = "libreoffice-language-pack";
          args.language = "zh-CN";
        }
        "localsend"
        "moonlight"
        "musescore"
        "musicbrainz-picard"
        "neovide-app"
        "netnewswire"
        "obs"
        "onedrive"
        "openinterminal-lite"
        "pearcleaner"
        "petrichor"
        "prismlauncher"
        "sfm"
        "squirrel-app"
        "steam"
        "telegram"
        "thunderbird"
        "utm"
        "zotero"
      ];
    };
  })
]
