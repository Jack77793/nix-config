{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.custom.development.python.extraPackages = lib.mkOption {
    type = lib.types.functionTo (lib.types.listOf lib.types.package);
    default = _: [ ];
    description = "Additional packages in the shared Python environment.";
  };

  config = lib.mkIf config.custom.development.python.enable {
    home-manager.users.${config.custom.mainUser}.home.packages = [
      (pkgs.python3.withPackages config.custom.development.python.extraPackages)
    ];
  };
}
