{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

{
  imports = [
    ./gpg.nix
  ]
  ++ lib.optionals (_class == "nixos") [
    ./fingerprint.nix
    ./keepassxc.nix
    ./secrets.nix
  ];

  config = lib.mkMerge [
    (lib.mkIf (_class == "nixos" && config.custom.desktop.enable) {
      home-manager.users.${config.custom.mainUser}.home.packages = with pkgs; [
        gcr_4
        seahorse
      ];
    })
    (lib.optionalAttrs (_class == "darwin") {
      security.pam.services.sudo_local.touchIdAuth = true;
    })
  ];
}
