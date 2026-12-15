{
  config,
  lib,
  _class,
  ...
}:

{
  home-manager.users.${config.custom.mainUser}.imports = lib.optionals config.custom.desktop.enable (
    [
      ./home.nix
    ]
    ++ lib.optionals (_class == "nixos") [
      ./cava.nix
      ./mpd.nix
      ./ncmpcpp.nix
    ]
  );
}
