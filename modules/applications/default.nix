{
  config,
  lib,
  _class,
  ...
}:

{
  imports = [
    ./gaming
    ./media
    ./networking
  ]
  ++ lib.optionals (_class == "darwin") [
    ./homebrew.nix
  ];

  home-manager.users.${config.custom.mainUser}.imports = lib.optionals config.custom.desktop.enable [
    ./documents.nix
    ./packages.nix
  ];
}
