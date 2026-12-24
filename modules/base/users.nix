{
  config,
  lib,
  pkgs,
  myVars,
  _class,
  ...
}:

{
  options.custom = {
    mainUser = lib.mkOption {
      type = lib.types.nonEmptyStr;
      description = "The primary user whose Hjem configuration is managed";
    };
    shellPath = lib.mkOption {
      type = lib.types.nonEmptyStr;
      readOnly = true;
      default =
        let
          shell = if _class == "darwin" then pkgs.zsh else config.users.users.${config.custom.mainUser}.shell;
        in
        if lib.isDerivation shell then "${shell}${shell.shellPath}" else shell;
      description = "Resolved login shell path for the primary user";
    };
  }
  // lib.optionalAttrs (_class == "nixos") {
    defaultUser.enable = lib.mkEnableOption "default user";
  };

  config = {
    _module.args.myVars = import ./vars.nix;
  }
  // (
    if _class == "darwin" then
      {
        # Priority 900 overrides Hjem's mkDefault (throw ...) while allowing host configs to override it.
        system.primaryUser = lib.mkOverride 900 config.custom.mainUser;
        users.users.${config.custom.mainUser} = {
          name = lib.mkDefault config.custom.mainUser;
          home = lib.mkDefault "/Users/${config.custom.mainUser}";
        };
      }
    else
      {
        users = lib.mkIf config.custom.defaultUser.enable {
          mutableUsers = false;
          users.${config.custom.mainUser} = {
            isNormalUser = true;
            initialHashedPassword = myVars.initialHashedPassword;
            uid = 1000;
            # Priority 900 overrides NixOS mkDefault while allowing host configs (priority 100) to override it.
            shell = lib.mkOverride 900 pkgs.zsh;
            home = "/home/${config.custom.mainUser}";
            extraGroups = lib.mkDefault myVars.usergroups;
            openssh.authorizedKeys.keys = myVars.sshKeys;
          };
        };
        custom.mainUser = lib.mkIf config.custom.defaultUser.enable (lib.mkDefault myVars.username);
      }
  );
}
