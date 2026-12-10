{
  config,
  lib,
  pkgs,
  options,
  ...
}:

lib.mkIf config.custom.hostDefaults.enable {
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
}
