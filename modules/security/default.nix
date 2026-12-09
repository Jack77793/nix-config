{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

{
  imports = [
    ./secrets.nix
  ]
  ++ lib.optionals (_class == "nixos") [
    ./fingerprint.nix
  ];

  config = lib.mkMerge [
    (lib.mkIf ((config.custom.profile or null) != "sandbox") {
      home-manager.users.${config.custom.mainUser}.imports = [ ./gpg.nix ];
    })
    (lib.mkIf (_class == "nixos" && config.custom.desktop.enable) {
      home-manager.users.${config.custom.mainUser} = {
        imports = [ ./keepassxc.nix ];
        home.packages = [ pkgs.gcr_4 ];
      };
    })
    (lib.optionalAttrs (_class == "darwin") {
      security.pam.services.sudo_local.touchIdAuth = true;
    })
  ];
}
