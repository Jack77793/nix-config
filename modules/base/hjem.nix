{
  config,
  lib,
  hjem,
  _class,
  ...
}:

{
  imports = [
    (if _class == "nixos" then hjem.nixosModules.default else hjem.darwinModules.default)
  ];

  config = {
    hjem = {
      clobberByDefault = false;

      users.${config.custom.mainUser} =
        { config, hjem-lib, ... }:
        let
          envVars = lib.filterAttrs (_: v: v != null) config.environment.sessionVariables;
        in
        {
          xdg.config.files."environment.d/10-hjem.conf" = lib.mkIf (_class == "nixos" && envVars != { }) {
            generator = lib.generators.toKeyValue {
              mkKeyValue = name: value: "${name}=${hjem-lib.toEnv value}";
            };
            value = envVars;
          };
        };
    };
  }
  // lib.optionalAttrs (_class == "nixos") {
    preservation.preserveAt."/nix/persist".directories = [
      "/var/lib/hjem"
    ];
  };
}
