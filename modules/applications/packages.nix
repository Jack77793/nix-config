{
  lib,
  osConfig,
  pkgs,
  ...
}:

let
  hasIntelVpl =
    pkgs.stdenv.hostPlatform.isLinux
    && pkgs.stdenv.hostPlatform.isx86_64
    && builtins.elem pkgs.vpl-gpu-rt (osConfig.hardware.graphics.extraPackages or [ ]);
in
{
  home.packages =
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
    ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      coreutils
      git
      macmon
      nodejs
      wget
      zulu
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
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
