{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

let
  hasIntelVpl =
    _class == "nixos"
    && pkgs.stdenv.hostPlatform.isx86_64
    && builtins.elem pkgs.vpl-gpu-rt (config.hardware.graphics.extraPackages or [ ]);
in
lib.mkIf config.custom.desktop.enable {
  home-manager.users.${config.custom.mainUser}.home.packages =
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
        // lib.optionalAttrs hasIntelVpl {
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
      macmon
      nodejs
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
}
