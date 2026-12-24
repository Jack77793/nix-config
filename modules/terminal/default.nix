{
  config,
  lib,
  options,
  _class,
  ...
}:

{
  imports = [
    ./ghostty.nix
    ./packages.nix
    ./shell
    ./tmux.nix
    ./tools.nix
  ];

  config =
    if _class == "darwin" then
      {
        programs.ssh.extraConfig = ''
          AddKeysToAgent yes
        '';
      }
    else
      lib.mkIf (config.custom.profile != "sandbox") {
        preservation.preserveAt."/nix/persist".directories = [
          "/var/lib/plocate"
        ];

        environment.shellAliases = {
          locate = "locate --database /var/lib/plocate/plocate.db";
        };

        services.locate = {
          enable = true;
          output = "/var/lib/plocate/plocate.db";
          prunePaths = options.services.locate.prunePaths.default ++ [ "/home/.snapshots" ];
        };
      };
}
