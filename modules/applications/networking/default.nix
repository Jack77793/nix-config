{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

{
  imports = [
    ./aria2.nix
  ]
  ++ lib.optionals (_class == "nixos") [
    ./browser.nix
    ./mail.nix
    ./qbittorrent.nix
  ];

  config = lib.mkIf config.custom.desktop.enable {
    hjem.users.${config.custom.mainUser} = {
      packages = with pkgs; [
        rclone
        yt-dlp
      ];

      xdg.config.files."yt-dlp/config".text = ''
        --downloader aria2c
        --downloader-args aria2c:'-c -x16 -s16 -k1M'
      '';
    };
  };
}
