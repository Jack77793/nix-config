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

  config = lib.mkIf config.custom.desktop.enable (
    lib.mkMerge [
      # rclone
      {
        home-manager.users.${config.custom.mainUser}.home.packages = [ pkgs.rclone ];
      }

      # yt-dlp
      {
        home-manager.users.${config.custom.mainUser} = {
          home.packages = [ pkgs.yt-dlp ];
          xdg.configFile."yt-dlp/config".text = ''
            --downloader aria2c
            --downloader-args aria2c:'-c -x16 -s16 -k1M'
          '';
        };
      }
    ]
  );
}
