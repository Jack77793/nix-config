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
    ./secrets.nix
  ]
  ++ lib.optionals (_class == "nixos") [
    ./keepassxc.nix
  ];

  config =
    if _class == "darwin" then
      {
        security.pam.services.sudo_local.touchIdAuth = true;
      }
    else
      lib.mkMerge [
        (lib.mkIf config.custom.desktop.enable {
          hjem.users.${config.custom.mainUser}.packages = with pkgs; [
            gcr_4
            seahorse
          ];
        })

        (lib.mkIf config.services.fprintd.enable {
          preservation.preserveAt."/nix/persist".directories = [
            {
              directory = "/var/lib/fprint";
              mode = "0700";
            }
          ];
        })
      ];
}
