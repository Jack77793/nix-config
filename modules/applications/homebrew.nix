{ config, lib, ... }:

lib.mkIf config.custom.desktop.enable {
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
}
