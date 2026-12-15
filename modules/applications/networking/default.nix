{
  config,
  lib,
  _class,
  ...
}:

{
  imports = lib.optionals (_class == "nixos") [
    ./qbittorrent.nix
  ];

  home-manager.users.${config.custom.mainUser}.imports = lib.optionals config.custom.desktop.enable (
    [
      ./home.nix
    ]
    ++ lib.optionals (_class == "nixos") [
      ./browser.nix
      ./mail.nix
    ]
  );
}
