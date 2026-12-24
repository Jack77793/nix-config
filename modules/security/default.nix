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

  config =
    if _class == "darwin" then
      {
        security.pam.services.sudo_local.touchIdAuth = true;
      }
    else
      lib.mkIf config.custom.desktop.enable {
        hjem.users.${config.custom.mainUser}.packages = with pkgs; [
          gcr_4
          seahorse
        ];
      };
}
